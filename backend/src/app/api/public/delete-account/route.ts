import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { Customer } from '@/models/Customer';
import { FcmDeviceToken } from '@/models/FcmDeviceToken';
import { Order } from '@/models/Order';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Invoice } from '@/models/Invoice';
import { LoginHistory } from '@/models/LoginHistory';
import { AuditLog } from '@/models/AuditLog';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { notifyResourceChanged } from '@/lib/site-sync';

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`delete-account:${ip}`, 10, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many requests. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const body = await req.json();
    const phone = String(body.phone || '').trim().slice(0, 30);
    const confirmationText = String(body.confirmationText || '').trim().toUpperCase();
    const verified = body.verified === true;
    const reason = String(body.reason || '').trim().slice(0, 300);

    if (!phone) {
      return NextResponse.json(
        { error: 'Authenticated phone number is required.' },
        { status: 400 }
      );
    }
    if (!verified) {
      return NextResponse.json(
        { error: 'User verification is required before account deletion.' },
        { status: 403 }
      );
    }
    if (confirmationText !== 'DELETE') {
      return NextResponse.json(
        { error: 'Please type DELETE to confirm permanent account deletion.' },
        { status: 400 }
      );
    }

    if (!isMongoConfigured()) {
      return NextResponse.json(
        { error: 'Database is not configured on the server.' },
        { status: 503 }
      );
    }

    await connectToDatabase();

    // Prevent deletion if the customer has active, undelivered orders in progress.
    const activeOrdersCount = await Order.countDocuments({
      customerPhone: phone,
      status: { $in: ['pending', 'confirmed', 'processing', 'dispatched'] },
    });
    if (activeOrdersCount > 0) {
      return NextResponse.json(
        {
          error: `You currently have ${activeOrdersCount} active order(s) in progress. Please wait until delivery is completed or cancelled before deleting your account.`,
          activeOrders: activeOrdersCount,
        },
        { status: 409 }
      );
    }

    const anonymizedLabel = `Deleted User (${phone.slice(-4).padStart(4, '*')})`;

    const [custRes, fcmRes, orderRes, payRes, invRes, loginRes] = await Promise.all([
      Customer.deleteMany({ phone }),
      FcmDeviceToken.deleteMany({ phone }),
      Order.updateMany(
        { customerPhone: phone },
        {
          $set: {
            customerName: 'Deleted User',
            customerPhone: 'ANONYMIZED',
            customerEmail: '',
            deliveryAddress: 'REDACTED',
          },
        }
      ),
      PaymentOrder.updateMany(
        { customerPhone: phone },
        {
          $set: {
            customerName: 'Deleted User',
            customerPhone: 'ANONYMIZED',
            customerEmail: '',
          },
        }
      ),
      Invoice.updateMany(
        { customerPhone: phone },
        {
          $set: {
            customerName: 'Deleted User',
            customerPhone: 'ANONYMIZED',
            customerAddress: 'REDACTED',
          },
        }
      ),
      LoginHistory.updateMany(
        { phone },
        {
          $set: {
            name: 'Deleted User',
            phone: 'ANONYMIZED',
            email: 'deleted',
          },
        }
      ),
    ]);

    await AuditLog.create({
      actorEmail: anonymizedLabel,
      actorRole: 'customer',
      action: 'delete',
      resource: 'customer',
      resourceId: anonymizedLabel,
      summary: `Customer deleted account via app. Profile removed (${custRes.deletedCount}), tokens removed (${fcmRes.deletedCount}), orders anonymized (${orderRes.modifiedCount}), payments anonymized (${payRes.modifiedCount}), invoices anonymized (${invRes.modifiedCount}).${reason ? ` Reason: ${reason}` : ''}`,
    });

    notifyResourceChanged('customers', 'delete');

    return NextResponse.json({
      ok: true,
      deletedAt: new Date().toISOString(),
      deletedProfileCount: custRes.deletedCount,
      removedDeviceTokens: fcmRes.deletedCount,
      anonymizedOrdersCount: orderRes.modifiedCount,
      anonymizedPaymentsCount: payRes.modifiedCount,
      anonymizedLoginRecords: loginRes.modifiedCount,
      retentionNote:
        'Your profile and notification tokens have been permanently deleted. Completed order and payment records have been anonymized and retained only as required by tax and accounting law.',
    });
  } catch (error) {
    const errMsg = error instanceof Error ? error.message : 'Account deletion failed';
    return NextResponse.json({ error: errMsg }, { status: 500 });
  }
}

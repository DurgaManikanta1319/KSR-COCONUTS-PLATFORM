import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { recordAuditLog } from '@/lib/site-sync';
import { Customer } from '@/models/Customer';
import { Order } from '@/models/Order';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Inquiry } from '@/models/Inquiry';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const [customers, orders, payments, inquiries] = await Promise.all([
      Customer.find().sort({ createdAt: -1 }).lean(),
      Order.find().select('customerPhone customerName totalAmount status createdAt orderNumber').sort({ createdAt: -1 }).limit(300).lean(),
      PaymentOrder.find().select('customerPhone customerName totalAmount status createdAt orderRef').sort({ createdAt: -1 }).limit(300).lean(),
      Inquiry.find().select('phone customerName type status message createdAt').sort({ createdAt: -1 }).limit(300).lean(),
    ]);

    return NextResponse.json({
      items: customers,
      orders,
      payments,
      inquiries,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load customers';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const body = await req.json();
    const name = String(body.name || '').trim();
    const phone = String(body.phone || '').trim();
    if (!name || !phone) {
      return NextResponse.json({ error: 'Name and phone are required' }, { status: 400 });
    }

    const created = await Customer.findOneAndUpdate(
      { phone },
      {
        $set: {
          name,
          phone,
          email: String(body.email || '').trim(),
          address: String(body.address || '').trim(),
          pinCode: String(body.pinCode || '').trim(),
          segment: body.segment || 'retail',
          notes: String(body.notes || '').trim(),
        },
      },
      { new: true, upsert: true, runValidators: true }
    );

    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'create',
      resource: 'customers',
      resourceId: String(created._id),
      summary: `Saved customer ${created.name} (${created.phone})`,
    });

    return NextResponse.json({ item: created }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to save customer';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

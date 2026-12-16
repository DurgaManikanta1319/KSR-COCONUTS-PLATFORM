import { NextRequest, NextResponse } from 'next/server';
import mongoose from 'mongoose';
import { requireAdminAndDb } from '@/lib/admin-api';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import { Order } from '@/models/Order';
import { Invoice } from '@/models/Invoice';

export async function PATCH(
  req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const { id } = await context.params;
    if (!mongoose.isValidObjectId(id)) {
      return NextResponse.json({ error: 'Invalid ID' }, { status: 400 });
    }

    const body = await req.json();
    const order = await Order.findById(id);
    if (!order) {
      return NextResponse.json({ error: 'Order not found' }, { status: 404 });
    }

    if (body.generateInvoice) {
      if (order.invoiceId) {
        return NextResponse.json({ item: order, invoiceId: order.invoiceId });
      }
      const invoice = await Invoice.create({
        invoiceNumber: `KSR-INV-${Date.now().toString().slice(-6)}`,
        billType: 'TAX INVOICE',
        status: order.paymentStatus === 'paid' ? 'paid' : 'pending',
        issueDate: new Date().toISOString().slice(0, 10),
        customer: {
          name: order.customerName,
          phone: order.customerPhone,
          email: order.customerEmail,
          address: order.deliveryAddress,
          gstin: '',
        },
        dispatch: {
          deliveryZone: order.deliveryZone,
          vehicleNumber: '',
          driverContact: order.assignedDriver,
        },
        items: order.items.map((it) => ({
          name: it.productName,
          description: it.variant,
          hsnCode: '0801',
          unit: 'pcs',
          quantity: it.quantity,
          rate: it.unitPrice,
          amount: it.total,
        })),
        subtotal: order.subtotal || order.totalAmount,
        discountAmount: order.discountAmount || 0,
        deliveryCharge: order.deliveryCharge || 0,
        grandTotal: order.totalAmount,
        amountPaid: order.paymentStatus === 'paid' ? order.totalAmount : 0,
        balanceDue: order.paymentStatus === 'paid' ? 0 : order.totalAmount,
        paymentMethod: order.paymentMethod,
      });

      order.invoiceId = String(invoice._id);
      await order.save();

      notifyResourceChanged('orders', 'update');
      recordAuditLog({
        actorEmail: auth.session.email,
        actorRole: auth.session.role,
        action: 'create',
        resource: 'invoices',
        resourceId: String(invoice._id),
        summary: `Generated invoice ${invoice.invoiceNumber} from order ${order.orderNumber}`,
      });

      return NextResponse.json({ item: order, invoice });
    }

    const allowedFields = [
      'status',
      'paymentStatus',
      'deliveryStatus',
      'assignedDriver',
      'deliveryZone',
      'refundAmount',
      'refundReason',
      'notes',
    ] as const;

    for (const key of allowedFields) {
      if (key in body) {
        (order as unknown as Record<string, unknown>)[key] = body[key];
      }
    }

    await order.save();
    notifyResourceChanged('orders', 'update');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'update',
      resource: 'orders',
      resourceId: id,
      summary: `Updated order ${order.orderNumber} (status: ${order.status})`,
    });

    return NextResponse.json({ item: order });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to update order';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

export async function DELETE(
  _req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const { id } = await context.params;
    if (!mongoose.isValidObjectId(id)) {
      return NextResponse.json({ error: 'Invalid ID' }, { status: 400 });
    }
    const deleted = await Order.findByIdAndDelete(id);
    if (!deleted) {
      return NextResponse.json({ error: 'Order not found' }, { status: 404 });
    }
    notifyResourceChanged('orders', 'delete');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'delete',
      resource: 'orders',
      resourceId: id,
      summary: `Deleted order ${deleted.orderNumber}`,
    });
    return NextResponse.json({ ok: true });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to delete order';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

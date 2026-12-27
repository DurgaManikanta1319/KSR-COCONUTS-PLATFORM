import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { Order } from '@/models/Order';
import { Product } from '@/models/Product';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  const { searchParams } = new URL(req.url);
  const scope = searchParams.get('scope') || 'active'; // 'active' | 'today'

  const query: Record<string, unknown> = {
    status: { $in: ['pending', 'confirmed', 'processing', 'dispatched'] },
  };

  if (scope === 'today') {
    const start = new Date();
    start.setHours(0, 0, 0, 0);
    query.createdAt = { $gte: start };
  }

  const [orders, lowStockProducts] = await Promise.all([
    Order.find(query).sort({ createdAt: -1 }).lean(),
    Product.find({ $or: [{ stock: false }, { stockQty: { $lte: 10 } }] })
      .sort({ stockQty: 1 })
      .lean(),
  ]);

  const varietyMap = new Map<
    string,
    { productName: string; variant: string; totalQty: number; orderCount: number }
  >();
  const zoneMap = new Map<
    string,
    {
      zone: string;
      totalQty: number;
      orderCount: number;
      orders: Array<{
        _id: string;
        orderNumber: string;
        customerName: string;
        customerPhone: string;
        deliveryAddress: string;
        status: string;
        totalAmount: number;
        itemsSummary: string;
      }>;
    }
  >();

  let totalPieces = 0;

  for (const order of orders) {
    const zoneKey = (order.deliveryZone || 'Unassigned Zone').trim();
    if (!zoneMap.has(zoneKey)) {
      zoneMap.set(zoneKey, {
        zone: zoneKey,
        totalQty: 0,
        orderCount: 0,
        orders: [],
      });
    }
    const zoneEntry = zoneMap.get(zoneKey)!;
    zoneEntry.orderCount += 1;

    let orderQty = 0;
    const summaryParts: string[] = [];

    for (const item of order.items || []) {
      const qty = Number(item.quantity || 0);
      orderQty += qty;
      totalPieces += qty;
      const pName = item.productName || 'Coconut';
      const variant = item.variant || 'Standard';
      summaryParts.push(`${qty}× ${pName}${variant ? ` (${variant})` : ''}`);

      const vKey = `${pName}::${variant}`;
      const existing = varietyMap.get(vKey);
      if (existing) {
        existing.totalQty += qty;
        existing.orderCount += 1;
      } else {
        varietyMap.set(vKey, {
          productName: pName,
          variant,
          totalQty: qty,
          orderCount: 1,
        });
      }
    }

    zoneEntry.totalQty += orderQty;
    zoneEntry.orders.push({
      _id: String(order._id),
      orderNumber: order.orderNumber,
      customerName: order.customerName,
      customerPhone: order.customerPhone || '',
      deliveryAddress: order.deliveryAddress || '',
      status: order.status,
      totalAmount: order.totalAmount,
      itemsSummary: summaryParts.join(', '),
    });
  }

  return NextResponse.json({
    generatedAt: new Date().toISOString(),
    scope,
    totalOrders: orders.length,
    totalPieces,
    byVariety: Array.from(varietyMap.values()).sort((a, b) => b.totalQty - a.totalQty),
    byZone: Array.from(zoneMap.values()).sort((a, b) => b.totalQty - a.totalQty),
    lowStockProducts: lowStockProducts.map((p) => ({
      _id: String(p._id),
      slug: p.slug,
      name: p.title?.en || p.slug,
      stock: p.stock,
      stockQty: p.stockQty ?? 0,
    })),
  });
}

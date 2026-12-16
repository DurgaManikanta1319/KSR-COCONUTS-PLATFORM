import { NextRequest, NextResponse } from 'next/server';
import mongoose from 'mongoose';
import { requireAdminAndDb } from '@/lib/admin-api';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import { Product } from '@/models/Product';
import { InventoryMovement, type InventoryMovementType } from '@/models/InventoryMovement';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const [products, movements] = await Promise.all([
      Product.find()
        .select('slug title stock stockQty lowStockThreshold damagedQty price')
        .sort({ sortOrder: 1, createdAt: 1 })
        .lean(),
      InventoryMovement.find().sort({ createdAt: -1 }).limit(60).lean(),
    ]);

    return NextResponse.json({ products, movements });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load inventory';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const body = await req.json();
    const { productId, type, quantity, reason, lowStockThreshold } = body as {
      productId?: string;
      type?: InventoryMovementType;
      quantity?: number;
      reason?: string;
      lowStockThreshold?: number;
    };

    if (!productId || !mongoose.isValidObjectId(productId)) {
      return NextResponse.json({ error: 'Valid productId is required' }, { status: 400 });
    }

    const product = await Product.findById(productId);
    if (!product) {
      return NextResponse.json({ error: 'Product not found' }, { status: 404 });
    }

    if (typeof lowStockThreshold === 'number' && lowStockThreshold >= 0) {
      product.lowStockThreshold = lowStockThreshold;
    }

    const qty = Math.max(0, Math.floor(Number(quantity || 0)));
    const previousQty = Number(product.stockQty || 0);
    let newQty = previousQty;

    if (type === 'in') {
      newQty = previousQty + qty;
    } else if (type === 'out') {
      newQty = Math.max(0, previousQty - qty);
    } else if (type === 'damaged') {
      newQty = Math.max(0, previousQty - qty);
      product.damagedQty = Number(product.damagedQty || 0) + qty;
    } else if (type === 'adjustment') {
      newQty = qty;
    } else {
      return NextResponse.json({ error: 'Invalid movement type' }, { status: 400 });
    }

    product.stockQty = newQty;
    product.stock = newQty > 0;
    await product.save();

    const movement = await InventoryMovement.create({
      productId: String(product._id),
      productName: product.title.en,
      type,
      quantity: qty,
      previousQty,
      newQty,
      reason: String(reason || `${type} update`).slice(0, 200),
      performedBy: auth.session.email,
    });

    notifyResourceChanged('products', 'update');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'update',
      resource: 'inventory',
      resourceId: String(product._id),
      summary: `${product.title.en} (${type}): ${previousQty} → ${newQty}`,
    });

    return NextResponse.json({ product, movement });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Inventory update failed';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

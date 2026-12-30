import { NextRequest, NextResponse } from 'next/server';
import mongoose, { type Model } from 'mongoose';
import { requireAdminAndDb } from '@/lib/admin-api';
import { replaceDataImagesWithCloudinary } from '@/lib/cloudinary';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';

const MODEL_TO_RESOURCE: Record<string, string> = {
  Product: 'products',
  DeliveryZone: 'delivery',
  GalleryItem: 'gallery',
  Review: 'reviews',
  FAQ: 'faqs',
  FestivalBanner: 'festivals',
  Inquiry: 'inquiries',
  PaymentOrder: 'payments',
  Invoice: 'invoices',
};

const IMMUTABLE_FIELDS = new Set(['_id', 'createdAt', 'updatedAt', '__v']);

function sanitizePayload(input: unknown): Record<string, unknown> {
  if (!input || typeof input !== 'object' || Array.isArray(input)) {
    return {};
  }
  const clean: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(input as Record<string, unknown>)) {
    if (key.startsWith('$') || IMMUTABLE_FIELDS.has(key)) continue;
    if (value && typeof value === 'object' && !Array.isArray(value) && !(value instanceof Date)) {
      clean[key] = sanitizePayload(value);
    } else {
      clean[key] = value;
    }
  }
  return clean;
}

function getResourceName<T>(model: Model<T>): string {
  return MODEL_TO_RESOURCE[model.modelName] || model.modelName.toLowerCase();
}

export function makeCollectionHandlers<T>(
  model: Model<T>,
  defaultSort: Record<string, 1 | -1> = { sortOrder: 1, createdAt: -1 }
) {
  const resource = getResourceName(model);

  async function GET(req: NextRequest) {
    const auth = await requireAdminAndDb();
    if (!auth.ok) return auth.response;

    try {
      const searchParams = req.nextUrl.searchParams;
      const status = searchParams.get('status');
      const pageParam = searchParams.get('page');
      const limitParam = searchParams.get('limit');

      const filter: Record<string, unknown> = {};
      if (status && status !== 'all') {
        filter.status = status;
      }

      if (pageParam || limitParam) {
        const page = Math.max(1, Number(pageParam || 1));
        const limit = Math.min(200, Math.max(1, Number(limitParam || 50)));
        const skip = (page - 1) * limit;

        const [items, total] = await Promise.all([
          model.find(filter).sort(defaultSort).skip(skip).limit(limit).lean(),
          model.countDocuments(filter),
        ]);

        return NextResponse.json({
          items,
          total,
          page,
          limit,
          totalPages: Math.max(1, Math.ceil(total / limit)),
        });
      }

      const items = await model.find(filter).sort(defaultSort).lean();
      return NextResponse.json({ items, total: items.length });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Failed to fetch items';
      return NextResponse.json({ error: message }, { status: 500 });
    }
  }

  async function POST(req: NextRequest) {
    const auth = await requireAdminAndDb();
    if (!auth.ok) return auth.response;

    try {
      const rawBody = await req.json();
      const body = await replaceDataImagesWithCloudinary(
        sanitizePayload(rawBody),
        `ksr-coconuts/${resource}`
      );
      const created = await model.create(body as Parameters<typeof model.create>[0]);

      notifyResourceChanged(resource, 'create');
      recordAuditLog({
        actorEmail: auth.session.email,
        actorRole: auth.session.role,
        action: 'create',
        resource,
        resourceId: String((created as { _id?: unknown })._id ?? ''),
        summary: `Created ${resource} item`,
      });

      return NextResponse.json({ item: created }, { status: 201 });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Failed to create item';
      return NextResponse.json({ error: message }, { status: 400 });
    }
  }

  return { GET, POST };
}

export function makeItemHandlers<T>(model: Model<T>) {
  const resource = getResourceName(model);

  async function PATCH(
    req: NextRequest,
    context: { params: Promise<{ id: string }> }
  ) {
    const auth = await requireAdminAndDb();
    if (!auth.ok) return auth.response;

    try {
      const { id } = await context.params;
      if (!mongoose.isValidObjectId(id)) {
        return NextResponse.json({ error: 'Invalid ID format' }, { status: 400 });
      }

      const rawBody = await req.json();
      const body = await replaceDataImagesWithCloudinary(
        sanitizePayload(rawBody),
        `ksr-coconuts/${resource}`
      );
      if (Object.keys(body).length === 0) {
        return NextResponse.json({ error: 'No valid fields to update' }, { status: 400 });
      }

      const updated = await model.findByIdAndUpdate(
        id,
        { $set: body },
        {
          new: true,
          runValidators: true,
        }
      );
      if (!updated) {
        return NextResponse.json({ error: 'Not found' }, { status: 404 });
      }

      notifyResourceChanged(resource, 'update');
      recordAuditLog({
        actorEmail: auth.session.email,
        actorRole: auth.session.role,
        action: 'update',
        resource,
        resourceId: id,
        summary: `Updated ${resource} (${Object.keys(body).join(', ')})`,
      });

      return NextResponse.json({ item: updated });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Failed to update item';
      return NextResponse.json({ error: message }, { status: 400 });
    }
  }

  async function DELETE(
    _req: NextRequest,
    context: { params: Promise<{ id: string }> }
  ) {
    const auth = await requireAdminAndDb();
    if (!auth.ok) return auth.response;

    try {
      const { id } = await context.params;
      if (!mongoose.isValidObjectId(id)) {
        return NextResponse.json({ error: 'Invalid ID format' }, { status: 400 });
      }

      const deleted = await model.findByIdAndDelete(id);
      if (!deleted) {
        return NextResponse.json({ error: 'Not found' }, { status: 404 });
      }

      notifyResourceChanged(resource, 'delete');
      recordAuditLog({
        actorEmail: auth.session.email,
        actorRole: auth.session.role,
        action: 'delete',
        resource,
        resourceId: id,
        summary: `Deleted ${resource} item`,
      });

      return NextResponse.json({ ok: true });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Failed to delete item';
      return NextResponse.json({ error: message }, { status: 400 });
    }
  }

  return { PATCH, DELETE };
}

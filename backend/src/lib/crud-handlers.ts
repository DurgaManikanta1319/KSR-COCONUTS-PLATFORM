import { NextRequest, NextResponse } from 'next/server';
import type { Model } from 'mongoose';
import { requireAdminAndDb } from '@/lib/admin-api';

export function makeCollectionHandlers<T>(
  model: Model<T>,
  defaultSort: Record<string, 1 | -1> = { sortOrder: 1, createdAt: -1 }
) {
  async function GET() {
    const auth = await requireAdminAndDb();
    if (!auth.ok) return auth.response;

    try {
      const items = await model.find().sort(defaultSort).lean();
      return NextResponse.json({ items });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Failed to fetch items';
      return NextResponse.json({ error: message }, { status: 500 });
    }
  }

  async function POST(req: NextRequest) {
    const auth = await requireAdminAndDb();
    if (!auth.ok) return auth.response;

    try {
      const body = await req.json();
      const created = await model.create(body);
      return NextResponse.json({ item: created }, { status: 201 });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Failed to create item';
      return NextResponse.json({ error: message }, { status: 400 });
    }
  }

  return { GET, POST };
}

export function makeItemHandlers<T>(model: Model<T>) {
  async function PATCH(
    req: NextRequest,
    context: { params: Promise<{ id: string }> }
  ) {
    const auth = await requireAdminAndDb();
    if (!auth.ok) return auth.response;

    try {
      const { id } = await context.params;
      const body = await req.json();
      const updated = await model.findByIdAndUpdate(id, body, {
        new: true,
        runValidators: true,
      });
      if (!updated) {
        return NextResponse.json({ error: 'Not found' }, { status: 404 });
      }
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
      const deleted = await model.findByIdAndDelete(id);
      if (!deleted) {
        return NextResponse.json({ error: 'Not found' }, { status: 404 });
      }
      return NextResponse.json({ ok: true });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Failed to delete item';
      return NextResponse.json({ error: message }, { status: 400 });
    }
  }

  return { PATCH, DELETE };
}

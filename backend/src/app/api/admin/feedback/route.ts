import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { Feedback } from '@/models/Feedback';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  const { searchParams } = new URL(req.url);
  const status = searchParams.get('status');
  const category = searchParams.get('category');

  const query: Record<string, string> = {};
  if (status && status !== 'all') query.status = status;
  if (category && category !== 'all') query.category = category;

  const items = await Feedback.find(query).sort({ createdAt: -1 }).lean();
  return NextResponse.json({ items });
}

export async function PATCH(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  const body = await req.json();
  const id = String(body.id || '').trim();
  const status = String(body.status || '').trim();

  if (!id || !['new', 'reviewing', 'resolved'].includes(status)) {
    return NextResponse.json(
      { error: 'Valid id and status (new, reviewing, resolved) are required.' },
      { status: 400 }
    );
  }

  const updated = await Feedback.findByIdAndUpdate(
    id,
    { $set: { status } },
    { new: true }
  ).lean();

  if (!updated) {
    return NextResponse.json({ error: 'Feedback not found' }, { status: 404 });
  }

  await recordAuditLog({
    actorEmail: auth.session.email,
    actorRole: auth.session.role || 'admin',
    action: 'update',
    resource: 'feedback',
    resourceId: id,
    summary: `Marked feedback "${updated.subject}" as ${status}`,
  });
  notifyResourceChanged('inquiries', 'update');
  return NextResponse.json({ item: updated });
}

export async function DELETE(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  const { searchParams } = new URL(req.url);
  const id = searchParams.get('id');
  if (!id) {
    return NextResponse.json({ error: 'Missing feedback id' }, { status: 400 });
  }

  const deleted = await Feedback.findByIdAndDelete(id).lean();
  if (!deleted) {
    return NextResponse.json({ error: 'Feedback not found' }, { status: 404 });
  }

  await recordAuditLog({
    actorEmail: auth.session.email,
    actorRole: auth.session.role || 'admin',
    action: 'delete',
    resource: 'feedback',
    resourceId: id,
    summary: `Deleted feedback "${deleted.subject}"`,
  });
  return NextResponse.json({ ok: true });
}

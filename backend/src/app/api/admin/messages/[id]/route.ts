import { NextRequest, NextResponse } from 'next/server';
import mongoose from 'mongoose';
import { requireAdminAndDb } from '@/lib/admin-api';
import { recordAuditLog } from '@/lib/site-sync';
import { MessageTemplate } from '@/models/MessageTemplate';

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
    const allowed = [
      'category',
      'trigger',
      'title',
      'message',
      'notificationType',
      'target',
      'isActive',
      'autoSend',
      'scheduleMode',
      'scheduleTime',
      'scheduledAt',
    ] as const;

    const patch: Record<string, unknown> = {};
    for (const key of allowed) {
      if (key in body) {
        if (key === 'scheduledAt') {
          patch.scheduledAt = body.scheduledAt ? new Date(String(body.scheduledAt)) : null;
        } else {
          patch[key] = body[key];
        }
      }
    }

    const updated = await MessageTemplate.findByIdAndUpdate(
      id,
      { $set: patch },
      { new: true, runValidators: true }
    );

    if (!updated) {
      return NextResponse.json({ error: 'Message template not found' }, { status: 404 });
    }

    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'update',
      resource: 'messages',
      resourceId: id,
      summary: `Updated message template "${updated.trigger}"`,
    });

    return NextResponse.json({ item: updated });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to update message template';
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

    const deleted = await MessageTemplate.findByIdAndDelete(id);
    if (!deleted) {
      return NextResponse.json({ error: 'Message template not found' }, { status: 404 });
    }

    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'delete',
      resource: 'messages',
      resourceId: id,
      summary: `Deleted message template "${deleted.trigger}"`,
    });

    return NextResponse.json({ ok: true });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to delete message template';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

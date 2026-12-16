import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import { PushNotification } from '@/models/PushNotification';

export async function DELETE(
  _req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const { id } = await context.params;
    const deleted = await PushNotification.findByIdAndDelete(id).lean();
    if (!deleted) {
      return NextResponse.json({ error: 'Notification not found' }, { status: 404 });
    }

    notifyResourceChanged('notifications', 'delete');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'delete',
      resource: 'notifications',
      resourceId: id,
      summary: `Deleted notification "${deleted.title}"`,
    });

    return NextResponse.json({ ok: true });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to delete notification';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

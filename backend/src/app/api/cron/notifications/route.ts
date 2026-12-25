import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { runAutoNotificationDispatcher } from '@/messaging/auto-dispatcher';
import { requireAdminAndDb } from '@/lib/admin-api';

export const dynamic = 'force-dynamic';

async function executeCron(req: NextRequest, allowAdminCookie: boolean) {
  const cronSecret = process.env.CRON_SECRET?.trim();
  if (cronSecret) {
    const authHeader = req.headers.get('authorization') || '';
    const tokenOk = authHeader === `Bearer ${cronSecret}`;
    if (!tokenOk) {
      if (allowAdminCookie) {
        const adminAuth = await requireAdminAndDb();
        if (!adminAuth.ok) return adminAuth.response;
      } else {
        return NextResponse.json({ error: 'Unauthorized cron request' }, { status: 401 });
      }
    }
  } else if (allowAdminCookie) {
    const adminAuth = await requireAdminAndDb();
    if (!adminAuth.ok) return adminAuth.response;
  }

  if (!isMongoConfigured()) {
    return NextResponse.json({ ok: true, dispatched: 0, source: 'no-db' });
  }

  await connectToDatabase();
  const dispatched = await runAutoNotificationDispatcher(true);
  return NextResponse.json({
    ok: true,
    dispatched,
    checkedAt: new Date().toISOString(),
  });
}

export async function GET(req: NextRequest) {
  return executeCron(req, false);
}

export async function POST(req: NextRequest) {
  return executeCron(req, true);
}

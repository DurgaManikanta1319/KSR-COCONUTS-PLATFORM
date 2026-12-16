import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { AuditLog } from '@/models/AuditLog';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const limit = Math.min(200, Math.max(1, Number(req.nextUrl.searchParams.get('limit') || 50)));
    const items = await AuditLog.find().sort({ createdAt: -1 }).limit(limit).lean();
    return NextResponse.json({ items });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to fetch audit logs';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

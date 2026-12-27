import { NextResponse } from 'next/server';

export const dynamic = 'force-dynamic';

export async function GET() {
  return NextResponse.json({
    ok: true,
    dispatched: 0,
    disabled: true,
    message: 'Automatic cron and auto-sending messages are disabled. Send manually via Admin Panel.',
  });
}

export async function POST() {
  return NextResponse.json({
    ok: true,
    dispatched: 0,
    disabled: true,
    message: 'Automatic cron and auto-sending messages are disabled. Send manually via Admin Panel.',
  });
}

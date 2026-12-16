import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { AnalyticsEvent } from '@/models/AnalyticsEvent';

function detectDevice(ua: string): 'mobile' | 'tablet' | 'desktop' {
  const lower = ua.toLowerCase();
  if (/ipad|tablet|playbook|silk/.test(lower)) return 'tablet';
  if (/mobile|android|iphone|ipod|blackberry|iemobile|opera mini/.test(lower)) return 'mobile';
  return 'desktop';
}

export async function POST(req: NextRequest) {
  if (!isMongoConfigured()) {
    return NextResponse.json({ ok: true, recorded: false });
  }

  try {
    const body = await req.json();
    await connectToDatabase();

    const ua = req.headers.get('user-agent') || '';
    const device = detectDevice(ua);

    await AnalyticsEvent.create({
      type: body.type || 'pageview',
      path: typeof body.path === 'string' ? body.path.slice(0, 200) : '/',
      label: typeof body.label === 'string' ? body.label.slice(0, 120) : '',
      device,
      referrer: typeof body.referrer === 'string' && body.referrer ? body.referrer.slice(0, 200) : 'direct',
      sessionId: typeof body.sessionId === 'string' ? body.sessionId.slice(0, 80) : '',
    });

    return NextResponse.json({ ok: true, recorded: true }, { status: 201 });
  } catch {
    return NextResponse.json({ ok: false }, { status: 200 });
  }
}

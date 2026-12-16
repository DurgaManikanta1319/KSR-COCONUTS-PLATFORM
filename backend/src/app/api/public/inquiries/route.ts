import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { Inquiry } from '@/models/Inquiry';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { notifyResourceChanged } from '@/lib/site-sync';

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`inquiry:${ip}`, 20, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many requests. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const body = await req.json();
    const customerName = String(body.customerName || '').trim();
    const phone = String(body.phone || '').trim();

    if (!customerName || !phone) {
      return NextResponse.json(
        { error: 'Name and phone number are required' },
        { status: 400 }
      );
    }

    if (!isMongoConfigured()) {
      return NextResponse.json({ ok: true, saved: false });
    }

    await connectToDatabase();
    const created = await Inquiry.create({
      section: String(body.section || 'contact'),
      productName: String(body.productName || ''),
      customerName,
      phone,
      email: String(body.email || ''),
      quantity: String(body.quantity || ''),
      message: String(body.message || ''),
      status: 'new',
    });

    notifyResourceChanged('inquiries', 'create');

    return NextResponse.json({ ok: true, saved: true, id: created._id }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to save inquiry';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

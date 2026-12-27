import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { Feedback, FeedbackCategory } from '@/models/Feedback';
import { Inquiry } from '@/models/Inquiry';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { notifyResourceChanged } from '@/lib/site-sync';

const ALLOWED_CATEGORIES = new Set<FeedbackCategory>([
  'Bug Report',
  'Feature Request',
  'General Suggestion',
]);

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`feedback:${ip}`, 15, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many feedback submissions. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const body = await req.json();
    const rawCategory = String(body.category || '').trim() as FeedbackCategory;
    const subject = String(body.subject || '').trim().slice(0, 160);
    const message = String(body.message || '').trim().slice(0, 3000);
    const screenshotDataUrl = String(body.screenshotDataUrl || '').trim();
    const customerName = String(body.customerName || 'App User').trim().slice(0, 120) || 'App User';
    const phone = String(body.phone || '').trim().slice(0, 30);
    const appVersion = String(body.appVersion || '1.0.4').trim().slice(0, 30);

    if (!ALLOWED_CATEGORIES.has(rawCategory)) {
      return NextResponse.json(
        { error: 'Invalid feedback category.' },
        { status: 400 }
      );
    }
    if (subject.length < 3) {
      return NextResponse.json(
        { error: 'Please enter a subject (at least 3 characters).' },
        { status: 400 }
      );
    }
    if (message.length < 10) {
      return NextResponse.json(
        { error: 'Please enter a detailed message (at least 10 characters).' },
        { status: 400 }
      );
    }
    if (screenshotDataUrl && screenshotDataUrl.length > 900_000) {
      return NextResponse.json(
        { error: 'Screenshot attachment is too large (max ~650 KB).' },
        { status: 400 }
      );
    }

    if (!isMongoConfigured()) {
      return NextResponse.json(
        { error: 'Database is not configured on the server.' },
        { status: 503 }
      );
    }

    await connectToDatabase();

    const created = await Feedback.create({
      category: rawCategory,
      subject,
      message,
      screenshotDataUrl,
      customerName,
      phone,
      appVersion,
      status: 'new',
    });

    // Also mirror a summary into Inquiries so Admin Panel Inquiries shows it immediately.
    await Inquiry.create({
      section: 'app-feedback',
      productName: `${rawCategory}: ${subject}`,
      customerName,
      phone: phone || 'Not provided',
      email: '',
      quantity: screenshotDataUrl ? 'With screenshot' : 'Text only',
      message,
      status: 'new',
    });

    notifyResourceChanged('inquiries', 'create');

    return NextResponse.json(
      {
        ok: true,
        id: String(created._id),
        category: created.category,
        subject: created.subject,
        createdAt: created.createdAt ?? new Date().toISOString(),
      },
      { status: 201 }
    );
  } catch (error) {
    const errMsg = error instanceof Error ? error.message : 'Failed to submit feedback';
    return NextResponse.json({ error: errMsg }, { status: 500 });
  }
}

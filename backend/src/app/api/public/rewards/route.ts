import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { Customer } from '@/models/Customer';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';

function buildReferralCode(phone: string): string {
  const digits = phone.replace(/\D/g, '');
  const tail = digits.slice(-4).padStart(4, '0');
  const suffix = Math.random().toString(36).substring(2, 4).toUpperCase();
  return `KSR${tail}${suffix}`;
}

export async function GET(req: NextRequest) {
  const { searchParams } = new URL(req.url);
  const phone = String(searchParams.get('phone') || '').trim();
  if (!phone) {
    return NextResponse.json({ error: 'Phone number is required' }, { status: 400 });
  }
  if (!isMongoConfigured()) {
    return NextResponse.json({
      coinsBalance: 0,
      referralCode: buildReferralCode(phone),
      referredBy: '',
    });
  }

  await connectToDatabase();
  let customer = await Customer.findOne({ phone });
  if (!customer) {
    customer = await Customer.create({
      name: 'Customer',
      phone,
      referralCode: buildReferralCode(phone),
      coinsBalance: 0,
    });
  } else if (!customer.referralCode) {
    customer.referralCode = buildReferralCode(phone);
    await customer.save();
  }

  return NextResponse.json({
    coinsBalance: customer.coinsBalance ?? 0,
    referralCode: customer.referralCode,
    referredBy: customer.referredBy || '',
  });
}

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`rewards:${ip}`, 30, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many requests. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const body = await req.json();
    const action = String(body.action || '').trim();
    const phone = String(body.phone || '').trim();
    if (!phone) {
      return NextResponse.json({ error: 'Phone number is required' }, { status: 400 });
    }
    if (!isMongoConfigured()) {
      return NextResponse.json({ ok: true, coinsBalance: 0 });
    }

    await connectToDatabase();
    let customer = await Customer.findOne({ phone });
    if (!customer) {
      customer = await Customer.create({
        name: 'Customer',
        phone,
        referralCode: buildReferralCode(phone),
        coinsBalance: 0,
      });
    } else if (!customer.referralCode) {
      customer.referralCode = buildReferralCode(phone);
    }

    if (action === 'earn') {
      const amount = Math.max(0, Number(body.orderAmount || 0));
      const earned = Math.max(5, Math.floor(amount / 20));
      customer.coinsBalance = (customer.coinsBalance ?? 0) + earned;
      await customer.save();
      return NextResponse.json({
        ok: true,
        earned,
        coinsBalance: customer.coinsBalance,
        referralCode: customer.referralCode,
      });
    }

    if (action === 'redeem') {
      const requested = Math.max(0, Math.floor(Number(body.coins || 0)));
      const available = customer.coinsBalance ?? 0;
      const redeemed = Math.min(requested, available);
      customer.coinsBalance = available - redeemed;
      await customer.save();
      return NextResponse.json({
        ok: true,
        redeemed,
        coinsBalance: customer.coinsBalance,
      });
    }

    if (action === 'apply_referral') {
      const code = String(body.referralCode || '').trim().toUpperCase();
      if (!code) {
        return NextResponse.json({ error: 'Referral code is required' }, { status: 400 });
      }
      if (customer.referredBy) {
        return NextResponse.json(
          { error: 'A referral code has already been applied to your account.' },
          { status: 409 }
        );
      }
      if (code === customer.referralCode) {
        return NextResponse.json(
          { error: 'You cannot use your own referral code.' },
          { status: 400 }
        );
      }

      const referrer = await Customer.findOne({ referralCode: code });
      if (!referrer) {
        return NextResponse.json(
          { error: 'Invalid referral code. Please check with your friend.' },
          { status: 404 }
        );
      }

      const bonus = 25;
      customer.referredBy = code;
      customer.coinsBalance = (customer.coinsBalance ?? 0) + bonus;
      referrer.coinsBalance = (referrer.coinsBalance ?? 0) + bonus;
      await Promise.all([customer.save(), referrer.save()]);

      return NextResponse.json({
        ok: true,
        bonus,
        coinsBalance: customer.coinsBalance,
        referredBy: customer.referredBy,
      });
    }

    return NextResponse.json({ error: 'Unsupported action' }, { status: 400 });
  } catch (error) {
    const msg = error instanceof Error ? error.message : 'Rewards request failed';
    return NextResponse.json({ error: msg }, { status: 500 });
  }
}

import { NextResponse } from 'next/server';
import { getSyncVersion } from '@/lib/site-sync';

export const dynamic = 'force-dynamic';

export async function GET() {
  return NextResponse.json(
    { version: getSyncVersion() },
    { headers: { 'Cache-Control': 'public, s-maxage=15, stale-while-revalidate=30' } }
  );
}

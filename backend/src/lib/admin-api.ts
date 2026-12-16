import { NextResponse } from 'next/server';
import { getAdminSession, AdminSessionPayload } from '@/lib/auth';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';

export async function requireAdminAndDb(): Promise<
  | { ok: true; session: AdminSessionPayload }
  | { ok: false; response: NextResponse }
> {
  const session = await getAdminSession();
  if (!session) {
    return {
      ok: false,
      response: NextResponse.json({ error: 'Unauthorized' }, { status: 401 }),
    };
  }

  if (!isMongoConfigured()) {
    return {
      ok: false,
      response: NextResponse.json(
        { error: 'MONGODB_URI is not configured in .env.local' },
        { status: 503 }
      ),
    };
  }

  try {
    await connectToDatabase();
    return { ok: true, session };
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Database connection failed';
    return {
      ok: false,
      response: NextResponse.json({ error: message }, { status: 500 }),
    };
  }
}

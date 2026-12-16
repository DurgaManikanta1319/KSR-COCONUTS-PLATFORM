import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { SiteSettings } from '@/models/SiteSettings';
import { DEFAULT_SITE_SETTINGS } from '@/lib/seed-defaults';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    let settings = await SiteSettings.findOne({ key: 'default' }).lean();
    if (!settings) {
      settings = await SiteSettings.create(DEFAULT_SITE_SETTINGS);
    }
    const merged = {
      ...DEFAULT_SITE_SETTINGS,
      ...settings,
      upi: {
        ...DEFAULT_SITE_SETTINGS.upi,
        ...(settings.upi || {}),
      },
      maintenanceBanner: {
        ...DEFAULT_SITE_SETTINGS.maintenanceBanner,
        ...(settings.maintenanceBanner || {}),
      },
    };
    return NextResponse.json({ settings: merged });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to fetch settings';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function PUT(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const body = await req.json();
    const updated = await SiteSettings.findOneAndUpdate(
      { key: 'default' },
      {
        $set: {
          launchCountdown: body.launchCountdown,
          announcementModal: body.announcementModal,
          whatsapp: body.whatsapp,
          upi: body.upi,
          maintenanceBanner: body.maintenanceBanner,
        },
      },
      { new: true, upsert: true, runValidators: true }
    );
    return NextResponse.json({ settings: updated });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to update settings';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { SiteSettings } from '@/models/SiteSettings';
import { uploadDataUrlToCloudinary } from '@/lib/cloudinary';
import { DEFAULT_SITE_SETTINGS } from '@/lib/seed-defaults';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';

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
      launchCountdown: {
        ...DEFAULT_SITE_SETTINGS.launchCountdown,
        ...(settings.launchCountdown || {}),
      },
      appTheme: {
        ...DEFAULT_SITE_SETTINGS.appTheme,
        ...(settings.appTheme || {}),
      },
      upi: {
        ...DEFAULT_SITE_SETTINGS.upi,
        ...(settings.upi || {}),
      },
      maintenanceBanner: {
        ...DEFAULT_SITE_SETTINGS.maintenanceBanner,
        ...(settings.maintenanceBanner || {}),
      },
      morningBanner: {
        ...DEFAULT_SITE_SETTINGS.morningBanner,
        ...(settings.morningBanner || {}),
      },
      nightBanner: {
        ...DEFAULT_SITE_SETTINGS.nightBanner,
        ...(settings.nightBanner || {}),
      },
      purlyEditPopup: {
        ...DEFAULT_SITE_SETTINGS.purlyEditPopup,
        ...(settings.purlyEditPopup || {}),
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
    if (typeof body.heroImage === 'string' && body.heroImage.startsWith('data:image/')) {
      body.heroImage = await uploadDataUrlToCloudinary(body.heroImage, 'ksr-coconuts/hero');
    }
    const updated = await SiteSettings.findOneAndUpdate(
      { key: 'default' },
      {
        $set: {
          launchCountdown: body.launchCountdown,
          announcementModal: body.announcementModal,
          whatsapp: body.whatsapp,
          upi: body.upi,
          maintenanceBanner: body.maintenanceBanner,
          ...(body.morningBanner ? { morningBanner: body.morningBanner } : {}),
          ...(body.nightBanner ? { nightBanner: body.nightBanner } : {}),
          ...(body.appTheme ? { appTheme: body.appTheme } : {}),
          ...(body.purlyEditPopup ? { purlyEditPopup: body.purlyEditPopup } : {}),
          ...(body.homepageSections ? { homepageSections: body.homepageSections } : {}),
          ...(body.aboutUs ? { aboutUs: body.aboutUs } : {}),
          ...(body.contactInfo ? { contactInfo: body.contactInfo } : {}),
          ...(body.legalPages ? { legalPages: body.legalPages } : {}),
          ...(body.appUpdate ? { appUpdate: body.appUpdate } : {}),
          ...(body.teamShowcase ? { teamShowcase: body.teamShowcase } : {}),
        },
      },
      { new: true, upsert: true, runValidators: true }
    );
    notifyResourceChanged('settings', 'update');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'settings_update',
      resource: 'settings',
      resourceId: 'default',
      summary: 'Updated site settings',
    });
    return NextResponse.json({ settings: updated });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to update settings';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

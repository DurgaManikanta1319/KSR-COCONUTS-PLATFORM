import { NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { recordAuditLog } from '@/lib/site-sync';
import { SiteSettings } from '@/models/SiteSettings';
import { Product } from '@/models/Product';
import { DeliveryZone } from '@/models/DeliveryZone';
import { GalleryItem } from '@/models/GalleryItem';
import { Review } from '@/models/Review';
import { FAQ } from '@/models/FAQ';
import { FestivalBanner } from '@/models/FestivalBanner';
import { Invoice } from '@/models/Invoice';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Inquiry } from '@/models/Inquiry';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  if (auth.session.role !== 'admin') {
    return NextResponse.json({ error: 'Forbidden: admin role required' }, { status: 403 });
  }

  try {
    const [
      settings,
      products,
      deliveryZones,
      galleryItems,
      reviews,
      faqs,
      festivalBanners,
      invoices,
      payments,
      inquiries,
    ] = await Promise.all([
      SiteSettings.find().lean(),
      Product.find().lean(),
      DeliveryZone.find().lean(),
      GalleryItem.find().lean(),
      Review.find().lean(),
      FAQ.find().lean(),
      FestivalBanner.find().lean(),
      Invoice.find().lean(),
      PaymentOrder.find().lean(),
      Inquiry.find().lean(),
    ]);

    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'seed',
      resource: 'backup',
      resourceId: 'export',
      summary: 'Exported full JSON database backup',
    });

    const payload = {
      exportedAt: new Date().toISOString(),
      collections: {
        settings,
        products,
        deliveryZones,
        galleryItems,
        reviews,
        faqs,
        festivalBanners,
        invoices,
        payments,
        inquiries,
      },
    };

    return new NextResponse(JSON.stringify(payload, null, 2), {
      status: 200,
      headers: {
        'Content-Type': 'application/json',
        'Content-Disposition': `attachment; filename="ksr-coconuts-backup-${new Date().toISOString().slice(0, 10)}.json"`,
        'Cache-Control': 'no-store',
      },
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Backup export failed';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

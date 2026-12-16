import { NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import { SiteSettings } from '@/models/SiteSettings';
import { Product } from '@/models/Product';
import { DeliveryZone } from '@/models/DeliveryZone';
import { GalleryItem } from '@/models/GalleryItem';
import { Review } from '@/models/Review';
import { FAQ } from '@/models/FAQ';
import {
  DEFAULT_SITE_SETTINGS,
  DEFAULT_PRODUCTS,
  DEFAULT_DELIVERY_ZONES,
  DEFAULT_GALLERY_ITEMS,
  DEFAULT_REVIEWS,
  DEFAULT_FAQS,
} from '@/lib/seed-defaults';

export async function POST() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const seeded: Record<string, number> = {};

    const existingSettings = await SiteSettings.findOne({ key: 'default' });
    if (!existingSettings) {
      await SiteSettings.create(DEFAULT_SITE_SETTINGS);
      seeded.settings = 1;
    }

    if ((await Product.countDocuments()) === 0) {
      await Product.insertMany(DEFAULT_PRODUCTS);
      seeded.products = DEFAULT_PRODUCTS.length;
    }

    if ((await DeliveryZone.countDocuments()) === 0) {
      await DeliveryZone.insertMany(DEFAULT_DELIVERY_ZONES);
      seeded.deliveryZones = DEFAULT_DELIVERY_ZONES.length;
    }

    if ((await GalleryItem.countDocuments()) === 0) {
      await GalleryItem.insertMany(DEFAULT_GALLERY_ITEMS);
      seeded.galleryItems = DEFAULT_GALLERY_ITEMS.length;
    }

    if ((await Review.countDocuments()) === 0) {
      await Review.insertMany(DEFAULT_REVIEWS);
      seeded.reviews = DEFAULT_REVIEWS.length;
    }

    if ((await FAQ.countDocuments()) === 0) {
      await FAQ.insertMany(DEFAULT_FAQS);
      seeded.faqs = DEFAULT_FAQS.length;
    }

    if (Object.keys(seeded).length > 0) {
      notifyResourceChanged('seed', 'seed');
      recordAuditLog({
        actorEmail: auth.session.email,
        actorRole: auth.session.role,
        action: 'seed',
        resource: 'seed',
        resourceId: 'default',
        summary: `Seeded collections: ${Object.keys(seeded).join(', ')}`,
      });
    }

    return NextResponse.json({ ok: true, seeded });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Seed failed';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

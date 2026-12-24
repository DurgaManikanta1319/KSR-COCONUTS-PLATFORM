import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { getCachedSiteData, setCachedSiteData, getSyncVersion } from '@/lib/site-sync';
import { SiteSettings } from '@/models/SiteSettings';
import { Product } from '@/models/Product';
import { DeliveryZone } from '@/models/DeliveryZone';
import { GalleryItem } from '@/models/GalleryItem';
import { Review } from '@/models/Review';
import { FAQ } from '@/models/FAQ';
import { FestivalBanner } from '@/models/FestivalBanner';
import { Coupon } from '@/models/Coupon';
import { PushNotification } from '@/models/PushNotification';
import { runAutoNotificationDispatcher } from '@/messaging/auto-dispatcher';
import {
  DEFAULT_SITE_SETTINGS,
  DEFAULT_PRODUCTS,
  DEFAULT_DELIVERY_ZONES,
  DEFAULT_GALLERY_ITEMS,
  DEFAULT_REVIEWS,
  DEFAULT_FAQS,
} from '@/lib/seed-defaults';

export const dynamic = 'force-dynamic';

export async function GET(req: NextRequest) {
  const currentVersion = getSyncVersion();
  const etag = `"v-${currentVersion}"`;
  if (req.headers.get('if-none-match') === etag) {
    return new NextResponse(null, {
      status: 304,
      headers: {
        ETag: etag,
        'Cache-Control': 'public, max-age=0, must-revalidate',
      },
    });
  }

  if (!isMongoConfigured()) {
    return NextResponse.json({
      source: 'fallback',
      version: currentVersion,
      settings: DEFAULT_SITE_SETTINGS,
      products: DEFAULT_PRODUCTS,
      deliveryZones: DEFAULT_DELIVERY_ZONES,
      galleryItems: DEFAULT_GALLERY_ITEMS,
      reviews: DEFAULT_REVIEWS,
      faqs: DEFAULT_FAQS,
      festivalBanners: [],
      notifications: [],
    });
  }

  const cached = getCachedSiteData();
  if (cached) {
    return NextResponse.json(cached.payload, {
      headers: {
        ETag: `"v-${cached.version}"`,
        'Cache-Control': 'public, max-age=0, must-revalidate',
        'X-Cache': 'HIT',
      },
    });
  }

  try {
    await connectToDatabase();
    await runAutoNotificationDispatcher();
    const [settings, products, deliveryZones, galleryItems, reviews, faqs, festivalBanners, coupons, notifications] =
      await Promise.all([
        SiteSettings.findOne({ key: 'default' }).lean(),
        Product.find().sort({ sortOrder: 1, createdAt: 1 }).lean(),
        DeliveryZone.find({ isActive: true }).sort({ sortOrder: 1, createdAt: 1 }).lean(),
        GalleryItem.find({ isActive: true }).sort({ sortOrder: 1, createdAt: 1 }).lean(),
        Review.find({ isActive: true }).sort({ sortOrder: 1, createdAt: -1 }).lean(),
        FAQ.find({ isActive: true }).sort({ sortOrder: 1, createdAt: 1 }).lean(),
        FestivalBanner.find({ isActive: true }).sort({ sortOrder: 1, createdAt: -1 }).lean(),
        Coupon.find({ isActive: true }).sort({ createdAt: -1 }).lean(),
        PushNotification.find({ status: { $ne: 'scheduled' } }).sort({ createdAt: -1 }).limit(10).lean(),
      ]);

    const payload = {
      source: 'mongodb',
      version: currentVersion,
      settings: settings || DEFAULT_SITE_SETTINGS,
      products: products.length > 0 ? products : DEFAULT_PRODUCTS,
      deliveryZones: deliveryZones.length > 0 ? deliveryZones : DEFAULT_DELIVERY_ZONES,
      galleryItems: galleryItems.length > 0 ? galleryItems : DEFAULT_GALLERY_ITEMS,
      reviews: reviews.length > 0 ? reviews : DEFAULT_REVIEWS,
      faqs: faqs.length > 0 ? faqs : DEFAULT_FAQS,
      festivalBanners,
      coupons,
      notifications,
    };

    const version = setCachedSiteData(payload, 30_000);

    return NextResponse.json(payload, {
      headers: {
        ETag: `"v-${version}"`,
        'Cache-Control': 'public, max-age=0, must-revalidate',
        'X-Cache': 'MISS',
      },
    });
  } catch {
    return NextResponse.json({
      source: 'fallback',
      version: currentVersion,
      settings: DEFAULT_SITE_SETTINGS,
      products: DEFAULT_PRODUCTS,
      deliveryZones: DEFAULT_DELIVERY_ZONES,
      galleryItems: DEFAULT_GALLERY_ITEMS,
      reviews: DEFAULT_REVIEWS,
      faqs: DEFAULT_FAQS,
      festivalBanners: [],
      notifications: [],
    });
  }
}

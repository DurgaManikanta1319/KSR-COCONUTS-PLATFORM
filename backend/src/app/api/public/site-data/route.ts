import { NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { SiteSettings } from '@/models/SiteSettings';
import { Product } from '@/models/Product';
import { DeliveryZone } from '@/models/DeliveryZone';
import { GalleryItem } from '@/models/GalleryItem';
import { Review } from '@/models/Review';
import { FAQ } from '@/models/FAQ';
import { FestivalBanner } from '@/models/FestivalBanner';
import {
  DEFAULT_SITE_SETTINGS,
  DEFAULT_PRODUCTS,
  DEFAULT_DELIVERY_ZONES,
  DEFAULT_GALLERY_ITEMS,
  DEFAULT_REVIEWS,
  DEFAULT_FAQS,
} from '@/lib/seed-defaults';

export const dynamic = 'force-dynamic';

export async function GET() {
  if (!isMongoConfigured()) {
    return NextResponse.json({
      source: 'fallback',
      settings: DEFAULT_SITE_SETTINGS,
      products: DEFAULT_PRODUCTS,
      deliveryZones: DEFAULT_DELIVERY_ZONES,
      galleryItems: DEFAULT_GALLERY_ITEMS,
      reviews: DEFAULT_REVIEWS,
      faqs: DEFAULT_FAQS,
      festivalBanners: [],
    });
  }

  try {
    await connectToDatabase();
    const [settings, products, deliveryZones, galleryItems, reviews, faqs, festivalBanners] =
      await Promise.all([
        SiteSettings.findOne({ key: 'default' }).lean(),
        Product.find().sort({ sortOrder: 1, createdAt: 1 }).lean(),
        DeliveryZone.find({ isActive: true }).sort({ sortOrder: 1, createdAt: 1 }).lean(),
        GalleryItem.find({ isActive: true }).sort({ sortOrder: 1, createdAt: 1 }).lean(),
        Review.find({ isActive: true }).sort({ sortOrder: 1, createdAt: -1 }).lean(),
        FAQ.find({ isActive: true }).sort({ sortOrder: 1, createdAt: 1 }).lean(),
        FestivalBanner.find({ isActive: true }).sort({ sortOrder: 1, createdAt: -1 }).lean(),
      ]);

    return NextResponse.json(
      {
        source: 'mongodb',
        settings: settings || DEFAULT_SITE_SETTINGS,
        products: products.length > 0 ? products : DEFAULT_PRODUCTS,
        deliveryZones: deliveryZones.length > 0 ? deliveryZones : DEFAULT_DELIVERY_ZONES,
        galleryItems: galleryItems.length > 0 ? galleryItems : DEFAULT_GALLERY_ITEMS,
        reviews: reviews.length > 0 ? reviews : DEFAULT_REVIEWS,
        faqs: faqs.length > 0 ? faqs : DEFAULT_FAQS,
        festivalBanners,
      },
      { headers: { 'Cache-Control': 'no-store, max-age=0' } }
    );
  } catch {
    return NextResponse.json({
      source: 'fallback',
      settings: DEFAULT_SITE_SETTINGS,
      products: DEFAULT_PRODUCTS,
      deliveryZones: DEFAULT_DELIVERY_ZONES,
      galleryItems: DEFAULT_GALLERY_ITEMS,
      reviews: DEFAULT_REVIEWS,
      faqs: DEFAULT_FAQS,
      festivalBanners: [],
    });
  }
}

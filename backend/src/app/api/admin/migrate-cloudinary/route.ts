import { NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { isCloudinaryConfigured, uploadDataUrlToCloudinary } from '@/lib/cloudinary';
import { Product } from '@/models/Product';
import { GalleryItem } from '@/models/GalleryItem';
import { FestivalBanner } from '@/models/FestivalBanner';
import { SiteSettings } from '@/models/SiteSettings';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';

export async function POST() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  if (!isCloudinaryConfigured()) {
    return NextResponse.json(
      {
        error:
          'Cloudinary is not configured. Add CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, and CLOUDINARY_API_SECRET in Vercel Environment Variables first.',
      },
      { status: 400 }
    );
  }

  let migratedProducts = 0;
  let migratedGallery = 0;
  let migratedBanners = 0;
  let migratedHero = false;

  const products = await Product.find({ image: { $regex: '^data:image/' } });
  for (const p of products) {
    if (p.image && p.image.startsWith('data:image/')) {
      p.image = await uploadDataUrlToCloudinary(p.image, 'ksr-coconuts/products');
      await p.save();
      migratedProducts += 1;
    }
  }

  const gallery = await GalleryItem.find({ src: { $regex: '^data:image/' } });
  for (const g of gallery) {
    if (g.src && g.src.startsWith('data:image/')) {
      g.src = await uploadDataUrlToCloudinary(g.src, 'ksr-coconuts/gallery');
      await g.save();
      migratedGallery += 1;
    }
  }

  const banners = await FestivalBanner.find({ imageUrl: { $regex: '^data:image/' } });
  for (const b of banners) {
    if (b.imageUrl && b.imageUrl.startsWith('data:image/')) {
      b.imageUrl = await uploadDataUrlToCloudinary(b.imageUrl, 'ksr-coconuts/festivals');
      await b.save();
      migratedBanners += 1;
    }
  }

  const settings = await SiteSettings.findOne({ key: 'default' });
  if (settings?.heroImage && settings.heroImage.startsWith('data:image/')) {
    settings.heroImage = await uploadDataUrlToCloudinary(
      settings.heroImage,
      'ksr-coconuts/hero'
    );
    await settings.save();
    migratedHero = true;
  }

  await recordAuditLog({
    actorEmail: auth.session.email,
    actorRole: auth.session.role || 'admin',
    action: 'update',
    resource: 'cloudinary',
    resourceId: 'migration',
    summary: `Migrated MongoDB base64 images to Cloudinary (products: ${migratedProducts}, gallery: ${migratedGallery}, banners: ${migratedBanners}, hero: ${migratedHero})`,
  });

  notifyResourceChanged('settings', 'cloudinary_migration');

  return NextResponse.json({
    ok: true,
    migratedProducts,
    migratedGallery,
    migratedBanners,
    migratedHero,
  });
}

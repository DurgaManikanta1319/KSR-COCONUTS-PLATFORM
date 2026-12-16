import mongoose, { Schema, Model } from 'mongoose';

export type GalleryCategory = 'harvesting' | 'packing' | 'loading' | 'events';

export interface IGalleryItem {
  title: { en: string; te: string };
  description: { en: string; te: string };
  category: GalleryCategory;
  src: string;
  aspect: string;
  isActive: boolean;
  sortOrder: number;
}

const GalleryItemSchema = new Schema<IGalleryItem>(
  {
    title: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    description: {
      en: { type: String, default: '' },
      te: { type: String, default: '' },
    },
    category: {
      type: String,
      enum: ['harvesting', 'packing', 'loading', 'events'],
      required: true,
    },
    src: { type: String, required: true },
    aspect: { type: String, default: 'aspect-[3/4]' },
    isActive: { type: Boolean, default: true },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

GalleryItemSchema.index({ isActive: 1, sortOrder: 1, createdAt: 1 });

export const GalleryItem: Model<IGalleryItem> =
  mongoose.models.GalleryItem || mongoose.model<IGalleryItem>('GalleryItem', GalleryItemSchema);

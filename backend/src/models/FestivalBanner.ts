import mongoose, { Schema, Model } from 'mongoose';

export type FestivalTheme = 'sankranti' | 'diwali' | 'ugadi' | 'ganesh' | 'custom';

export interface IFestivalBanner {
  title: { en: string; te: string };
  subtitle: { en: string; te: string };
  badgeText: string;
  offerCode: string;
  ctaText: { en: string; te: string };
  theme: FestivalTheme;
  imageUrl: string;
  isActive: boolean;
  sortOrder: number;
}

const FestivalBannerSchema = new Schema<IFestivalBanner>(
  {
    title: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    subtitle: {
      en: { type: String, default: '' },
      te: { type: String, default: '' },
    },
    badgeText: { type: String, default: 'FESTIVAL SPECIAL' },
    offerCode: { type: String, default: '' },
    ctaText: {
      en: { type: String, default: 'Claim Offer on WhatsApp' },
      te: { type: String, default: 'వాట్సాప్‌లో ఆఫర్ పొందండి' },
    },
    theme: {
      type: String,
      enum: ['sankranti', 'diwali', 'ugadi', 'ganesh', 'custom'],
      default: 'sankranti',
    },
    imageUrl: { type: String, default: '' },
    isActive: { type: Boolean, default: true },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

FestivalBannerSchema.index({ isActive: 1, sortOrder: 1, createdAt: -1 });

export const FestivalBanner: Model<IFestivalBanner> =
  mongoose.models.FestivalBanner ||
  mongoose.model<IFestivalBanner>('FestivalBanner', FestivalBannerSchema);

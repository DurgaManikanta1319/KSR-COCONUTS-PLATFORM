import mongoose, { Schema, Model } from 'mongoose';

export interface IReview {
  name: string;
  location: string;
  rating: number;
  text: { en: string; te: string };
  dateLabel: string;
  isActive: boolean;
  sortOrder: number;
}

const ReviewSchema = new Schema<IReview>(
  {
    name: { type: String, required: true },
    location: { type: String, default: 'East Godavari, AP' },
    rating: { type: Number, default: 5, min: 1, max: 5 },
    text: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    dateLabel: { type: String, default: 'Verified Buyer' },
    isActive: { type: Boolean, default: true },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

export const Review: Model<IReview> =
  mongoose.models.Review || mongoose.model<IReview>('Review', ReviewSchema);

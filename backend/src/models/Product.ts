import mongoose, { Schema, Model } from 'mongoose';

export interface IProduct {
  slug: string;
  title: { en: string; te: string };
  desc: { en: string; te: string };
  price: string;
  rating: number;
  stock: boolean;
  image: string;
  color: string;
  badge: string;
  sortOrder: number;
}

const ProductSchema = new Schema<IProduct>(
  {
    slug: { type: String, required: true, unique: true, trim: true },
    title: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    desc: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    price: { type: String, required: true },
    rating: { type: Number, default: 4.9, min: 0, max: 5 },
    stock: { type: Boolean, default: true },
    image: { type: String, required: true },
    color: { type: String, default: 'from-emerald-500/10 to-teal-500/10' },
    badge: { type: String, default: '' },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

export const Product: Model<IProduct> =
  mongoose.models.Product || mongoose.model<IProduct>('Product', ProductSchema);

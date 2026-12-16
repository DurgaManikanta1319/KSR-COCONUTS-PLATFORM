import mongoose, { Schema, Model } from 'mongoose';

export interface IProductVariant {
  label: string;
  weight: string;
  retailPrice: number;
  wholesalePrice: number;
  stockQty: number;
}

export interface IProduct {
  slug: string;
  title: { en: string; te: string };
  desc: { en: string; te: string };
  category: string;
  price: string;
  retailPrice: number;
  wholesalePrice: number;
  discountPercent: number;
  rating: number;
  stock: boolean;
  stockQty: number;
  lowStockThreshold: number;
  damagedQty: number;
  isFeatured: boolean;
  image: string;
  images: string[];
  variants: IProductVariant[];
  scheduledPrice?: {
    price: number;
    effectiveAt: string;
    applied: boolean;
  };
  color: string;
  badge: string;
  sortOrder: number;
}

const ProductVariantSchema = new Schema<IProductVariant>(
  {
    label: { type: String, required: true },
    weight: { type: String, default: '' },
    retailPrice: { type: Number, default: 0, min: 0 },
    wholesalePrice: { type: Number, default: 0, min: 0 },
    stockQty: { type: Number, default: 0, min: 0 },
  },
  { _id: false }
);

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
    category: { type: String, default: 'Coconuts', trim: true },
    price: { type: String, required: true },
    retailPrice: { type: Number, default: 0, min: 0 },
    wholesalePrice: { type: Number, default: 0, min: 0 },
    discountPercent: { type: Number, default: 0, min: 0, max: 90 },
    rating: { type: Number, default: 4.9, min: 0, max: 5 },
    stock: { type: Boolean, default: true },
    stockQty: { type: Number, default: 100, min: 0 },
    lowStockThreshold: { type: Number, default: 20, min: 0 },
    damagedQty: { type: Number, default: 0, min: 0 },
    isFeatured: { type: Boolean, default: false },
    image: { type: String, required: true },
    images: { type: [String], default: [] },
    variants: { type: [ProductVariantSchema], default: [] },
    scheduledPrice: {
      price: { type: Number, default: 0 },
      effectiveAt: { type: String, default: '' },
      applied: { type: Boolean, default: false },
    },
    color: { type: String, default: 'from-emerald-500/10 to-teal-500/10' },
    badge: { type: String, default: '' },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

ProductSchema.index({ sortOrder: 1, createdAt: 1 });
ProductSchema.index({ stock: 1, sortOrder: 1 });
ProductSchema.index({ stockQty: 1 });

export const Product: Model<IProduct> =
  mongoose.models.Product || mongoose.model<IProduct>('Product', ProductSchema);

import mongoose, { Schema, Model } from 'mongoose';

export interface IFcmDeviceToken {
  token: string;
  phone: string;
  platform: 'android' | 'ios' | 'web';
  lastSeenAt: Date;
  createdAt?: Date;
}

const FcmDeviceTokenSchema = new Schema<IFcmDeviceToken>(
  {
    token: { type: String, required: true, unique: true, trim: true },
    phone: { type: String, default: '', trim: true, index: true },
    platform: {
      type: String,
      enum: ['android', 'ios', 'web'],
      default: 'android',
    },
    lastSeenAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

export const FcmDeviceToken: Model<IFcmDeviceToken> =
  mongoose.models.FcmDeviceToken ||
  mongoose.model<IFcmDeviceToken>('FcmDeviceToken', FcmDeviceTokenSchema);

import mongoose, { Schema, Model } from 'mongoose';

export interface ISiteSettings {
  key: string;
  launchCountdown: {
    enabled: boolean;
    targetDate: string;
  };
  announcementModal: {
    enabled: boolean;
    titleEn: string;
    titleTe: string;
    bodyEn: string;
    bodyTe: string;
    ctaEn: string;
    ctaTe: string;
  };
  whatsapp: {
    phoneNumber: string;
    defaultGreeting: string;
  };
  upi: {
    upiId: string;
    payeeName: string;
  };
  maintenanceBanner: {
    enabled: boolean;
    mode: 'fullpage' | 'banner' | 'modal';
    allowDismiss: boolean;
    titleEn: string;
    titleTe: string;
    messageEn: string;
    messageTe: string;
    etaText: string;
  };
  homepageSections?: {
    showProducts: boolean;
    showWholesale: boolean;
    showDelivery: boolean;
    showGallery: boolean;
    showReviews: boolean;
    showFaq: boolean;
  };
  aboutUs?: {
    titleEn: string;
    titleTe: string;
    storyEn: string;
    storyTe: string;
  };
  contactInfo?: {
    phone: string;
    email: string;
    addressEn: string;
    addressTe: string;
    hours: string;
  };
  legalPages?: {
    privacyPolicy: string;
    termsOfService: string;
    refundPolicy: string;
  };
  updatedAt?: Date;
}

const SiteSettingsSchema = new Schema<ISiteSettings>(
  {
    key: { type: String, required: true, unique: true, default: 'default' },
    launchCountdown: {
      enabled: { type: Boolean, default: true },
      targetDate: { type: String, default: '2026-07-01T10:00:00+05:30' },
    },
    announcementModal: {
      enabled: { type: Boolean, default: true },
      titleEn: { type: String, default: 'Fresh Harvest Season Is Live!' },
      titleTe: { type: String, default: 'తాజా కొబ్బరి పంట సీజన్ ప్రారంభమైంది!' },
      bodyEn: {
        type: String,
        default: 'Direct farm-to-door delivery across Ethakota, Rajahmundry & East Godavari.',
      },
      bodyTe: {
        type: String,
        default: 'ఈతకోట, రాజమండ్రి & తూర్పు గోదావరి అంతటా నేరుగా తోట నుండి డెలివరీ.',
      },
      ctaEn: { type: String, default: 'Check Delivery Rates' },
      ctaTe: { type: String, default: 'డెలివరీ ధరలు చూడండి' },
    },
    whatsapp: {
      phoneNumber: { type: String, default: '919989152333' },
      defaultGreeting: { type: String, default: '🌴 KSR COCONUTS™' },
    },
    upi: {
      upiId: { type: String, default: '9989152333@ybl' },
      payeeName: { type: String, default: 'KSR COCONUTS' },
    },
    maintenanceBanner: {
      enabled: { type: Boolean, default: false },
      mode: { type: String, enum: ['fullpage', 'banner', 'modal'], default: 'fullpage' },
      allowDismiss: { type: Boolean, default: true },
      titleEn: { type: String, default: 'Scheduled Maintenance' },
      titleTe: { type: String, default: 'నిర్వహణ ప్రకటన' },
      messageEn: {
        type: String,
        default: 'We are updating our harvest catalog. For urgent orders, reach us directly on WhatsApp.',
      },
      messageTe: {
        type: String,
        default: 'మేము మా వెబ్‌సైట్‌ను అప్‌డేట్ చేస్తున్నాము. అత్యవసర ఆర్డర్ల కోసం వాట్సాప్‌లో సంప్రదించండి.',
      },
      etaText: { type: String, default: 'Back shortly' },
    },
    homepageSections: {
      showProducts: { type: Boolean, default: true },
      showWholesale: { type: Boolean, default: true },
      showDelivery: { type: Boolean, default: true },
      showGallery: { type: Boolean, default: true },
      showReviews: { type: Boolean, default: true },
      showFaq: { type: Boolean, default: true },
    },
    aboutUs: {
      titleEn: { type: String, default: 'From Ethakota Groves to Your Doorstep' },
      titleTe: { type: String, default: 'ఈతకోట తోటల నుండి మీ ఇంటి వరకు' },
      storyEn: {
        type: String,
        default:
          'KSR Coconuts™ delivers farm-fresh tender coconuts, mature coconuts, copra, and cold-pressed coconut oil directly from East Godavari.',
      },
      storyTe: {
        type: String,
        default:
          'KSR కోకోనట్స్™ తూర్పు గోదావరి నుండి తాజా కొబ్బరి బొండాలు, కొబ్బరికాయలు మరియు కొబ్బరి నూనెను నేరుగా అందిస్తుంది.',
      },
    },
    contactInfo: {
      phone: { type: String, default: '+91 9989152333' },
      email: { type: String, default: 'ksrcoconuts@gmail.com' },
      addressEn: { type: String, default: 'Ethakota, East Godavari, Andhra Pradesh - 533238' },
      addressTe: { type: String, default: 'ఈతకోట, తూర్పు గోదావరి, ఆంధ్రప్రదేశ్ - 533238' },
      hours: { type: String, default: '6:00 AM – 8:00 PM (Daily)' },
    },
    legalPages: {
      privacyPolicy: {
        type: String,
        default: 'We collect only the contact and delivery details needed to fulfill your coconut orders and inquiries.',
      },
      termsOfService: {
        type: String,
        default: 'Fresh agricultural produce is inspected upon dispatch and delivery. Bulk orders are subject to East Godavari jurisdiction.',
      },
      refundPolicy: {
        type: String,
        default: 'Damaged or spoiled produce reported within 6 hours of delivery is eligible for replacement or full refund.',
      },
    },
  },
  { timestamps: true }
);

if (
  mongoose.models.SiteSettings &&
  (!mongoose.models.SiteSettings.schema.path('maintenanceBanner.enabled') ||
    !mongoose.models.SiteSettings.schema.path('upi.upiId') ||
    !mongoose.models.SiteSettings.schema.path('legalPages.privacyPolicy'))
) {
  delete mongoose.models.SiteSettings;
}

export const SiteSettings: Model<ISiteSettings> =
  mongoose.models.SiteSettings || mongoose.model<ISiteSettings>('SiteSettings', SiteSettingsSchema);

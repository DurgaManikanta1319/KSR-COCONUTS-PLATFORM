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
  },
  { timestamps: true }
);

if (
  mongoose.models.SiteSettings &&
  (!mongoose.models.SiteSettings.schema.path('maintenanceBanner.enabled') ||
    !mongoose.models.SiteSettings.schema.path('upi.upiId'))
) {
  delete mongoose.models.SiteSettings;
}

export const SiteSettings: Model<ISiteSettings> =
  mongoose.models.SiteSettings || mongoose.model<ISiteSettings>('SiteSettings', SiteSettingsSchema);

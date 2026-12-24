'use client';

import React, { createContext, useContext, useState, useEffect } from 'react';
import { translations, Language } from '../i18n/translations';
import {
  DEFAULT_SITE_SETTINGS,
  DEFAULT_PRODUCTS,
  DEFAULT_DELIVERY_ZONES,
  DEFAULT_GALLERY_ITEMS,
  DEFAULT_REVIEWS,
  DEFAULT_FAQS,
} from '@/lib/seed-defaults';

export interface FestivalBannerItem {
  _id?: string;
  title: { en: string; te: string };
  subtitle: { en: string; te: string };
  badgeText: string;
  offerCode: string;
  ctaText: { en: string; te: string };
  theme: 'sankranti' | 'diwali' | 'ugadi' | 'ganesh' | 'custom';
  imageUrl: string;
  isActive: boolean;
  sortOrder: number;
}

export interface PushNotificationItem {
  _id?: string;
  title: string;
  message: string;
  target: 'all' | 'website' | 'app';
  type: string;
  createdAt?: string;
}

export interface TeamShowcaseConfig {
  purlyTitle: string;
  purlySubtitle: string;
  purlyMembers: Array<{ name: string; role: string; badge?: string; bio?: string }>;
  qaHeading: string;
  qaSubheading: string;
  qaTagline: string;
  qaMotto: string;
  qaMembers: Array<{ name: string; badge?: string; role: string; description: string }>;
}

export interface SiteDataState {
  settings: typeof DEFAULT_SITE_SETTINGS & { teamShowcase?: TeamShowcaseConfig };
  products: typeof DEFAULT_PRODUCTS;
  deliveryZones: typeof DEFAULT_DELIVERY_ZONES;
  galleryItems: typeof DEFAULT_GALLERY_ITEMS;
  reviews: typeof DEFAULT_REVIEWS;
  faqs: typeof DEFAULT_FAQS;
  festivalBanners: FestivalBannerItem[];
  notifications: PushNotificationItem[];
}

const DEFAULT_SITE_DATA: SiteDataState = {
  settings: DEFAULT_SITE_SETTINGS,
  products: DEFAULT_PRODUCTS,
  deliveryZones: DEFAULT_DELIVERY_ZONES,
  galleryItems: DEFAULT_GALLERY_ITEMS,
  reviews: DEFAULT_REVIEWS,
  faqs: DEFAULT_FAQS,
  festivalBanners: [],
  notifications: [],
};

type Theme = 'light' | 'dark';

interface AppContextType {
  language: Language;
  setLanguage: (lang: Language) => void;
  theme: Theme;
  setTheme: (theme: Theme) => void;
  toggleTheme: () => void;
  t: typeof translations.en;
  siteData: SiteDataState;
}

const AppContext = createContext<AppContextType | undefined>(undefined);

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [language, setLanguageState] = useState<Language>('en');
  const [theme, setThemeState] = useState<Theme>('light');
  const [mounted, setMounted] = useState(false);
  const [siteData, setSiteData] = useState<SiteDataState>(DEFAULT_SITE_DATA);

  useEffect(() => {
    // Read persisted language and theme on client-side mount
    const savedLang = localStorage.getItem('ksr-lang') as Language;
    if (savedLang === 'en' || savedLang === 'te') {
      setLanguageState(savedLang);
    }

    const savedTheme = localStorage.getItem('ksr-theme') as Theme;
    if (savedTheme === 'light' || savedTheme === 'dark') {
      setThemeState(savedTheme);
      if (savedTheme === 'dark') {
        document.documentElement.classList.add('dark');
      } else {
        document.documentElement.classList.remove('dark');
      }
    } else {
      // Default to Light Mode (Brand Standard)
      setThemeState('light');
      document.documentElement.classList.remove('dark');
    }
    setMounted(true);

    let active = true;
    const loadSiteData = () => {
      fetch('/api/public/site-data', { cache: 'no-store' })
        .then((res) => (res.ok ? res.json() : null))
        .then((data) => {
          if (!active || !data || !data.settings) return;
          setSiteData({
            settings: {
              ...DEFAULT_SITE_SETTINGS,
              ...data.settings,
              upi: {
                ...DEFAULT_SITE_SETTINGS.upi,
                ...(data.settings.upi || {}),
              },
              maintenanceBanner: {
                ...DEFAULT_SITE_SETTINGS.maintenanceBanner,
                ...(data.settings.maintenanceBanner || {}),
              },
            },
            products: data.products || DEFAULT_PRODUCTS,
            deliveryZones: data.deliveryZones || DEFAULT_DELIVERY_ZONES,
            galleryItems: data.galleryItems || DEFAULT_GALLERY_ITEMS,
            reviews: data.reviews || DEFAULT_REVIEWS,
            faqs: data.faqs || DEFAULT_FAQS,
            festivalBanners: data.festivalBanners || [],
            notifications: data.notifications || [],
          });
        })
        .catch(() => {
          // Keep built-in defaults on network error
        });
    };

    loadSiteData();

    let eventSource: EventSource | null = null;
    if (typeof EventSource !== 'undefined') {
      eventSource = new EventSource('/api/public/events');
      eventSource.addEventListener('site_updated', () => {
        loadSiteData();
      });
    }

    const onVisibilityChange = () => {
      if (document.visibilityState === 'visible') {
        loadSiteData();
      }
    };
    document.addEventListener('visibilitychange', onVisibilityChange);

    return () => {
      active = false;
      eventSource?.close();
      document.removeEventListener('visibilitychange', onVisibilityChange);
    };
  }, []);

  const setLanguage = (lang: Language) => {
    setLanguageState(lang);
    localStorage.setItem('ksr-lang', lang);
  };

  const setTheme = (newTheme: Theme) => {
    setThemeState(newTheme);
    localStorage.setItem('ksr-theme', newTheme);
    if (newTheme === 'dark') {
      document.documentElement.classList.add('dark');
    } else {
      document.documentElement.classList.remove('dark');
    }
  };

  const toggleTheme = () => {
    const targetTheme: Theme = theme === 'light' ? 'dark' : 'light';
    setTheme(targetTheme);
  };

  const t = translations[language];

  // Return standard context, fallback to safe defaults during SSR hydration to avoid mismatch
  return (
    <AppContext.Provider value={{
      language,
      setLanguage,
      theme: mounted ? theme : 'light',
      setTheme,
      toggleTheme,
      t,
      siteData,
    }}>
      {children}
    </AppContext.Provider>
  );
};

export const useApp = () => {
  const context = useContext(AppContext);
  if (context === undefined) {
    throw new Error('useApp must be used within an AppProvider');
  }
  return context;
};

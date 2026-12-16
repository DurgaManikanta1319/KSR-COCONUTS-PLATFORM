import { MetadataRoute } from 'next';

const BASE_URL = 'https://www.ksrcoconuts.online';

export default function sitemap(): MetadataRoute.Sitemap {
  const now = new Date();

  const routes: Array<{
    path: string;
    changeFrequency: 'weekly' | 'monthly' | 'yearly';
    priority: number;
  }> = [
    { path: '', changeFrequency: 'weekly', priority: 1.0 },
    { path: '/about', changeFrequency: 'monthly', priority: 0.9 },
    { path: '/contact', changeFrequency: 'monthly', priority: 0.9 },
    { path: '/privacy-policy', changeFrequency: 'yearly', priority: 0.7 },
    { path: '/terms', changeFrequency: 'yearly', priority: 0.7 },
    { path: '/shipping-policy', changeFrequency: 'monthly', priority: 0.7 },
    { path: '/cancellation-policy', changeFrequency: 'yearly', priority: 0.6 },
    { path: '/refund-policy', changeFrequency: 'yearly', priority: 0.7 },
    { path: '/return-policy', changeFrequency: 'yearly', priority: 0.6 },
    { path: '/delete-account', changeFrequency: 'yearly', priority: 0.6 },
  ];

  return routes.map((route) => ({
    url: `${BASE_URL}${route.path}`,
    lastModified: now,
    changeFrequency: route.changeFrequency,
    priority: route.priority,
  }));
}

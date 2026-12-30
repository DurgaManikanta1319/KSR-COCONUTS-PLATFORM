import crypto from 'crypto';

export interface CloudinaryConfig {
  cloudName: string;
  apiKey: string;
  apiSecret: string;
}

export function getCloudinaryConfig(): CloudinaryConfig | null {
  const cloudName = process.env.CLOUDINARY_CLOUD_NAME?.trim() || '';
  const apiKey = process.env.CLOUDINARY_API_KEY?.trim() || '';
  const apiSecret = process.env.CLOUDINARY_API_SECRET?.trim() || '';
  if (!cloudName || !apiKey || !apiSecret) return null;
  return { cloudName, apiKey, apiSecret };
}

export function isCloudinaryConfigured(): boolean {
  return getCloudinaryConfig() !== null;
}

/**
 * Uploads a `data:image/...` URI to Cloudinary and returns the `secure_url`.
 * Returns the original string unchanged if Cloudinary is not configured or
 * if the input is already a regular URL/path.
 */
export async function uploadDataUrlToCloudinary(
  value: string,
  folder = 'ksr-coconuts'
): Promise<string> {
  if (!value || !value.startsWith('data:image/')) return value;
  const cfg = getCloudinaryConfig();
  if (!cfg) return value;

  const timestamp = Math.floor(Date.now() / 1000);
  const signatureBase = `folder=${folder}&timestamp=${timestamp}${cfg.apiSecret}`;
  const signature = crypto.createHash('sha1').update(signatureBase).digest('hex');

  const form = new FormData();
  form.append('file', value);
  form.append('api_key', cfg.apiKey);
  form.append('timestamp', String(timestamp));
  form.append('folder', folder);
  form.append('signature', signature);

  const res = await fetch(
    `https://api.cloudinary.com/v1_1/${encodeURIComponent(cfg.cloudName)}/image/upload`,
    { method: 'POST', body: form }
  );

  if (!res.ok) {
    const errText = await res.text().catch(() => '');
    throw new Error(`Cloudinary upload failed (${res.status}): ${errText}`);
  }

  const data = (await res.json()) as { secure_url?: string };
  return data.secure_url || value;
}

const IMAGE_KEYS = new Set(['image', 'src', 'heroImage', 'imageUrl']);

/**
 * Recursively converts any `data:image/...` fields in a payload to Cloudinary URLs
 * when Cloudinary is configured.
 */
export async function replaceDataImagesWithCloudinary(
  payload: Record<string, unknown>,
  folder = 'ksr-coconuts'
): Promise<Record<string, unknown>> {
  if (!isCloudinaryConfigured()) return payload;

  for (const [key, val] of Object.entries(payload)) {
    if (typeof val === 'string' && IMAGE_KEYS.has(key) && val.startsWith('data:image/')) {
      payload[key] = await uploadDataUrlToCloudinary(val, folder);
    } else if (val && typeof val === 'object' && !Array.isArray(val) && !(val instanceof Date)) {
      await replaceDataImagesWithCloudinary(val as Record<string, unknown>, folder);
    }
  }
  return payload;
}

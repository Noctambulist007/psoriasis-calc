import { UAParser } from 'ua-parser-js';

export interface DeviceInfo {
  deviceType: 'Desktop' | 'Mobile' | 'Tablet';
  platform: string;
  browser: string;
  model: string;
  vendor?: string;
  screen?: string;
  language?: string;
  userAgent?: string;
}

export interface GeoLocationInfo {
  city?: string;
  region?: string;
  country?: string;
  countryCode?: string;
  ip?: string;
  latitude?: number;
  longitude?: number;
}

export function detectDeviceInfo(): DeviceInfo {
  if (typeof window === 'undefined') {
    return {
      deviceType: 'Desktop',
      platform: 'Unknown OS',
      browser: 'Unknown Browser',
      model: 'Desktop PC',
    };
  }

  const parser = new UAParser(navigator.userAgent);
  const result = parser.getResult();

  // 1. Device Type
  let deviceType: 'Desktop' | 'Mobile' | 'Tablet' = 'Desktop';
  const parsedType = result.device.type;

  if (parsedType === 'mobile') {
    deviceType = 'Mobile';
  } else if (parsedType === 'tablet') {
    deviceType = 'Tablet';
  } else {
    // Touchscreen iPad/Mac tablet fallback check
    const isTouchTablet =
      navigator.maxTouchPoints &&
      navigator.maxTouchPoints > 1 &&
      /Macintosh/i.test(navigator.userAgent);
    if (isTouchTablet) {
      deviceType = 'Tablet';
    } else if (/Mobile|iP(hone|od)|Android/i.test(navigator.userAgent)) {
      deviceType = 'Mobile';
    }
  }

  // 2. OS / Platform
  const osName = result.os.name || 'Unknown OS';
  const osVersion = result.os.version ? ` ${result.os.version}` : '';
  const platform = `${osName}${osVersion}`.trim();

  // 3. Browser
  const browserName = result.browser.name || 'Unknown Browser';
  const browserVersion = result.browser.major || result.browser.version || '';
  const browser = `${browserName}${browserVersion ? ` ${browserVersion}` : ''}`.trim();

  // 4. Model & Vendor
  const vendor = result.device.vendor || '';
  let model = result.device.model || '';
  if (!model) {
    if (osName.includes('Mac')) model = 'Macintosh';
    else if (osName.includes('Windows')) model = 'Windows PC';
    else if (osName.includes('iOS')) model = 'iPhone / iPad';
    else if (osName.includes('Android')) model = 'Android Device';
    else model = 'PC';
  }

  return {
    deviceType,
    platform,
    browser,
    model: vendor ? `${vendor} ${model}` : model,
    vendor,
    screen: `${window.screen?.width || 0}x${window.screen?.height || 0}`,
    language: navigator.language || 'en',
    userAgent: navigator.userAgent,
  };
}

export async function fetchGeoLocationInfo(): Promise<GeoLocationInfo | null> {
  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 2500);

    const response = await fetch('https://ipapi.co/json/', {
      signal: controller.signal,
    });
    clearTimeout(timeoutId);

    if (response.ok) {
      const data = await response.json();
      if (data && !data.error) {
        return {
          city: data.city,
          region: data.region,
          country: data.country_name || data.country,
          countryCode: data.country_code,
          ip: data.ip,
          latitude: data.latitude,
          longitude: data.longitude,
        };
      }
    }
  } catch {
    // Silently fall back to server-side IP detection
  }
  return null;
}

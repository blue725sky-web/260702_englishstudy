export const API_BASE =
  typeof window !== 'undefined' && !!(window as unknown as { Capacitor?: unknown }).Capacitor
    ? 'https://260702-englishstudy.vercel.app'
    : ''

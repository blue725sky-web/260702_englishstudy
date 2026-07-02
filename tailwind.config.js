/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        'en-blue':      '#60a5fa',
        'en-blue-dark': '#1e3a5f',
        'surface':      '#0f172a',
        'surface-2':    '#1e293b',
        'surface-3':    '#334155',
      },
    },
  },
  plugins: [],
}

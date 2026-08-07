import { Cairo } from 'next/font/google';
import './globals.css';

const cairo = Cairo({ subsets: ['arabic', 'latin'], weight: ['300','400','500','600','700','800','900'] });

export const metadata = {
  title: 'CraftGo — منصة الحرفيين',
  description: 'منصة CraftGo تربط الزبائن بأفضل الحرفيين المحليين',
};

export default function RootLayout({ children }) {
  return (
    <html lang="ar" dir="rtl" data-theme="dark">
      <body className={cairo.className}>
        {children}
      </body>
    </html>
  );
}

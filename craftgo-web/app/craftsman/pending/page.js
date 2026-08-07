'use client';
import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import styles from './pending.module.css';

export default function PendingVerificationPage() {
  const [isAr, setIsAr] = useState(true);
  const [isDark, setIsDark] = useState(true);
  const router = useRouter();

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
    document.documentElement.setAttribute('lang', isAr ? 'ar' : 'en');
    document.documentElement.setAttribute('dir', isAr ? 'rtl' : 'ltr');
  }, [isDark, isAr]);

  return (
    <div className={styles.screenContainer}>
      <div className={styles.mobileWrapper}>
        {/* Top Controls */}
        <div className={styles.topBar}>
          <div style={{ flex: 1 }} />
          <div className={styles.topRightToggles}>
            <button className={styles.topBtn} onClick={() => setIsAr(!isAr)}>
              {isAr ? 'EN' : 'عربي'}
            </button>
            <button className={styles.topBtn} onClick={() => setIsDark(!isDark)}>
              {isDark ? '☀️' : '🌙'}
            </button>
          </div>
        </div>

        {/* Content */}
        <div className={styles.content}>
          <div className={styles.hourglassIcon}>⏳</div>

          <h2 className={styles.title}>
            {isAr ? 'حسابك قيد المراجعة' : 'Account Pending Verification'}
          </h2>

          <p className={styles.description}>
            {isAr 
              ? 'شكراً لتسجيلك معنا! الإدارة تقوم حالياً بمراجعة هويتك وأعمالك. ستصلك رسالة عند تفعيل حسابك بالكامل لتتمكن من استقبال الطلبات.'
              : 'Thank you for registering! Our admins are reviewing your ID and portfolio. You will be notified once your account is fully activated.'}
          </p>

          <div className={styles.badgeInfo}>
            <span>🕒</span>
            <span className={styles.badgeText}>
              {isAr ? 'عادة ما تستغرق المراجعة 24-48 ساعة' : 'Usually takes 24-48 hours'}
            </span>
          </div>

          <button 
            className="btn btn-primary w-full btn-lg" 
            style={{ marginTop: '40px' }}
            onClick={() => router.push('/craftsman/home')}
          >
            {isAr ? 'استكشف لوحة التحكم' : 'Explore Dashboard'}
          </button>
        </div>
      </div>
    </div>
  );
}

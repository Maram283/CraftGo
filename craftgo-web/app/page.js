'use client';
import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import styles from './page.module.css';

export default function ResponsiveWebLanding() {
  const [isAr, setIsAr] = useState(true);
  const [isDark, setIsDark] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const router = useRouter();

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
    document.documentElement.setAttribute('lang', isAr ? 'ar' : 'en');
    document.documentElement.setAttribute('dir', isAr ? 'rtl' : 'ltr');
  }, [isDark, isAr]);

  return (
    <div className={styles.screenContainer}>
      {/* ── HEADER NAVBAR ── */}
      <nav className={styles.navbar}>
        <div className={styles.brandLogo} onClick={() => router.push('/')}>
          <img src="/logo.png" alt="CraftGo Logo" className={styles.logoImage} />
          <h1 className="gold-gradient" style={{ fontWeight: 900, fontSize: '1.8rem', fontFamily: "'Cairo', sans-serif" }}>
            CraftGo
          </h1>
        </div>
        <div className={styles.navControls}>
          <button className={styles.topBtn} onClick={() => setIsAr(!isAr)}>
            🌐 {isAr ? 'English' : 'عربي'}
          </button>
          <button className={styles.topBtn} onClick={() => setIsDark(!isDark)}>
            {isDark ? '☀️ Light' : '🌙 Dark'}
          </button>
        </div>
      </nav>

      {/* ── MAIN HERO SPLIT CONTENT ── */}
      <main className={`${styles.heroSection} fade-in`}>
        {/* Left Side: Info & Actions */}
        <div className={styles.heroLeft}>
          <img src="/logo.png" alt="CraftGo Logo" className={styles.heroLogo} />
          
          <div className={styles.welcomeBadge}>
            ✨ {isAr ? 'منصة الحرف والابتكار الرائدة' : 'The Leading Craft & Artisan Platform'}
          </div>
          
          <h1 className={`${styles.mainTitle} gold-gradient`}>
            {isAr ? 'فن حقيقي بأيد موثوقة' : 'Real Craft, Trusted Hands'}
          </h1>
          
          <p className={styles.subText}>
            {isAr 
              ? 'نربطك بأفضل الحرفيين المهرة في منطقتك. تصفح الأعمال الفريدة، اطلب تصاميمك المخصصة بالذكاء الاصطناعي، واستمتع بتجربة تسوق آمنة وسلسة تدعم الإنتاج المحلي.'
              : 'We connect you with the most skilled local craftsmen. Browse unique handmade items, request custom AI orders, and enjoy a safe shopping experience supporting local talent.'}
          </p>

          {/* Features horizontal chips */}
          <div className={styles.chipsContainer}>
            <div className={styles.featureChip}>
              <span className={styles.chipIcon}>💡</span>
              <span>{isAr ? 'طلبات ذكية بالـ AI' : 'AI Smart Orders'}</span>
            </div>
            <div className={styles.featureChip}>
              <span className={styles.chipIcon}>⚖️</span>
              <span>{isAr ? 'عروض تنافسية' : 'Competitive Bids'}</span>
            </div>
            <div className={styles.featureChip}>
              <span className={styles.chipIcon}>🛡️</span>
              <span>{isAr ? 'ضمان دفع آمن' : 'Secure Escrow'}</span>
            </div>
          </div>

          <button 
            className={`${styles.ctaButton} btn btn-primary`}
            onClick={() => setShowModal(true)}
          >
            {isAr ? 'ابدأ رحلتك الآن' : 'Start Your Journey'}
          </button>
        </div>

        {/* Right Side: Showcase Photo Stack */}
        <div className={styles.heroRight}>
          <div className={styles.galleryContainer}>
            <div className={`${styles.galleryCard} ${styles.cardLeft2}`} style={{ backgroundImage: 'url(/plate.jpg)' }} />
            <div className={`${styles.galleryCard} ${styles.cardLeft1}`} style={{ backgroundImage: 'url(/pottery.jpg)' }} />
            <div className={`${styles.galleryCard} ${styles.cardCenter}`} style={{ backgroundImage: 'url(/jewelry.jpg)' }} />
            <div className={`${styles.galleryCard} ${styles.cardRight1}`} style={{ backgroundImage: 'url(/basket.jpg)' }} />
            <div className={`${styles.galleryCard} ${styles.cardRight2}`} style={{ backgroundImage: 'url(/crochet.jpg)' }} />
          </div>
        </div>
      </main>

      {/* ── ROLE SELECTION OVERLAY MODAL ── */}
      {showModal && (
        <div className={styles.modalOverlay}>
          <div className={styles.modalContent}>
            <div className={styles.modalHeader}>
              <h2 className={`${styles.modalTitle} gold-gradient`}>
                {isAr ? 'أهلاً بك في عالم الحرف' : 'Welcome to the Craft World'}
              </h2>
              <p className={styles.modalSubtitle}>
                {isAr ? 'حدد طبيعة حسابك للمتابعة' : 'Select your account type to proceed'}
              </p>
            </div>

            <div className={styles.cardsGrid}>
              {/* Card 1: Craftsman */}
              <div className={styles.roleCard} onClick={() => { setShowModal(false); router.push('/auth/craftsman'); }}>
                <div className={styles.roleIcon}>🛠️</div>
                <h3 className={styles.roleTitle}>{isAr ? 'أنا حرفي' : 'I am a Craftsman'}</h3>
                <p className={styles.roleDesc}>
                  {isAr 
                    ? 'سجل لتقديم خدماتك، تلقي الطلبات، وعرض أعمالك الإبداعية المميزة.'
                    : 'Register to offer your services, receive orders, and showcase your work.'}
                </p>
              </div>

              {/* Card 2: Customer */}
              <div className={styles.roleCard} onClick={() => { setShowModal(false); router.push('/auth/login'); }}>
                <div className={styles.roleIcon}>🔍</div>
                <h3 className={styles.roleTitle}>{isAr ? 'أبحث عن حرفي' : 'I am looking for a Craftsman'}</h3>
                <p className={styles.roleDesc}>
                  {isAr
                    ? 'تصفح أمهر الحرفيين في منطقتك، واطلب خدمات تناسب احتياجاتك.'
                    : 'Browse the most skilled craftsmen in your area and request matching services.'}
                </p>
              </div>

              {/* Card 3: Admin */}
              <div className={styles.roleCard} onClick={() => { setShowModal(false); router.push('/admin/home'); }}>
                <div className={styles.roleIcon}>🛡️</div>
                <h3 className={styles.roleTitle}>{isAr ? 'إدارة النظام' : 'System Administration'}</h3>
                <p className={styles.roleDesc}>
                  {isAr
                    ? 'الدخول بصلاحيات الأدمن لإدارة التطبيق والتحكم بالمستخدمين.'
                    : 'Access with admin privileges to manage the application and users.'}
                </p>
              </div>
            </div>

            <button className={styles.closeBtn} onClick={() => setShowModal(false)}>
              {isAr ? 'إغلاق' : 'Close'}
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

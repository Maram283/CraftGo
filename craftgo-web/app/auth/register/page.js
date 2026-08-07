'use client';
import { useState, useEffect } from 'react';
import Link from 'next/link';
import { useRouter, useSearchParams } from 'next/navigation';
import { Suspense } from 'react';

const T = {
  ar: {
    title: 'إنشاء حساب جديد',
    subtitle: 'انضم لآلاف المستخدمين على منصة CraftGo',
    chooseRole: 'اختر نوع الحساب',
    customerRole: { label: 'زبون', desc: 'أبحث عن حرفيين وخدمات' },
    craftsmanRole: { label: 'حرفي', desc: 'أقدّم خدماتي وأستقبل طلبات' },
    name: 'الاسم الكامل', namePh: 'أدخل اسمك الكامل',
    email: 'البريد الإلكتروني', emailPh: 'أدخل بريدك',
    phone: 'رقم الهاتف', phonePh: 'أدخل رقم هاتفك',
    password: 'كلمة المرور', passwordPh: 'أنشئ كلمة مرور قوية',
    confirm: 'تأكيد كلمة المرور', confirmPh: 'أعد إدخال كلمة المرور',
    category: 'التخصص', categoryPh: 'اختر تخصصك',
    city: 'المدينة', cityPh: 'اختر مدينتك',
    submit: 'إنشاء الحساب',
    haveAccount: 'لديك حساب بالفعل؟',
    login: 'تسجيل الدخول',
    terms: 'بإنشاء الحساب، أوافق على شروط الاستخدام وسياسة الخصوصية',
  },
  en: {
    title: 'Create New Account',
    subtitle: 'Join thousands of users on CraftGo platform',
    chooseRole: 'Choose Account Type',
    customerRole: { label: 'Customer', desc: 'Looking for craftsmen & services' },
    craftsmanRole: { label: 'Craftsman', desc: 'Offer services & receive orders' },
    name: 'Full Name', namePh: 'Enter your full name',
    email: 'Email Address', emailPh: 'Enter your email',
    phone: 'Phone Number', phonePh: 'Enter your phone number',
    password: 'Password', passwordPh: 'Create a strong password',
    confirm: 'Confirm Password', confirmPh: 'Re-enter your password',
    category: 'Specialty', categoryPh: 'Select your specialty',
    city: 'City', cityPh: 'Select your city',
    submit: 'Create Account',
    haveAccount: 'Already have an account?',
    login: 'Login',
    terms: 'By creating an account, I agree to the Terms of Use and Privacy Policy',
  }
};

const CATEGORIES_AR = ['نجارة', 'سباكة', 'كهرباء', 'دهان', 'خزف', 'خياطة', 'حدادة', 'مجوهرات', 'أعمال بناء', 'أخرى'];
const CATEGORIES_EN = ['Carpentry', 'Plumbing', 'Electrical', 'Painting', 'Pottery', 'Tailoring', 'Blacksmithing', 'Jewelry', 'Construction', 'Other'];
const CITIES_AR = ['رام الله', 'نابلس', 'الخليل', 'جنين', 'طولكرم', 'قلقيلية', 'سلفيت', 'طوباس', 'أريحا', 'بيت لحم'];
const CITIES_EN = ['Ramallah', 'Nablus', 'Hebron', 'Jenin', 'Tulkarm', 'Qalqilya', 'Salfit', 'Tubas', 'Jericho', 'Bethlehem'];

function RegisterContent() {
  const searchParams = useSearchParams();
  const initialRole = searchParams.get('role') === 'craftsman' ? 'craftsman' : 'customer';
  const [isAr, setIsAr] = useState(true);
  const [isDark, setIsDark] = useState(true);
  const [role, setRole] = useState(initialRole);
  const [loading, setLoading] = useState(false);
  const [step, setStep] = useState(1);
  const router = useRouter();
  const t = T[isAr ? 'ar' : 'en'];

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
    document.documentElement.setAttribute('dir', isAr ? 'rtl' : 'ltr');
    document.documentElement.setAttribute('lang', isAr ? 'ar' : 'en');
  }, [isDark, isAr]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    await new Promise(r => setTimeout(r, 1000));
    setLoading(false);
    router.push(role === 'craftsman' ? '/craftsman' : '/customer');
  };

  return (
    <div style={{ display: 'flex', minHeight: '100vh' }}>
      {/* Left */}
      <div style={{ flex: 1, background: 'linear-gradient(135deg, #0D1420 0%, #1A2535 100%)', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '60px 48px', position: 'relative', overflow: 'hidden' }}>
        <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(ellipse at 30% 40%, rgba(212,160,23,0.15) 0%, transparent 65%)', pointerEvents: 'none' }} />
        <div style={{ position: 'relative', zIndex: 1, maxWidth: 440, width: '100%' }}>
          <Link href="/" style={{ color: 'rgba(255,255,255,0.5)', fontSize: '0.875rem', display: 'inline-block', marginBottom: 48 }}>
            ← {isAr ? 'العودة للرئيسية' : 'Back to Home'}
          </Link>
          <div style={{ fontSize: '3rem', marginBottom: 12 }}>⚒️</div>
          <span className="gold-gradient" style={{ fontSize: '2.5rem', fontWeight: 900, display: 'block', marginBottom: 8 }}>CraftGo</span>
          <p style={{ color: 'rgba(255,255,255,0.55)' }}>{isAr ? 'انضم لمجتمع الحرفيين والزبائن' : 'Join the craftsmen & clients community'}</p>
          <div style={{ marginTop: 48, display: 'flex', flexDirection: 'column', gap: 12 }}>
            {(isAr
              ? ['🔐 حساب آمن ومحمي بالكامل', '📱 اربط حسابك بالتطبيق', '⭐ ابدأ بناء سمعتك الآن', '💰 استلم مدفوعاتك بسهولة']
              : ['🔐 Fully secured & protected account', '📱 Link your account with the app', '⭐ Start building your reputation', '💰 Receive payments easily']
            ).map((f, i) => (
              <p key={i} style={{ color: 'rgba(255,255,255,0.7)', fontSize: '0.9rem', padding: '12px 16px', background: 'rgba(255,255,255,0.05)', borderRadius: 10, border: '1px solid rgba(255,255,255,0.08)' }}>{f}</p>
            ))}
          </div>
        </div>
      </div>

      {/* Right */}
      <div style={{ width: 560, background: 'var(--bg)', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '48px 40px', overflowY: 'auto' }}>
        <div style={{ position: 'absolute', top: 20, insetInlineEnd: 20, display: 'flex', gap: 8 }}>
          <button onClick={() => setIsAr(p => !p)} className="btn btn-sm btn-secondary">{isAr ? 'EN' : 'عر'}</button>
          <button onClick={() => setIsDark(p => !p)} className="btn btn-sm btn-secondary">{isDark ? '☀️' : '🌙'}</button>
        </div>
        <div style={{ width: '100%', maxWidth: 460 }} className="fade-in">
          <h2 className="h3" style={{ marginBottom: 4 }}>{t.title}</h2>
          <p className="text-secondary body-sm" style={{ marginBottom: 28 }}>{t.subtitle}</p>

          {/* Role Selection */}
          <p className="form-label" style={{ marginBottom: 10 }}>{t.chooseRole}</p>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, marginBottom: 24 }}>
            {(['customer', 'craftsman']).map(r => (
              <div key={r} onClick={() => setRole(r)}
                style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8, padding: '20px 16px', border: `2px solid ${role === r ? 'var(--gold)' : 'var(--border)'}`, borderRadius: 10, cursor: 'pointer', background: role === r ? 'var(--gold-bg)' : 'var(--surface2)', transition: 'all 0.2s', textAlign: 'center' }}>
                <span style={{ fontSize: '1.8rem' }}>{r === 'customer' ? '👤' : '🔨'}</span>
                <span style={{ fontWeight: 700, fontSize: '0.9rem' }}>{r === 'customer' ? t.customerRole.label : t.craftsmanRole.label}</span>
                <span style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>{r === 'customer' ? t.customerRole.desc : t.craftsmanRole.desc}</span>
              </div>
            ))}
          </div>

          <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <div className="form-group">
              <label className="form-label">{t.name}</label>
              <input type="text" className="form-input" placeholder={t.namePh} required />
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 14 }}>
              <div className="form-group">
                <label className="form-label">{t.email}</label>
                <input type="email" className="form-input" placeholder={t.emailPh} required />
              </div>
              <div className="form-group">
                <label className="form-label">{t.phone}</label>
                <input type="tel" className="form-input" placeholder={t.phonePh} />
              </div>
            </div>

            {role === 'craftsman' && (
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 14 }}>
                <div className="form-group">
                  <label className="form-label">{t.category}</label>
                  <select className="form-input form-select" required>
                    <option value="">{t.categoryPh}</option>
                    {(isAr ? CATEGORIES_AR : CATEGORIES_EN).map((c, i) => <option key={i}>{c}</option>)}
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">{t.city}</label>
                  <select className="form-input form-select" required>
                    <option value="">{t.cityPh}</option>
                    {(isAr ? CITIES_AR : CITIES_EN).map((c, i) => <option key={i}>{c}</option>)}
                  </select>
                </div>
              </div>
            )}

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 14 }}>
              <div className="form-group">
                <label className="form-label">{t.password}</label>
                <input type="password" className="form-input" placeholder={t.passwordPh} required />
              </div>
              <div className="form-group">
                <label className="form-label">{t.confirm}</label>
                <input type="password" className="form-input" placeholder={t.confirmPh} required />
              </div>
            </div>

            <p className="caption text-dim" style={{ textAlign: 'center' }}>{t.terms}</p>

            <button type="submit" className="btn btn-primary w-full btn-lg" disabled={loading}>
              {loading ? '⟳ ' + (isAr ? 'جارٍ الإنشاء...' : 'Creating...') : t.submit}
            </button>
          </form>

          <p className="caption text-dim" style={{ textAlign: 'center', marginTop: 20 }}>
            {t.haveAccount}{' '}
            <Link href="/auth/login" style={{ color: 'var(--gold)', fontWeight: 600 }}>{t.login}</Link>
          </p>
        </div>
      </div>
    </div>
  );
}

export default function RegisterPage() {
  return (
    <Suspense fallback={<div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>⟳</div>}>
      <RegisterContent />
    </Suspense>
  );
}

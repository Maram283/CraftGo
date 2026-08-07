'use client';
import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import styles from './craftsman.module.css';

const CATEGORIES = [
  { icon: '🪡', titleAr: 'خياطة وتطريز', titleEn: 'Crochet & Knitting', descAr: 'ملابس، دمى، وأقمشة مطرزة يدوياً.', descEn: 'Handmade clothes, toys, and embroidered fabrics.' },
  { icon: '🏺', titleAr: 'الفخار والخزف', titleEn: 'Pottery & Ceramics', descAr: 'أواني فخارية، لوحات سيراميك، وتحف طينية.', descEn: 'Clay pots, ceramic plates, and earthen masterpieces.' },
  { icon: '💎', titleAr: 'الحلي والمجوهرات', titleEn: 'Jewelry & Accessories', descAr: 'خواتم، أساور، وعقود يدوية فاخرة.', descEn: 'Premium handmade rings, bracelets, and necklaces.' },
  { icon: '🪵', titleAr: 'أعمال الخشب والأثاث', titleEn: 'Woodworking', descAr: 'حفر على الخشب، إطارات، وهدايا خشبية.', descEn: 'Wood carving, custom frames, and wooden gifts.' },
  { icon: '🧺', titleAr: 'صناعة السلال والقش', titleEn: 'Weaving & Baskets', descAr: 'سلال قش، مقاعد تقليدية، وحصائر يدوية.', descEn: 'Straw baskets, traditional stools, and handmade mats.' },
  { icon: '🎨', titleAr: 'الرسم والزخرفة', titleEn: 'Painting & Decoration', descAr: 'لوحات فنية، خط عربي، وزخرفة الزجاج.', descEn: 'Artistic paintings, Arabic calligraphy, and glass decor.' }
];

const CITIES_AR = ['رام الله', 'نابلس', 'الخليل', 'جنين', 'طولكرم', 'قلقيلية', 'سلفيت', 'طوباس', 'أريحا', 'بيت لحم'];
const CITIES_EN = ['Ramallah', 'Nablus', 'Hebron', 'Jenin', 'Tulkarm', 'Qalqilya', 'Salfit', 'Tubas', 'Jericho', 'Bethlehem'];

export default function CraftsmanAuthFlow() {
  const [isAr, setIsAr] = useState(true);
  const [isDark, setIsDark] = useState(true);
  
  // flow modes: 'login' | 'categories' | 'register'
  const [flowMode, setFlowMode] = useState('login');
  const [selectedCat, setSelectedCat] = useState(null);

  // Form states
  const [loginEmail, setLoginEmail] = useState('');
  const [loginPassword, setLoginPassword] = useState('');

  // Register steps wizard state
  const [registerStep, setRegisterStep] = useState(0);
  const [regName, setRegName] = useState('');
  const [regEmail, setRegEmail] = useState('');
  const [regPhone, setRegPhone] = useState('');
  const [regPassword, setRegPassword] = useState('');
  const [regCity, setRegCity] = useState('');
  const [otpCode, setOtpCode] = useState('');
  const [idUploaded, setIdUploaded] = useState(false);
  const [portfolioUploaded, setPortfolioUploaded] = useState(false);

  const router = useRouter();

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
    document.documentElement.setAttribute('lang', isAr ? 'ar' : 'en');
    document.documentElement.setAttribute('dir', isAr ? 'rtl' : 'ltr');
  }, [isDark, isAr]);

  const handleLoginSubmit = (e) => {
    e.preventDefault();
    // Redirect to craftsman dashboard
    router.push('/craftsman/home');
  };

  const handleRegisterSubmit = (e) => {
    e.preventDefault();
    // Redirect to pending verification screen
    router.push('/craftsman/pending');
  };

  const handleBack = () => {
    if (flowMode === 'login') {
      router.push('/');
    } else if (flowMode === 'categories') {
      setFlowMode('login');
    } else if (flowMode === 'register') {
      if (registerStep > 0) {
        setRegisterStep(p => p - 1);
      } else {
        setFlowMode('categories');
      }
    }
  };

  return (
    <div className={styles.screenContainer}>
      <div className={styles.mobileWrapper}>
        {/* Top Controls */}
        <div className={styles.topBar}>
          <button className={styles.topBtn} onClick={handleBack}>
            {isAr ? '↩ عودة' : '↩ Back'}
          </button>
          <div className={styles.topRightToggles}>
            <button className={styles.topBtn} onClick={() => setIsAr(!isAr)}>
              {isAr ? 'EN' : 'عربي'}
            </button>
            <button className={styles.topBtn} onClick={() => setIsDark(!isDark)}>
              {isDark ? '☀️' : '🌙'}
            </button>
          </div>
        </div>

        {/* ── FLOW 1: LOGIN ── */}
        {flowMode === 'login' && (
          <div className="fade-in">
            <div className={styles.headerIcon}>🔑</div>
            <div className={styles.titleArea}>
              <h2 className={styles.title}>{isAr ? 'تسجيل الدخول' : 'Login'}</h2>
              <p className={styles.subtitle}>
                {isAr ? 'أهلاً بك مجدداً في مجتمع الحرفيين' : 'Welcome back to the craftsmen community'}
              </p>
            </div>

            <form onSubmit={handleLoginSubmit} className={styles.form}>
              <div className={styles.inputGroup}>
                <label className={styles.label}>{isAr ? 'البريد الإلكتروني أو رقم الهاتف' : 'Email or Phone'}</label>
                <input 
                  type="text" 
                  className={styles.input} 
                  value={loginEmail} 
                  onChange={e => setLoginEmail(e.target.value)} 
                  placeholder="craftsman@demo.com" 
                  required 
                />
              </div>

              <div className={styles.inputGroup}>
                <label className={styles.label}>{isAr ? 'كلمة المرور' : 'Password'}</label>
                <input 
                  type="password" 
                  className={styles.input} 
                  value={loginPassword} 
                  onChange={e => setLoginPassword(e.target.value)} 
                  placeholder="••••••••" 
                  required 
                />
              </div>

              <div className={styles.forgotPass}>
                <a href="#" className={styles.forgotLink}>{isAr ? 'نسيت كلمة المرور؟' : 'Forgot Password?'}</a>
              </div>

              <button type="submit" className="btn btn-primary w-full" style={{ marginTop: '10px' }}>
                {isAr ? 'دخول' : 'Sign In'}
              </button>
            </form>

            <div className={styles.toggleFooter}>
              <p className={styles.toggleText}>
                {isAr ? 'ليس لديك حساب؟ ' : "Don't have an account? "}
                <span className={styles.toggleLink} onClick={() => setFlowMode('categories')}>
                  {isAr ? 'سجل الآن' : 'Register Now'}
                </span>
              </p>
            </div>
          </div>
        )}

        {/* ── FLOW 2: CATEGORY SELECTION ── */}
        {flowMode === 'categories' && (
          <div className="fade-in">
            <div className={styles.titleArea}>
              <h2 className={styles.title}>{isAr ? 'اختر تخصصك الحرفي' : 'Select Your Craft'}</h2>
              <p className={styles.subtitle}>
                {isAr ? 'اختر الفئة التي تعبر عن مهارتك الحرفية' : 'Choose the category that matches your skills'}
              </p>
            </div>

            <div className={styles.categoriesList}>
              {CATEGORIES.map((cat, idx) => (
                <div 
                  key={idx} 
                  className={styles.categoryCard} 
                  onClick={() => {
                    setSelectedCat(cat);
                    setFlowMode('register');
                    setRegisterStep(0);
                  }}
                >
                  <span className={styles.catIcon}>{cat.icon}</span>
                  <div className={styles.catInfo}>
                    <h4 className={styles.catTitle}>{isAr ? cat.titleAr : cat.titleEn}</h4>
                    <p className={styles.catDesc}>{isAr ? cat.descAr : cat.descEn}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* ── FLOW 3: MULTI-STEP REGISTER WIZARD ── */}
        {flowMode === 'register' && selectedCat && (
          <div className="fade-in">
            {/* Step indicators */}
            <div className={styles.progressRow}>
              {[0, 1, 2, 3].map((stepIdx) => (
                <div 
                  key={stepIdx} 
                  className={`${styles.progressBar} ${stepIdx <= registerStep ? styles.activeProgress : ''}`}
                />
              ))}
            </div>

            <div className={styles.titleArea} style={{ marginBottom: '20px' }}>
              <div className={styles.catBadge}>
                {selectedCat.icon} {isAr ? selectedCat.titleAr : selectedCat.titleEn}
              </div>
              <h3 className={styles.title} style={{ marginTop: '10px' }}>
                {isAr ? 'حساب جديد' : 'Create Account'}
              </h3>
            </div>

            <form onSubmit={handleRegisterSubmit} className={styles.form}>
              {/* STEP 0: Base Info */}
              {registerStep === 0 && (
                <div className="fade-in flex-col gap-16">
                  <div className={styles.inputGroup}>
                    <label className={styles.label}>{isAr ? 'الاسم الكامل' : 'Full Name'}</label>
                    <input 
                      type="text" 
                      className={styles.input} 
                      value={regName} 
                      onChange={e => setRegName(e.target.value)} 
                      placeholder={isAr ? 'أدخل اسمك بالكامل' : 'Enter your full name'} 
                      required 
                    />
                  </div>
                  <div className={styles.inputGroup}>
                    <label className={styles.label}>{isAr ? 'البريد الإلكتروني' : 'Email Address'}</label>
                    <input 
                      type="email" 
                      className={styles.input} 
                      value={regEmail} 
                      onChange={e => setRegEmail(e.target.value)} 
                      placeholder="name@example.com" 
                      required 
                    />
                  </div>
                  <div className={styles.inputGroup}>
                    <label className={styles.label}>{isAr ? 'المدينة في فلسطين' : 'City in Palestine'}</label>
                    <select 
                      className={styles.input} 
                      value={regCity} 
                      onChange={e => setRegCity(e.target.value)}
                      required
                    >
                      <option value="">{isAr ? 'اختر مدينتك...' : 'Select your city...'}</option>
                      {(isAr ? CITIES_AR : CITIES_EN).map((city, idx) => (
                        <option key={idx} value={city}>{city}</option>
                      ))}
                    </select>
                  </div>
                  <button 
                    type="button" 
                    className="btn btn-primary w-full" 
                    onClick={() => { if (regName && regEmail && regCity) setRegisterStep(1); }}
                    style={{ marginTop: '15px' }}
                  >
                    {isAr ? 'التالي' : 'Next'}
                  </button>
                </div>
              )}

              {/* STEP 1: Phone & OTP */}
              {registerStep === 1 && (
                <div className="fade-in flex-col gap-16">
                  <div className={styles.inputGroup}>
                    <label className={styles.label}>{isAr ? 'رقم الهاتف' : 'Phone Number'}</label>
                    <input 
                      type="tel" 
                      className={styles.input} 
                      value={regPhone} 
                      onChange={e => setRegPhone(e.target.value)} 
                      placeholder="059XXXXXXX" 
                      required 
                    />
                  </div>
                  <div className={styles.inputGroup}>
                    <label className={styles.label}>{isAr ? 'رمز التحقق (OTP)' : 'Verification Code (OTP)'}</label>
                    <input 
                      type="text" 
                      className={styles.input} 
                      value={otpCode} 
                      onChange={e => setOtpCode(e.target.value)} 
                      placeholder="XXXX" 
                    />
                  </div>
                  <p className="caption text-dim">
                    {isAr ? 'تم إرسال رمز تحقق تجريبي إلى هاتفك' : 'A test verification code has been sent to your phone'}
                  </p>
                  <button 
                    type="button" 
                    className="btn btn-primary w-full" 
                    onClick={() => { if (regPhone) setRegisterStep(2); }}
                    style={{ marginTop: '15px' }}
                  >
                    {isAr ? 'تحقق ومتابعة' : 'Verify & Continue'}
                  </button>
                </div>
              )}

              {/* STEP 2: Password Setting */}
              {registerStep === 2 && (
                <div className="fade-in flex-col gap-16">
                  <div className={styles.inputGroup}>
                    <label className={styles.label}>{isAr ? 'كلمة المرور' : 'Password'}</label>
                    <input 
                      type="password" 
                      className={styles.input} 
                      value={regPassword} 
                      onChange={e => setRegPassword(e.target.value)} 
                      placeholder="••••••••" 
                      required 
                    />
                  </div>
                  <div className={styles.inputGroup}>
                    <label className={styles.label}>{isAr ? 'تأكيد كلمة المرور' : 'Confirm Password'}</label>
                    <input 
                      type="password" 
                      className={styles.input} 
                      placeholder="••••••••" 
                      required 
                    />
                  </div>
                  <button 
                    type="button" 
                    className="btn btn-primary w-full" 
                    onClick={() => { if (regPassword) setRegisterStep(3); }}
                    style={{ marginTop: '15px' }}
                  >
                    {isAr ? 'التالي' : 'Next'}
                  </button>
                </div>
              )}

              {/* STEP 3: Verification Documents & Uploads */}
              {registerStep === 3 && (
                <div className="fade-in flex-col gap-16">
                  <p className="body-sm text-secondary">
                    {isAr 
                      ? 'للحفاظ على جودة وأمان المنصة، يرجى إرفاق الوثائق التالية للمراجعة:' 
                      : 'To maintain platform quality and security, please attach the following documents for review:'}
                  </p>
                  
                  {/* ID Card Upload Simulator */}
                  <div 
                    className={`${styles.uploadBox} ${idUploaded ? styles.uploaded : ''}`}
                    onClick={() => setIdUploaded(true)}
                  >
                    <span className={styles.uploadIcon}>🪪</span>
                    <div>
                      <h5 className={styles.uploadTitle}>{isAr ? 'الهوية الشخصية' : 'Personal ID'}</h5>
                      <p className="caption text-dim">
                        {idUploaded 
                          ? (isAr ? '✅ تم الرفع بنجاح' : '✅ Uploaded successfully') 
                          : (isAr ? 'انقر لرفع صورة الهوية' : 'Click to upload ID photo')}
                      </p>
                    </div>
                  </div>

                  {/* Portfolio Upload Simulator */}
                  <div 
                    className={`${styles.uploadBox} ${portfolioUploaded ? styles.uploaded : ''}`}
                    onClick={() => setPortfolioUploaded(true)}
                  >
                    <span className={styles.uploadIcon}>📁</span>
                    <div>
                      <h5 className={styles.uploadTitle}>{isAr ? 'نموذج من أعمالك (Portfolio)' : 'Work Portfolio'}</h5>
                      <p className="caption text-dim">
                        {portfolioUploaded 
                          ? (isAr ? '✅ تم الرفع بنجاح' : '✅ Uploaded successfully') 
                          : (isAr ? 'انقر لرفع ملفات أو صور أعمالك' : 'Click to upload portfolio photos')}
                      </p>
                    </div>
                  </div>

                  <button 
                    type="submit" 
                    className="btn btn-primary w-full" 
                    disabled={!idUploaded}
                    style={{ marginTop: '15px' }}
                  >
                    {isAr ? 'إرسال طلب التسجيل' : 'Submit Registration Request'}
                  </button>
                </div>
              )}
            </form>
          </div>
        )}
      </div>
    </div>
  );
}

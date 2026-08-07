'use client';
import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import styles from './login.module.css';

export default function CustomerLoginPage() {
  const [isAr, setIsAr] = useState(true);
  const [isDark, setIsDark] = useState(true);
  const [isLogin, setIsLogin] = useState(true);
  const [obscurePass, setObscurePass] = useState(true);

  // Form Fields
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');

  const router = useRouter();

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
    document.documentElement.setAttribute('lang', isAr ? 'ar' : 'en');
    document.documentElement.setAttribute('dir', isAr ? 'rtl' : 'ltr');
  }, [isDark, isAr]);

  const handleSubmit = (e) => {
    e.preventDefault();
    // Simulate login/register success and redirect to client dashboard
    router.push('/customer/home');
  };

  return (
    <div className={styles.screenContainer}>
      <div className={styles.mobileWrapper}>
        {/* Top Controls */}
        <div className={styles.topBar}>
          <button className={styles.topBtn} onClick={() => router.push('/')}>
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

        {/* Title */}
        <div className={styles.titleArea}>
          <h2 className={styles.title}>
            {isLogin 
              ? (isAr ? 'تسجيل دخول الزبون' : 'Customer Login') 
              : (isAr ? 'حساب زبون جديد' : 'New Customer Account')}
          </h2>
          <p className={styles.subtitle}>
            {isLogin 
              ? (isAr ? 'سجل دخولك للوصول إلى حسابك' : 'Sign in to access your account')
              : (isAr ? 'أنشئ حساباً للبحث عن أمهر الحرفيين' : 'Create an account to search craftsmen')}
          </p>
        </div>

        {/* Form */}
        <form onSubmit={handleSubmit} className={styles.form}>
          {!isLogin && (
            <div className={styles.inputGroup}>
              <label className={styles.label}>{isAr ? 'الاسم الكامل' : 'Full Name'}</label>
              <input 
                type="text" 
                className={styles.input} 
                value={name} 
                onChange={(e) => setName(e.target.value)} 
                placeholder={isAr ? 'أدخل اسمك الكامل' : 'Enter your full name'}
                required 
              />
            </div>
          )}

          <div className={styles.inputGroup}>
            <label className={styles.label}>{isAr ? 'البريد الإلكتروني' : 'Email Address'}</label>
            <input 
              type="email" 
              className={styles.input} 
              value={email} 
              onChange={(e) => setEmail(e.target.value)} 
              placeholder={isAr ? 'customer@demo.com' : 'customer@demo.com'}
              required 
            />
          </div>

          {!isLogin && (
            <div className={styles.inputGroup}>
              <label className={styles.label}>{isAr ? 'رقم الهاتف' : 'Phone Number'}</label>
              <input 
                type="tel" 
                className={styles.input} 
                value={phone} 
                onChange={(e) => setPhone(e.target.value)} 
                placeholder="059XXXXXXX" 
              />
            </div>
          )}

          <div className={styles.inputGroup}>
            <label className={styles.label}>{isAr ? 'كلمة المرور' : 'Password'}</label>
            <div className={styles.passwordWrapper}>
              <input 
                type={obscurePass ? 'password' : 'text'} 
                className={styles.input} 
                value={password} 
                onChange={(e) => setPassword(e.target.value)} 
                placeholder="••••••••" 
                required 
              />
              <button 
                type="button" 
                className={styles.obscureBtn} 
                onClick={() => setObscurePass(!obscurePass)}
              >
                {obscurePass ? '👁️' : '🙈'}
              </button>
            </div>
          </div>

          {!isLogin && (
            <div className={styles.inputGroup}>
              <label className={styles.label}>{isAr ? 'تأكيد كلمة المرور' : 'Confirm Password'}</label>
              <input 
                type="password" 
                className={styles.input} 
                value={confirmPassword} 
                onChange={(e) => setConfirmPassword(e.target.value)} 
                placeholder="••••••••" 
                required 
              />
            </div>
          )}

          {isLogin && (
            <div className={styles.forgotPass}>
              <a href="#" className={styles.forgotLink}>{isAr ? 'نسيت كلمة المرور؟' : 'Forgot Password?'}</a>
            </div>
          )}

          <button type="submit" className="btn btn-primary w-full" style={{ marginTop: '10px' }}>
            {isLogin ? (isAr ? 'دخول' : 'Login') : (isAr ? 'إنشاء الحساب' : 'Register')}
          </button>

          {isLogin && (
            <>
              <div className={styles.dividerRow}>
                <span className={styles.line}></span>
                <span className={styles.orText}>{isAr ? 'أو' : 'OR'}</span>
                <span className={styles.line}></span>
              </div>

              {/* Google Sign-In */}
              <button 
                type="button" 
                className={styles.googleBtn}
                onClick={() => router.push('/customer/home')}
              >
                <span className={styles.googleIcon}>G</span>
                <span className={styles.googleText}>
                  {isAr ? 'متابعة بحساب Google' : 'Continue with Google'}
                </span>
              </button>

              <button 
                type="button" 
                className={`${styles.guestBtn} btn btn-secondary w-full`} 
                onClick={() => router.push('/customer/home?guest=true')}
              >
                {isAr ? 'الدخول كزائر 👤' : 'Enter as Guest 👤'}
              </button>
            </>
          )}
        </form>

        {/* Toggle between login/register */}
        <div className={styles.toggleFooter}>
          <p className={styles.toggleText}>
            {isLogin 
              ? (isAr ? 'ليس لديك حساب؟ ' : "Don't have an account? ")
              : (isAr ? 'لديك حساب بالفعل؟ ' : 'Already have an account? ')}
            <span className={styles.toggleLink} onClick={() => setIsLogin(!isLogin)}>
              {isLogin ? (isAr ? 'إنشاء حساب' : 'Sign Up') : (isAr ? 'تسجيل الدخول' : 'Sign In')}
            </span>
          </p>
        </div>
      </div>
    </div>
  );
}

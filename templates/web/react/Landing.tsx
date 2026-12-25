/**
 * Sukoon UI v15 Glass Island — قالب صفحة هبوط (React).
 * الاستخدام: غلّف التطبيق بـ <SukoonProvider> واستورد '@sukoon/ui-web/css' مرة واحدة،
 * ثم اعرض <LandingPage />. في مشروعك استبدل الاستيراد النسبي بـ '@sukoon/ui-web'.
 */
import {
  Accordion, AvatarStack, Badge, Button, Feature, Hero, Logo, PricingCard, SukoonGlassButton, TopNav, useSukoon,
  SukoonIslandV5,
} from '@sukoon/ui-web';

export default function LandingPage() {
  const { mode, setMode } = useSukoon();
  return (
    <>

        <div style={{ display: 'flex', justifyContent: 'center', padding: '18px 16px 4px' }}>
          <SukoonIslandV5 kind="share" title="مشاركة البطاقة" subtitle="جارٍ الإرسال" meter={68} value="٦٨٪" />
        </div>
      <TopNav
        floating
        logo={<Logo href="#" />}
        links={[
          { label: 'المزايا', href: '#features', current: true },
          { label: 'الأسعار', href: '#pricing' },
          { label: 'الأسئلة', href: '#faq' },
        ]}
        actions={
          <>
            <button
              className="sk-icon-btn"
              aria-label="تبديل الوضع الليلي"
              onClick={() => setMode(mode === 'dark' ? 'light' : 'dark')}
            >
              {mode === 'dark' ? '☀️' : '🌙'}
            </button>
            <SukoonGlassButton size="sm">ابدأ مجانًا</SukoonGlassButton>
          </>
        }
      />

      <Hero
        eyebrow="محفظة رقمية فاخرة"
        title={<>مالك يدور حولك…<br /><span className="sk-gradient-text">بهدوءٍ يليق بك</span></>}
        lead="تحويل فوري، بطاقة زيتونية أنيقة، ومكافآت ذهبية تنمو مع كل عملية — تجربة عربية واحدة على هاتفك ومتصفحك."
        actions={
          <>
            <Button size="lg">افتح حسابك</Button>
            <Button size="lg" variant="ghost">شاهد المزايا ↓</Button>
          </>
        }
        below={
          <div className="sk-row" style={{ justifyContent: 'center', gap: 16 }}>
            <AvatarStack people={[{ name: 'نورة ع' }, { name: 'محمد س' }, { name: 'ليان خ' }, { name: 'عمر ح' }]} />
            <span className="sk-caption"><strong>+٢٤٠ ألف عميل</strong> يثقون بسكون · ★★★★★ ٤٫٩</span>
          </div>
        }
      />

      <section className="sk-section" id="features">
        <div className="sk-container">
          <span className="sk-eyebrow">لماذا سكون؟</span>
          <h2 className="sk-display" style={{ margin: '14px 0 12px' }}>
            فخامة هادئة، <span className="sk-gold-text">في كل تفصيلة</span>
          </h2>
          <div className="sk-grid sk-stagger" style={{ marginTop: 44 }}>
            <Feature icon="⚡" title="تحويل في ثوانٍ">حوّل لأي بنك محلي فورًا، على مدار الساعة، دون رسوم خفية.</Feature>
            <Feature icon="✦" title="مكافآت ذهبية">نقاط «بذرة» على كل عملية تتحول إلى خصومات وتجارب.</Feature>
            <Feature icon="🛡" title="أمان بلا قلق">بصمة وجه وبطاقة افتراضية لكل متجر وتنبيه فوري لكل حركة.</Feature>
          </div>
        </div>
      </section>

      <section className="sk-section" id="pricing" style={{ paddingTop: 0 }}>
        <div className="sk-container">
          <h2 className="sk-display" style={{ textAlign: 'center', marginBottom: 48 }}>باقة على مقاسك</h2>
          <div className="sk-grid" style={{ alignItems: 'start' }}>
            <PricingCard name="الأساسية" price="٠" period="ر.س / شهر" ctaLabel="ابدأ مجانًا"
              features={['تحويلات محلية مجانية', 'بطاقة افتراضية', 'نقاط بذرة ١٪']} />
            <PricingCard name="الذهبية" price="٤٩" period="ر.س / شهر" featured ctaLabel="اشترك الآن"
              badge={<Badge tone="gold">الأكثر اختيارًا</Badge>}
              features={['كاش باك حتى ٥٪', 'بطاقة معدنية فاخرة', 'دخول صالات المطارات', 'تحويل دولي بسعر السوق']} />
            <PricingCard name="الأعمال" price="١٤٩" period="ر.س / شهر" ctaLabel="تحدث معنا"
              features={['حسابات فريق وبطاقات موظفين', 'روابط دفع ومتجر إلكتروني', 'تقارير ومحاسبة تلقائية']} />
          </div>
        </div>
      </section>

      <section className="sk-section" id="faq" style={{ paddingTop: 0 }}>
        <div className="sk-container--narrow">
          <h2 className="sk-headline" style={{ textAlign: 'center', marginBottom: 30 }}>أسئلة تتردد كثيرًا</h2>
          <Accordion
            defaultOpen={[0]}
            items={[
              { title: 'هل سكون بنك مرخّص؟', content: 'نعم، مؤسسة مالية مرخّصة وتخضع لإشراف الجهات التنظيمية.' },
              { title: 'كيف أفتح حسابي؟', content: 'في أقل من خمس دقائق: رقم جوال وتحقق بالهوية وبصمة وجه.' },
              { title: 'هل تعمل على الويب والهاتف؟', content: 'بالتأكيد؛ نفس التجربة والهوية مع مزامنة لحظية.' },
            ]}
          />
        </div>
      </section>

      <footer className="sk-footer">
        <div className="sk-container sk-row sk-row--between">
          <Logo href="#" />
          <p className="sk-caption">© ٢٠٢٦ سكون المالية — قالب من Sukoon UI.</p>
        </div>
      </footer>
    </>
  );
}

/**
 * Sukoon UI v15 Glass Island — قالب أسعار SaaS (React): تبديل شهري/سنوي + مقارنة + تسجيل.
 * غلّف بـ <SukoonProvider preset="violet"> واستورد '@sukoon/ui-web/css'.
 */
import { useState, type FormEvent } from 'react';
import {
  Accordion, Badge, Button, Checkbox, ConnectButton, DataTable, Dialog, Hero,
  Logo, PricingCard, TextField, Toggle, TopNav, useSukoon, type SukoonBrand,
  SukoonIslandV5,
} from '@sukoon/ui-web';

const CONNECT: { brand: SukoonBrand; label: string }[] = [
  { brand: 'google', label: 'المتابعة عبر جوجل (Google)' },
  { brand: 'github', label: 'المتابعة عبر جيت هب (GitHub)' },
  { brand: 'apple', label: 'المتابعة عبر آبل (Apple)' },
];

export default function SaasPricingPage() {
  const { toast } = useSukoon();
  const [yearly, setYearly] = useState(false);
  const [signupOpen, setSignupOpen] = useState(false);
  const price = (monthly: string, annual: string) => (yearly ? annual : monthly);
  const openSignup = () => setSignupOpen(true);
  const submit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setSignupOpen(false);
    toast('أهلًا بك في بذرة 🌿 تحقق من بريدك لتفعيل الحساب.', 'success');
  };

  return (
    <>
      <TopNav
        logo={<Logo href="#" name="بذرة" mark="ب" />}
        links={[
          { label: 'المنتج', href: '#' },
          { label: 'الأسعار', href: '#', current: true },
          { label: 'الأسئلة', href: '#faq' },
        ]}
        actions={
          <>
            <Button variant="ghost" size="sm" className="sk-hide-mobile">تسجيل الدخول</Button>
            <Button size="sm" onClick={openSignup}>ابدأ مجانًا</Button>
          </>
        }
      />

      <Hero
        eyebrow="الأسعار"
        title={<>ابدأ صغيرًا…<br /><span className="sk-gradient-text">وانمُ بهدوء</span></>}
        lead="بدون بطاقة ائتمان، وبدون مفاجآت. ألغِ في أي وقت واحتفظ ببياناتك."
        actions={
          <div className="sk-row" style={{ gap: 14 }}>
            <span style={{ fontWeight: 650 }}>شهري</span>
            <Toggle checked={yearly} onChange={setYearly} aria-label="الدفع السنوي" />
            <span style={{ fontWeight: 650 }}>سنوي</span>
            <Badge tone="gold">وفّر ٢٠٪</Badge>
          </div>
        }
      />

      <main className="sk-container" style={{ paddingBottom: 72 }}>
        <div style={{ display: 'flex', justifyContent: 'center', padding: '18px 16px 4px' }}>
          <SukoonIslandV5 kind="timer" title="تجربتك المجانية" subtitle="متبقي" value="١٢ يومًا" meter={40} />
        </div>

        <div className="sk-grid sk-stagger" style={{ alignItems: 'start' }}>
          <PricingCard name="البذرة" price={price('٠', '٠')} period="ر.س / شهر" ctaLabel="ابدأ مجانًا"
            onCta={openSignup}
            description="للفرد والمشاريع الناشئة."
            features={['حتى ٥ أعضاء فريق', '٣ مشاريع نشطة', 'تقارير أساسية', 'دعم بالبريد']} />
          <PricingCard name="النمو ✦" price={price('٤٩', '٣٩')} period="ر.س / شهر" featured
            ctaLabel="جرّب ١٤ يومًا مجانًا" onCta={openSignup}
            badge={<Badge tone="gold">الأكثر اختيارًا</Badge>}
            description="للفرق التي تنمو وتحتاج قوة أكبر."
            features={['أعضاء بلا حدود', 'مشاريع بلا حدود', 'أتمتة وتكاملات', 'تقارير متقدمة ورسوم حية', 'دعم أولوية خلال ساعة']} />
          <PricingCard name="المؤسسات" price={price('١٤٩', '١١٩')} period="ر.س / شهر"
            ctaLabel="تحدث مع المبيعات" onCta={openSignup}
            description="أمان وتحكم على مستوى المؤسسة."
            features={['تسجيل دخول موحد SSO', 'سجلات تدقيق كاملة', 'استضافة خاصة', 'مدير نجاح مخصص']} />
        </div>

        <section style={{ marginTop: 72 }}>
          <h2 className="sk-headline" style={{ textAlign: 'center', marginBottom: 30 }}>مقارنة سريعة</h2>
          <DataTable
            rowKey={(row) => row.feature}
            rows={[
              { feature: 'أعضاء الفريق', seed: '٥', growth: 'بلا حدود', ent: 'بلا حدود' },
              { feature: 'المشاريع', seed: '٣', growth: 'بلا حدود', ent: 'بلا حدود' },
              { feature: 'الأتمتة والتكاملات', seed: '—', growth: '✓', ent: '✓' },
              { feature: 'تسجيل دخول موحد SSO', seed: '—', growth: '—', ent: '✓' },
              { feature: 'الدعم', seed: 'بريد', growth: 'أولوية', ent: 'مدير مخصص' },
            ]}
            columns={[
              { key: 'feature', header: 'الميزة', render: (row) => row.feature },
              { key: 'seed', header: 'البذرة', render: (row) => row.seed },
              { key: 'growth', header: 'النمو ✦', render: (row) => row.growth },
              { key: 'ent', header: 'المؤسسات', render: (row) => row.ent },
            ]}
          />
        </section>

        <section id="faq" style={{ marginTop: 72 }}>
          <div className="sk-container--narrow">
            <h2 className="sk-headline" style={{ textAlign: 'center', marginBottom: 28 }}>أسئلة الأسعار</h2>
            <Accordion
              defaultOpen={[0]}
              items={[
                { title: 'هل أحتاج بطاقة ائتمان للتجربة؟', content: 'لا. جرّب باقة النمو ١٤ يومًا كاملة دون أي بيانات دفع.' },
                { title: 'ماذا يحدث لبياناتي عند الإلغاء؟', content: 'تبقى متاحة للتصدير ٩٠ يومًا، ويمكنك العودة دون فقدان شيء.' },
                { title: 'خصومات للجهات غير الربحية؟', content: 'نعم، خصم ٥٠٪ للجمعيات والمؤسسات التعليمية.' },
              ]}
            />
          </div>
        </section>

        <section className="sk-balance-hero" style={{ marginTop: 72, textAlign: 'center' }}>
          <h2 className="sk-display" style={{ position: 'relative', zIndex: 1, margin: '0 0 12px' }}>
            بذرتك الأولى… علينا 🌿
          </h2>
          <p className="sk-balance-hero__sub" style={{ maxWidth: 520, marginInline: 'auto' }}>
            انضم إلى أكثر من ١٢ ألف فريق يدير عمله بهدوء مع بذرة.
          </p>
          <div className="sk-row" style={{ justifyContent: 'center', marginTop: 26, position: 'relative', zIndex: 1 }}>
            <Button variant="gold" size="lg" onClick={openSignup}>ابدأ مجانًا الآن</Button>
          </div>
        </section>
      </main>

      <footer className="sk-footer">
        <div className="sk-container sk-row sk-row--between">
          <Logo href="#" name="بذرة" mark="ب" />
          <p className="sk-caption">© ٢٠٢٦ بذرة — قالب أسعار SaaS من Sukoon UI.</p>
        </div>
      </footer>

      <Dialog open={signupOpen} onClose={() => setSignupOpen(false)} title="أنشئ حسابك ✦" actions={<span />}>
        <p className="sk-muted" style={{ margin: '0 0 20px', lineHeight: 1.7 }}>دقيقة واحدة وتبدأ. بدون بطاقة ائتمان.</p>
        <form onSubmit={submit} className="sk-stack">
          <TextField label="الاسم" required placeholder="اسمك الكريم" />
          <TextField label="البريد المهني" type="email" required placeholder="you@company.com" dir="ltr" />
          <Checkbox card required label="أوافق على شروط الاستخدام وسياسة الخصوصية" />
          <div className="sk-row" style={{ justifyContent: 'flex-end' }}>
            <Button variant="ghost" onClick={() => setSignupOpen(false)}>إلغاء</Button>
            <Button type="submit">إنشاء الحساب</Button>
          </div>
        </form>
        <div className="sk-row" style={{ margin: '20px 0 14px' }}>
          <hr className="sk-divider" style={{ flex: 1 }} />
          <span className="sk-caption">أو تابع عبر</span>
          <hr className="sk-divider" style={{ flex: 1 }} />
        </div>
        <div className="sk-stack" style={{ ['--sk-stack-gap' as string]: '10px' }}>
          {CONNECT.map(({ brand, label }) => (
            <ConnectButton key={brand} brand={brand} variant="outline" block label={label}
              onClick={() => { setSignupOpen(false); toast(`جارٍ التحويل إلى ${label}…`); }} />
          ))}
        </div>
      </Dialog>
    </>
  );
}

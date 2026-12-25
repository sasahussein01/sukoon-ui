/**
 * Sukoon UI v15 Glass Island — قالب معرض أعمال شخصي (React).
 * غلّف بـ <SukoonProvider preset="onyxOlive" defaultMode="dark"> واستورد CSS.
 */
import { useState, type FormEvent } from 'react';
import {
  Avatar, Badge, Button, Card, Chip, Hero, Logo, Progress, Select, Tabs, TextField,
  Textarea, TopNav, useSukoon,
  SukoonIslandV5,
} from '@sukoon/ui-web';

interface Work { title: string; cat: string; emoji: string; year: string; desc: string; tags: string[]; bg: string }
const WORKS: Work[] = [
  { title: 'محفظة سكون', cat: 'fintech', emoji: '🌿', year: '٢٠٢٦', bg: 'var(--sk-gradient-olive)',
    desc: 'إعادة تصميم كاملة لمحفظة رقمية: رصيد زيتوني ومكافآت ذهبية ونمو تفعيل ٣٤٪.', tags: ['Flutter', 'ويب', 'هوية'] },
  { title: 'متجر بذرة', cat: 'commerce', emoji: '🌸', year: '٢٠٢٥',
    bg: 'linear-gradient(150deg, var(--sk-tertiary-container), var(--sk-primary-container))',
    desc: 'تجربة تسوق عربية فاخرة للعناية الطبيعية بمعدل تحويل ضعف السوق.', tags: ['تجارة إلكترونية', 'RTL'] },
  { title: 'وكيل برمجي ذكي', cat: 'fintech', emoji: '✦', year: '٢٠٢٥',
    bg: 'linear-gradient(150deg, #16241c, #2e4a3a)',
    desc: 'واجهة وكيل ذكاء اصطناعي: صفوف أدوات وفروقات كود ومؤلّف أنيق.', tags: ['ذكاء اصطناعي', 'React'] },
  { title: 'تطبيق مقهى البتلة', cat: 'commerce', emoji: '☕', year: '٢٠٢٤',
    bg: 'linear-gradient(150deg, var(--sk-primary-container), var(--sk-surface-container))',
    desc: 'طلب مسبق وولاء ذهبي لسلسلة مقاهٍ مختصة في ثلاث مدن.', tags: ['هاتف', 'ولاء'] },
];

export default function PortfolioPage() {
  const { toast } = useSukoon();
  const [filter, setFilter] = useState('all');
  const shown = WORKS.filter((work) => filter === 'all' || work.cat === filter);
  const submit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    toast('وصلتني رسالتك ✦ سأرد خلال يومي عمل.', 'success');
    event.currentTarget.reset();
  };

  return (
    <>
      <TopNav
        floating
        logo={<Logo href="#" name="ليان الحربي" mark="ل" />}
        links={[
          { label: 'أعمالي', href: '#work', current: true },
          { label: 'عني', href: '#about' },
          { label: 'تواصل', href: '#contact' },
        ]}
        actions={<Button variant="gold" size="sm">ابدأ مشروعك</Button>}
      />

      <Hero
        align="start"
        eyebrow={<Badge tone="success">متاحة لمشاريع جديدة ✦</Badge>}
        title={<>أصمم منتجات عربية<br /><span className="sk-gradient-text">تليق بذائقة أهلها</span></>}
        lead="مصممة منتجات منذ ٨ سنوات، أبني تجارب مالية وتجارية فاخرة للهاتف والويب بهوية واحدة هادئة."
        actions={
          <>
            <Button size="lg">شاهد أعمالي</Button>
            <Button size="lg" variant="ghost">احجز مكالمة</Button>
          </>
        }
        below={
          <div className="sk-row" style={{ gap: 36 }}>
            {[{ v: '٤٠+', l: 'منتج أُطلق' }, { v: '١٢', l: 'جائزة تصميم' }, { v: '٩٨٪', l: 'رضا العملاء' }].map((stat) => (
              <div key={stat.l}>
                <div className="sk-stat__value" style={{ fontSize: 32 }}>{stat.v}</div>
                <div className="sk-caption">{stat.l}</div>
              </div>
            ))}
          </div>
        }
      />

      <main className="sk-container" id="work" style={{ paddingBlock: 64 }}>
        <div style={{ display: 'flex', justifyContent: 'center', padding: '18px 16px 4px' }}>
          <SukoonIslandV5 kind="score" title="تقييم العملاء" subtitle="آخر مشروع" value="٤٫٩ ★" />
        </div>

        <div className="sk-row sk-row--between" style={{ marginBottom: 30 }}>
          <div>
            <span className="sk-eyebrow">معرض الأعمال</span>
            <h2 className="sk-display" style={{ marginTop: 12 }}>مشاريع أفتخر بها</h2>
          </div>
          <Tabs
            variant="pill"
            aria-label="تصنيف الأعمال"
            value={filter}
            onChange={setFilter}
            items={[
              { value: 'all', label: 'الكل' },
              { value: 'fintech', label: 'مالية' },
              { value: 'commerce', label: 'تجارة' },
            ]}
          />
        </div>

        <div className="sk-grid sk-grid--2 sk-stagger">
          {shown.map((work) => (
            <Card key={work.title} interactive style={{ padding: 18 }}>
              <div aria-hidden="true" style={{
                aspectRatio: '16/10', display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontSize: 84, borderRadius: 'var(--sk-petal-lg)', background: work.bg,
              }}>{work.emoji}</div>
              <div style={{ padding: '20px 8px 8px' }}>
                <div className="sk-row sk-row--between">
                  <h3 className="sk-title">{work.title}</h3>
                  <Badge tone="gold">{work.year}</Badge>
                </div>
                <p className="sk-muted" style={{ lineHeight: 1.75 }}>{work.desc}</p>
                <div className="sk-row">
                  {work.tags.map((tag) => <Chip key={tag}>{tag}</Chip>)}
                </div>
              </div>
            </Card>
          ))}
        </div>
      </main>

      <section className="sk-section" id="about"
        style={{ background: 'color-mix(in srgb, var(--sk-surface-container-low) 55%, transparent)', paddingBlock: 64 }}>
        <div className="sk-container sk-grid sk-grid--2" style={{ alignItems: 'center' }}>
          <div className="sk-pearl" style={{ borderRadius: 'var(--sk-petal-xl)', padding: 'clamp(28px,4vw,44px)', textAlign: 'center' }}>
            <Avatar size="lg" name="ليان الحربي" style={{ width: 110, height: 110, fontSize: 36 }} />
            <h3 className="sk-title" style={{ margin: '18px 0 4px' }}>ليان الحربي</h3>
            <p className="sk-caption">مصممة منتجات · الرياض</p>
            <div className="sk-row" style={{ justifyContent: 'center', marginTop: 18 }}>
              <Badge tone="gold">Sukoon UI</Badge><Badge>Figma</Badge><Badge>Flutter</Badge><Badge>React</Badge>
            </div>
          </div>
          <div>
            <span className="sk-eyebrow">عني</span>
            <h2 className="sk-display" style={{ margin: '14px 0' }}>الهدوء…<br />أفخم ما يمكن تصميمه</h2>
            <p className="sk-lead">الفخامة الحقيقية وضوح واثق وتفاصيل مدروسة. أبني أنظمة تصميم عربية تعيش على الهاتف والموقع معًا.</p>
            <div className="sk-stack" style={{ marginTop: 28 }}>
              {[{ label: 'أنظمة التصميم', value: 95 }, { label: 'تجربة المستخدم العربية RTL', value: 92 }, { label: 'الحركة والتفاعل', value: 88 }].map((skill) => (
                <div key={skill.label}>
                  <div className="sk-row sk-row--between"><strong>{skill.label}</strong><span className="sk-caption">{skill.value}٪</span></div>
                  <Progress value={skill.value} aria-label={skill.label} />
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>

      <section className="sk-section" id="contact" style={{ paddingBlock: 72 }}>
        <div className="sk-container--narrow" style={{ textAlign: 'center' }}>
          <span className="sk-seed-dot" style={{ width: 11, height: 11 }} />
          <h2 className="sk-display" style={{ margin: '18px 0 12px' }}>
            عندك مشروع يستحق<br /><span className="sk-gold-text">لمسة هادئة فاخرة؟</span>
          </h2>
          <p className="sk-lead">أستقبل مشروعين فقط كل ربع سنة.</p>
          <form onSubmit={submit} className="sk-stack" style={{ marginTop: 34, textAlign: 'start' }}>
            <div className="sk-grid sk-grid--2" style={{ gap: 16 }}>
              <TextField label="اسمك" required placeholder="مثال: نورة العتيبي" />
              <TextField label="بريدك الإلكتروني" type="email" required placeholder="you@company.com" dir="ltr" />
            </div>
            <Select label="نوع المشروع" options={[
              { value: 'app', label: 'تطبيق هاتف' },
              { value: 'web', label: 'موقع إلكتروني' },
              { value: 'both', label: 'هاتف + ويب معًا' },
              { value: 'system', label: 'نظام تصميم' },
            ]} />
            <Textarea label="عن مشروعك" required placeholder="ما الذي تبنيه؟ ولمن؟" />
            <Button variant="gold" size="lg" block type="submit">أرسل الرسالة ✦</Button>
          </form>
        </div>
      </section>

      <footer className="sk-footer">
        <div className="sk-container sk-row sk-row--between">
          <Logo href="#" name="ليان الحربي" mark="ل" />
          <p className="sk-caption">© ٢٠٢٦ — قالب معرض أعمال من Sukoon UI.</p>
        </div>
      </footer>
    </>
  );
}

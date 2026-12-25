/**
 * Sukoon UI v15 Glass Island — قالب لوحة تحكم (React): شريط جانبي + رسوم + جدول + ⌘K.
 * غلّف بـ <SukoonProvider> واستورد '@sukoon/ui-web/css' مرة واحدة.
 */
import { useState } from 'react';
import {
  Alert, Avatar, Badge, BarChart, Breadcrumb, Button, Card, CommandPalette, DataTable,
  DonutChart, EarnCard, Island, Logo, Pagination, SearchBar, Segmented, Sidebar, Sparkline,
  StatCard, useCommandPaletteShortcut, useSukoon,
  SukoonIslandV5,
} from '@sukoon/ui-web';

interface Tx { id: number; title: string; sub: string; cat: string; done: boolean; amount: string; incoming: boolean }
const TRANSACTIONS: Tx[] = [
  { id: 1, title: 'راتب ديسمبر', sub: 'شركة الأفق التقنية', cat: 'دخل', done: true, amount: '+١٨٬٥٠٠', incoming: true },
  { id: 2, title: 'قهوة مختصة', sub: 'محمصة البذرة', cat: 'طعام', done: true, amount: '−٤٢', incoming: false },
  { id: 3, title: 'تحويل إلى مريم', sub: 'عشاء أمس 🌿', cat: 'تحويل', done: false, amount: '−٣٠٠', incoming: false },
  { id: 4, title: 'مكافأة بذرة ذهبية', sub: 'كاش باك نهاية الأسبوع', cat: 'مكافآت', done: true, amount: '+١٢٠', incoming: true },
];

export default function DashboardPage() {
  const { mode, setMode, toast } = useSukoon();
  const [paletteOpen, setPaletteOpen] = useCommandPaletteShortcut();
  const [period, setPeriod] = useState('week');
  const [page, setPage] = useState(1);

  return (
    <div className="sk-shell">
      <Sidebar
        logo={<Logo href="#" />}
        sections={[
          { title: 'الرئيسية', items: [
            { label: 'نظرة عامة', icon: '⌂', href: '#', current: true },
            { label: 'المحفظة', icon: '▦', href: '#', count: '٣' },
            { label: 'التحويلات', icon: '⇄', href: '#' },
            { label: 'المكافآت', icon: '✦', href: '#' },
          ] },
          { title: 'الإدارة', items: [
            { label: 'البطاقات', icon: '◉', href: '#' },
            { label: 'الإعدادات', icon: '⚙', href: '#' },
          ] },
        ]}
        footer={
          <EarnCard title="بذرتك الذهبية 🌿" progress={76}
            description="بقي ٢٤٠ نقطة لتصل إلى المستوى الذهبي." progressLabel="٧٦٪ من الطريق" />
        }
      />

      <main className="sk-page-pad">
        <div style={{ display: 'flex', justifyContent: 'center', padding: '18px 16px 4px' }}>
          <SukoonIslandV5 kind="crypto" title="بيتكوين" subtitle="المحفظة" delta="+٢٫٤٪" />
        </div>

        <div className="sk-row sk-row--between">
          <div>
            <Breadcrumb items={[{ label: 'الرئيسية', href: '#' }, { label: 'نظرة عامة' }]} />
            <h1 className="sk-headline" style={{ marginTop: 8 }}>مساء الخير، نورة 🌙</h1>
            <p className="sk-muted" style={{ margin: '4px 0 0' }}>ملخص مالك اليوم — كل شيء هادئ وتحت السيطرة.</p>
          </div>
          <div className="sk-row">
            <Button variant="tonal" onClick={() => setPaletteOpen(true)}>
              بحث سريع <span className="sk-kbd">⌘K</span>
            </Button>
            <button className="sk-icon-btn" aria-label="تبديل الوضع الليلي"
              onClick={() => setMode(mode === 'dark' ? 'light' : 'dark')}>
              {mode === 'dark' ? '☀️' : '🌙'}
            </button>
            <Avatar name="نورة العتيبي" status />
          </div>
        </div>

        <Island
          compact="راتب ديسمبر وصل ✦ ١٨٬٥٠٠ ر.س"
          className="sk-fade-up"
        >
          <strong>راتب ديسمبر</strong>
          <p className="sk-caption" style={{ margin: '6px 0 0', lineHeight: 1.7 }}>
            أُودع قبل ١٢ دقيقة. خصصنا تلقائيًا ١٠٪ لهدف «رحلة اليابان».
          </p>
        </Island>

        <div className="sk-grid sk-grid--4 sk-stagger" style={{ marginTop: 22 }}>
          <StatCard icon="◉" label="الرصيد الإجمالي" value="٤٨٬٢٥٠ ر.س" delta="▲ ١٢٫٤٪ هذا الشهر" />
          <StatCard icon="⇄" label="مصروفات ديسمبر" value="٦٬٨٤٠ ر.س" delta="▼ ٣٫١٪ عن نوفمبر" deltaTone="down" />
          <StatCard icon="✦" label="نقاط البذرة" value="١٢٬٤٨٠" delta="▲ ٨٤٠ هذا الأسبوع" />
          <StatCard icon="◎" label="هدف اليابان" value="٧٦٪" delta="على المسار — أبريل ٢٠٢٧" />
        </div>

        <div className="sk-grid" style={{ gridTemplateColumns: '2fr 1fr', marginTop: 20 }}>
          <Card style={{ padding: 26 }}>
            <div className="sk-row sk-row--between">
              <h2 className="sk-title" style={{ fontSize: 18 }}>التدفق النقدي</h2>
              <Segmented
                aria-label="الفترة"
                value={period}
                onChange={setPeriod}
                options={[
                  { value: 'week', label: 'أسبوع' },
                  { value: 'month', label: 'شهر' },
                  { value: 'year', label: 'سنة' },
                ]}
              />
            </div>
            <Sparkline data={[18, 24, 21, 34, 30, 46, 58]} height={130} aria-label="التدفق النقدي يتصاعد" />
            <BarChart
              aria-label="مصروفات أيام الأسبوع"
              data={[
                { label: 'السبت', value: 210 }, { label: 'الأحد', value: 290 },
                { label: 'الاثنين', value: 245 }, { label: 'الثلاثاء', value: 370 },
                { label: 'الأربعاء', value: 460, highlight: true }, { label: 'الخميس', value: 325 },
                { label: 'الجمعة', value: 265 },
              ]}
            />
          </Card>

          <Card style={{ padding: 26 }}>
            <h2 className="sk-title" style={{ fontSize: 18, marginBottom: 18 }}>أين يذهب مالك؟</h2>
            <DonutChart
              size={160}
              centerLabel="٦٬٨٤٠"
              centerSub="ر.س هذا الشهر"
              data={[
                { label: 'السكن', value: 42 }, { label: 'الطعام', value: 28 },
                { label: 'التنقل', value: 18 }, { label: 'أخرى', value: 12 },
              ]}
            />
            <Alert tone="success" icon="✦">
              مصروفاتك أقل من ميزانيتك بـ <strong>١٬١٦٠ ر.س</strong> — أحسنت!
            </Alert>
          </Card>
        </div>

        <section style={{ marginTop: 24 }}>
          <div className="sk-row sk-row--between" style={{ marginBottom: 14 }}>
            <h2 className="sk-title" style={{ fontSize: 18 }}>أحدث الحركات</h2>
            <SearchBar placeholder="ابحث في الحركات…" />
          </div>
          <DataTable
            rows={TRANSACTIONS}
            rowKey={(tx) => tx.id}
            columns={[
              { key: 'desc', header: 'الوصف', render: (tx) => (
                <><strong>{tx.title}</strong><div className="sk-caption">{tx.sub}</div></>
              ) },
              { key: 'cat', header: 'التصنيف', render: (tx) => tx.cat },
              { key: 'status', header: 'الحالة', render: (tx) => (
                <Badge tone={tx.done ? 'success' : 'gold'}>{tx.done ? 'مكتمل' : 'قيد التنفيذ'}</Badge>
              ) },
              { key: 'amount', header: 'المبلغ', numeric: true, render: (tx) => (
                <span className={`sk-tx-amount ${tx.incoming ? 'sk-tx-amount--in' : 'sk-tx-amount--out'}`}>{tx.amount}</span>
              ) },
            ]}
          />
          <div className="sk-row sk-row--between" style={{ marginTop: 16 }}>
            <span className="sk-caption">عرض ٤ من ١٢٨ حركة</span>
            <Pagination page={page} totalPages={32} onChange={setPage} />
          </div>
        </section>
      </main>

      <CommandPalette
        open={paletteOpen}
        onClose={() => setPaletteOpen(false)}
        items={[
          { id: 'transfer', group: 'إجراءات', label: 'تحويل جديد', icon: '⇄', onSelect: () => toast('بدء تحويل جديد ✦') },
          { id: 'card', group: 'إجراءات', label: 'طلب بطاقة ذهبية', icon: '✦', onSelect: () => toast('طلب البطاقة قيد المعالجة', 'success') },
          { id: 'goal', group: 'إجراءات', label: 'إضافة هدف ادخار', icon: '◎', onSelect: () => toast('هدف جديد 🌿') },
          { id: 'wallet', group: 'التنقل', label: 'المحفظة', icon: '▦', onSelect: () => {} },
          { id: 'rewards', group: 'التنقل', label: 'المكافآت', icon: '🌿', onSelect: () => {} },
        ]}
      />
    </div>
  );
}

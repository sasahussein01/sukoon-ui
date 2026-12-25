/**
 * Sukoon UI v15 Glass Island — قالب متجر إلكتروني (React): منتجات + بحث/تصفية + سلة سفلية.
 * غلّف بـ <SukoonProvider preset="pearl"> واستورد '@sukoon/ui-web/css'.
 */
import { useMemo, useState } from 'react';
import {
  Badge, BottomSheet, Button, Chip, EarnCard, EmptyState, Hero, ListTile, Logo, Progress,
  Rating, SearchBar, TopNav, useSukoon,
  SukoonIslandV5,
} from '@sukoon/ui-web';

interface Product {
  id: number; name: string; cat: string; emoji: string;
  price: number; old?: number; rating: number; desc: string;
}
const PRODUCTS: Product[] = [
  { id: 1, name: 'زيت البذرة الذهبي', cat: 'oils', emoji: '🫒', price: 189, old: 249, rating: 5, desc: 'معصور على البارد لبشرة مشرقة' },
  { id: 2, name: 'عطر هدوء', cat: 'perfume', emoji: '🌸', price: 320, rating: 5, desc: 'مسك وورد وخشب صندل هادئ' },
  { id: 3, name: 'شمعة غروب الزيتون', cat: 'home', emoji: '🕯', price: 95, old: 120, rating: 4, desc: 'شمع صويا برائحة دافئة' },
  { id: 4, name: 'سيروم الصباح', cat: 'oils', emoji: '☀️', price: 215, rating: 5, desc: 'فيتامين ج + حمض الهيالورونيك' },
  { id: 5, name: 'عطر بتلة', cat: 'perfume', emoji: '🌷', price: 285, old: 340, rating: 5, desc: 'ياسمين وعنبر ذهبي' },
  { id: 6, name: 'مبخرة البتلة', cat: 'home', emoji: '🏺', price: 160, rating: 4, desc: 'سيراميك يدوي بزوايا بتلة' },
];
const fmt = (n: number) => n.toLocaleString('ar-EG');
const FILTERS = [
  { value: 'all', label: 'الكل' }, { value: 'oils', label: 'زيوت' },
  { value: 'perfume', label: 'عطور' }, { value: 'home', label: 'للمنزل' },
];

export default function StorePage() {
  const { toast } = useSukoon();
  const [filter, setFilter] = useState('all');
  const [query, setQuery] = useState('');
  const [cart, setCart] = useState<Map<number, number>>(new Map());
  const [cartOpen, setCartOpen] = useState(false);

  const shown = useMemo(
    () => PRODUCTS.filter((p) => (filter === 'all' || p.cat === filter) && p.name.includes(query.trim())),
    [filter, query],
  );
  const cartCount = [...cart.values()].reduce((a, b) => a + b, 0);
  const cartTotal = [...cart.entries()].reduce(
    (sum, [id, qty]) => sum + (PRODUCTS.find((p) => p.id === id)?.price ?? 0) * qty, 0,
  );
  const addToCart = (product: Product) => {
    setCart((prev) => new Map(prev).set(product.id, (prev.get(product.id) ?? 0) + 1));
    toast(`أُضيف «${product.name}» إلى سلتك ✦`, 'success');
  };

  return (
    <>
      <TopNav
        logo={<Logo href="#" name="بذرة" mark="ب" />}
        links={[
          { label: 'المتجر', href: '#products', current: true },
          { label: 'حكايتنا', href: '#story' },
          { label: 'آراء عملائنا', href: '#reviews' },
        ]}
        actions={
          <Button size="sm" onClick={() => setCartOpen(true)}>
            🛍 السلة <Badge tone="gold">{fmt(cartCount)}</Badge>
          </Button>
        }
      />

      <Hero
        eyebrow="مجموعة الخريف الذهبية"
        title={<>عناية تنمو معك،<br /><span className="sk-gradient-text">كبذرةٍ في ضوء الصباح</span></>}
        lead="زيوت طبيعية معصورة على البارد وعطور هادئة — شحن مجاني فوق ٢٠٠ ر.س."
        actions={
          <>
            <Button size="lg">تسوق المجموعة</Button>
            <Badge tone="gold">خصم ٢٥٪ بكود: بذرة</Badge>
          </>
        }
      />

      <main className="sk-container" id="products" style={{ paddingBlock: 56 }}>
        <div style={{ display: 'flex', justifyContent: 'center', padding: '18px 16px 4px' }}>
          <SukoonIslandV5 kind="navigation" title="طلبك في الطريق" subtitle="يصل خلال" value="٢٥ دقيقة" />
        </div>

        <div className="sk-row sk-row--between" style={{ marginBottom: 22 }}>
          <h2 className="sk-headline">الأكثر محبةً 🌿</h2>
          <SearchBar placeholder="ابحث عن منتج…" value={query} onChange={setQuery} />
        </div>
        <div className="sk-row" style={{ marginBottom: 28 }} role="group" aria-label="تصنيفات">
          {FILTERS.map((f) => (
            <Chip key={f.value} selected={filter === f.value} onSelectedChange={() => setFilter(f.value)}>
              {f.label}
            </Chip>
          ))}
        </div>

        {shown.length === 0 ? (
          <EmptyState icon="🌱" title="لا شيء ينمو هنا بعد"
            description="جرّب كلمة بحث أخرى أو تصنيفًا مختلفًا."
            action={<Button variant="secondary" onClick={() => { setQuery(''); setFilter('all'); }}>عرض الكل</Button>} />
        ) : (
          <div className="sk-grid sk-stagger">
            {shown.map((product) => (
              <article key={product.id} className="sk-product">
                <div className="sk-product__media" aria-hidden="true">{product.emoji}</div>
                <div className="sk-product__body">
                  <div className="sk-row sk-row--between">
                    <h3 className="sk-title" style={{ fontSize: 17 }}>{product.name}</h3>
                    {product.old ? <Badge tone="gold">خصم</Badge> : null}
                  </div>
                  <p className="sk-muted" style={{ margin: 0, fontSize: 14 }}>{product.desc}</p>
                  <Rating value={product.rating} readOnly aria-label={`${product.rating} من ٥`} />
                  <div className="sk-row sk-row--between" style={{ marginTop: 'auto', paddingTop: 8 }}>
                    <span>
                      <span className="sk-price">{fmt(product.price)} ر.س</span>
                      {product.old ? <span className="sk-price__old">{fmt(product.old)}</span> : null}
                    </span>
                    <Button size="sm" onClick={() => addToCart(product)}>أضف للسلة</Button>
                  </div>
                </div>
              </article>
            ))}
          </div>
        )}
      </main>

      <section className="sk-section" id="story"
        style={{ background: 'color-mix(in srgb, var(--sk-surface-container-low) 60%, transparent)', paddingBlock: 64 }}>
        <div className="sk-container sk-grid sk-grid--2" style={{ alignItems: 'center' }}>
          <div>
            <span className="sk-eyebrow">حكايتنا</span>
            <h2 className="sk-display" style={{ margin: '14px 0 12px' }}>من بذرة صغيرة…<br />إلى طقس يومي هادئ</h2>
            <p className="sk-lead">بدأنا في مطبخ صغير بالرياض، واليوم نصل إلى أكثر من ٨٠ ألف منزل.</p>
          </div>
          <EarnCard title="اجمعي نقاطًا مع كل طلب" progress={64}
            description="كل ١ ر.س = نقطة بذرة. عند ٥٠٠ نقطة تحصلين على منتج هدية."
            progressLabel="لديك ٣٢٠ من ٥٠٠ نقطة ✦" />
        </div>
      </section>

      <BottomSheet open={cartOpen} onClose={() => setCartOpen(false)} title="سلتك 🛍">
        {cart.size === 0 ? (
          <EmptyState icon="🌱" title="سلتك فارغة" description="ازرع فيها شيئًا جميلًا." />
        ) : (
          <div className="sk-list">
            {[...cart.entries()].map(([id, qty]) => {
              const product = PRODUCTS.find((p) => p.id === id)!;
              return (
                <ListTile key={id} icon={product.emoji} title={product.name}
                  subtitle={`الكمية: ${fmt(qty)}`}
                  trailing={<strong className="sk-tx-amount">{fmt(product.price * qty)} ر.س</strong>} />
              );
            })}
          </div>
        )}
        <hr className="sk-divider" style={{ margin: '16px 0' }} />
        <div className="sk-row sk-row--between" style={{ marginBottom: 18 }}>
          <span className="sk-muted">الإجمالي (شامل الضريبة)</span>
          <strong className="sk-price">{fmt(cartTotal)} ر.س</strong>
        </div>
        <Progress value={Math.min(100, (cartTotal / 200) * 100)} aria-label="تقدم الشحن المجاني" />
        <p className="sk-caption" style={{ margin: '8px 0 18px' }}>
          {cartTotal >= 200 ? 'شحنك مجاني ✦' : `بقي ${fmt(200 - cartTotal)} ر.س للشحن المجاني`}
        </p>
        <Button variant="gold" size="lg" block
          onClick={() => {
            if (!cart.size) { toast('سلتك فارغة بعد 🌱', 'error'); return; }
            setCart(new Map()); setCartOpen(false);
            toast('تم استلام طلبك! سيصلك تأكيد قريبًا ✦', 'success');
          }}>
          إتمام الشراء ✦
        </Button>
      </BottomSheet>
    </>
  );
}

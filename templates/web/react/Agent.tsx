/**
 * Sukoon UI v15 Glass Island — قالب واجهة وكيل ذكاء اصطناعي (React).
 * غلّف بـ <SukoonProvider preset="midnight" defaultMode="dark"> واستورد CSS.
 */
import { useState } from 'react';
import {
  AgentMessage, Avatar, Badge, Button, Chip, CodeBlock, Composer, Logo, ReasoningBlock,
  Sidebar, ToolCall, TopNav, TypingIndicator, useSukoon,
  SukoonIslandV5,
} from '@sukoon/ui-web';

interface Message { id: number; role: 'user' | 'agent'; text: string }

const CODE = `class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  // رصيد زيتوني + بلاطات + حركات — هوية سكون كاملة
  Widget build(BuildContext context) => SukoonScaffold(
        body: Column(children: [
          const SukoonBalanceHero(amount: '٤٨٬٢٥٠', currency: 'ر.س'),
          SukoonActionTiles(tiles: [
            ActionTile(icon: Icons.swap_horiz, label: 'تحويل'),
            ActionTile(icon: Icons.auto_awesome, label: 'مكافآت', gold: true),
          ]),
        ]),
      );
}`;

export default function AgentPage() {
  const { toast } = useSukoon();
  const [messages, setMessages] = useState<Message[]>([]);
  const [typing, setTyping] = useState(false);
  const [testsDone, setTestsDone] = useState(false);

  const send = (text: string) => {
    setMessages((prev) => [...prev, { id: Date.now(), role: 'user', text }]);
    setTyping(true);
    window.setTimeout(() => {
      setTyping(false);
      setTestsDone(true);
      setMessages((prev) => [...prev, {
        id: Date.now() + 1, role: 'agent',
        text: 'تمام ✦ سأبنيها بمكونات سكون نفسها حتى تتطابق تجربة الهاتف والموقع، ثم أعرض النتيجة للمراجعة.',
      }]);
    }, 1400);
  };

  return (
    <div className="sk-shell">
      <Sidebar
        logo={<Logo href="#" name="وكيل سكون" />}
        sections={[
          { title: 'اليوم', items: [
            { label: 'بناء شاشة محفظة', icon: '✦', href: '#', current: true },
            { label: 'إصلاح خطأ تسجيل الدخول', href: '#' },
            { label: 'مراجعة كود الدفع', href: '#' },
          ] },
          { title: 'هذا الأسبوع', items: [
            { label: 'تصميم صفحة هبوط', href: '#' },
            { label: 'ترجمة واجهة التطبيق', href: '#' },
          ] },
        ]}
        footer={
          <div className="sk-list-tile" style={{ padding: 10 }}>
            <Avatar size="sm" name="عمر الحربي" status />
            <span className="sk-list-tile__body">
              <span className="sk-list-tile__title" style={{ display: 'block' }}>عمر الحربي</span>
              <span className="sk-list-tile__sub">الباقة الذهبية ✦</span>
            </span>
          </div>
        }
      />

      <main>
        <div style={{ display: 'flex', justifyContent: 'center', padding: '18px 16px 4px' }}>
          <SukoonIslandV5 kind="agent" title="وكيل سكون" subtitle="يفكّر الآن" />
        </div>

        <TopNav
          logo={
            <div>
              <strong>بناء شاشة محفظة</strong>
              <div className="sk-caption">نموذج سكون-٢ · سياق ١٢٨ ألف رمز</div>
            </div>
          }
          actions={
            <>
              <Badge tone="success">متصل</Badge>
              <Button variant="tonal" size="sm" onClick={() => toast('نُسخ رابط المحادثة ✦', 'success')}>
                مشاركة
              </Button>
            </>
          }
        />

        <div className="sk-agent-thread" style={{ maxWidth: 820, marginInline: 'auto', padding: '28px 20px 170px' }}>
          <AgentMessage role="user" name="عمر الحربي">
            ابنِ لي شاشة محفظة فاخرة بمكتبة سكون: رصيد زيتوني، بلاطات إجراءات، وآخر الحركات —
            وتشتغل على الهاتف والموقع بنفس الشكل.
          </AgentMessage>

          <ReasoningBlock>
            سأستخدم BalanceHero بالخلفية الزيتونية، ثم ActionTiles بأربع بلاطات، وقائمة حركات
            بصفوف ListTile. للويب نفس المكونات من @sukoon/ui-web لضمان التطابق.
          </ReasoningBlock>

          <ToolCall name="edit_file · wallet_screen.dart" icon="✎" added={142} removed={18} defaultOpen>
            أضفت BalanceHero وActionTiles وقائمة الحركات مع حالة فارغة أنيقة.
          </ToolCall>
          <ToolCall
            name="run_tests · flutter test" icon="▷" added={24} removed={0}
            status={testsDone ? 'done' : 'running'}
            statusLabel={testsDone ? '٢٤/٢٤ ناجحًا ✓' : undefined}
          >
            {testsDone ? 'كل الاختبارات ناجحة، بما فيها اختبار التطابق البصري.' : '٢٣ ناجحًا حتى الآن…'}
          </ToolCall>

          <AgentMessage role="agent" name="سكون">
            <p style={{ margin: '0 0 14px' }}>جاهز ✦ هذه شاشة المحفظة — ومكونات الويب توأمها حرفيًا:</p>
            <CodeBlock code={CODE} fileName="wallet_screen.dart" language="dart" />
            <div className="sk-row" style={{ marginTop: 16 }}>
              <Chip onSelectedChange={() => send('أضف رسمًا بيانيًا للمصروفات')}>أضف رسمًا للمصروفات</Chip>
              <Chip onSelectedChange={() => send('حوّلها لنسخة ويب React')}>حوّلها لنسخة ويب</Chip>
              <Chip onSelectedChange={() => send('غيّر الـpreset إلى onyxOlive')}>preset: onyxOlive</Chip>
            </div>
          </AgentMessage>

          {messages.map((message) => (
            <AgentMessage key={message.id} role={message.role} name={message.role === 'user' ? 'عمر الحربي' : 'سكون'}>
              {message.text}
            </AgentMessage>
          ))}
          {typing ? (
            <AgentMessage role="agent" name="سكون"><TypingIndicator /></AgentMessage>
          ) : null}
        </div>
      </main>

      <div style={{
        position: 'fixed', insetInline: 0, bottom: 0, padding: '14px 16px 20px',
        background: 'linear-gradient(transparent, var(--sk-surface) 38%)',
      }}>
        <div style={{ maxWidth: 820, marginInline: 'auto' }}>
          <Composer
            placeholder="اطلب من وكيل سكون… (Enter للإرسال)"
            onSend={send}
            leading={<button type="button" className="sk-icon-btn" aria-label="إرفاق ملف">＋</button>}
          />
          <p className="sk-caption" style={{ textAlign: 'center', margin: '10px 0 0' }}>
            وكيل سكون قد يخطئ أحيانًا — راجع الكود قبل النشر.
          </p>
        </div>
      </div>
    </div>
  );
}

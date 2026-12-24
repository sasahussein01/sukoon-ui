/**
 * Sukoon UI — React Native sample gallery.
 *
 * Drop this file into an Expo / React Native app (adjust the import to
 * '@sukoon/ui-react-native' once installed) to see every component live.
 * For Arabic RTL, call I18nManager.allowRTL(true) + forceRTL(true) before
 * the app mounts, then restart — see README.
 */
import React, { useState } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import {
  Avatar,
  Badge,
  BottomNav,
  Button,
  Card,
  Chip,
  Dialog,
  OtpInput,
  ProgressBar,
  ProgressRing,
  Rating,
  SearchBar,
  SectionHeader,
  SeedDot,
  SeedLoader,
  Segmented,
  SettingsRow,
  Sheet,
  Slider,
  Stepper,
  SukoonProvider,
  TextField,
  Toggle,
  sukoonPresetList,
  useIsland,
  useSukoonTheme,
  useToast,
  type SukoonPresetName,
} from '../src';

function Gallery({
  dark,
  setDark,
  setPreset,
}: {
  dark: boolean;
  setDark: (v: boolean) => void;
  setPreset: (p: SukoonPresetName) => void;
}) {
  const { colors, typography, preset } = useSukoonTheme();
  const island = useIsland();
  const toast = useToast();

  const [notifications, setNotifications] = useState(true);
  const [volume, setVolume] = useState(0.65);
  const [name, setName] = useState('');
  const [search, setSearch] = useState('');
  const [otp, setOtp] = useState('');
  const [rating, setRating] = useState(4);
  const [qty, setQty] = useState(2);
  const [segment, setSegment] = useState('day');
  const [tab, setTab] = useState('home');
  const [dialogOpen, setDialogOpen] = useState(false);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [selectedChip, setSelectedChip] = useState('الكل');

  return (
    <View style={[styles.root, { backgroundColor: colors.surface }]}>
      <ScrollView contentContainerStyle={styles.content} showsVerticalScrollIndicator={false}>
        <View style={styles.header}>
          <SeedDot size={12} pulse />
          <Text style={[typography.headlineLarge, { color: colors.onSurface }]}>
            سكون — Sukoon UI
          </Text>
        </View>
        <Text style={[typography.bodyLarge, { color: colors.onSurfaceVariant }]}>
          {`الهوية الحالية: ${preset.arabicLabel} · ${preset.label}`}
        </Text>

        <SectionHeader title="الهويات" subtitle="١٠ هويات لونية جاهزة" />
        <View style={styles.wrapRow}>
          {sukoonPresetList.map((p) => (
            <Chip
              key={p.name}
              label={p.arabicLabel}
              selected={p.name === preset.name}
              onPress={() => setPreset(p.name)}
            />
          ))}
        </View>
        <Toggle
          label="الوضع الليلي"
          value={dark}
          onValueChange={setDark}
        />

        <SectionHeader title="الأزرار" />
        <View style={styles.wrapRow}>
          <Button label="ابدأ الآن" onPress={() => toast.show({ message: 'أهلًا بك في سكون', variant: 'success' })} />
          <Button label="ذهبي" variant="gold" onPress={() => island.show({ title: 'تم الاستلام', message: 'وصلتك دفعة جديدة بقيمة ١٢٥٠ جنيهًا', expanded: true })} />
          <Button label="ناعم" variant="tonal" />
          <Button label="إطار" variant="outlined" />
          <Button label="نصي" variant="text" />
        </View>

        <SectionHeader title="التحكم" />
        <Card>
          <Toggle label="الإشعارات" value={notifications} onValueChange={setNotifications} />
          <Slider
            value={volume}
            onValueChange={setVolume}
            showValue
            formatValue={(v) => `${Math.round(v * 100)}٪`}
            accessibilityLabel="مستوى الصوت"
          />
          <Segmented
            options={[
              { key: 'day', label: 'يومي' },
              { key: 'week', label: 'أسبوعي' },
              { key: 'month', label: 'شهري' },
            ]}
            value={segment}
            onChange={setSegment}
          />
          <View style={[styles.wrapRow, { marginTop: 16 }]}>
            <Stepper value={qty} onChange={setQty} minimumValue={0} maximumValue={10} />
            <Rating value={rating} onChange={setRating} />
          </View>
        </Card>

        <SectionHeader title="الإدخال" />
        <SearchBar value={search} onChangeText={setSearch} placeholder="ابحث عن شيء هادئ…" />
        <TextField
          label="الاسم"
          value={name}
          onChangeText={setName}
          placeholder="اكتب اسمك"
          helperText="يظهر في ملفك الشخصي"
        />
        <OtpInput value={otp} onChange={setOtp} length={6} onComplete={(code) => toast.show({ message: `الرمز: ${code}`, variant: 'seed' })} />

        <SectionHeader title="التقدم" actionLabel="الكل" onAction={() => undefined} />
        <Card seedCorner>
          <View style={styles.progressRow}>
            <ProgressRing progress={0.72} />
            <View style={{ flex: 1, gap: 14 }}>
              <ProgressBar progress={0.72} />
              <ProgressBar progress={0.4} color={colors.tertiary} />
              <SeedLoader size={44} />
            </View>
          </View>
        </Card>

        <SectionHeader title="الأشخاص والإعدادات" />
        <Card padding={8}>
          <SettingsRow
            title="أحمد السيد"
            subtitle="متصل الآن"
            icon={<Avatar name="أحمد السيد" size={44} presence="online" />}
            trailing={<Badge count={3} />}
            onPress={() => undefined}
          />
          <SettingsRow
            title="اللغة"
            subtitle="العربية (مصر)"
            icon={<Text style={{ color: colors.onPrimaryContainer, fontSize: 18 }}>{'ع'}</Text>}
            onPress={() => setSheetOpen(true)}
          />
          <SettingsRow
            title="حذف الحساب"
            destructive
            icon={<Text style={{ color: colors.error, fontSize: 18 }}>{'✕'}</Text>}
            onPress={() => setDialogOpen(true)}
          />
        </Card>

        <View style={styles.wrapRow}>
          {['الكل', 'المفضلة', 'الأحدث'].map((c) => (
            <Chip key={c} label={c} selected={selectedChip === c} onPress={() => setSelectedChip(c)} />
          ))}
        </View>
      </ScrollView>

      <BottomNav
        activeKey={tab}
        onChange={setTab}
        items={[
          { key: 'home', label: 'الرئيسية', icon: (a) => <NavGlyph glyph="⌂" active={a} /> },
          { key: 'wallet', label: 'المحفظة', icon: (a) => <NavGlyph glyph="◉" active={a} />, badge: 2 },
          { key: 'settings', label: 'الإعدادات', icon: (a) => <NavGlyph glyph="⚙" active={a} /> },
        ]}
      />

      <Dialog
        visible={dialogOpen}
        title="حذف الحساب؟"
        message="سيتم حذف كل بياناتك نهائيًا. لا يمكن التراجع عن هذا الإجراء."
        confirmLabel="احذف"
        cancelLabel="إلغاء"
        destructive
        onConfirm={() => {
          setDialogOpen(false);
          toast.show({ message: 'تم الحذف', variant: 'error' });
        }}
        onCancel={() => setDialogOpen(false)}
      />
      <Sheet visible={sheetOpen} onClose={() => setSheetOpen(false)} title="اختر اللغة">
        <SettingsRow title="العربية" subtitle="مصر" onPress={() => setSheetOpen(false)} />
        <SettingsRow title="English" subtitle="US" onPress={() => setSheetOpen(false)} />
        <Button label="تم" fullWidth onPress={() => setSheetOpen(false)} />
      </Sheet>
    </View>
  );
}

function NavGlyph({ glyph, active }: { glyph: string; active: boolean }) {
  const { colors } = useSukoonTheme();
  return (
    <Text
      style={{
        fontSize: 21,
        color: active ? colors.onPrimaryContainer : colors.onSurfaceVariant,
      }}
    >
      {glyph}
    </Text>
  );
}

export default function App() {
  const [preset, setPreset] = useState<SukoonPresetName>('sukoon');
  const [dark, setDark] = useState(false);
  return (
    <SukoonProvider preset={preset} colorScheme={dark ? 'dark' : 'light'}>
      <Gallery dark={dark} setDark={setDark} setPreset={setPreset} />
    </SukoonProvider>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1 },
  content: { padding: 20, paddingTop: 56, paddingBottom: 130, gap: 18 },
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  wrapRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 10, alignItems: 'center' },
  progressRow: { flexDirection: 'row', alignItems: 'center', gap: 20 },
});

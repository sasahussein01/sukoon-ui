// Sukoon Media example — every adapter on one calm Arabic page.
//
// Run inside a Flutter app that depends on sukoon_media:
//   flutter run -t example/example.dart
// (Add camera/photo usage descriptions first — see ../README.md.)

import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:sukoon_media/sukoon_media.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonQrCode is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart' hide SukoonQrCode;

void main() => runApp(
  const SukoonApp(title: 'وسائط سكون', island: true, home: MediaDemoPage()),
);

class MediaDemoPage extends StatefulWidget {
  const MediaDemoPage({super.key});

  @override
  State<MediaDemoPage> createState() => _MediaDemoPageState();
}

class _MediaDemoPageState extends State<MediaDemoPage> {
  final SukoonAudioPlayer _audio = SukoonAudioPlayer(
    title: 'ليلة هادئة',
    artist: 'فرقة النور',
  );
  final SukoonRiveController _rive = SukoonRiveController();
  List<SukoonAttachment> _attachments = const <SukoonAttachment>[];

  @override
  void initState() {
    super.initState();
    // Public sample track — replace with your own source.
    unawaited(
      _audio.loadUrl(
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      ),
    );
  }

  @override
  void dispose() {
    _audio.dispose();
    _rive.dispose();
    super.dispose();
  }

  Widget _section(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SukoonSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SukoonSeedDot(size: 7),
              const SizedBox(width: SukoonSpacing.xs),
              Text(title, style: context.textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('وسائط سكون')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          _section(
            'حركة تفتّح البذرة',
            Wrap(
              spacing: SukoonSpacing.sm,
              runSpacing: SukoonSpacing.sm,
              children: <Widget>[
                FilledButton(
                  onPressed: () => SukoonCelebration.celebrate(context),
                  child: const Text('احتفل بالبذور'),
                ).animate().bloomIn(),
                FilledButton.tonal(
                  onPressed: () => SukoonCelebration.celebrate(
                    context,
                    config: SukoonConfettiConfig.grand,
                  ),
                  child: const Text('احتفال كبير'),
                ).animate(delay: 80.ms).seedPop(),
                OutlinedButton(
                  onPressed: () => SukoonIsland.success(context, 'أهلًا بك'),
                  child: const Text('جزيرة سكون'),
                ).animate(delay: 160.ms).petalSlide(),
              ],
            ),
          ),
          _section(
            'صورة شبكية',
            const SukoonNetworkImage(
              url: 'https://picsum.photos/800/450',
              height: 200,
              semanticsLabel: 'صورة تجريبية',
            ),
          ),
          _section(
            'مشغّل الصوت',
            Column(
              children: <Widget>[
                SukoonAudioPlayerView(controller: _audio),
                const SizedBox(height: SukoonSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => _audio.showInIsland(context),
                  icon: const Icon(Icons.music_note_rounded),
                  label: const Text('إظهار في الجزيرة'),
                ),
              ],
            ),
          ),
          _section(
            'الفيديو',
            SukoonVideo.network(
              Uri.parse(
                'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
              ),
              title: 'فيديو تجريبي',
              subtitle: 'Big Buck Bunny',
              onFullscreen: () =>
                  SukoonIsland.success(context, 'ملء الشاشة من التطبيق المضيف'),
            ),
          ),
          _section(
            'رمز الدفع والتحقق',
            Wrap(
              spacing: SukoonSpacing.md,
              runSpacing: SukoonSpacing.md,
              children: <Widget>[
                SukoonQrCode(
                  data: SukoonQrData.pay(
                    merchantName: 'متجر النور',
                    accountId: '01001234567',
                    amount: 250,
                  ),
                  size: 170,
                  caption: 'امسح للدفع — 250 ج.م',
                ),
                SukoonQrCode(
                  data: SukoonQrData.twoFactor(
                    issuer: 'Sukoon',
                    account: 'ar@example.com',
                    secret: 'JBSWY3DPEHPK3PXP',
                  ),
                  size: 170,
                  caption: 'تحقّق بخطوتين',
                ),
              ],
            ),
          ),
          _section(
            'المسح والمرفقات',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: SukoonSpacing.sm,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () async {
                        final SukoonScanResult? result =
                            await SukoonScannerScreen.push(context);
                        if (result != null && context.mounted) {
                          SukoonIsland.success(
                            context,
                            'تم مسح: ${result.value}',
                          );
                        }
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: const Text('مسح رمز'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        final List<SukoonAttachment> picked =
                            await SukoonAttachments.showSheet(context);
                        if (picked.isNotEmpty) {
                          setState(
                            () => _attachments = <SukoonAttachment>[
                              ..._attachments,
                              ...picked,
                            ],
                          );
                        }
                      },
                      icon: const Icon(Icons.attach_file_rounded),
                      label: const Text('إضافة مرفق'),
                    ),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.sm),
                SukoonAttachmentChips(
                  attachments: _attachments,
                  onRemove: (SukoonAttachment a) => setState(
                    () => _attachments = _attachments
                        .where((SukoonAttachment x) => x != a)
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          _section(
            'Rive',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Add your own .riv asset (declared in pubspec) — until
                // then this calmly shows the error seed instead of crashing.
                SukoonRive.asset(
                  'assets/animations/bloom.riv',
                  controller: _rive,
                  height: 180,
                  boolInputs: const <String, bool>{'isOpen': true},
                  onTapTrigger: 'tap',
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Wrap(
                  spacing: SukoonSpacing.sm,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: _rive.play,
                      child: const Text('تشغيل'),
                    ),
                    OutlinedButton(
                      onPressed: _rive.pause,
                      child: const Text('إيقاف'),
                    ),
                    OutlinedButton(
                      onPressed: () => _rive.fire('tap'),
                      child: const Text('إطلاق tap'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sukoon Camera Plus (v73) — calm camera capture, on-device
/// AR<->EN translation, skeleton loading mirroring real layouts,
/// resumable background downloads, and a fast PDF viewer.
/// Permissions/lifecycle are the host's responsibility.
library;

import 'package:background_downloader/background_downloader.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

const sukoonCameraPlusVersion = '73.0.0';

/// Available cameras, guarded (empty list instead of throwing).
Future<List<CameraDescription>> sukoonCameras() async {
  try {
    return await availableCameras();
  } catch (_) {
    return const [];
  }
}

/// On-device translation (models download on first use).
class SukoonTranslator {
  SukoonTranslator({
    this.source = TranslateLanguage.arabic,
    this.target = TranslateLanguage.english,
  }) : _translator = OnDeviceTranslator(
          sourceLanguage: source,
          targetLanguage: target,
        );
  final TranslateLanguage source;
  final TranslateLanguage target;
  final OnDeviceTranslator _translator;

  Future<SukoonResult<String>> translate(String text) async {
    try {
      return SukoonOk(await _translator.translateText(text));
    } catch (_) {
      return const SukoonErr('تعذرت الترجمة، تأكد من الاتصال لتنزيل النموذج');
    }
  }

  Future<void> close() => _translator.close();
}

/// Skeleton that mirrors the real layout (anti-slop loading).
class SukoonSkeletonize extends StatelessWidget {
  const SukoonSkeletonize({
    super.key,
    required this.loading,
    required this.child,
  });
  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Skeletonizer(enabled: loading, child: child);
}

/// Enqueue a resumable background download with progress callback.
Future<bool> sukoonBackgroundDownload(
  String url,
  String filename, {
  void Function(double progress)? onProgress,
}) async {
  final task = DownloadTask(
    url: url,
    filename: filename,
    updates: Updates.statusAndProgress,
  );
  final result = await FileDownloader().download(
    task,
    onProgress: onProgress,
  );
  return result.status == TaskStatus.complete;
}

/// Fast PDF viewer with Sukoon chrome around it.
class SukoonPdfView extends StatelessWidget {
  const SukoonPdfView({super.key, required this.filePath, this.title});
  final String filePath;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
            child: Text(title!,
                style: const TextStyle(
                  fontFamily: 'SukoonArabic',
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                )),
          ),
        Expanded(child: PdfViewer.file(filePath)),
      ],
    );
  }
}

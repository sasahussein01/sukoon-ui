import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v35/sukoon_kits_v35.dart';

// Sukoon UI v35 kits — local AI / privacy / offline as
// interactive ledgers (kits thirteen to fifteen). Model sizes
// in whole megabytes with speed figures that carry their
// basis, prompt history measured from tokens over time;
// permissions and an exact-byte inventory with basis-point
// shares summing to 10000 and an export/delete state machine;
// a sync queue with exact counts/bytes, explicit conflict
// choices, a storage budget whose declared shares sum to
// 10000, and a whole-second backoff schedule. JSON
// round-trips, auditInput re-verified through
// SukoonSlopAudit.check, tap interactions light + dark.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact helpers (permille, bytes, megabytes)', () {
    test('permille floors and formats in Arabic', () {
      expect(sukoonKitsV35Version, '35.0.0');
      expect(sukoonPermilleV35(1872, 4680), 400);
      expect(sukoonPermilleV35(5782, 8192), 705);
      expect(sukoonPermilleV35(2, 3), 666);
      expect(sukoonPermilleV35(5, 0), 0);
      expect(sukoonFormatPermilleArV35(705), '٧٠٫٥٪');
      expect(sukoonFormatBasisPointsArV35(6581), '٦٥٫٨٪');
      expect(sukoonBasisPointSharesV35(<int>[1, 1, 1]), <int>[
        3334,
        3333,
        3333,
      ]);
      expect(sukoonCeilDivV35(4680, 4), 1170);
    });

    test('bytes and megabytes are exact and grouped', () {
      expect(sukoonFormatBytesArV35(5264896), '٥٬٢٦٤٬٨٩٦ بايت');
      expect(sukoonFormatBytesArV35(0), '٠ بايت');
      expect(sukoonFormatMbArV35(2140), '٢٬١٤٠ ميجابايت');
      expect(sukoonFormatIntArV35(-33973862), '−٣٣٬٩٧٣٬٨٦٢');
    });

    test('kit kinds name the three new domains', () {
      expect(SukoonKitKindV35.values, hasLength(3));
      expect(SukoonKitKindV35.localAi.labelAr, 'الذكاء المحلي');
      expect(SukoonKitKindV35.privacy.labelAr, 'الخصوصية');
      expect(SukoonKitKindV35.offline.labelAr, 'دون اتصال');
      expect(SukoonKitKindV35.localAi.kitId, 'local-ai');
      expect(SukoonKitKindV35.privacy.kitId, 'privacy');
      expect(SukoonKitKindV35.offline.kitId, 'offline');
    });
  });

  group('local AI state (sizes, download, honest speed, history)', () {
    test('sample: catalogue, downloaded, budget permille derived', () {
      final SukoonLocalAiStateV35 s = SukoonLocalAiStateV35.demo();
      expect(s.models, hasLength(5));
      expect(s.readyCount, 2);
      expect(s.downloadingCount, 1);
      expect(s.countInState(SukoonModelDownloadStateV35.paused), 1);
      expect(s.countInState(SukoonModelDownloadStateV35.notDownloaded), 1);
      // Catalogue 780+2140+4680+1024+1980 = 10604 MB.
      expect(s.catalogMb, 10604);
      // Downloaded 780+2140+1872+0+990 = 5782 MB.
      expect(s.downloadedMbTotal, 5782);
      expect(s.readyMb, 2920);
      // Owed: (4680-1872) + (1980-990) = 3798 MB.
      expect(s.remainingDownloadMb, 3798);
      // 5782 of 8192 budget = 705 permille, headroom 2410.
      expect(s.storageUsedPermille, 705);
      expect(s.budgetHeadroomMb, 2410);
      expect(s.overBudgetMb, 0);
      expect(s.withinBudget, isTrue);
      expect(s.activeModel!.id, 'daftar-medium');
      expect(s.hasActiveModel, isTrue);
      expect(s.smallestReady!.id, 'hayy-small');
      // Download permille per model, exact.
      expect(s.downloadPermilleOf('arabic-large'), 400);
      expect(s.downloadPermilleOf('code-local'), 500);
      expect(s.downloadPermilleOf('hayy-small'), 1000);
      expect(s.downloadPermilleOf('tarjama-light'), 0);
      expect(s.remainingMbOf('arabic-large'), 2808);
      // Exact byte identity of a declared size.
      expect(s.modelById('daftar-medium')!.sizeBytes, 2140 * 1024 * 1024);
      expect(s.modelById('daftar-medium')!.parameterLabelAr, contains('٣٫٢'));
    });

    test('speed figures carry their basis, unknown has no number', () {
      final SukoonLocalAiStateV35 s = sukoonLocalAiSampleV35();
      expect(s.countBySpeedBasis(SukoonModelSpeedBasisV35.measured), 2);
      expect(s.countBySpeedBasis(SukoonModelSpeedBasisV35.estimated), 2);
      expect(s.countBySpeedBasis(SukoonModelSpeedBasisV35.unknown), 1);
      final SukoonLocalModelV35 unknown = s.modelById('tarjama-light')!;
      expect(unknown.declaredTokensPerSecond, isNull);
      expect(unknown.speedLabelAr, contains('مش معروفة'));
      expect(unknown.speedLabelAr, contains('مفيش رقم'));
      expect(
        s.modelById('hayy-small')!.speedLabelAr,
        contains('مقاسة على الجهاز'),
      );
      expect(
        s.modelById('arabic-large')!.speedLabelAr,
        contains('تقدير من المضيف'),
      );
      // A basis/number mismatch is refused at construction.
      expect(
        () => SukoonLocalAiStateV35(
          models: const <SukoonLocalModelV35>[
            SukoonLocalModelV35(
              id: 'x',
              nameAr: 'نموذج',
              familyAr: 'عيلة',
              parameterBillionsTenths: 10,
              sizeMb: 100,
              contextTokens: 1024,
              quantizationLabelAr: 'تكميم ٤-بت',
              speedBasis: SukoonModelSpeedBasisV35.unknown,
              declaredTokensPerSecond: 99,
              licenseLabelAr: 'معلن',
              languagesAr: 'عربي',
            ),
          ],
          storageBudgetMb: 1024,
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonLocalAiStateV35(
          models: const <SukoonLocalModelV35>[
            SukoonLocalModelV35(
              id: 'x',
              nameAr: 'نموذج',
              familyAr: 'عيلة',
              parameterBillionsTenths: 10,
              sizeMb: 100,
              contextTokens: 1024,
              quantizationLabelAr: 'تكميم ٤-بت',
              speedBasis: SukoonModelSpeedBasisV35.measured,
              licenseLabelAr: 'معلن',
              languagesAr: 'عربي',
            ),
          ],
          storageBudgetMb: 1024,
        ),
        throwsArgumentError,
      );
    });

    test('prompt history: measured speed from tokens over time', () {
      final SukoonLocalAiStateV35 s = sukoonLocalAiSampleV35();
      expect(s.promptCount, 4);
      expect(s.totalPromptTokens, 155);
      expect(s.totalResponseTokens, 541);
      expect(s.totalElapsedMs, 33500);
      // Weighted overall: 541000 ~/ 33500 = 16.
      expect(s.overallMeasuredTokensPerSecond, 16);
      expect(s.promptHistory[0].measuredTokensPerSecond, 15);
      expect(s.promptHistory[1].measuredTokensPerSecond, 24);
      expect(s.promptHistory[2].measuredTokensPerSecond, 14);
      expect(s.promptHistory[3].measuredTokensPerSecond, 22);
      expect(s.promptHistory[0].totalTokens, 222);
      expect(s.promptCountFor('daftar-medium'), 2);
      expect(s.promptCountFor('code-local'), 0);
    });

    test('no-host adapter claims neither download nor inference', () async {
      const SukoonLocalAiNoHostAdapterV35 adapter =
          SukoonLocalAiNoHostAdapterV35();
      expect(adapter.hostProvidesDownload, isFalse);
      expect(adapter.hostProvidesInference, isFalse);
      expect(adapter.hostNoteAr, contains('مفيش مضيف مربوط'));
      expect(await adapter.requestDownload('hayy-small'), isFalse);
      expect(await adapter.requestRemove('hayy-small'), isFalse);
      final SukoonLocalAiControllerV35 c = SukoonLocalAiControllerV35();
      addTearDown(c.dispose);
      expect(c.adapter, isA<SukoonLocalAiNoHostAdapterV35>());
    });

    test('controller: download life moves whole megabytes', () {
      final SukoonLocalAiControllerV35 c = SukoonLocalAiControllerV35();
      addTearDown(c.dispose);
      // Queue then start the not-downloaded translation model.
      expect(c.queueDownload('tarjama-light'), SukoonDownloadResultV35.queued);
      expect(
        c.queueDownload('tarjama-light'),
        SukoonDownloadResultV35.refusedState,
      );
      expect(c.startDownload('tarjama-light'), SukoonDownloadResultV35.started);
      expect(
        c.advanceDownload('tarjama-light', 0),
        SukoonDownloadResultV35.refusedStep,
      );
      expect(
        c.advanceDownload('tarjama-light', 512),
        SukoonDownloadResultV35.advanced,
      );
      expect(c.state.downloadPermilleOf('tarjama-light'), 500);
      expect(c.pauseDownload('tarjama-light'), SukoonDownloadResultV35.paused);
      // Paused cannot advance; resume keeps the partial bytes.
      expect(
        c.advanceDownload('tarjama-light', 512),
        SukoonDownloadResultV35.refusedState,
      );
      expect(c.startDownload('tarjama-light'), SukoonDownloadResultV35.resumed);
      // Overshooting the declared size clamps to ready.
      expect(
        c.advanceDownload('tarjama-light', 99999),
        SukoonDownloadResultV35.completed,
      );
      expect(c.state.isReady('tarjama-light'), isTrue);
      expect(c.state.downloadedMbOf('tarjama-light'), 1024);
      expect(c.state.readyCount, 3);
      // Unknown models are refused by name everywhere.
      expect(
        c.queueDownload('nope'),
        SukoonDownloadResultV35.refusedUnknownModel,
      );
      expect(
        c.advanceDownload('nope', 1),
        SukoonDownloadResultV35.refusedUnknownModel,
      );
      expect(
        c.removeDownload('nope'),
        SukoonDownloadResultV35.refusedUnknownModel,
      );
    });

    test('controller: fail keeps partial, remove clears active', () {
      final SukoonLocalAiControllerV35 c = SukoonLocalAiControllerV35();
      addTearDown(c.dispose);
      expect(c.failDownload('arabic-large'), SukoonDownloadResultV35.failed);
      expect(c.state.downloadedMbOf('arabic-large'), 1872);
      expect(c.state.remainingDownloadMb, 3798);
      // Retry from failed resumes from the partial megabytes.
      expect(c.startDownload('arabic-large'), SukoonDownloadResultV35.resumed);
      // Active model removal clears the selection with it.
      expect(c.state.activeModelId, 'daftar-medium');
      expect(
        c.removeDownload('daftar-medium'),
        SukoonDownloadResultV35.removed,
      );
      expect(c.state.activeModelId, isNull);
      expect(c.state.downloadedMbOf('daftar-medium'), 0);
      expect(
        c.removeDownload('daftar-medium'),
        SukoonDownloadResultV35.refusedState,
      );
      // Only a ready model can become active.
      expect(c.setActiveModel('arabic-large'), isFalse);
      expect(c.setActiveModel('hayy-small'), isTrue);
      expect(c.clearActiveModel(), isTrue);
      expect(c.clearActiveModel(), isFalse);
    });

    test('controller: prompt recording refusals are named', () {
      final SukoonLocalAiControllerV35 c = SukoonLocalAiControllerV35();
      addTearDown(c.dispose);
      SukoonPromptRecordV35 rec(String id, String model) =>
          SukoonPromptRecordV35(
            id: id,
            modelId: model,
            promptAr: 'سؤال',
            promptTokens: 10,
            responseTokens: 40,
            elapsedMs: 2000,
            minutesAgo: 0,
          );
      expect(
        c.recordPrompt(rec('p9', 'hayy-small')),
        SukoonPromptRecordResultV35.recorded,
      );
      expect(c.state.promptCount, 5);
      expect(c.state.overallMeasuredTokensPerSecond, 16);
      expect(
        c.recordPrompt(rec('p9', 'hayy-small')),
        SukoonPromptRecordResultV35.duplicateId,
      );
      expect(
        c.recordPrompt(rec('p10', 'nope')),
        SukoonPromptRecordResultV35.unknownModel,
      );
      // A run against a partial download is refused, not logged.
      expect(
        c.recordPrompt(rec('p10', 'arabic-large')),
        SukoonPromptRecordResultV35.modelNotReady,
      );
      expect(
        c.recordPrompt(
          const SukoonPromptRecordV35(
            id: 'p10',
            modelId: 'hayy-small',
            promptAr: 'سؤال',
            promptTokens: 0,
            responseTokens: 40,
            elapsedMs: 2000,
            minutesAgo: 0,
          ),
        ),
        SukoonPromptRecordResultV35.invalidCounts,
      );
      expect(c.removePrompt('p9'), isTrue);
      expect(c.removePrompt('p9'), isFalse);
      expect(c.clearPromptHistory(), 4);
      expect(c.state.promptCount, 0);
      expect(c.state.overallMeasuredTokensPerSecond, 0);
      expect(c.clearPromptHistory(), 0);
    });

    test('invalid ledgers are refused at construction', () {
      final SukoonLocalAiStateV35 s = sukoonLocalAiSampleV35();
      // Ready but partial.
      expect(
        () => SukoonLocalAiStateV35(
          models: s.models,
          downloadStateById: const <String, SukoonModelDownloadStateV35>{
            'hayy-small': SukoonModelDownloadStateV35.ready,
          },
          downloadedMbById: const <String, int>{'hayy-small': 10},
          storageBudgetMb: 8192,
        ),
        throwsArgumentError,
      );
      // Active model not ready.
      expect(
        () => SukoonLocalAiStateV35(
          models: s.models,
          activeModelId: 'arabic-large',
          storageBudgetMb: 8192,
        ),
        throwsArgumentError,
      );
      // Downloaded past the declared size.
      expect(
        () => SukoonLocalAiStateV35(
          models: s.models,
          downloadedMbById: const <String, int>{'hayy-small': 781},
          storageBudgetMb: 8192,
        ),
        throwsArgumentError,
      );
      // Prompt for an unknown model.
      expect(
        () => SukoonLocalAiStateV35(
          models: s.models,
          promptHistory: const <SukoonPromptRecordV35>[
            SukoonPromptRecordV35(
              id: 'px',
              modelId: 'nope',
              promptAr: 'سؤال',
              promptTokens: 1,
              responseTokens: 1,
              elapsedMs: 100,
              minutesAgo: 0,
            ),
          ],
          storageBudgetMb: 8192,
        ),
        throwsArgumentError,
      );
    });
  });

  group('privacy state (permissions, inventory, tracking, requests)', () {
    test('sample: permission counts, sensitive counted separately', () {
      final SukoonPrivacyStateV35 s = SukoonPrivacyStateV35.demo();
      expect(s.permissions, hasLength(6));
      expect(s.grantedCount, 2);
      expect(s.limitedCount, 2);
      expect(s.deniedCount, 1);
      expect(s.notAskedCount, 1);
      expect(s.sensitiveCount, 5);
      // Only the camera is sensitive and fully granted.
      expect(s.grantedSensitiveCount, 1);
      expect(s.limitedSensitiveCount, 2);
      expect(
        s.permissionById('microphone')!.status,
        SukoonPermissionStatusV35.denied,
      );
      expect(s.permissionById('contacts')!.lastUsedMinutesAgo, isNull);
    });

    test('sample: inventory bytes exact, shares sum to 10000', () {
      final SukoonPrivacyStateV35 s = sukoonPrivacySampleV35();
      expect(s.totalBytes, 407910144);
      expect(s.totalRecords, 3914);
      expect(s.bytesInCategory(SukoonDataCategoryV35.media), 268435456);
      expect(s.recordsInCategory(SukoonDataCategoryV35.usage), 2048);
      expect(s.categoryShareBasisPoints, <int>[1, 118, 6581, 2, 6, 3290, 2]);
      expect(
        s.categoryShareBasisPoints.fold(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.shareBasisPointsOf(SukoonDataCategoryV35.media), 6581);
      expect(s.largestCategory, SukoonDataCategoryV35.media);
      // Declared sharing and unencrypted bytes, exact.
      expect(s.sharedBytes, 425984);
      expect(s.sharedPermille, 1);
      expect(s.unencryptedBytes, 268500992);
      expect(s.unencryptedPermille, 658);
    });

    test('sample: tracking toggles derived counts', () {
      final SukoonPrivacyStateV35 s = sukoonPrivacySampleV35();
      expect(s.tracking, hasLength(4));
      expect(s.trackingEnabledCount, 2);
      expect(s.trackingDisabledCount, 2);
      expect(s.trackingOffPermille, 500);
      expect(s.trackingEnabled(SukoonTrackingKindV35.analytics), isFalse);
      expect(s.trackingEnabled(SukoonTrackingKindV35.crashReports), isTrue);
    });

    test('sample: requests open/draft/completed and export bytes', () {
      final SukoonPrivacyStateV35 s = sukoonPrivacySampleV35();
      expect(s.requests, hasLength(4));
      expect(s.openRequestCount, 2);
      expect(s.countRequests(SukoonPrivacyRequestStatusV35.draft), 1);
      expect(s.countRequests(SukoonPrivacyRequestStatusV35.completed), 1);
      expect(s.countRequestsOfKind(SukoonPrivacyRequestKindV35.export), 2);
      expect(s.countRequestsOfKind(SukoonPrivacyRequestKindV35.delete), 2);
      expect(s.oldestOpenRequest!.id, 'req-delete-location');
      // 273000000 + 5100000 reported export bytes.
      expect(s.reportedExportBytes, 278100000);
      // Ready export: 30-day retention, requested 1 day ago.
      expect(s.exportDaysLeft(s.requestById('req-export-ready')!), 29);
      expect(s.exportDaysLeft(s.requestById('req-delete-location')!), isNull);
      expect(
        s.requestById('req-delete-location')!.scopeLabelAr,
        'الموقع، بيانات الأعطال',
      );
    });

    test('state machine: legal roads and refused jumps', () {
      final SukoonPrivacyStateV35 s = sukoonPrivacySampleV35();
      final SukoonPrivacyRequestV35 draft = s.requestById(
        'req-delete-backups',
      )!;
      expect(
        draft.canTransitionTo(SukoonPrivacyRequestStatusV35.submitted),
        isTrue,
      );
      expect(
        draft.canTransitionTo(SukoonPrivacyRequestStatusV35.completed),
        isFalse,
      );
      final SukoonPrivacyRequestV35 deleting = s.requestById(
        'req-delete-location',
      )!;
      // A delete completes from inProgress; it has no ready step.
      expect(
        deleting.canTransitionTo(SukoonPrivacyRequestStatusV35.completed),
        isTrue,
      );
      expect(
        deleting.canTransitionTo(SukoonPrivacyRequestStatusV35.ready),
        isFalse,
      );
      final SukoonPrivacyRequestV35 ready = s.requestById('req-export-ready')!;
      expect(
        ready.canTransitionTo(SukoonPrivacyRequestStatusV35.completed),
        isTrue,
      );
      expect(
        ready.canTransitionTo(SukoonPrivacyRequestStatusV35.inProgress),
        isFalse,
      );
      final SukoonPrivacyRequestV35 done = s.requestById('req-export-done')!;
      expect(done.isTerminal, isTrue);
      expect(done.legalNextStates, isEmpty);
      expect(
        done.canTransitionTo(SukoonPrivacyRequestStatusV35.submitted),
        isFalse,
      );
    });

    test('controller: moves, refusals, create, toggles, permissions', () {
      final SukoonPrivacyControllerV35 c = SukoonPrivacyControllerV35();
      addTearDown(c.dispose);
      // Draft delete walks the whole road.
      expect(
        c.submitRequest('req-delete-backups'),
        SukoonPrivacyRequestResultV35.moved,
      );
      expect(
        c.moveRequest(
          'req-delete-backups',
          SukoonPrivacyRequestStatusV35.completed,
        ),
        SukoonPrivacyRequestResultV35.illegalTransition,
      );
      expect(
        c.moveRequest(
          'req-delete-backups',
          SukoonPrivacyRequestStatusV35.inProgress,
        ),
        SukoonPrivacyRequestResultV35.moved,
      );
      expect(
        c.moveRequest(
          'req-delete-backups',
          SukoonPrivacyRequestStatusV35.completed,
        ),
        SukoonPrivacyRequestResultV35.moved,
      );
      expect(
        c.cancelRequest('req-delete-backups'),
        SukoonPrivacyRequestResultV35.terminalRequest,
      );
      expect(
        c.submitRequest('nope'),
        SukoonPrivacyRequestResultV35.unknownRequest,
      );
      // Export ready -> completed keeps its reported bytes.
      expect(
        c.moveRequest(
          'req-export-ready',
          SukoonPrivacyRequestStatusV35.completed,
        ),
        SukoonPrivacyRequestResultV35.moved,
      );
      expect(c.state.requestById('req-export-ready')!.exportBytes, 5100000);
      // Create: duplicate and empty scope refused by name.
      expect(
        c.createRequest(
          id: 'req-new',
          kind: SukoonPrivacyRequestKindV35.export,
          categories: const <SukoonDataCategoryV35>[
            SukoonDataCategoryV35.profile,
          ],
        ),
        SukoonPrivacyRequestResultV35.created,
      );
      expect(
        c.createRequest(
          id: 'req-new',
          kind: SukoonPrivacyRequestKindV35.export,
          categories: const <SukoonDataCategoryV35>[
            SukoonDataCategoryV35.profile,
          ],
        ),
        SukoonPrivacyRequestResultV35.duplicateId,
      );
      expect(
        c.createRequest(
          id: 'req-empty',
          kind: SukoonPrivacyRequestKindV35.delete,
          categories: const <SukoonDataCategoryV35>[],
        ),
        SukoonPrivacyRequestResultV35.emptyScope,
      );
      // Tracking and permissions move derived counts.
      expect(c.toggleTracking(SukoonTrackingKindV35.analytics), isTrue);
      expect(c.state.trackingEnabledCount, 3);
      expect(c.state.trackingOffPermille, 250);
      expect(c.setTracking(SukoonTrackingKindV35.analytics, true), isFalse);
      expect(
        c.setPermissionStatus('microphone', SukoonPermissionStatusV35.granted),
        isTrue,
      );
      expect(c.state.grantedSensitiveCount, 2);
      expect(
        c.setPermissionStatus('nope', SukoonPermissionStatusV35.granted),
        isFalse,
      );
      // Host-reported inventory bytes update the totals exactly.
      expect(c.updateInventoryBytes('inv-diagnostics', 0), isTrue);
      expect(c.state.totalBytes, 407910144 - 65536);
      expect(c.updateInventoryBytes('nope', 1), isFalse);
      expect(c.updateInventoryBytes('inv-media', -1), isFalse);
    });

    test('invalid ledgers are refused at construction', () {
      final SukoonPrivacyStateV35 s = sukoonPrivacySampleV35();
      // A delete carrying export bytes.
      expect(
        () => SukoonPrivacyStateV35(
          permissions: s.permissions,
          inventory: s.inventory,
          tracking: s.tracking,
          requests: const <SukoonPrivacyRequestV35>[
            SukoonPrivacyRequestV35(
              id: 'r1',
              kind: SukoonPrivacyRequestKindV35.delete,
              status: SukoonPrivacyRequestStatusV35.completed,
              categories: <SukoonDataCategoryV35>[SukoonDataCategoryV35.media],
              requestedDaysAgo: 1,
              exportBytes: 10,
            ),
          ],
        ),
        throwsArgumentError,
      );
      // Export bytes before the export is ready.
      expect(
        () => SukoonPrivacyStateV35(
          permissions: s.permissions,
          inventory: s.inventory,
          tracking: s.tracking,
          requests: const <SukoonPrivacyRequestV35>[
            SukoonPrivacyRequestV35(
              id: 'r1',
              kind: SukoonPrivacyRequestKindV35.export,
              status: SukoonPrivacyRequestStatusV35.inProgress,
              categories: <SukoonDataCategoryV35>[SukoonDataCategoryV35.media],
              requestedDaysAgo: 1,
              exportBytes: 10,
            ),
          ],
        ),
        throwsArgumentError,
      );
      // Empty request scope.
      expect(
        () => SukoonPrivacyStateV35(
          permissions: s.permissions,
          inventory: s.inventory,
          tracking: s.tracking,
          requests: const <SukoonPrivacyRequestV35>[
            SukoonPrivacyRequestV35(
              id: 'r1',
              kind: SukoonPrivacyRequestKindV35.export,
              status: SukoonPrivacyRequestStatusV35.draft,
              categories: <SukoonDataCategoryV35>[],
              requestedDaysAgo: 0,
            ),
          ],
        ),
        throwsArgumentError,
      );
      // Negative inventory bytes.
      expect(
        () => SukoonPrivacyStateV35(
          permissions: s.permissions,
          inventory: const <SukoonDataInventoryItemV35>[
            SukoonDataInventoryItemV35(
              id: 'i1',
              category: SukoonDataCategoryV35.media,
              labelAr: 'صور',
              bytes: -1,
              recordCount: 0,
              oldestDaysAgo: 0,
              sharedWithThirdParty: false,
              encryptedAtRest: true,
            ),
          ],
          tracking: s.tracking,
        ),
        throwsArgumentError,
      );
    });
  });

  group('offline state (queue, conflicts, budget, backoff)', () {
    test('sample: exact counts and bytes per status', () {
      final SukoonOfflineStateV35 s = SukoonOfflineStateV35.demo();
      expect(s.items, hasLength(10));
      expect(s.pendingCount, 8);
      expect(s.pendingBytes, 5264896);
      expect(s.queuedCount, 3);
      expect(s.queuedBytes, 5246464);
      expect(s.countInStatus(SukoonSyncItemStatusV35.sending), 1);
      expect(s.failedCount, 2);
      expect(s.failedBytes, 3584);
      expect(s.countInStatus(SukoonSyncItemStatusV35.conflict), 2);
      expect(s.doneCount, 2);
      expect(s.doneBytes, 1049600);
      expect(s.donePermille, 200);
      expect(s.nextQueued!.id, 's1');
      expect(s.oldestPendingMinutesAgo, 180);
      expect(s.retryableCount, 1);
      expect(s.exhaustedCount, 1);
      // Pending + done bytes account for the whole ledger.
      expect(s.pendingBytes + s.doneBytes, 6314496);
    });

    test('sample: conflicts decided and undecided counted', () {
      final SukoonOfflineStateV35 s = sukoonOfflineSampleV35();
      expect(s.conflicts, hasLength(2));
      expect(s.undecidedConflictCount, 1);
      expect(s.decidedConflictCount, 1);
      expect(s.countChoice(SukoonConflictChoiceV35.keepRemote), 1);
      expect(s.countChoice(SukoonConflictChoiceV35.mergeBoth), 0);
      final SukoonSyncConflictV35 c1 = s.conflictById('c1')!;
      expect(c1.isUndecided, isTrue);
      expect(c1.mergeSupported, isTrue);
      expect(c1.byteDelta, 2048);
      final SukoonSyncConflictV35 c2 = s.conflictById('c2')!;
      expect(c2.isDecided, isTrue);
      expect(c2.mergeSupported, isFalse);
      expect(c2.byteDelta, 0);
    });

    test('sample: budget shares sum to 10000, excess named', () {
      final SukoonOfflineStateV35 s = sukoonOfflineSampleV35();
      expect(s.declaredShareBasisPoints, <int>[4000, 3500, 1500, 1000]);
      expect(
        s.declaredShareBasisPoints.fold(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.actualShareBasisPoints, <int>[2593, 5555, 1111, 741]);
      expect(s.actualShareBasisPoints.fold(0, (int a, int b) => a + b), 10000);
      expect(s.storageUsedBytes, 283115520);
      expect(s.storageUsedPermille, 1054);
      expect(s.overBudgetBytes, 14680064);
      expect(s.budgetHeadroomBytes, 0);
      // Floored allotments leave exactly 2 bytes unallotted.
      expect(s.budgetBytesFor(s.buckets[0]), 107374182);
      expect(s.budgetBytesFor(s.buckets[1]), 93952409);
      expect(s.unallottedBudgetBytes, 2);
      expect(s.varianceBytesFor(s.buckets[0]), -33973862);
      expect(s.varianceBytesFor(s.buckets[1]), 63333991);
      expect(s.actualShareBasisPointsOf('media'), 5555);
      expect(s.actualShareBasisPointsOf('nope'), 0);
    });

    test('backoff schedule doubles in whole seconds to the cap', () {
      final SukoonOfflineStateV35 s = sukoonOfflineSampleV35();
      expect(s.backoffScheduleSeconds, <int>[30, 60, 120, 240, 480]);
      expect(s.totalBackoffSeconds, 930);
      expect(s.backoffDelaySecondsForAttempt(1), 30);
      expect(s.backoffDelaySecondsForAttempt(5), 480);
      // Past the schedule the cap holds: 900, never 960.
      expect(s.backoffDelaySecondsForAttempt(6), 900);
      expect(s.backoffDelaySecondsForAttempt(20), 900);
      expect(() => s.backoffDelaySecondsForAttempt(0), throwsArgumentError);
      // s5 failed twice: next wait is attempt three, 120s.
      expect(s.nextRetryDelaySeconds(s.itemById('s5')!), 120);
      // s6 is exhausted; a queued item has no retry wait.
      expect(s.nextRetryDelaySeconds(s.itemById('s6')!), isNull);
      expect(s.nextRetryDelaySeconds(s.itemById('s1')!), isNull);
    });

    test('controller: queue life, attempts counted once', () {
      final SukoonOfflineControllerV35 c = SukoonOfflineControllerV35();
      addTearDown(c.dispose);
      expect(c.markSending('s1'), SukoonSyncResultV35.sending);
      expect(c.state.itemById('s1')!.attempts, 1);
      expect(c.markSending('s1'), SukoonSyncResultV35.refusedState);
      expect(c.markFailed('s1'), SukoonSyncResultV35.failedRecorded);
      // Failure does not recount the attempt.
      expect(c.state.itemById('s1')!.attempts, 1);
      expect(c.requeue('s1'), SukoonSyncResultV35.requeued);
      expect(c.markSending('s1'), SukoonSyncResultV35.sending);
      expect(c.state.itemById('s1')!.attempts, 2);
      expect(c.markDone('s1'), SukoonSyncResultV35.done);
      expect(c.state.doneCount, 3);
      expect(c.state.pendingBytes, 5264896 - 2048);
      expect(c.markDone('s1'), SukoonSyncResultV35.refusedState);
      expect(c.markSending('nope'), SukoonSyncResultV35.refusedUnknownItem);
      // Exhausted failure refuses requeue by name.
      expect(c.requeue('s6'), SukoonSyncResultV35.refusedExhausted);
      expect(c.state.itemById('s6')!.status, SukoonSyncItemStatusV35.failed);
      // Requeue-all moves only the retryable one (s5).
      expect(c.requeueAllRetryable(), 1);
      expect(c.state.itemById('s5')!.status, SukoonSyncItemStatusV35.queued);
      expect(c.requeueAllRetryable(), 0);
      // Enqueue: duplicate refused, fresh item joins the queue.
      const SukoonSyncItemV35 fresh = SukoonSyncItemV35(
        id: 's11',
        labelAr: 'ملحوظة جديدة',
        kind: SukoonSyncItemKindV35.create,
        status: SukoonSyncItemStatusV35.queued,
        bytes: 512,
        attempts: 0,
        queuedMinutesAgo: 0,
        entityLabelAr: 'ملحوظة',
      );
      expect(c.enqueue(fresh), SukoonSyncResultV35.enqueued);
      expect(c.enqueue(fresh), SukoonSyncResultV35.refusedDuplicate);
      expect(c.clearDone(), 3);
      expect(c.state.doneCount, 0);
      expect(c.clearDone(), 0);
    });

    test('controller: conflict choices, merge honesty, apply', () {
      final SukoonOfflineControllerV35 c = SukoonOfflineControllerV35();
      addTearDown(c.dispose);
      // Merge where unsupported is refused by name.
      expect(
        c.resolveConflict('c2', SukoonConflictChoiceV35.mergeBoth),
        SukoonSyncResultV35.refusedMergeUnsupported,
      );
      expect(
        c.resolveConflict('nope', SukoonConflictChoiceV35.keepLocal),
        SukoonSyncResultV35.refusedUnknownConflict,
      );
      // Decide-later is recorded but still counts undecided.
      expect(
        c.resolveConflict('c1', SukoonConflictChoiceV35.decideLater),
        SukoonSyncResultV35.conflictResolved,
      );
      expect(c.state.undecidedConflictCount, 1);
      // An undecided conflict item cannot be confirmed done.
      expect(c.markDone('s7'), SukoonSyncResultV35.refusedState);
      // Merge is supported for c1; deciding it lets the host
      // confirm the item done and the conflict leaves with it.
      expect(
        c.resolveConflict('c1', SukoonConflictChoiceV35.mergeBoth),
        SukoonSyncResultV35.conflictResolved,
      );
      expect(c.state.undecidedConflictCount, 0);
      expect(c.markDone('s7'), SukoonSyncResultV35.done);
      expect(c.state.conflictById('c1'), isNull);
      expect(c.state.conflicts, hasLength(1));
    });

    test('invalid ledgers are refused at construction', () {
      final SukoonOfflineStateV35 s = sukoonOfflineSampleV35();
      // Declared budget shares that do not sum to 10000.
      expect(
        () => SukoonOfflineStateV35(
          items: s.items,
          buckets: const <SukoonStorageBucketV35>[
            SukoonStorageBucketV35(
              id: 'a',
              labelAr: 'أ',
              bytes: 10,
              budgetBasisPoints: 5000,
            ),
            SukoonStorageBucketV35(
              id: 'b',
              labelAr: 'ب',
              bytes: 10,
              budgetBasisPoints: 4999,
            ),
          ],
          totalBudgetBytes: 1000,
        ),
        throwsArgumentError,
      );
      // Conflict pointing at a non-conflict item.
      expect(
        () => SukoonOfflineStateV35(
          items: s.items,
          conflicts: const <SukoonSyncConflictV35>[
            SukoonSyncConflictV35(
              id: 'cx',
              itemId: 's1',
              labelAr: 'تعارض',
              localBytes: 1,
              remoteBytes: 1,
              localMinutesAgo: 1,
              remoteMinutesAgo: 1,
              mergeSupported: false,
            ),
          ],
          buckets: s.buckets,
          totalBudgetBytes: s.totalBudgetBytes,
        ),
        throwsArgumentError,
      );
      // Merge chosen where merging is unsupported.
      expect(
        () => SukoonOfflineStateV35(
          items: s.items,
          conflicts: const <SukoonSyncConflictV35>[
            SukoonSyncConflictV35(
              id: 'cx',
              itemId: 's10',
              labelAr: 'تعارض',
              localBytes: 1,
              remoteBytes: 1,
              localMinutesAgo: 1,
              remoteMinutesAgo: 1,
              mergeSupported: false,
              choice: SukoonConflictChoiceV35.mergeBoth,
            ),
          ],
          buckets: s.buckets,
          totalBudgetBytes: s.totalBudgetBytes,
        ),
        throwsArgumentError,
      );
      // Backoff cap below base.
      expect(
        () => SukoonOfflineStateV35(
          items: s.items,
          buckets: s.buckets,
          totalBudgetBytes: s.totalBudgetBytes,
          backoffBaseSeconds: 60,
          backoffCapSeconds: 30,
        ),
        throwsArgumentError,
      );
    });
  });

  group('JSON round-trips and audit', () {
    test('all three states survive JSON exactly', () {
      final SukoonLocalAiControllerV35 ac = SukoonLocalAiControllerV35();
      addTearDown(ac.dispose);
      ac.queueDownload('tarjama-light');
      ac.startDownload('tarjama-light');
      ac.advanceDownload('tarjama-light', 256);
      final SukoonLocalAiStateV35 ai2 = SukoonLocalAiStateV35.fromJson(
        jsonDecode(jsonEncode(ac.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(ai2.toJson()), jsonEncode(ac.state.toJson()));
      expect(ai2.downloadPermilleOf('tarjama-light'), 250);
      expect(ai2.modelById('tarjama-light')!.declaredTokensPerSecond, isNull);

      final SukoonPrivacyControllerV35 pc = SukoonPrivacyControllerV35();
      addTearDown(pc.dispose);
      pc.toggleTracking(SukoonTrackingKindV35.adsPersonalization);
      pc.submitRequest('req-delete-backups');
      final SukoonPrivacyStateV35 privacy2 = SukoonPrivacyStateV35.fromJson(
        jsonDecode(jsonEncode(pc.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(privacy2.toJson()), jsonEncode(pc.state.toJson()));
      expect(privacy2.totalBytes, 407910144);
      expect(
        privacy2.requestById('req-delete-backups')!.status,
        SukoonPrivacyRequestStatusV35.submitted,
      );

      final SukoonOfflineControllerV35 oc = SukoonOfflineControllerV35();
      addTearDown(oc.dispose);
      oc.resolveConflict('c1', SukoonConflictChoiceV35.keepLocal);
      oc.requeue('s5');
      final SukoonOfflineStateV35 offline2 = SukoonOfflineStateV35.fromJson(
        jsonDecode(jsonEncode(oc.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(offline2.toJson()), jsonEncode(oc.state.toJson()));
      expect(offline2.pendingBytes, 5264896);
      expect(offline2.backoffScheduleSeconds, <int>[30, 60, 120, 240, 480]);
    });

    test('auditInput passes SukoonSlopAudit for all three kits', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonLocalAiSampleV35().auditInput,
        sukoonPrivacySampleV35().auditInput,
        sukoonOfflineSampleV35().auditInput,
      ];
      for (final SukoonSlopAuditInput input in inputs) {
        final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
        expect(result.passed, isTrue, reason: result.summaryAr);
        expect(result.totalPoints, lessThanOrEqualTo(5));
      }
      // Copy lines state facts with numbers, no vague phrases.
      for (final SukoonSlopAuditInput input in inputs) {
        for (final String line in input.copyLines) {
          expect(SukoonSlopAudit.containsEmoji(line), isFalse, reason: line);
        }
      }
    });
  });

  group('interactive widgets (tap updates state, light + dark)', () {
    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      for (int i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -520));
        await tester.pumpAndSettle();
      }
      expect(finder, findsWidgets);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
    }

    testWidgets('local AI: queue, start, advance, activate', (
      WidgetTester tester,
    ) async {
      final SukoonLocalAiControllerV35 c = SukoonLocalAiControllerV35();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonLocalAiKitV35(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('نماذج جاهزة على الجهاز'), findsWidgets);
      expect(find.textContaining('مفيش مضيف مربوط'), findsNothing);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v35-ai-queue-tarjama-light')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v35-ai-queue-tarjama-light')),
      );
      await tester.pumpAndSettle();
      expect(
        c.state.downloadStateOf('tarjama-light'),
        SukoonModelDownloadStateV35.queued,
      );
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v35-ai-start-tarjama-light')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v35-ai-start-tarjama-light')),
      );
      await tester.pumpAndSettle();
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v35-ai-advance-tarjama-light')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v35-ai-advance-tarjama-light')),
      );
      await tester.pumpAndSettle();
      // A quarter of 1024 MB recorded: 256 MB, 250 permille.
      expect(c.state.downloadedMbOf('tarjama-light'), 256);
      expect(c.state.downloadPermilleOf('tarjama-light'), 250);
      expect(events, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('privacy dark: toggle tracking, advance request', (
      WidgetTester tester,
    ) async {
      final SukoonPrivacyControllerV35 c = SukoonPrivacyControllerV35();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonPrivacyKitV35(controller: c, dark: true)),
      );
      expect(find.textContaining('حساسة مسموحة بالكامل'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v35-tracking-toggle-analytics')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v35-tracking-toggle-analytics')),
      );
      await tester.pumpAndSettle();
      expect(c.state.trackingEnabledCount, 3);
      await scrollTo(
        tester,
        find.byKey(
          const ValueKey<String>('v35-request-req-delete-backups-submitted'),
        ),
      );
      await tester.tap(
        find.byKey(
          const ValueKey<String>('v35-request-req-delete-backups-submitted'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        c.state.requestById('req-delete-backups')!.status,
        SukoonPrivacyRequestStatusV35.submitted,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('offline: send, confirm, resolve conflict', (
      WidgetTester tester,
    ) async {
      final SukoonOfflineControllerV35 c = SukoonOfflineControllerV35();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonOfflineKitV35(controller: c)));
      expect(find.textContaining('عناصر لسه ما وصلتش'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v35-sync-send-s1')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v35-sync-send-s1')));
      await tester.pumpAndSettle();
      expect(c.state.itemById('s1')!.status, SukoonSyncItemStatusV35.sending);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v35-sync-done-s1')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v35-sync-done-s1')));
      await tester.pumpAndSettle();
      expect(c.state.itemById('s1')!.status, SukoonSyncItemStatusV35.done);
      expect(c.state.pendingBytes, 5264896 - 2048);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v35-conflict-c1-mergeBoth')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v35-conflict-c1-mergeBoth')),
      );
      await tester.pumpAndSettle();
      expect(c.state.undecidedConflictCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all three kits render dark without overflow', (
      WidgetTester tester,
    ) async {
      for (final Widget kit in <Widget>[
        const SukoonLocalAiKitV35(dark: true),
        const SukoonPrivacyKitV35(dark: true),
        const SukoonOfflineKitV35(dark: true),
      ]) {
        await tester.pumpWidget(_host(kit));
        await tester.pumpAndSettle();
        expect(find.byType(ListView), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}

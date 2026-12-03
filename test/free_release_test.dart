import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:track/config/app_environment.dart';
import 'package:track/data/commitment_repository.dart';
import 'package:track/data/db/database.dart';
import 'package:track/data/default_trackers.dart';
import 'package:track/data/entry_repository.dart';
import 'package:track/data/focus_repository.dart';
import 'package:track/main.dart' show TrackTheme;
import 'package:track/models/focus_models.dart';
import 'package:track/models/models.dart' show DayOutcome;
import 'package:track/screens/detail_screen.dart';
import 'package:track/screens/settings_screen.dart';
import 'package:track/screens/startup_gate.dart';
import 'package:track/screens/trackers_screen.dart';
import 'package:track/services/focus_platform.dart';
import 'package:track/services/health_service.dart';
import 'package:track/state/app_startup.dart';
import 'package:track/state/app_state.dart';
import 'package:track/util/day_key.dart';

import 'focus_repository_test.dart' show FakeEnforcer;

/// The free-release contract, pinned.
///
/// Track Pro ships every feature to every user: no subscription, no purchase, no
/// entitlement and no gate. Everything in this file failed on the freemium build,
/// so a regression that reintroduces a tier — even one that compiles — breaks a
/// test here. The core suite runs against the real `AppState` over a real
/// in-memory database; a widget pass walks the interface and asserts no purchase
/// surface is reachable; static tripwires assert the purchase SDK and the removed
/// monetization modules never come back.
void main() {
  coreSuite();
  widgetSuite();
  staticSuite();
}

// ---------------------------------------------------------------------------
// Core behaviour, against the real state layer.
// ---------------------------------------------------------------------------

void coreSuite() {
  late TrackDatabase db;
  late CommitmentRepository commitments;

  setUp(() {
    db = TrackDatabase.forTesting(NativeDatabase.memory());
    commitments = CommitmentRepository(db);
  });

  tearDown(() => db.close());

  Future<AppState> open({HealthService? health, FocusRepository? focus}) async {
    final s = AppState(repo: EntryRepository(db), commitmentRepo: commitments, health: health, focusRepo: focus);
    await s.load();
    return s;
  }

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  group('trackers — no ceiling', () {
    test('every catalogue tracker can be shown at once', () async {
      final state = await open();
      // Show every core tracker and add every "add more" catalogue entry.
      for (final t in state.trackers.where((t) => t.hidden).toList()) {
        expect(state.toggleHidden(t.id), isTrue, reason: '${t.id} can be shown');
      }
      for (final e in DefaultTrackers.addable) {
        expect(state.toggleAdded(e.id), isTrue, reason: '${e.id} can be added');
      }
      expect(state.visibleTrackers.length, state.trackers.length);
    });

    test('a fully populated dashboard still accepts writes', () async {
      final state = await open();
      for (final e in DefaultTrackers.addable) {
        state.toggleAdded(e.id);
      }
      expect(state.log('water', 250), isTrue);
      expect(state.today('water'), 250);
      expect(state.log('meditation', 20), isTrue, reason: 'a catalogue tracker logs like a core one');
    });

    test('hiding and showing is always allowed, in any order, forever', () async {
      final state = await open();
      for (final t in state.trackers) {
        state.toggleHidden(t.id);
      }
      expect(state.visibleTrackers, isEmpty);
      for (final t in state.trackers) {
        expect(state.toggleHidden(t.id), isTrue, reason: '${t.id} can come back');
      }
      expect(state.visibleTrackers.length, state.trackers.length);
    });

    test('the choice survives a restart, and no write was refused on the way through the database', () async {
      final state = await open();
      for (final e in DefaultTrackers.addable) {
        state.toggleAdded(e.id);
      }
      expect(state.log('water', 300), isTrue);
      await settle();

      final reopened = AppState(repo: EntryRepository(db), commitmentRepo: commitments);
      await reopened.load();
      expect(reopened.visibleTrackers.length, reopened.trackers.length);
      expect(reopened.today('water'), 300, reason: 'history is intact across the restart');
    });
  });

  group('routines — no ceiling', () {
    test('more than the old free limit of routines can run at once', () async {
      final state = await open();
      const count = 8; // the freemium build refused the sixth
      for (var i = 0; i < count; i++) {
        await commitments.create(
          id: 'routine_$i',
          name: 'Routine $i',
          emoji: '🏃',
          color: 0xFF5B7CFA,
          outcome: 'Done',
          minimumAction: 'Start',
          fullAction: 'Finish',
          weekdays: const {1, 2, 3, 4, 5, 6, 7},
        );
      }
      expect(state.commitments.length, count);
    });
  });

  group('focus lock — no locked capability', () {
    test('a profile and a schedule can be saved without any entitlement', () async {
      final focus = FocusRepository(db: db, enforcer: FakeEnforcer());
      final state = await open(focus: focus);
      expect(state.hasFocusSupport, isTrue);

      final profile = await focus.saveProfile(
        name: 'Deep work',
        mode: FocusMode.deep,
        minutes: 50,
        packages: const ['com.example.a', 'com.example.b', 'com.example.c', 'com.example.d'],
      );
      expect(profile.packages.length, 4, reason: 'the app list is not clamped to a free ceiling');

      final schedule = await focus.saveSchedule(
        mode: FocusMode.deep,
        minutes: 50,
        hour: 9,
        minute: 0,
        weekdays: const {1, 3, 5},
      );
      expect(schedule.enabled, isTrue);
      await state.refreshFocusState();
      expect(state.focusProfiles, hasLength(1));
      expect(state.focusSchedules, hasLength(1));
    });

    test('the whole focus history is readable, not just the most recent sessions', () async {
      final focus = FocusRepository(db: db, enforcer: FakeEnforcer());
      final state = await open(focus: focus);

      // Finish more sessions than the freemium build revealed (it showed 7).
      for (var i = 0; i < 9; i++) {
        final session = await focus.start(mode: FocusMode.standard, minutes: 1, requestedPackages: const []);
        await focus.finish(session, reason: FocusEndReason.userEnded);
      }
      await state.refreshFocusState();
      expect(state.focusHistory.length, 9, reason: 'every recorded session is on screen');
    });
  });

  group('history — every day is readable', () {
    test('rows far beyond the old free window come back from the store', () async {
      final state = await open();
      expect(await state.setDayValue('water', dayKeyFromToday(3), 500), isTrue);
      expect(await state.setDayValue('water', dayKeyFromToday(10), 700), isTrue, reason: 'past the old 7-day lock');
      expect(await state.setDayValue('water', dayKeyFromToday(25), 900), isTrue, reason: 'past the old dashboard window');

      final rows = await state.recordedDays('water', limit: state.days);
      final byDay = {for (final r in rows) r.day: r.value};
      expect(byDay[dayKeyFromToday(10)], 700);
      expect(byDay[dayKeyFromToday(25)], 900);
    });

    test('the insights range control reaches the full window', () async {
      final state = await open();
      state.setRange('quarter');
      expect(state.range, 'quarter', reason: 'the 90-day range is not gated');
      state.setRange('month');
      expect(state.range, 'month');
      state.setRange('week');
      expect(state.range, 'week');
    });
  });

  group('insights — no locked section', () {
    test('the engine computes patterns once the sample supports them, with nothing withheld', () async {
      final state = await open();
      // Log the minimum sample the engine asks for, on two trackers.
      for (var back = 1; back <= 16; back++) {
        expect(await state.setDayValue('sleep', dayKeyFromToday(back), 7.5), isTrue);
        expect(await state.setDayValue('mood', dayKeyFromToday(back), 4), isTrue);
      }
      await state.refreshInsights();
      expect(state.hasEnoughForPatterns, isTrue);
      // Every finding the engine produced is in the one list the screen renders —
      // there is no separate "advanced" collection behind a lock.
      expect(state.insights, isNotEmpty);
    });
  });

  group('Health Connect — not purchase-gated', () {
    test('a denied grant still runs the sync path and reports the standing', () async {
      // Before the free release this returned -2 for anyone without a paid
      // entitlement, before the permission was even read.
      final state = await open(health: _DeniedHealthService());
      final result = await state.syncHealth(askPermission: false);
      expect(result, isZero, reason: 'the sync runs; no entitlement code is returned');
      expect(state.healthPermission, HealthPermissionState.denied);
    });

    test('an unavailable provider reports itself instead of a paywall', () async {
      final state = await open();
      final result = await state.syncHealth(askPermission: false);
      expect(result, isZero);
      expect(state.healthPermission, HealthPermissionState.unavailable);
    });
  });

  group('export — no entitlement needed', () {
    test('JSON and CSV export work with data in the store', () async {
      final state = await open();
      expect(state.log('water', 250), isTrue);
      expect(state.log('expenses', 120), isTrue);
      await settle();

      final payload = jsonDecode(await state.exportJson()) as Map<String, dynamic>;
      expect(payload['trackers'], isNotEmpty, reason: 'the trackers and their history are in the export');
      expect(payload['events'], isNotEmpty, reason: 'the logged rows are in the export');

      final csv = await state.exportCsv();
      expect(csv.split('\n').length, greaterThan(1));
    });
  });

  group('fresh install — everything is available on first run', () {
    test('configuration is clean and the whole catalogue is reachable', () async {
      final state = await open();
      expect(AppEnvironment.validate(), isEmpty, reason: 'the free release needs no billing configuration');
      for (final t in state.trackers.where((t) => t.hidden).toList()) {
        state.toggleHidden(t.id);
      }
      expect(state.toggleAdded('meditation'), isTrue);
      expect(state.log('meditation', 10), isTrue);
      expect(state.today('meditation'), 10);
    });
  });

  group('existing data survives the upgrade', () {
    test('a pre-free-release database keeps its rows, settings and legacy keys', () async {
      // Simulate what an older build left behind: logged rows, settings, and the
      // legacy `pro.entitlement` cache the billing layer used to write.
      final state = await open();
      expect(state.log('water', 400), isTrue);
      await commitments.create(
        id: 'run',
        name: 'Run',
        emoji: '🏃',
        color: 0xFF5B7CFA,
        outcome: '5k',
        minimumAction: 'Shoes on',
        fullAction: 'Run 5 km',
        weekdays: const {1, 3, 5},
      );
      await commitments.record(commitmentId: 'run', outcome: DayOutcome.full);
      await db.trackDao.setSetting('pro.entitlement', jsonEncode({'isPro': true, 'planId': 'track_pro_annual'}));
      await db.trackDao.setSetting('dark', '1');
      await settle();

      final reopened = AppState(repo: EntryRepository(db), commitmentRepo: commitments);
      await reopened.load();

      expect(reopened.today('water'), 400, reason: 'tracker history is untouched');
      expect(reopened.commitments.length, 1, reason: 'routines are untouched');
      expect(reopened.isDark, isTrue, reason: 'preferences are untouched');
      expect(
        await db.trackDao.getSetting('pro.entitlement'),
        isNotNull,
        reason: 'the free release ignores the legacy key but never deletes user data',
      );
      expect(reopened.visibleTrackers.length, greaterThanOrEqualTo(3), reason: 'all shipped trackers remain');
    });
  });
}

// ---------------------------------------------------------------------------
// Widget pass: no screen offers an upgrade, a paywall or a purchase surface.
// ---------------------------------------------------------------------------

void widgetSuite() {
  const banned = <String>[
    'Upgrade',
    'UPGRADE',
    'Premium',
    'Subscribe',
    'Restore purchases',
    'Manage subscription',
    'Free trial',
    'free trial',
    'Unlock with Pro',
    'See Pro',
    'LIMIT REACHED',
    'Confirming with Google Play',
  ];

  void expectNoPurchaseCopy(WidgetTester tester, String where) {
    for (final phrase in banned) {
      expect(find.textContaining(phrase), findsNothing, reason: '"$phrase" reachable from $where');
    }
    expect(find.text('PRO'), findsNothing, reason: 'a PRO chip reachable from $where');
  }

  Widget harness(AppState state, Widget home) => ChangeNotifierProvider<AppState>.value(
    value: state,
    child: MaterialApp(theme: TrackTheme.light(), darkTheme: TrackTheme.dark(), home: home),
  );

  testWidgets('no tab offers an upgrade, a paywall or a purchase surface', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = TrackDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final state = AppState(
      repo: EntryRepository(db),
      commitmentRepo: CommitmentRepository(db),
      focusRepo: FocusRepository(db: db, enforcer: FakeEnforcer()),
    );
    final startup = AppStartup(state: state, essential: () async => state.load());

    await tester.pumpWidget(harness(state, StartupGate(startup: startup)));
    await tester.pumpAndSettle();

    for (final i in <int>[0, 1, 2, 3, 4]) {
      state.setTab(i);
      await tester.pumpAndSettle();
      expectNoPurchaseCopy(tester, 'tab index $i');
    }
  });

  testWidgets('tracker management, a detail screen and Settings carry no purchase surface', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = TrackDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final state = AppState(
      repo: EntryRepository(db),
      commitmentRepo: CommitmentRepository(db),
      focusRepo: FocusRepository(db: db, enforcer: FakeEnforcer()),
    );
    final startup = AppStartup(state: state, essential: () async => state.load());
    await tester.runAsync(startup.start);
    await tester.runAsync(state.completeOnboarding);

    // Tracker management: the old build put a PRO chip and a usage meter here.
    await tester.pumpWidget(harness(state, const TrackersScreen()));
    await tester.pumpAndSettle();
    expectNoPurchaseCopy(tester, 'the Trackers screen');
    expect(find.text('Add'), findsWidgets, reason: 'every catalogue tracker is directly addable');

    // A tracker detail screen: the old build locked history past seven days here.
    await tester.pumpWidget(harness(state, const DetailScreen(trackerId: 'water')));
    await tester.pumpAndSettle();
    expectNoPurchaseCopy(tester, 'a tracker detail screen');

    // Settings: the old build had a Premium card, restore and manage-subscription rows.
    await tester.pumpWidget(harness(state, const SettingsScreen()));
    await tester.pumpAndSettle();
    expectNoPurchaseCopy(tester, 'Settings');
    expect(find.text('Add'), findsWidgets, reason: 'the catalogue rows report their own state');
  });
}

// ---------------------------------------------------------------------------
// Static tripwires: the purchase SDK and the removed modules must not return.
// ---------------------------------------------------------------------------

void staticSuite() {
  test('pubspec.yaml declares no purchase SDK', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('in_app_purchase'), isFalse, reason: 'Google Play Billing is not a dependency');
  });

  test('no Dart source imports the removed monetization modules', () {
    // This file is exempt from its own scan: the banned strings below are the
    // tripwire's data, not imports.
    const self = 'free_release_test.dart';
    final offenders = <String>[];
    for (final dir in <String>['lib', 'test']) {
      for (final file in Directory(dir).listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart') || file.path.contains(self)) continue;
        final text = file.readAsStringSync();
        const banned = [
          'in_app_purchase',
          'paywall_screen.dart',
          'billing_service.dart',
          'pro_analytics.dart',
          'config/pro_config.dart',
          'widgets/pro_gate.dart',
        ];
        for (final b in banned) {
          if (text.contains(b)) offenders.add('${file.path}: $b');
        }
      }
    }
    expect(offenders, isEmpty, reason: 'the monetization modules were removed from the active app');
  });

  test('no Dart source under lib/ still references the entitlement machinery', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart') || file.path.endsWith('.g.dart')) continue;
      final text = file.readAsStringSync();
      const banned = [
        'isPro',
        'Entitlement',
        'BillingService',
        'ProAnalytics',
        'ProConfig',
        'showPaywall',
        'PaywallTrigger',
        'freeTrackerLimit',
        'freeHistoryDays',
        'canUseHealthSync',
        'canUseAdvancedInsights',
        'canUseProNotifications',
        'canBlockMoreApps',
        'canUseFocusProfiles',
        'canUseFocusSchedules',
        'canSeeFocusAnalytics',
        'visibleFocusHistory',
        'hiddenFocusSessions',
        'widgetRingCount',
        'planStatusLine',
        'applyEntitlement',
        'purchaseAwaitingVerification',
        'markSoftPromptShown',
        'softPromptLastShown',
      ];
      for (final b in banned) {
        if (text.contains(b)) offenders.add('${file.path}: $b');
      }
    }
    expect(offenders, isEmpty, reason: 'the entitlement predicate is gone, not inverted');
  });
}

/// A HealthService whose platform reports the provider as present but denied.
/// Overriding at the same seam the real service uses keeps the platform channel
/// out of the test while the sync path still runs end to end.
class _DeniedHealthService extends HealthService {
  @override
  Future<HealthPermissionState> permissionState() async => HealthPermissionState.denied;
}

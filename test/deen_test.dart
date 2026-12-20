import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:track/deen/content.dart';
import 'package:track/deen/content_rights.dart';
import 'package:track/deen/languages.dart';
import 'package:track/deen/library_state.dart';
import 'package:track/deen/learning_paths.dart';
import 'package:track/deen/quran_verses.dart';
import 'package:track/deen/search_normalization.dart';
import 'package:track/deen_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('lesson catalogue', () {
    test('starts with ten source-listed modules and no claimed scholar approvals', () {
      expect(lessons, hasLength(10));
      expect(lessons.every((lesson) => lesson.sources.isNotEmpty), isTrue);
      expect(lessons.every((lesson) => lesson.version.isNotEmpty), isTrue);
      expect(lessons.every((lesson) => lesson.state == ReviewState.scholarReviewPending), isTrue);
      expect(ReviewState.values.map((state) => state.name), isNot(contains('approved')));
      expect(lessons.every((lesson) => lesson.sections.isNotEmpty), isTrue);
    });

    test('search finds religious references and topical vocabulary', () {
      expect(searchLessons('2:177').map((lesson) => lesson.id), contains('faith-foundations'));
      expect(searchLessons('wudu').map((lesson) => lesson.id), contains('purification'));
      expect(searchLessons('Sahih Muslim 8a').map((lesson) => lesson.id), contains('witness-of-faith'));
      expect(searchLessons('nothing matches'), isEmpty);
    });

    test('search can filter by category', () {
      expect(searchLessons('', category: 'Worship').map((lesson) => lesson.id), containsAll(['five-pillars', 'prayer-learning']));
      expect(searchLessons('purification', category: 'Everyday knowledge').map((lesson) => lesson.id), contains('purification'));
      expect(searchLessons('faith', category: 'Ethics'), isEmpty);
    });

    test('review labels never imply approval for pending work', () {
      expect(reviewLabel(ReviewState.scholarReviewPending), 'Scholar review pending');
      expect(ReviewState.values.map((state) => state.name), isNot(contains('approved')));
      expect(lessons.every((lesson) => lesson.state != ReviewState.scholarReviewPending || pendingLessonReviews.any((record) => record.lessonId == lesson.id && record.status == LessonReviewStatus.pending && record.version == lesson.version)), isTrue);
    });
  });

  test('rights register covers the requested material categories conservatively', () {
    expect(contentRightsRegistry.map((record) => record.kind).toSet(), containsAll(ContentKind.values));
    expect(contentRightsRegistry.map((record) => record.id).toSet().length, contentRightsRegistry.length);
    expect(contentRightsRegistry.every((record) => record.source.isNotEmpty && record.authorOrTranslator.isNotEmpty && record.edition.isNotEmpty && record.rightsHolder.isNotEmpty && record.conditions.isNotEmpty), isTrue);
    expect(contentRightsRegistry.where((record) => record.status == RightsStatus.cleared).every((record) => record.kind == ContentKind.font), isTrue);
    final arabic = contentRightsRegistry.singleWhere((record) => record.kind == ContentKind.quranArabic);
    expect(arabic.status, RightsStatus.conditional);
    expect(arabic.permits(PermittedUse.verbatimAppDisplay), isTrue);
    expect(arabic.permits(PermittedUse.verbatimOfflineBundle), isTrue);
    expect(arabic.edition, contains('Six selected verses'));
    final translations = contentRightsRegistry.singleWhere((record) => record.kind == ContentKind.translation);
    expect(translations.status, RightsStatus.permissionRequired);
    expect(translations.permits(PermittedUse.verbatimAppDisplay), isFalse);
    expect(contentRightsRegistry.singleWhere((record) => record.kind == ContentKind.tafsir).status, RightsStatus.linkOnly);
    expect(contentRightsRegistry.singleWhere((record) => record.kind == ContentKind.hadith).status, RightsStatus.linkOnly);
    expect(contentRightsRegistry.singleWhere((record) => record.kind == ContentKind.recitation).status, RightsStatus.permissionRequired);
    expect(contentRightsRegistry.singleWhere((record) => record.kind == ContentKind.interfaceAsset).status, RightsStatus.unknown);
    expect(contentRightsRegistry.singleWhere((record) => record.kind == ContentKind.editorialContent).status, RightsStatus.unknown);
    expect(contentRightsRegistry.singleWhere((record) => record.id == 'quran-tanzil-navigator-six-excerpts').status, RightsStatus.conditional);
  });

  test('each bundled lesson has a pending review record with no invented reviewer', () {
    expect(pendingLessonReviews, hasLength(10));
    expect(pendingLessonReviews.map((record) => record.lessonId).toSet(), lessons.map((lesson) => lesson.id).toSet());
    expect(pendingLessonReviews.every((record) => record.status == LessonReviewStatus.pending && record.reviewer == 'Not assigned'), isTrue);
    expect(pendingLessonReviews.every((record) => record.version == '0.1.0' && record.scope.isNotEmpty), isTrue);
  });

  test('selected Quran Arabic excerpts are attributed to the exact Tanzil reference', () {
    expect(quranVerses, hasLength(6));
    expect(quranVerses.map((verse) => verse.reference), containsAll(['Qur’an 2:177', 'Qur’an 49:13', 'Qur’an 16:90', 'Qur’an 5:6', 'Qur’an 4:103', 'Qur’an 2:43']));
    expect(quranVerses.every((verse) => verse.arabic.isNotEmpty && verse.sourceUrl.startsWith('https://tanzil.net/#')), isTrue);
    expect(quranVerses.first.searchableText, contains('ليس البر'));
    expect(normalizeSearchText(quranVerses.first.arabic), contains(normalizeSearchText('ليس البر')));
  });

  test('search folding handles Arabic marks without changing the displayed source', () {
    const original = 'إِنَّ ٱلْحَقَّ كَذَٰلِكَ';
    expect(normalizeSearchText(original), 'ان الحق كذلك');
    expect(original, 'إِنَّ ٱلْحَقَّ كَذَٰلِكَ');
    expect(normalizeSearchText('ک ی ى'), 'ك ي ي');
  });

  test('learning paths provide valid, ordered routes through sourced lessons', () {
    expect(learningPaths, hasLength(3));
    for (final path in learningPaths) {
      expect(path.lessonIds, isNotEmpty);
      expect(path.orderedLessons.map((lesson) => lesson.id), path.lessonIds);
      expect(path.orderedLessons.every((lesson) => lesson.sources.isNotEmpty), isTrue);
      expect(path.estimatedMinutes, greaterThan(0));
    }
  });

  test('script-specific language tags, direction and conservative fallbacks', () {
    expect(deenLanguages.take(7).map((language) => language.languageCode), ['en', 'ur', 'ar', 'bn', 'hi', 'id', 'ms']);
    expect(deenLanguages.map((language) => language.code), containsAll([
      'ks-Arab', 'ks-Deva', 'ks-Latn', 'ks-Shrd', 'pa-Guru', 'pa-Arab', 'uz-Latn', 'uz-Cyrl', 'uz-Arab', 'zh-Hans', 'zh-Hant',
    ]));
    expect(deenLanguages.first.locale.languageCode, 'en');
    expect(directionForLanguage('ur'), TextDirection.rtl);
    expect(directionForLanguage('pa-Arab-PK'), TextDirection.rtl);
    expect(directionForLanguage('pa-Guru-IN'), TextDirection.ltr);
    expect(directionForLanguage('ks-Deva-IN'), TextDirection.ltr);
    expect(directionForLanguage('ks-Shrd'), TextDirection.ltr);
    expect(deenLanguages.singleWhere((language) => language.code == 'ks-Shrd').availability, LanguageAvailability.researchOnly);
    expect(directionForLanguage('uz-Cyrl-UZ'), TextDirection.ltr);
    expect(directionForLanguage('uz-Arab-AF'), TextDirection.rtl);
    expect(directionForLanguage('zh-Hant-HK'), TextDirection.ltr);
    expect(directionForLanguage('ks-IN'), TextDirection.ltr, reason: 'do not guess a script from region alone');
    expect(directionForLanguage('unknown'), TextDirection.ltr);
    expect(resolveAvailableLanguage('en-US').code, 'en-Latn');
    expect(resolveAvailableLanguage('pa-Arab-PK').code, 'en-Latn');
    expect(deenLanguages.where((language) => language.availability == LanguageAvailability.available).map((language) => language.languageCode), ['en']);
  });

  group('local learning preferences', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('fresh install starts with empty, loaded local learning state', () async {
      final preferences = await SharedPreferences.getInstance();
      final state = DeenLibraryState(preferences);
      expect(state.loaded, isFalse);
      await state.load();
      expect(state.loaded, isTrue);
      expect(state.bookmarks, isEmpty);
      expect(state.completed, isEmpty);
      expect(state.saveFailed, isFalse);
    });

    test('bookmarks and progress persist between state instances', () async {
      final preferences = await SharedPreferences.getInstance();
      final first = DeenLibraryState(preferences);
      await first.load();
      await first.toggleBookmark('faith-foundations');
      await first.setCompleted('five-pillars', true);

      final reopened = DeenLibraryState(preferences);
      await reopened.load();
      expect(reopened.isBookmarked('faith-foundations'), isTrue);
      expect(reopened.isCompleted('five-pillars'), isTrue);
      expect(reopened.saveFailed, isFalse);
    });

    test('existing v1 keys and unrelated legacy data survive an upgrade load', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'deen.bookmarks.v1': ['faith-foundations', 'retired-lesson-id'],
        'deen.completed.v1': ['five-pillars', 'future-lesson-id'],
        'deen.dark_mode.v1': true,
        'legacy.tracker.preference': 'keep-me',
      });
      final preferences = await SharedPreferences.getInstance();
      final state = DeenLibraryState(preferences);
      await state.load();

      expect(state.bookmarks, containsAll(['faith-foundations', 'retired-lesson-id']));
      expect(state.completed, containsAll(['five-pillars', 'future-lesson-id']));
      expect(state.visibleBookmarkCount, 1);
      expect(state.visibleCompletedCount, 1);
      expect(state.darkMode, isTrue);
      expect(preferences.getString('legacy.tracker.preference'), 'keep-me');
      expect(await state.toggleBookmark('witness-of-faith'), isTrue);
      expect(preferences.getStringList('deen.bookmarks.v1'), containsAll(['faith-foundations', 'retired-lesson-id', 'witness-of-faith']));
    });

    test('rejects unknown lesson IDs without writing or changing existing data', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'deen.bookmarks.v1': ['faith-foundations'],
        'deen.completed.v1': ['five-pillars'],
      });
      final preferences = await SharedPreferences.getInstance();
      final state = DeenLibraryState(preferences);
      await state.load();
      final bookmarksBefore = preferences.getStringList('deen.bookmarks.v1');
      final completedBefore = preferences.getStringList('deen.completed.v1');

      expect(await state.toggleBookmark('not-a-lesson'), isFalse);
      expect(await state.setCompleted('', true), isFalse);
      expect(state.bookmarks, {'faith-foundations'});
      expect(state.completed, {'five-pillars'});
      expect(preferences.getStringList('deen.bookmarks.v1'), bookmarksBefore);
      expect(preferences.getStringList('deen.completed.v1'), completedBefore);
      expect(state.saveFailed, isFalse);
    });

    test('bookmark and completion mutations are reversible', () async {
      final preferences = await SharedPreferences.getInstance();
      final state = DeenLibraryState(preferences);
      await state.load();
      expect(await state.toggleBookmark('faith-foundations'), isTrue);
      expect(state.isBookmarked('faith-foundations'), isTrue);
      expect(await state.toggleBookmark('faith-foundations'), isTrue);
      expect(state.isBookmarked('faith-foundations'), isFalse);
      expect(await state.setCompleted('five-pillars', true), isTrue);
      expect(await state.setCompleted('five-pillars', false), isTrue);
      expect(state.isCompleted('five-pillars'), isFalse);
    });

    test('concurrent writes serialize and retain independent changes', () async {
      final preferences = await SharedPreferences.getInstance();
      final state = DeenLibraryState(preferences);
      await state.load();
      final results = await Future.wait([
        state.toggleBookmark('faith-foundations'),
        state.toggleBookmark('five-pillars'),
        state.setCompleted('prayer-learning', true),
      ]);
      expect(results, everyElement(isTrue));
      expect(state.bookmarks, containsAll(['faith-foundations', 'five-pillars']));
      expect(state.completed, contains('prayer-learning'));
      expect(preferences.getStringList('deen.bookmarks.v1'), containsAll(['faith-foundations', 'five-pillars']));
    });

    test('clear removes only bookmarks and reading progress', () async {
      final preferences = await SharedPreferences.getInstance();
      final state = DeenLibraryState(preferences);
      await state.load();
      await state.setDarkMode(true);
      await state.toggleBookmark('faith-foundations');
      await state.setCompleted('five-pillars', true);
      await state.clearLearningData();

      expect(state.bookmarks, isEmpty);
      expect(state.completed, isEmpty);
      expect(state.darkMode, isTrue);
    });
  });

  testWidgets('main navigation exposes all five learning destinations', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final state = DeenLibraryState(preferences);
    await state.load();
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: const DeenApp()));
    await tester.pumpAndSettle();

    expect(find.text('DEEN'), findsOneWidget);
    for (final label in ['Home', 'Learn', 'Quran', 'Hadith', 'Library']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Knowledge that\nstarts with care.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Learn').last);
    await tester.pumpAndSettle();
    expect(find.text('Build understanding\none step at a time.'), findsOneWidget);
    expect(find.text('10 lessons'), findsOneWidget);
    expect(find.text('Suggested learning paths'), findsOneWidget);
    expect(find.text('First steps in learning'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('First steps in learning'));
    await tester.pumpAndSettle();
    expect(find.text('Start this path'), findsOneWidget);
    await tester.tap(find.text('Start this path'));
    await tester.pumpAndSettle();
    expect(find.text('A map of Islamic belief'), findsOneWidget);
    expect(find.text('Mark this lesson read'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Mark this lesson read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as still in progress'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Continue this path'), findsOneWidget);
    await tester.tap(find.text('Continue this path'));
    await tester.pumpAndSettle();
    expect(find.text('The testimony of faith'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quran').last);
    await tester.pumpAndSettle();
    expect(find.text('Selected Arabic verses'), findsOneWidget);
    expect(find.text('Qur’an 2:177'), findsWidgets);
    expect(find.byType(SelectableText), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

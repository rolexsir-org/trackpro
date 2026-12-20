/// Rights and review inventory for material used or considered by DEEN.
///
/// This is conservative product metadata, not legal advice or a grant of
/// rights. Blank/unknown fields mean link-only; never infer permission from
/// accessibility, attribution, or an API endpoint.
enum RightsStatus { cleared, conditional, permissionRequired, linkOnly, unknown }
enum ContentKind { quranArabic, translation, tafsir, hadith, recitation, publication, editorialContent, font, interfaceAsset }
enum PermittedUse { verbatimAppDisplay, verbatimOfflineBundle, linkToSource, licensedFontBundling }

class ContentRightsRecord {
  const ContentRightsRecord({
    required this.id,
    required this.kind,
    required this.source,
    required this.authorOrTranslator,
    required this.edition,
    required this.rightsHolder,
    required this.status,
    required this.permittedUses,
    required this.conditions,
    this.url,
    this.reviewedOn,
  });

  final String id;
  final ContentKind kind;
  final String source;
  final String authorOrTranslator;
  final String edition;
  final String rightsHolder;
  final RightsStatus status;
  final Set<PermittedUse> permittedUses;
  final String conditions;
  final String? url;
  final String? reviewedOn;

  bool permits(PermittedUse use) => permittedUses.contains(use);
}

const contentRightsRegistry = <ContentRightsRecord>[
  ContentRightsRecord(
    id: 'quran-tanzil-navigator-six-excerpts',
    kind: ContentKind.quranArabic,
    source: 'Tanzil Navigator', authorOrTranslator: 'Tanzil Project text contributors; individual authorship not specified',
    edition: 'Six selected verses; Navigator text mode not identified; not full coverage',
    rightsHolder: 'Tanzil project / underlying text rights as stated by Tanzil',
    status: RightsStatus.conditional,
    permittedUses: {PermittedUse.verbatimAppDisplay, PermittedUse.verbatimOfflineBundle, PermittedUse.linkToSource},
    conditions: 'Governs lib/deen/quran_verses.dart only. Verbatim in-app/offline distribution is allowed under CC BY 3.0 only if unchanged. Include Tanzil attribution, direct verse links and assets/quran/TANZIL-NOTICE.txt. Exact codepoint audit is required for changes. Applies only to six shipped excerpts.',
    url: 'https://tanzil.net/docs/text_license', reviewedOn: '2026-12-19',
  ),
  ContentRightsRecord(
    id: 'quran-translations', kind: ContentKind.translation,
    source: 'Quran.com links and Tanzil translation directory / external Quran editions',
    authorOrTranslator: 'Edition-specific translator not selected', edition: 'No edition selected',
    rightsHolder: 'Translator and/or publisher; not established',
    status: RightsStatus.permissionRequired, permittedUses: {PermittedUse.linkToSource},
    conditions: 'Governs outbound Quran.com study links in lib/deen_app.dart and any future translation edition. No translation wording is bundled. Obtain edition-specific permission before reproduction; API/public access and free access do not grant offline redistribution.',
    url: 'https://tanzil.net/trans/', reviewedOn: '2026-12-19',
  ),
  ContentRightsRecord(
    id: 'tafsir-editions', kind: ContentKind.tafsir,
    source: 'No tafsir wording integrated; lesson links lead to external study libraries', authorOrTranslator: 'No edition selected', edition: 'Link/reference only; no edition text copied',
    rightsHolder: 'Edition-specific author, editor, translator and/or publisher unknown',
    status: RightsStatus.linkOnly, permittedUses: {PermittedUse.linkToSource},
    conditions: 'No tafsir wording is bundled. Governs study-library links/references in the Qur’an-study lesson only. Rights must be established separately for each work, edition, translation and database before reproduction.',
    reviewedOn: '2026-12-19',
  ),
  ContentRightsRecord(
    id: 'hadith-text-and-translations', kind: ContentKind.hadith,
    source: 'Sunnah.com and referenced collections', authorOrTranslator: 'Varies by collection and edition; not selected',
    edition: 'References only; no Hadith wording or grading database bundled',
    rightsHolder: 'Collection/database, translator and publisher rights not established',
    status: RightsStatus.linkOnly, permittedUses: {PermittedUse.linkToSource},
    conditions: 'Governs collection and report reference links in lib/deen/content.dart and lib/deen_app.dart; no Hadith wording or grade database is bundled. Do not scrape or mass reproduce. API access requires approval and is not a general bundle license. Verify exact translation, edition, numbering and grade attribution; obtain permission for uses not expressly allowed by the rights holder.',
    url: 'https://sunnah.com/about', reviewedOn: '2026-12-19',
  ),
  ContentRightsRecord(
    id: 'recitation-audio', kind: ContentKind.recitation,
    source: 'No recording integrated; EveryAyah and Quran Foundation reviewed as potential sources',
    authorOrTranslator: 'Reciter/performer not selected', edition: 'No recording selected',
    rightsHolder: 'Recording/master and publisher rights unknown',
    status: RightsStatus.permissionRequired, permittedUses: {PermittedUse.linkToSource},
    conditions: 'Publicly listed/downloadable files are not a blanket audio license. Clear exact recording, streaming/offline use, territories and update/removal conditions before integration.',
    url: 'https://www.everyayah.com/recitations_ayat.html', reviewedOn: '2026-12-19',
  ),
  ContentRightsRecord(
    id: 'deen-lesson-drafts-v0.1.0', kind: ContentKind.editorialContent,
    source: 'DEEN bundled English lesson drafts',
    authorOrTranslator: 'Draft authorship/byline not attributed in lesson records',
    edition: 'Ten introductory modules, version 0.1.0 · lib/deen/content.dart',
    rightsHolder: 'Project owner/contributor assignment not documented',
    status: RightsStatus.unknown, permittedUses: {},
    conditions: 'No third-party lesson passage is identified as copied, but the repository does not record the named draft author or a rights assignment/license for external distribution. Confirm authorship and distribution authority before release; separate this rights question from scholarly review.',
  ),
  ContentRightsRecord(
    id: 'educational-publications', kind: ContentKind.publication,
    source: 'External education/reference links in content.dart (Cornell, Oxford Islamic Studies, Amman Message, Qur’anic Arabic Corpus)',
    authorOrTranslator: 'Linked pages only; no third-party passage copied', edition: 'Reference links; no publication edition reproduced',
    rightsHolder: 'Respective linked publisher/site; not established for reproduction',
    status: RightsStatus.linkOnly, permittedUses: {PermittedUse.linkToSource},
    conditions: 'These are outbound reference links, not copied publication text. Educational purpose or citation does not itself grant reuse; identify each exact author, edition, publisher/rights holder, license scope, attribution and offline/adaptation terms before copying.',
    url: 'https://guides.library.cornell.edu/IslamSoutheastAsia/IslamDatabases', reviewedOn: '2026-12-19',
  ),
  ContentRightsRecord(
    id: 'deen-android-interface-assets', kind: ContentKind.interfaceAsset,
    source: 'DEEN launcher and launch-screen vector resources',
    authorOrTranslator: 'Repository contributor not attributed',
    edition: 'android/app/src/main/res/drawable/ic_launcher_foreground.xml, drawable/launch_background.xml, mipmap-anydpi-v26/ic_launcher.xml and values/colors.xml',
    rightsHolder: 'Project owner/author assignment not documented',
    status: RightsStatus.unknown, permittedUses: {},
    conditions: 'These in-repository Android resources are not external religious content. No third-party source was found, but authorship and distribution-rights assignment are not recorded. Confirm creator/assignment before external release.',
  ),
  ContentRightsRecord(
    id: 'font-inter', kind: ContentKind.font, source: 'Inter', authorOrTranslator: 'The Inter Project Authors',
    edition: 'Bundled font files; SIL Open Font License 1.1', rightsHolder: 'The Inter Project Authors',
    status: RightsStatus.cleared, permittedUses: {PermittedUse.licensedFontBundling},
    conditions: 'Governs the four Inter font files declared in pubspec.yaml. Bundle this notice; do not sell the font by itself. See assets/fonts/Inter-LICENSE.txt.',
    url: 'https://github.com/rsms/inter', reviewedOn: '2026-12-19',
  ),
  ContentRightsRecord(
    id: 'font-noto-naskh-arabic', kind: ContentKind.font, source: 'Noto Naskh Arabic',
    authorOrTranslator: 'The Noto Project Authors', edition: 'Variable font; SIL Open Font License 1.1',
    rightsHolder: 'The Noto Project Authors', status: RightsStatus.cleared,
    permittedUses: {PermittedUse.licensedFontBundling},
    conditions: 'Governs assets/fonts/NotoNaskhArabic[wght].ttf declared in pubspec.yaml and used only in Arabic excerpt panels. Bundle this notice; do not sell the font by itself. See assets/fonts/NotoNaskhArabic-OFL.txt.',
    url: 'https://github.com/google/fonts/tree/main/ofl/notonaskharabic', reviewedOn: '2026-12-19',
  ),
];

enum LessonReviewStatus { pending }

class LessonReviewRecord {
  const LessonReviewRecord({required this.lessonId, required this.version, required this.reviewer, required this.scope});
  final String lessonId;
  final String version;
  final LessonReviewStatus status = LessonReviewStatus.pending;
  final String reviewer;
  final String scope;
}

/// No independent reviewer has been established. Keep all ten bundled drafts
/// explicitly pending; never display an approval or endorsement badge.
const pendingLessonReviews = <LessonReviewRecord>[
  LessonReviewRecord(lessonId: 'faith-foundations', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'witness-of-faith', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'five-pillars', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'prayer-learning', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'purification', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'character-ethics', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'quran-reading', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'hadith-literacy', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'seerah-study', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
  LessonReviewRecord(lessonId: 'difference-of-opinion', version: '0.1.0', reviewer: 'Not assigned', scope: 'Independent qualified scholarly review unavailable'),
];

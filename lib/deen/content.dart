import 'package:flutter/foundation.dart';

import 'search_normalization.dart';

/// Content in DEEN keeps editorial explanation separate from scripture and
/// translation. A small Quran Arabic selection is separately sourced in
/// `quran_verses.dart`; no translation, tafsir or Hadith wording is copied.
/// This build intentionally has no approved state: it has no qualified review
/// evidence or workflow capable of setting one.
enum ReviewState { editorialDraft, sourceChecked, scholarReviewPending }

@immutable
class DeenSource {
  const DeenSource({required this.title, required this.reference, required this.url, this.kind = 'Reference'});

  final String title;
  final String reference;
  final String url;
  final String kind;
}

@immutable
class LessonSection {
  const LessonSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

@immutable
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.level,
    required this.readMinutes,
    required this.summary,
    required this.sections,
    required this.sources,
    this.quranReferences = const [],
    this.hadithReferences = const [],
    this.tags = const [],
    this.version = '0.1.0',
    this.state = ReviewState.scholarReviewPending,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String level;
  final int readMinutes;
  final String summary;
  final List<LessonSection> sections;
  final List<DeenSource> sources;
  final List<String> quranReferences;
  final List<String> hadithReferences;
  final List<String> tags;
  final String version;
  final ReviewState state;

  String get searchableText => <String>[
        title,
        subtitle,
        category,
        summary,
        ...sections.map((section) => '${section.heading} ${section.body}'),
        ...quranReferences,
        ...hadithReferences,
        ...tags,
        ...sources.map((source) => '${source.title} ${source.reference}'),
      ].join(' ');

  String get searchableTextNormalized => normalizeSearchText(searchableText);
}

const quranFoundation = DeenSource(
  title: 'Quran Foundation',
  reference: 'Quran study and reference library',
  url: 'https://quran.com',
  kind: 'Primary text & study',
);

const tanzilSource = DeenSource(
  title: 'Tanzil Project',
  reference: 'Verified Quran text · text license and updates',
  url: 'https://tanzil.net/docs/text_license',
  kind: 'Text provenance',
);

const sunnahSource = DeenSource(
  title: 'Sunnah.com',
  reference: 'Collection and hadith references',
  url: 'https://sunnah.com',
  kind: 'Hadith reference',
);

const ammanSource = DeenSource(
  title: 'The Amman Message',
  reference: 'Recognition of Islamic schools and traditions',
  url: 'https://ammanmessage.com/',
  kind: 'Institutional statement',
);

const lessons = <Lesson>[
  Lesson(
    id: 'faith-foundations', title: 'A map of Islamic belief', subtitle: 'Start with the foundations, then follow the evidence.',
    category: 'Belief', level: 'Beginner', readMinutes: 6,
    summary: 'A calm orientation to the central themes of faith and how to use this library responsibly.',
    sections: [
      LessonSection(heading: 'Begin with the shared foundations', body: 'Islamic learning begins by studying belief, worship, character and responsibility together. The Qur’an introduces faith as a whole-life commitment; it is not only a list of ideas or a checklist of actions. This overview is an editorial guide, not a creed text or a ruling.'),
      LessonSection(heading: 'Read in layers', body: 'Keep the Arabic source, a named translation of its meanings, a named tafsir, and a teacher’s or editor’s explanation distinct. A translation is a human rendering of meaning, not the Arabic Qur’an itself. When scholars differ, read the school, scope and reasoning named in the source rather than treating one summary as universal.'),
      LessonSection(heading: 'A good next step', body: 'Read the referenced passages in a translation you trust, compare their surrounding context, and take questions about doctrine to a qualified teacher in the tradition you follow.'),
    ],
    sources: [quranFoundation, tanzilSource, ammanSource], quranReferences: ['Qur’an 112:1–4', 'Qur’an 2:177'],
    tags: ['aqidah', 'belief', 'faith', 'study skills'],
  ),
  Lesson(
    id: 'witness-of-faith', title: 'The testimony of faith', subtitle: 'Meaning, understanding and the place of the shahada.',
    category: 'Belief', level: 'Beginner', readMinutes: 5,
    summary: 'An introductory study note on the testimony of faith, with references for further learning.',
    sections: [
      LessonSection(heading: 'A beginning, not a slogan', body: 'The shahada is the testimony by which a person professes the oneness of God and the prophethood of Muhammad. It is central to Muslim identity and worship. Its meaning, conditions and legal implications are studied in detail by qualified teachers; a short overview cannot stand in for that instruction.'),
      LessonSection(heading: 'Study with context', body: 'Read the Qur’anic passages on worship and prophethood in context. In the hadith literature, the well-known report of Jibril is collected in Sahih Muslim and is used in teaching about Islam, iman and ihsan. Editions and numbering can vary; follow the named collection and edition.'),
    ],
    sources: [quranFoundation, const DeenSource(title: 'Sahih Muslim', reference: 'Book of Faith · Hadith of Jibril (commonly numbered 8a)', url: 'https://sunnah.com/muslim:8a', kind: 'Hadith reference'), sunnahSource],
    quranReferences: ['Qur’an 3:18', 'Qur’an 47:19'], hadithReferences: ['Sahih Muslim 8a'],
    tags: ['shahada', 'tawhid', 'faith'],
  ),
  Lesson(
    id: 'five-pillars', title: 'The five pillars', subtitle: 'A framework for learning the central acts of worship.',
    category: 'Worship', level: 'Beginner', readMinutes: 7,
    summary: 'Explore the five pillars as a connected framework; detailed practice is learned with trusted guidance.',
    sections: [
      LessonSection(heading: 'A framework found in the sources', body: 'The five pillars are the testimony of faith, prayer, zakat, fasting Ramadan and pilgrimage for those able to undertake it. The well-known report in Sahih Muslim presents them together. The Qur’an addresses these acts across many passages rather than as one stand-alone checklist.'),
      LessonSection(heading: 'Learn each practice carefully', body: 'The conditions, timing and details of each act are explained through Qur’an, Sunnah and centuries of jurisprudence. Differences in some practical details are not a reason to assume that every community follows one identical method. Use a teacher and a reliable manual for your school or tradition.'),
      LessonSection(heading: 'Continue your study', body: 'Begin with an overview, then study prayer, charitable giving, fasting and pilgrimage as separate subjects. Ask a qualified scholar about personal circumstances.'),
    ],
    sources: [quranFoundation, const DeenSource(title: 'Sahih Muslim', reference: 'Book of Faith · Hadith 16 (numbering may vary by edition)', url: 'https://sunnah.com/muslim:16', kind: 'Hadith reference'), sunnahSource],
    quranReferences: ['Qur’an 2:43', 'Qur’an 2:183', 'Qur’an 3:97', 'Qur’an 9:60'], hadithReferences: ['Sahih Muslim 16'],
    tags: ['pillars', 'prayer', 'zakat', 'fasting', 'hajj'],
  ),
  Lesson(
    id: 'prayer-learning', title: 'Learning the daily prayer', subtitle: 'Build understanding alongside practice.',
    category: 'Worship', level: 'Beginner', readMinutes: 6,
    summary: 'A study pathway for learning prayer without pretending that one short page covers every school’s details.',
    sections: [
      LessonSection(heading: 'A structured act of worship', body: 'The five daily prayers have appointed times and a shared core structure. The Qur’an repeatedly calls believers to establish prayer; the Prophet’s practice is transmitted in hadith and elaborated by jurists. Learn the movements, recitations, prerequisites and what to do when circumstances change from a qualified teacher.'),
      LessonSection(heading: 'Recognize legitimate detail', body: 'Juristic schools share the obligation and central purpose of prayer while differing in some details of method and evidence. This page does not select a ruling for you. Follow a trusted local teacher or a well-sourced manual in your tradition.'),
    ],
    sources: [quranFoundation, sunnahSource, ammanSource],
    quranReferences: ['Qur’an 4:103', 'Qur’an 2:238'], tags: ['salah', 'salat', 'prayer', 'worship'],
  ),
  Lesson(
    id: 'purification', title: 'Purification: a study guide', subtitle: 'Terms, sources and why details can differ.',
    category: 'Everyday knowledge', level: 'Beginner', readMinutes: 6,
    summary: 'An orientation to purification before worship; practical rulings depend on circumstances and school.',
    sections: [
      LessonSection(heading: 'Start with the source', body: 'The Qur’an discusses purification in connection with prayer, and the hadith corpus records the Prophet’s practice. Jurists developed detailed accounts of ritual purity, water, ablution, bathing and circumstances that affect them.'),
      LessonSection(heading: 'A note on differences', body: 'Details may vary across recognized schools, and personal situations can change the guidance that applies. This introductory page is not a checklist for validity and does not issue a personal ruling. Consult a teacher who can hear the circumstances and explain the evidence.'),
    ],
    sources: [quranFoundation, sunnahSource], quranReferences: ['Qur’an 5:6'],
    tags: ['wudu', 'ablution', 'ghusl', 'taharah', 'purity'],
  ),
  Lesson(
    id: 'character-ethics', title: 'Character and ethical conduct', subtitle: 'Study virtue as both worship and responsibility.',
    category: 'Ethics', level: 'Beginner', readMinutes: 6,
    summary: 'A source-led introduction to justice, trust, compassion and good conduct in Muslim learning.',
    sections: [
      LessonSection(heading: 'Ethics is part of religious learning', body: 'The Qur’an addresses justice, keeping trusts, truthful speech and care for others. These themes are studied alongside worship and belief. A single verse reference is an entry point, not a complete ethical framework.'),
      LessonSection(heading: 'Move from principle to situation', body: 'Applying an ethical principle can require knowledge of context, competing responsibilities and the people affected. Read the source, consider its setting and seek qualified advice where a real dispute or harm is involved.'),
    ],
    sources: [quranFoundation, sunnahSource], quranReferences: ['Qur’an 16:90', 'Qur’an 4:135', 'Qur’an 49:13'],
    tags: ['akhlaq', 'ethics', 'justice', 'character', 'trust'],
  ),
  Lesson(
    id: 'quran-reading', title: 'How to study the Qur’an', subtitle: 'Text, translation, tafsir and context are not the same thing.',
    category: 'Qur’an study', level: 'Beginner', readMinutes: 7,
    summary: 'A practical orientation to careful reading and the distinction between revelation and interpretation.',
    sections: [
      LessonSection(heading: 'Keep the layers visible', body: 'The Arabic Qur’anic text is the source text. A translation conveys a translator’s understanding of its meanings; tafsir is a scholarly work of interpretation; an editorial note is a separate explanation. Label each one by its author, edition and rights. Never present a translation as the Arabic text.'),
      LessonSection(heading: 'Read beyond a search snippet', body: 'Open the surah and surrounding ayat, note who is addressed and what the passage is discussing, then consult tafsir from an identified edition. A keyword match is a route into study, not an interpretation by itself.'),
      LessonSection(heading: 'Why DEEN links out for study editions', body: 'The six selected Arabic excerpts in DEEN are copied verbatim from the linked Tanzil Navigator verse pages with the required attribution, links and copyright notice. The exact text-type label is not asserted. Translation and tafsir permissions are separate; DEEN has not cleared reuse rights for those editions, so it links to source libraries rather than reproducing their text.'),
    ],
    sources: [tanzilSource, quranFoundation, const DeenSource(title: 'Qur’anic Arabic Corpus', reference: 'Word-level linguistic analysis and grammar resource', url: 'https://corpus.quran.com/', kind: 'Research tool')],
    quranReferences: ['Qur’an 17:9', 'Qur’an 39:18'], tags: ['Quran', 'tafsir', 'translation', 'Arabic', 'study'],
  ),
  Lesson(
    id: 'hadith-literacy', title: 'Reading Hadith responsibly', subtitle: 'Collection, chain, grading, translation and context.',
    category: 'Hadith study', level: 'Beginner', readMinutes: 8,
    summary: 'Learn what a citation can tell you—and what it cannot—before sharing a narration.',
    sections: [
      LessonSection(heading: 'A hadith is more than a quotation', body: 'Hadith scholarship studies reports attributed to the Prophet, including their chains of transmission, wording, narrators and routes. A collection reference helps readers locate a report; a grading must be attributed to the named scholar or editor who supplied it.'),
      LessonSection(heading: 'Do not flatten the record', body: 'Numbering may differ across editions, and scholars can assess a report or a particular chain differently. Translation is also an editorial layer. Preserve the collection, book, number, translator and grading attribution supplied by the source; do not silently repair, paraphrase or merge entries.'),
      LessonSection(heading: 'Rights matter', body: 'Classical Arabic works and modern databases or translations have different rights. DEEN currently links to reference collections and does not reproduce their hadith text. No API or redistribution permission from Sunnah.com is claimed.'),
    ],
    sources: [sunnahSource, const DeenSource(title: 'Cornell University Library', reference: 'Islamic studies databases and primary-source discovery', url: 'https://guides.library.cornell.edu/IslamSoutheastAsia/IslamDatabases', kind: 'Research guide')],
    hadithReferences: ['Sahih al-Bukhari · collection reference', 'Sahih Muslim · collection reference'],
    tags: ['hadith', 'sunnah', 'grading', 'isnad', 'authentication'],
  ),
  Lesson(
    id: 'seerah-study', title: 'Studying the Prophetic biography', subtitle: 'History, transmitted reports and lessons kept distinct.',
    category: 'Seerah', level: 'Beginner', readMinutes: 6,
    summary: 'A method for approaching the seerah without making unsupported claims about dates or reports.',
    sections: [
      LessonSection(heading: 'Use more than one kind of source', body: 'The seerah draws on the Qur’an, hadith, early biographical writing and later scholarship. These sources have different purposes and methods. The Qur’an is not a chronological biography, and every detail in a popular timeline is not equally established.'),
      LessonSection(heading: 'Separate report from reflection', body: 'When studying an event, record the source and how it is transmitted, then label any lesson or contemporary application as interpretation. If dates or details differ between works, show the disagreement rather than inventing precision.'),
    ],
    sources: [quranFoundation, sunnahSource, const DeenSource(title: 'Oxford Islamic Studies Online', reference: 'Reference work on Islam and Muslim history', url: 'https://www.oxfordislamicstudies.com/', kind: 'Scholarly reference')],
    quranReferences: ['Qur’an 33:21', 'Qur’an 3:144'], tags: ['seerah', 'sirah', 'history', 'Prophet'],
  ),
  Lesson(
    id: 'difference-of-opinion', title: 'Understanding scholarly differences', subtitle: 'Compare arguments with care, not scorecards.',
    category: 'Study skills', level: 'Intermediate', readMinutes: 8,
    summary: 'A respectful framework for reading recognized juristic disagreement and shared foundations.',
    sections: [
      LessonSection(heading: 'First identify the question', body: 'Scholarly disagreement is not one single category. Scholars may differ over how a text is understood, how reports are evaluated, which legal principle applies, or whether a circumstance changes the answer. Name the specific issue before comparing positions.'),
      LessonSection(heading: 'Represent each position fairly', body: 'A useful comparison names the school or scholar, the primary sources relied upon, the reasoning and the scope of the conclusion. Distinguish a reported consensus from a majority view or a disagreement. Do not claim consensus without a qualified, specific source.'),
      LessonSection(heading: 'Respect diversity without erasing it', body: 'Islamic history includes multiple jurisprudential traditions. Their presence is not permission for an app to issue a ruling or rank communities. DEEN will not publish a school comparison until the references, translation rights and qualified review are recorded.'),
    ],
    sources: [ammanSource, const DeenSource(title: 'Cornell University Library', reference: 'Islamic Law Online and Islamic-studies resources', url: 'https://guides.library.cornell.edu/IslamSoutheastAsia/IslamDatabases', kind: 'Research guide')],
    tags: ['madhhab', 'fiqh', 'ikhtilaf', 'schools', 'consensus'],
  ),
];

List<Lesson> searchLessons(String query, {String? category}) {
  final q = normalizeSearchText(query);
  return lessons.where((lesson) {
    final matchesQuery = q.isEmpty || lesson.searchableTextNormalized.contains(q);
    final matchesCategory = category == null || category == 'All' || lesson.category == category;
    return matchesQuery && matchesCategory;
  }).toList(growable: false);
}

String reviewLabel(ReviewState state) => switch (state) {
      ReviewState.editorialDraft => 'Editorial draft',
      ReviewState.sourceChecked => 'Sources checked',
      ReviewState.scholarReviewPending => 'Scholar review pending',
    };

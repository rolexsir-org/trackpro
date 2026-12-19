import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'deen/content.dart';
import 'deen/content_rights.dart';
import 'deen/languages.dart';
import 'deen/library_state.dart';
import 'deen/quran_verses.dart';
import 'deen/search_normalization.dart';
import 'deen/learning_paths.dart';

const _emerald = Color(0xFF166A52);
const _ink = Color(0xFF202722);
const _muted = Color(0xFF66716A);
const _paper = Color(0xFFF7F6F0);
const _line = Color(0xFFE5E5DC);

Color _secondary(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFADB7B0)
    : _muted;

Future<void> runDeenApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DeenBootstrap());
}

class DeenBootstrap extends StatefulWidget {
  const DeenBootstrap({super.key});

  @override
  State<DeenBootstrap> createState() => _DeenBootstrapState();
}

class _DeenBootstrapState extends State<DeenBootstrap> {
  late Future<DeenLibraryState> _loading;

  @override
  void initState() {
    super.initState();
    _loading = _load();
  }

  Future<DeenLibraryState> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final library = DeenLibraryState(preferences);
    await library.load();
    return library;
  }

  void _retry() => setState(() => _loading = _load());

  @override
  Widget build(BuildContext context) => FutureBuilder<DeenLibraryState>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _StartupMessage(onRetry: _retry, failed: true);
          if (!snapshot.hasData) return const _StartupMessage(failed: false);
          return ChangeNotifierProvider.value(value: snapshot.data!, child: const DeenApp());
        },
      );
}

class _StartupMessage extends StatelessWidget {
  const _StartupMessage({required this.failed, this.onRetry});
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        home: Scaffold(
          body: SafeArea(child: Center(child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('DEEN', style: TextStyle(color: _emerald, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 4)),
              const SizedBox(height: 18),
              if (!failed) const CircularProgressIndicator(),
              if (failed) ...[
                const Icon(Icons.storage_rounded, color: _emerald, size: 30),
                const SizedBox(height: 14),
                const Text('Your local library could not open.', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                const Text('No learning data was changed. Check your device and try again.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.45)),
                const SizedBox(height: 16),
                FilledButton(onPressed: onRetry, child: const Text('Try again')),
              ],
            ]),
          ))),
        ),
      );
}

class DeenApp extends StatelessWidget {
  const DeenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<DeenLibraryState>().darkMode;
    return MaterialApp(
      title: 'DEEN — Islamic learning, with care',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const DeenShell(),
    );
  }
}

ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _emerald,
      brightness: brightness,
      surface: dark ? const Color(0xFF171C19) : _paper,
    ),
    scaffoldBackgroundColor: dark ? const Color(0xFF171C19) : _paper,
    fontFamily: 'Inter',
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(backgroundColor: base.scaffoldBackgroundColor, surfaceTintColor: Colors.transparent),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      backgroundColor: dark ? const Color(0xFF171C19) : _paper,
      indicatorColor: dark ? const Color(0xFF224638) : const Color(0xFFE3EEE8),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
        fontSize: 11,
        fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
      )),
    ),
    dividerTheme: DividerThemeData(color: dark ? const Color(0xFF303A34) : _line, thickness: 1, space: 1),
    textTheme: base.textTheme.apply(
      bodyColor: dark ? const Color(0xFFE8ECE8) : _ink,
      displayColor: dark ? const Color(0xFFF4F5F2) : _ink,
    ),
  );
}

class DeenShell extends StatefulWidget {
  const DeenShell({super.key});

  @override
  State<DeenShell> createState() => _DeenShellState();
}

class _DeenShellState extends State<DeenShell> {
  int _index = 0;
  String _query = '';

  void _openLesson(Lesson lesson) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => LessonPage(lesson: lesson),
      ));

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(onOpen: _openLesson, onExplore: () => setState(() => _index = 1)),
      LearnPage(query: _query, onQueryChanged: (value) => setState(() => _query = value), onOpen: _openLesson),
      QuranPage(query: _query, onQueryChanged: (value) => setState(() => _query = value)),
      HadithPage(query: _query, onQueryChanged: (value) => setState(() => _query = value)),
      LibraryPage(query: _query, onQueryChanged: (value) => setState(() => _query = value), onOpen: _openLesson),
    ];
    return Scaffold(
      body: SafeArea(top: true, bottom: false, child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'Learn'),
          NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories), label: 'Quran'),
          NavigationDestination(icon: Icon(Icons.format_quote_outlined), selectedIcon: Icon(Icons.format_quote_rounded), label: 'Hadith'),
          NavigationDestination(icon: Icon(Icons.library_books_outlined), selectedIcon: Icon(Icons.library_books), label: 'Library'),
        ],
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.children, this.maxWidth = 760});
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(padding: const EdgeInsets.fromLTRB(22, 16, 22, 36), children: children),
        ),
      );
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, {this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: TextStyle(
        fontSize: 10.5, letterSpacing: 1.45, fontWeight: FontWeight.w700,
        color: color ?? (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF9BB5A7) : _muted),
      ));
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing, this.onTap});
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 20, letterSpacing: -.5, fontWeight: FontWeight.w600))),
        if (trailing != null) TextButton(onPressed: onTap, child: Text(trailing!)),
      ]);
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpen, required this.onExplore});
  final ValueChanged<Lesson> onOpen;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final libraryState = context.watch<DeenLibraryState>();
    final next = lessons.firstWhere((lesson) => !libraryState.isCompleted(lesson.id), orElse: () => lessons.first);
    return _PageFrame(children: [
      Row(children: [
        const Expanded(child: _Eyebrow('A place to learn, thoughtfully')),
        IconButton(tooltip: 'Settings and language', onPressed: () => _showSettings(context), icon: const Icon(Icons.tune_rounded)),
      ]),
      const SizedBox(height: 16),
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1F342B) : const Color(0xFFEAF0E9),
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          const Positioned.fill(child: CustomPaint(painter: _GeometryPainter())),
          Padding(padding: const EdgeInsets.fromLTRB(22, 24, 22, 23), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('DEEN', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 4, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFB8D6C2) : _emerald)),
            const SizedBox(height: 25),
            const Text('Knowledge that\nstarts with care.', style: TextStyle(fontSize: 32, height: 1.08, letterSpacing: -1.4, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text('A growing library for learning, reflection and reliable references.', style: TextStyle(fontSize: 14, height: 1.55, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFC2CEC6) : const Color(0xFF4F6055))),
            const SizedBox(height: 21),
            FilledButton.icon(onPressed: onExplore, icon: const Icon(Icons.arrow_forward_rounded, size: 18), label: const Text('Explore learning paths')),
          ])),
        ]),
      ),
      const SizedBox(height: 27),
      const _Eyebrow('Your learning, on this device'),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: _ProgressStat(value: '${libraryState.visibleCompletedCount}', label: 'lessons read')),
        const SizedBox(width: 10),
        Expanded(child: _ProgressStat(value: '${libraryState.visibleBookmarkCount}', label: 'saved for later')),
      ]),
      if (libraryState.saveFailed) const _LocalSaveWarning(),
      const SizedBox(height: 27),
      _SectionTitle('Pick up where you are', trailing: 'Learning paths', onTap: onExplore),
      const SizedBox(height: 4),
      Text('A short, source-led introduction. You can read at your own pace.', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFADB7B0) : _muted, height: 1.45, fontSize: 13)),
      const SizedBox(height: 13),
      _LessonRow(lesson: next, onTap: () => onOpen(next), showCategory: true),
      const SizedBox(height: 26),
      const _SectionTitle('Explore the library'),
      const SizedBox(height: 12),
      _TopicRow(icon: Icons.auto_stories_outlined, title: 'Quran study', detail: 'References, reading method and source notes', onTap: () => _openTab(context, 2)),
      _TopicRow(icon: Icons.format_quote_outlined, title: 'Hadith literacy', detail: 'Collections, grading and context', onTap: () => _openTab(context, 3)),
      _TopicRow(icon: Icons.balance_outlined, title: 'Scholarly differences', detail: 'Read positions in context and with care', onTap: () => onOpen(lessons.firstWhere((item) => item.id == 'difference-of-opinion'))),
      const SizedBox(height: 24),
      const _IntegrityNote(),
    ]);
  }
}

void _openTab(BuildContext context, int index) {
  final shell = context.findAncestorStateOfType<_DeenShellState>();
  shell?.setState(() => shell._index = index);
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w600, letterSpacing: -.5)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: _secondary(context))),
        ]),
      );
}

class LearnPage extends StatefulWidget {
  const LearnPage({super.key, required this.query, required this.onQueryChanged, required this.onOpen});
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<Lesson> onOpen;
  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  String _category = 'All';
  static const _categories = ['All', 'Belief', 'Worship', 'Ethics', 'Qur’an study', 'Hadith study', 'Seerah', 'Everyday knowledge', 'Study skills'];

  @override
  Widget build(BuildContext context) {
    final filtered = searchLessons(widget.query, category: _category);
    return _PageFrame(children: [
      const _Eyebrow('Learn · guided pathways'),
      const SizedBox(height: 7),
      const Text('Build understanding\none step at a time.', style: TextStyle(fontSize: 30, height: 1.1, letterSpacing: -1, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text('Ten short introductory modules. Every lesson names its references and shows its review status.', style: TextStyle(fontSize: 14, height: 1.5, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFADB7B0) : _muted)),
      const SizedBox(height: 17),
      _SearchField(value: widget.query, onChanged: widget.onQueryChanged, hint: 'Search topics, references, words…'),
      const SizedBox(height: 13),
      SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, children: _categories.map((value) => Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(label: Text(value), selected: value == _category, onSelected: (_) => setState(() => _category = value)),
          )).toList())),
      const SizedBox(height: 12),
      Text('${filtered.length} lessons', style: TextStyle(fontSize: 12, color: _secondary(context))),
      const SizedBox(height: 16),
      const _SectionTitle('Suggested learning paths'),
      const SizedBox(height: 5),
      Text('A suggested sequence through the existing lessons—not a required syllabus or ruling.', style: TextStyle(fontSize: 12, height: 1.45, color: _secondary(context))),
      const SizedBox(height: 7),
      for (final path in learningPaths) _LearningPathCard(
        path: path,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LearningPathPage(path: path))),
      ),
      const SizedBox(height: 14),
      const _SectionTitle('All lessons'),
      const SizedBox(height: 5),
      if (filtered.isEmpty) const _EmptySearch() else ...filtered.map((lesson) => _LessonRow(lesson: lesson, onTap: () => widget.onOpen(lesson), showCategory: true)),
    ]);
  }
}

class _LearningPathCard extends StatelessWidget {
  const _LearningPathCard({required this.path, required this.onTap});
  final LearningPath path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final libraryState = context.watch<DeenLibraryState>();
    final completed = path.lessonIds.where(libraryState.isCompleted).length;
    final progress = path.lessonIds.isEmpty ? 0.0 : completed / path.lessonIds.length;
    return Card(
      margin: const EdgeInsets.only(top: 7),
      elevation: 0,
      color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF202923) : const Color(0xFFEFF2EC),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(path.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              const Icon(Icons.arrow_forward_rounded, size: 18),
            ]),
            const SizedBox(height: 5),
            Text(path.description, style: TextStyle(fontSize: 12, height: 1.4, color: _secondary(context))),
            const SizedBox(height: 11),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: progress, minHeight: 5, backgroundColor: Theme.of(context).dividerColor),
            ),
            const SizedBox(height: 6),
            Text('$completed of ${path.lessonIds.length} lessons · about ${path.estimatedMinutes} minutes', style: TextStyle(fontSize: 11, color: _secondary(context))),
          ]),
        ),
      ),
    );
  }
}

class LearningPathPage extends StatelessWidget {
  const LearningPathPage({super.key, required this.path});
  final LearningPath path;

  @override
  Widget build(BuildContext context) {
    final libraryState = context.watch<DeenLibraryState>();
    final pathLessons = path.orderedLessons;
    final remaining = pathLessons.where((lesson) => !libraryState.isCompleted(lesson.id)).toList();
    final Lesson? next = remaining.isEmpty ? null : remaining.first;
    final completed = pathLessons.where((lesson) => libraryState.isCompleted(lesson.id)).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Learning path', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
      body: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.fromLTRB(22, 14, 22, 36), children: [
          const _Eyebrow('Suggested study sequence'),
          const SizedBox(height: 8),
          Text(path.title, style: const TextStyle(fontSize: 30, height: 1.12, letterSpacing: -1, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Text(path.description, style: TextStyle(fontSize: 14, height: 1.55, color: _secondary(context))),
          const SizedBox(height: 13),
          Text('This editorial order is optional. Each lesson names its own references and review status; the path itself is not religious guidance.', style: TextStyle(fontSize: 12, height: 1.5, color: _secondary(context))),
          const SizedBox(height: 17),
          LinearProgressIndicator(value: pathLessons.isEmpty ? 0 : completed / pathLessons.length, minHeight: 6),
          const SizedBox(height: 7),
          Text('$completed of ${pathLessons.length} lessons read · about ${path.estimatedMinutes} minutes', style: TextStyle(fontSize: 12, color: _secondary(context))),
          const SizedBox(height: 18),
          if (next != null) FilledButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonPage(lesson: next))),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(completed == 0 ? 'Start this path' : 'Continue this path'),
          ),
          if (next == null) const _InlineEmpty('You have marked every lesson in this path as read. Revisit any step below at your own pace.'),
          const SizedBox(height: 13),
          const _SectionTitle('Path steps'),
          const SizedBox(height: 5),
          for (var index = 0; index < pathLessons.length; index++)
            _PathStepTile(number: index + 1, lesson: pathLessons[index], completed: libraryState.isCompleted(pathLessons[index].id)),
          const SizedBox(height: 15),
          const _IntegrityNote(),
        ]),
      )),
    );
  }
}

class _PathStepTile extends StatelessWidget {
  const _PathStepTile({required this.number, required this.lesson, required this.completed});
  final int number;
  final Lesson lesson;
  final bool completed;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(side: BorderSide(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: completed ? const Color(0xFFE3EEE8) : Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: completed ? _emerald : _secondary(context),
            child: completed ? const Icon(Icons.check_rounded) : Text('$number'),
          ),
          title: Text(lesson.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: Text('${lesson.category} · ${lesson.readMinutes} min · ${reviewLabel(lesson.state)}'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonPage(lesson: lesson))),
        ),
      );
}

class QuranPage extends StatelessWidget {
  const QuranPage({super.key, required this.query, required this.onQueryChanged});
  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final term = normalizeSearchText(query);
    final verses = quranVerses.where((verse) => term.isEmpty || verse.searchableText.contains(term)).toList();
    final references = <({Lesson lesson, String reference})>[
      for (final lesson in lessons)
        for (final reference in lesson.quranReferences)
          (lesson: lesson, reference: reference),
    ].where((item) => term.isEmpty || normalizeSearchText('${item.reference} ${item.lesson.title} ${item.lesson.summary}').contains(term)).toList();
    return _PageFrame(children: [
      const _Eyebrow('Quran · source-aware study'),
      const SizedBox(height: 7),
      const Text('Read the source.\nKeep the layers clear.', style: TextStyle(fontSize: 29, height: 1.1, letterSpacing: -1, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      const _IntegrityNote(),
      const SizedBox(height: 20),
      _SearchField(value: query, onChanged: onQueryChanged, hint: 'Search Arabic, topic or reference…'),
      const SizedBox(height: 22),
      const _SectionTitle('Selected Arabic verses'),
      const SizedBox(height: 5),
      Text('Verbatim Arabic excerpts from the linked Tanzil Navigator pages · no translation included. This is not a complete Quran edition.', style: TextStyle(fontSize: 12, height: 1.45, color: _secondary(context))),
      const SizedBox(height: 8),
      if (verses.isEmpty && references.isEmpty) const _EmptySearch(),
      for (final verse in verses) _QuranVersePanel(verse: verse),
      const SizedBox(height: 20),
      const _SectionTitle('Study references'),
      const SizedBox(height: 5),
      Text('References are discovery aids, not a substitute for reading the full passage and its context.', style: TextStyle(fontSize: 13, height: 1.45, color: _secondary(context))),
      const SizedBox(height: 8),
      for (final item in references) _ReferenceRow(
        title: item.reference,
        detail: item.lesson.title,
        onTap: () => _openExternal(context, _referenceUri(item.reference, 'https://quran.com')),
        trailing: Icons.open_in_new_rounded,
      ),
      const SizedBox(height: 16),
      _SourceLink(source: tanzilSource),
      _SourceLink(source: quranFoundation),
      Text('Attribution: Quran text courtesy of the Tanzil Project. Used verbatim under CC BY 3.0; text must not be changed. The required notice is bundled at assets/quran/TANZIL-NOTICE.txt. Translations and tafsir are not reproduced because their reuse rights are separate.', style: TextStyle(fontSize: 11.5, height: 1.55, color: _secondary(context))),
    ]);
  }
}

class HadithPage extends StatelessWidget {
  const HadithPage({super.key, required this.query, required this.onQueryChanged});
  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final term = normalizeSearchText(query);
    final found = lessons.where((lesson) => lesson.hadithReferences.isNotEmpty &&
        (term.isEmpty || lesson.searchableTextNormalized.contains(term))).toList();
    return _PageFrame(children: [
      const _Eyebrow('Hadith · reference and method'),
      const SizedBox(height: 7),
      const Text('A report needs\nits full context.', style: TextStyle(fontSize: 30, height: 1.1, letterSpacing: -1, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      const _IntegrityNote(),
      const SizedBox(height: 20),
      _SearchField(value: query, onChanged: onQueryChanged, hint: 'Search collections, grading, references…'),
      const SizedBox(height: 21),
      const _SectionTitle('Study guides'),
      const SizedBox(height: 5),
      if (found.isEmpty) const _EmptySearch() else ...found.map((lesson) => _LessonRow(lesson: lesson, onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonPage(lesson: lesson))), showCategory: true)),
      const SizedBox(height: 23),
      const _SectionTitle('Reference collections'),
      const SizedBox(height: 8),
      _ReferenceRow(title: 'Sahih al-Bukhari', detail: 'Collection reference · Arabic and translations at source', onTap: () => _openExternal(context, Uri.parse('https://sunnah.com/bukhari'))),
      _ReferenceRow(title: 'Sahih Muslim', detail: 'Collection reference · edition numbering may differ', onTap: () => _openExternal(context, Uri.parse('https://sunnah.com/muslim'))),
      _ReferenceRow(title: 'Other hadith collections', detail: 'Browse the publisher’s collection index', onTap: () => _openExternal(context, Uri.parse('https://sunnah.com'))),
      const SizedBox(height: 12),
      _SourceLink(source: sunnahSource),
      Text('DEEN does not reproduce hadith text, translations or a copied grading database. A source listing is not a claim that DEEN has permission to redistribute it.', style: TextStyle(fontSize: 12, height: 1.55, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFADB7B0) : _muted)),
    ]);
  }
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key, required this.query, required this.onQueryChanged, required this.onOpen});
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<Lesson> onOpen;

  @override
  Widget build(BuildContext context) {
    final libraryState = context.watch<DeenLibraryState>();
    final result = searchLessons(query);
    final saved = lessons.where((item) => libraryState.isBookmarked(item.id)).toList();
    final started = lessons.where((item) => libraryState.isCompleted(item.id)).toList();
    return _PageFrame(children: [
      const _Eyebrow('Library · your reading desk'),
      const SizedBox(height: 7),
      const Text('Keep what matters\nclose at hand.', style: TextStyle(fontSize: 30, height: 1.1, letterSpacing: -1, fontWeight: FontWeight.w600)),
      const SizedBox(height: 14),
      _SearchField(value: query, onChanged: onQueryChanged, hint: 'Search every lesson and reference…'),
      if (libraryState.saveFailed) const _LocalSaveWarning(),
      const SizedBox(height: 21),
      if (query.trim().isEmpty) ...[
        _SectionTitle('Saved for later', trailing: '${saved.length}'),
        const SizedBox(height: 5),
        if (saved.isEmpty) const _InlineEmpty('Bookmarks stay private on this device. Save a lesson to find it here.') else ...saved.map((lesson) => _LessonRow(lesson: lesson, onTap: () => onOpen(lesson))),
        const SizedBox(height: 23),
        _SectionTitle('Reading progress', trailing: '${started.length} of ${lessons.length}'),
        const SizedBox(height: 5),
        if (started.isEmpty) const _InlineEmpty('Your progress is optional and stored only on this device.') else ...started.map((lesson) => _LessonRow(lesson: lesson, onTap: () => onOpen(lesson))),
        const SizedBox(height: 23),
        const _SectionTitle('About this library'),
        const SizedBox(height: 5),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ContentRegisterPage())),
          child: const _GovernancePanel(),
        ),
        const SizedBox(height: 23),
        const _SectionTitle('Preferences & privacy'),
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Dark reading theme'), subtitle: const Text('A softer low-light palette'), value: libraryState.darkMode, onChanged: (value) => libraryState.setDarkMode(value)),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.language_rounded), title: const Text('Language'), subtitle: const Text('English only · no translations available yet'), onTap: () => _showLanguage(context)),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.delete_outline_rounded), title: const Text('Clear bookmarks and reading progress'), onTap: () => _confirmClear(context)),
        Text('Free to use. No ads, account, subscription, or tracking. Search and saved learning data stay on this device.', style: TextStyle(fontSize: 12, height: 1.5, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFADB7B0) : _muted)),
      ] else ...[
        Text('${result.length} results', style: TextStyle(fontSize: 12, color: _secondary(context))),
        const SizedBox(height: 6),
        if (result.isEmpty) const _EmptySearch() else ...result.map((lesson) => _LessonRow(lesson: lesson, onTap: () => onOpen(lesson), showCategory: true)),
      ],
    ]);
  }
}

class LessonPage extends StatelessWidget {
  const LessonPage({super.key, required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('DEEN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2)),
        actions: [
          Consumer<DeenLibraryState>(builder: (context, libraryState, _) => IconButton(
                tooltip: libraryState.isBookmarked(lesson.id) ? 'Remove bookmark' : 'Save lesson',
                onPressed: () async {
                  await libraryState.toggleBookmark(lesson.id);
                  if (libraryState.saveFailed && context.mounted) _message(context, 'Bookmark was not saved. Your previous data is unchanged.');
                },
                icon: Icon(libraryState.isBookmarked(lesson.id) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
              )),
        ],
      ),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: ListView(padding: const EdgeInsets.fromLTRB(23, 10, 23, 36), children: [
        _Eyebrow('${lesson.category}  ·  ${lesson.level}  ·  ${lesson.readMinutes} min'),
        const SizedBox(height: 9),
        Text(lesson.title, style: const TextStyle(fontSize: 32, height: 1.12, fontWeight: FontWeight.w600, letterSpacing: -1.1)),
        const SizedBox(height: 9),
        Text(lesson.subtitle, style: TextStyle(fontSize: 15, height: 1.5, color: dark ? const Color(0xFFADB7B0) : _muted)),
        const SizedBox(height: 16),
        _ReviewBadge(state: lesson.state),
        const SizedBox(height: 22),
        Text(lesson.summary, style: const TextStyle(fontSize: 16, height: 1.65, fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
        for (final section in lesson.sections) ...[
          Text(section.heading, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -.35)),
          const SizedBox(height: 8),
          Text(section.body, style: TextStyle(fontSize: 15, height: 1.75, color: dark ? const Color(0xFFD3DAD4) : const Color(0xFF424C45))),
          const SizedBox(height: 21),
        ],
        if (lesson.quranReferences.isNotEmpty) ...[
          const _SectionTitle('Quran references'),
          const SizedBox(height: 5),
          for (final ref in lesson.quranReferences) _ReferenceRow(title: ref, detail: 'Open the full passage at Quran.com', onTap: () => _openExternal(context, _referenceUri(ref, 'https://quran.com'))),
          const SizedBox(height: 15),
        ],
        if (lesson.hadithReferences.isNotEmpty) ...[
          const _SectionTitle('Hadith references'),
          const SizedBox(height: 5),
          for (final ref in lesson.hadithReferences) _ReferenceRow(title: ref, detail: 'Reference only · source editions may number differently', onTap: () => _openExternal(context, _hadithUri(ref))),
          const SizedBox(height: 15),
        ],
        const _SectionTitle('Sources & further study'),
        const SizedBox(height: 5),
        for (final source in lesson.sources) _SourceLink(source: source),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _Eyebrow('Editorial record'),
          const SizedBox(height: 7),
          Text('Version ${lesson.version} · ${reviewLabel(lesson.state)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 4),
          Text('This editorial explanation has not been approved by a scholar. It is not a fatwa or a substitute for qualified teaching. Source editions and reuse rights are tracked separately.', style: TextStyle(fontSize: 12, height: 1.5, color: dark ? const Color(0xFFADB7B0) : _muted)),
        ])),
        const SizedBox(height: 20),
        Consumer<DeenLibraryState>(builder: (context, libraryState, _) => Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () async {
                    await libraryState.setCompleted(lesson.id, !libraryState.isCompleted(lesson.id));
                    if (libraryState.saveFailed && context.mounted) _message(context, 'Reading progress was not saved. Your previous data is unchanged.');
                  },
                  icon: Icon(libraryState.isCompleted(lesson.id) ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
                  label: Text(libraryState.isCompleted(lesson.id) ? 'Mark as still in progress' : 'Mark this lesson read'),
                ),
              ),
              if (libraryState.saveFailed) const _LocalSaveWarning(),
            ])),
      ]))),
    );
  }
}

class ContentRegisterPage extends StatelessWidget {
  const ContentRegisterPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Content register', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(padding: const EdgeInsets.fromLTRB(22, 12, 22, 34), children: [
              const _Eyebrow('Editorial record · bundled library'),
              const SizedBox(height: 8),
              const Text('Sources, versions and review status.', style: TextStyle(fontSize: 27, height: 1.15, letterSpacing: -.8, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text('This register makes provenance visible. It is not a hosted CMS: there are no reviewer accounts, approval controls, server-side audit log or content updates. Nothing in the app can mark a lesson approved.', style: TextStyle(fontSize: 13, height: 1.55, color: _secondary(context))),
              const SizedBox(height: 18),
              const _SectionTitle('Required publication sequence'),
              const SizedBox(height: 8),
              const _WorkflowStep(number: '01', title: 'Editorial draft', detail: 'Separate source text, translation and DEEN explanation.'),
              const _WorkflowStep(number: '02', title: 'Source and rights checks', detail: 'Verify exact edition, citation, attribution, reuse terms and update rules.'),
              const _WorkflowStep(number: '03', title: 'Qualified human review', detail: 'Record reviewer, tradition, language, scope, version and date.'),
              const _WorkflowStep(number: '04', title: 'Publish and preserve history', detail: 'Release only the reviewed version; keep a correction and removal trail.'),
              const SizedBox(height: 20),
              const _SectionTitle('Bundled lesson records'),
              const SizedBox(height: 6),
              for (final lesson in lessons) _RegisterLesson(lesson: lesson),
              const SizedBox(height: 12),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Independent review records · 10 pending', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text('No qualified reviewer is assigned; these are not approvals or endorsements.'),
                children: [for (final review in pendingLessonReviews) _PendingReviewTile(record: review)],
              ),
              const SizedBox(height: 12),
              Text('No earlier version history or external reviewer approval is represented in this app.', style: TextStyle(fontSize: 12, height: 1.55, color: _secondary(context))),
              const SizedBox(height: 22),
              const _SectionTitle('Source rights register'),
              const SizedBox(height: 5),
              Text('Permission is edition- and use-specific. “Link only” and “permission required” records are not app distribution grants.', style: TextStyle(fontSize: 12, height: 1.5, color: _secondary(context))),
              const SizedBox(height: 4),
              for (final record in contentRightsRegistry) _RightsRecordTile(record: record),
              const SizedBox(height: 12),
              Text('Full terms, sources and limitations are documented in docs/RESEARCH.md and docs/CONTENT_WORKFLOW.md in the source repository. This register is not legal advice.', style: TextStyle(fontSize: 12, height: 1.55, color: _secondary(context))),
            ]),
          ),
        ),
      );
}

class _PendingReviewTile extends StatelessWidget {
  const _PendingReviewTile({required this.record});
  final LessonReviewRecord record;

  @override
  Widget build(BuildContext context) {
    final lesson = lessons.firstWhere((item) => item.id == record.lessonId);
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.pending_outlined, size: 19, color: Color(0xFF80622B)),
      title: Text(lesson.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      subtitle: Text('Version ${record.version} · Pending · Reviewer: ${record.reviewer}\n${record.scope}', style: TextStyle(fontSize: 10.5, height: 1.4, color: _secondary(context))),
    );
  }
}

class _RightsRecordTile extends StatelessWidget {
  const _RightsRecordTile({required this.record});
  final ContentRightsRecord record;

  @override
  Widget build(BuildContext context) {
    final status = switch (record.status) {
      RightsStatus.cleared => 'Cleared · conditions apply',
      RightsStatus.conditional => 'Conditional · limited scope',
      RightsStatus.permissionRequired => 'Permission required',
      RightsStatus.linkOnly => 'Link/reference only',
      RightsStatus.unknown => 'Unknown · do not reproduce',
    };
    final kind = switch (record.kind) {
      ContentKind.quranArabic => 'Quran Arabic text',
      ContentKind.translation => 'Translation',
      ContentKind.tafsir => 'Tafsir',
      ContentKind.hadith => 'Hadith',
      ContentKind.recitation => 'Recitation audio',
      ContentKind.publication => 'Educational publication',
      ContentKind.editorialContent => 'DEEN editorial lessons',
      ContentKind.font => 'Font',
      ContentKind.interfaceAsset => 'App interface asset',
    };
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
      title: Text(record.source, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text('$kind · $status', style: const TextStyle(fontSize: 11)),
      children: [
        Align(alignment: Alignment.centerLeft, child: Text('Author / translator: ${record.authorOrTranslator}', style: TextStyle(fontSize: 11, height: 1.4, color: _secondary(context)))),
        Align(alignment: Alignment.centerLeft, child: Text('Edition: ${record.edition}', style: TextStyle(fontSize: 11, height: 1.4, color: _secondary(context)))),
        Align(alignment: Alignment.centerLeft, child: Text('Rights holder: ${record.rightsHolder}', style: TextStyle(fontSize: 11, height: 1.4, color: _secondary(context)))),
        Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(top: 5), child: Text(record.conditions, style: TextStyle(fontSize: 11, height: 1.45, color: _secondary(context))))),
        if (record.url != null)
          Align(alignment: Alignment.centerLeft, child: TextButton.icon(
            onPressed: () => _openExternal(context, Uri.parse(record.url!)),
            icon: const Icon(Icons.open_in_new_rounded, size: 15),
            label: const Text('Open source page'),
          )),
      ],
    );
  }
}

class _WorkflowStep extends StatelessWidget {
  const _WorkflowStep({required this.number, required this.title, required this.detail});
  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(number, style: const TextStyle(color: _emerald, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(detail, style: TextStyle(fontSize: 11.5, height: 1.45, color: _secondary(context))),
          ])),
        ]),
      );
}

class _RegisterLesson extends StatelessWidget {
  const _RegisterLesson({required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(13, 12, 10, 9),
        decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(lesson.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
            Text('v${lesson.version}', style: TextStyle(fontSize: 10, color: _secondary(context))),
          ]),
          const SizedBox(height: 4),
          Text('${lesson.category} · ${reviewLabel(lesson.state)}', style: TextStyle(fontSize: 11, color: _secondary(context))),
          const SizedBox(height: 4),
          for (final source in lesson.sources)
            InkWell(
              onTap: () => _openExternal(context, Uri.parse(source.url)),
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
                const Icon(Icons.open_in_new_rounded, size: 13, color: _emerald),
                const SizedBox(width: 7),
                Expanded(child: Text('${source.title} · ${source.reference}', style: const TextStyle(fontSize: 10.5, height: 1.35))),
              ])),
            ),
        ]),
      );
}

Uri _referenceUri(String reference, String base) {
  final match = RegExp(r"(\d+):(\d+)").firstMatch(reference);
  return match == null ? Uri.parse(base) : Uri.parse('$base/${match.group(1)}/${match.group(2)}');
}

Uri _hadithUri(String reference) {
  final lower = reference.toLowerCase();
  if (lower.contains('muslim 8')) return Uri.parse('https://sunnah.com/muslim:8a');
  if (lower.contains('muslim 16')) return Uri.parse('https://sunnah.com/muslim:16');
  return Uri.parse('https://sunnah.com');
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson, required this.onTap, this.showCategory = false});
  final Lesson lesson;
  final VoidCallback onTap;
  final bool showCategory;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 3, height: 49, decoration: BoxDecoration(color: _emerald.withValues(alpha: .65), borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (showCategory) ...[Text(lesson.category.toUpperCase(), style: TextStyle(fontSize: 9.5, letterSpacing: 1, color: _secondary(context), fontWeight: FontWeight.w700)), const SizedBox(height: 4)],
            Text(lesson.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -.2)),
            const SizedBox(height: 3),
            Text(lesson.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, height: 1.45, color: _secondary(context))),
            const SizedBox(height: 6),
            Text('${lesson.readMinutes} min  ·  ${reviewLabel(lesson.state)}', style: TextStyle(fontSize: 10.5, color: _secondary(context))),
          ])),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_ios_rounded, size: 13, color: _secondary(context)),
        ])),
      );
}

class _ReviewBadge extends StatelessWidget {
  const _ReviewBadge({required this.state});
  final ReviewState state;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF3B3424) : const Color(0xFFF1ECDC), borderRadius: BorderRadius.circular(7)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFF8B6B31)), const SizedBox(width: 6), Text(reviewLabel(state), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF80622B)))]),
      );
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.value, required this.onChanged, required this.hint});
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
        key: const ValueKey('global-search'),
        controller: _controller,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.search_rounded, size: 21),
          filled: true,
          fillColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF222925) : const Color(0xFFEFEEE8),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      );
}

class _QuranVersePanel extends StatelessWidget {
  const _QuranVersePanel({required this.verse});
  final QuranVerse verse;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 11),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(verse.reference, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _emerald))),
            IconButton(
              tooltip: 'Open Tanzil source',
              visualDensity: VisualDensity.compact,
              onPressed: () => _openExternal(context, Uri.parse(verse.sourceUrl)),
              icon: const Icon(Icons.open_in_new_rounded, size: 17),
            ),
          ]),
          Text(verse.topic, style: TextStyle(fontSize: 11.5, height: 1.4, color: _secondary(context))),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.rtl,
            child: SelectableText(
              verse.arabic,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 23,
                height: 2.0,
                fontFamily: 'NotoNaskhArabic',
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('Tanzil Project · linked Navigator verse text · CC BY 3.0', style: TextStyle(fontSize: 10, color: _secondary(context))),
        ]),
      );
}

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({required this.title, required this.detail, required this.onTap, this.trailing = Icons.arrow_forward_rounded});
  final String title;
  final String detail;
  final VoidCallback onTap;
  final IconData trailing;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(detail, style: TextStyle(fontSize: 11.5, height: 1.35, color: _secondary(context))),
        trailing: Icon(trailing, size: 17, color: _emerald),
        onTap: onTap,
      );
}

class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.source});
  final DeenSource source;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 1),
        dense: true,
        leading: const Icon(Icons.link_rounded, size: 18, color: _emerald),
        title: Text(source.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text('${source.kind} · ${source.reference}', style: TextStyle(fontSize: 11, height: 1.35, color: _secondary(context))),
        trailing: const Icon(Icons.open_in_new_rounded, size: 15),
        onTap: () => _openExternal(context, Uri.parse(source.url)),
      );
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.icon, required this.title, required this.detail, required this.onTap});
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 2),
        leading: Icon(icon, color: _emerald),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(detail, style: TextStyle(fontSize: 11.5, color: _secondary(context))),
        trailing: const Icon(Icons.arrow_forward_rounded, size: 16),
        onTap: onTap,
      );
}

class _IntegrityNote extends StatelessWidget {
  const _IntegrityNote();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(13)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.verified_outlined, color: _emerald, size: 19),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Source first. Authority is not implied.', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 5),
            Text('A small set of Quran Arabic excerpts is reproduced verbatim from Tanzil with attribution. No translation or Hadith text is reproduced. Lessons are editorial drafts, not scholar-approved guidance.', style: TextStyle(fontSize: 11.5, height: 1.5, color: _secondary(context))),
          ])),
        ]),
      );
}

class _GovernancePanel extends StatelessWidget {
  const _GovernancePanel();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF202824) : const Color(0xFFF0F0E9), borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Careful by design', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          Text('Each lesson has a version, source list and visible review state. Nothing in this preview has been approved by a scholar. Publication requires rights checks, a recorded editorial history and qualified review.', style: TextStyle(fontSize: 12, height: 1.55, color: _secondary(context))),
          const SizedBox(height: 9),
          const Text('Content versioning & review process', style: TextStyle(fontSize: 11, color: _emerald, fontWeight: FontWeight.w600)),
        ]),
      );
}

class _LocalSaveWarning extends StatelessWidget {
  const _LocalSaveWarning();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF3A2C23) : const Color(0xFFFFF1E6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'That change was not saved. Your previous local data is unchanged.',
          style: TextStyle(fontSize: 12, height: 1.4, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFF2C8A6) : const Color(0xFF7D3D0A)),
        ),
      );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(text, style: TextStyle(color: _secondary(context), fontSize: 12.5, height: 1.5)));
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch();
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Column(children: [Icon(Icons.search_off_rounded, color: _secondary(context)), const SizedBox(height: 8), Text('No matching lessons yet.', style: TextStyle(color: _secondary(context)))]));
}

class _GeometryPainter extends CustomPainter {
  const _GeometryPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = _emerald.withValues(alpha: .055)..style = PaintingStyle.stroke..strokeWidth = 1;
    final r = Rect.fromLTWH(size.width - 102, -34, 170, 170);
    for (var i = 0; i < 4; i++) {
      final inset = i * 22.0;
      final rect = r.deflate(inset);
      if (rect.width <= 0 || rect.height <= 0) continue;
      canvas.drawRect(rect, paint);
      final path = Path()..moveTo(rect.center.dx, rect.top)..lineTo(rect.right, rect.center.dy)..lineTo(rect.center.dx, rect.bottom)..lineTo(rect.left, rect.center.dy)..close();
      canvas.drawPath(path, paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<void> _openExternal(BuildContext context, Uri uri) async {
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) _message(context, 'This source could not be opened right now.');
  } catch (_) {
    if (context.mounted) _message(context, 'This source could not be opened right now. Check your connection and try again.');
  }
}

void _message(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

void _showSettings(BuildContext rootContext) {
  showModalBottomSheet<void>(
    context: rootContext,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Reading preferences', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: const Text('Language'),
            subtitle: const Text('English interface · more languages after human review'),
            onTap: () {
              Navigator.pop(sheetContext);
              _showLanguage(rootContext);
            },
          ),
          Consumer<DeenLibraryState>(builder: (context, libraryState, _) => SwitchListTile.adaptive(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark reading theme'),
                value: libraryState.darkMode,
                onChanged: libraryState.setDarkMode,
              )),
          const ListTile(
            leading: Icon(Icons.lock_outline_rounded),
            title: Text('Privacy by default'),
            subtitle: Text('No account, ads, tracking or network sync. Progress stays on this device.'),
          ),
        ]),
      ),
    ),
  );
}

void _showLanguage(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reading languages'),
        content: SizedBox(
          width: 380,
          height: 360,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('English is available. Planned languages remain unavailable until human translation and review are complete.'),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: deenLanguages.map((language) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(language.name),
                  subtitle: Text(switch (language.availability) {
                    LanguageAvailability.available => 'Interface and lessons available',
                    LanguageAvailability.planned => '${language.direction == TextDirection.rtl ? 'Right-to-left' : 'Left-to-right'} layout planned · no translation yet',
                    LanguageAvailability.researchOnly => 'Historical/liturgical script · research only',
                  }),
                  trailing: Text(switch (language.availability) {
                    LanguageAvailability.available => 'Available',
                    LanguageAvailability.planned => 'Planned',
                    LanguageAvailability.researchOnly => 'Research only',
                  }, style: TextStyle(
                    fontSize: 11,
                    color: language.availability == LanguageAvailability.available ? _emerald : _secondary(context),
                  )), 
                )).toList(),
              ),
            ),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );

Future<void> _confirmClear(BuildContext context) async {
  final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
        title: const Text('Clear local learning data?'),
        content: const Text('This removes saved lessons and reading progress from this device. It does not remove the library.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear data'))],
      ));
  if (ok == true && context.mounted) {
    final libraryState = context.read<DeenLibraryState>();
    await libraryState.clearLearningData();
    if (context.mounted) {
      _message(context, libraryState.saveFailed ? 'Could not clear all local learning data. Try again.' : 'Local learning data cleared.');
    }
  }
}

import 'content.dart';

/// Editorially sequenced routes through the existing source-linked lessons.
/// Order is a study suggestion, not a religious hierarchy or required syllabus.
class LearningPath {
  const LearningPath({required this.id, required this.title, required this.description, required this.lessonIds});

  final String id;
  final String title;
  final String description;
  final List<String> lessonIds;

  int get estimatedMinutes => lessonIds.fold<int>(0, (sum, id) {
        for (final lesson in lessons) {
          if (lesson.id == id) return sum + lesson.readMinutes;
        }
        return sum;
      });

  List<Lesson> get orderedLessons => [
        for (final id in lessonIds)
          for (final lesson in lessons)
            if (lesson.id == id) lesson,
      ];
}

const learningPaths = <LearningPath>[
  LearningPath(
    id: 'first-steps',
    title: 'First steps in learning',
    description: 'A gentle route through belief, the testimony of faith and the shared pillars of practice.',
    lessonIds: ['faith-foundations', 'witness-of-faith', 'five-pillars'],
  ),
  LearningPath(
    id: 'worship-and-care',
    title: 'Worship and daily care',
    description: 'Study prayer and purification with explicit reminders that practical details can differ by school and circumstance.',
    lessonIds: ['five-pillars', 'prayer-learning', 'purification', 'character-ethics'],
  ),
  LearningPath(
    id: 'reading-sources',
    title: 'Reading sources responsibly',
    description: 'Learn how to distinguish Quran text, translation, interpretation, hadith reports and historical reflection.',
    lessonIds: ['quran-reading', 'hadith-literacy', 'seerah-study', 'difference-of-opinion'],
  ),
];

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content.dart';

/// Stores optional lesson bookmarks, completion and display preference on this
/// device. The v1 keys remain the source of truth so an upgrade never discards
/// existing values. Unknown lesson IDs are retained but cannot be newly written.
class DeenLibraryState extends ChangeNotifier {
  DeenLibraryState(this._preferences);

  final SharedPreferences _preferences;
  static const _bookmarksKey = 'deen.bookmarks.v1';
  static const _completedKey = 'deen.completed.v1';
  static const _darkKey = 'deen.dark_mode.v1';

  static final Set<String> _knownLessonIds = lessons.map((lesson) => lesson.id).toSet();

  Set<String> _bookmarks = <String>{};
  Set<String> _completed = <String>{};
  bool _darkMode = false;
  bool _loaded = false;
  bool _saveFailed = false;
  Future<void> _writeQueue = Future<void>.value();

  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  Set<String> get completed => Set.unmodifiable(_completed);
  int get visibleBookmarkCount => _bookmarks.where(_knownLessonIds.contains).length;
  int get visibleCompletedCount => _completed.where(_knownLessonIds.contains).length;
  bool get darkMode => _darkMode;
  bool get loaded => _loaded;
  bool get saveFailed => _saveFailed;

  Future<void> load() async {
    if (_loaded) return;
    _bookmarks = (_preferences.getStringList(_bookmarksKey) ?? const <String>[]).toSet();
    _completed = (_preferences.getStringList(_completedKey) ?? const <String>[]).toSet();
    _darkMode = _preferences.getBool(_darkKey) ?? false;
    _loaded = true;
    notifyListeners();
  }

  bool isBookmarked(String id) => _bookmarks.contains(id);
  bool isCompleted(String id) => _completed.contains(id);

  bool _isWritableLesson(String id) => _loaded && id.isNotEmpty && _knownLessonIds.contains(id);

  Future<bool> toggleBookmark(String id) {
    if (!_isWritableLesson(id)) return Future<bool>.value(false);
    return _enqueue(() async {
      final next = Set<String>.of(_bookmarks);
      if (!next.add(id)) next.remove(id);
      if (!await _preferences.setStringList(_bookmarksKey, next.toList()..sort())) return false;
      _bookmarks = next;
      return true;
    });
  }

  Future<bool> setCompleted(String id, bool value) {
    if (!_isWritableLesson(id)) return Future<bool>.value(false);
    return _enqueue(() async {
      final next = Set<String>.of(_completed);
      if (value) {
        next.add(id);
      } else {
        next.remove(id);
      }
      if (!await _preferences.setStringList(_completedKey, next.toList()..sort())) return false;
      _completed = next;
      return true;
    });
  }

  Future<bool> setDarkMode(bool value) => _enqueue(() async {
        if (!await _preferences.setBool(_darkKey, value)) return false;
        _darkMode = value;
        return true;
      });

  Future<bool> clearLearningData() => _enqueue(() async {
        final oldBookmarks = _preferences.getStringList(_bookmarksKey);
        final oldCompleted = _preferences.getStringList(_completedKey);
        final removedBookmarks = await _preferences.remove(_bookmarksKey);
        final removedCompleted = removedBookmarks && await _preferences.remove(_completedKey);
        if (removedBookmarks && removedCompleted) {
          _bookmarks.clear();
          _completed.clear();
          return true;
        }

        // If the two-key clear only partly succeeded, best-effort restore the
        // old values before reporting failure; the UI does not claim a wipe.
        if (oldBookmarks != null) await _preferences.setStringList(_bookmarksKey, oldBookmarks);
        if (oldCompleted != null) await _preferences.setStringList(_completedKey, oldCompleted);
        return false;
      });

  Future<bool> _enqueue(Future<bool> Function() mutation) {
    final result = Completer<bool>();
    _writeQueue = _writeQueue.then((_) async {
      var succeeded = false;
      try {
        succeeded = await mutation();
      } catch (_) {
        succeeded = false;
      }
      _saveFailed = !succeeded;
      notifyListeners();
      result.complete(succeeded);
    });
    return result.future;
  }
}

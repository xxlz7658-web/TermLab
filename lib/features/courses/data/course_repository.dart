import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';

class CourseCatalog {
  const CourseCatalog({
    required this.modules,
    required this.lessonsById,
    required this.lessonsByModule,
  });

  final List<CourseModuleMeta> modules;
  final Map<String, Lesson> lessonsById;
  final Map<String, List<Lesson>> lessonsByModule;

  List<Lesson> get allLessons => lessonsById.values.toList();
}

/// Loads built-in course manifest and lesson JSON assets.
class CourseRepository {
  CourseRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  CourseCatalog? _cached;

  Future<CourseCatalog> loadCatalog() async {
    if (_cached != null) return _cached!;

    final manifestStr = await _bundle.loadString('assets/courses/manifest.json');
    final manifest = CourseManifest.fromJson(
      jsonDecode(manifestStr) as Map<String, dynamic>,
    );

    final lessonsById = <String, Lesson>{};
    final lessonsByModule = <String, List<Lesson>>{};

    for (final module in manifest.modules) {
      final moduleLessons = <Lesson>[];
      for (final assetPath in module.lessonAssets) {
        final lessonStr = await _bundle.loadString(assetPath);
        final lesson = Lesson.fromJson(
          jsonDecode(lessonStr) as Map<String, dynamic>,
        );
        lessonsById[lesson.id] = lesson;
        moduleLessons.add(lesson);
      }
      lessonsByModule[module.id] = moduleLessons;
    }

    _cached = CourseCatalog(
      modules: manifest.modules,
      lessonsById: lessonsById,
      lessonsByModule: lessonsByModule,
    );
    return _cached!;
  }

  Future<Lesson?> getLessonById(String lessonId) async {
    final catalog = await loadCatalog();
    return catalog.lessonsById[lessonId];
  }
}

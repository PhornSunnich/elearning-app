import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../courses/domain/entities/course_content.dart';
import '../../../courses/presentation/viewmodels/course_details_viewmodel.dart';
import 'lesson_progress_viewmodel.dart';

/// The first lesson of a course the student has not completed yet
/// (or the first lesson when everything is done). Null if the course has
/// no lessons.
final nextLessonProvider =
    FutureProvider.family<Lesson?, String>((ref, courseId) async {
  final content = await ref.watch(courseContentProvider(courseId).future);
  final progress = await ref.watch(courseProgressProvider(courseId).future);

  final lessons = content.modules.expand((m) => m.lessons).toList();
  if (lessons.isEmpty) return null;

  return lessons.firstWhere(
    (l) => !progress.isCompleted(l.id),
    orElse: () => lessons.first,
  );
});
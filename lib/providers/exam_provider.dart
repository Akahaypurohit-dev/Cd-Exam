import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api/api_service.dart';
import '../models/exam_model.dart';
import '../models/user_exam_model.dart';
import 'app_init_provider.dart';

/// All Exams Provider
/// Loads and caches the list of all available exams
final examsProvider = FutureProvider<List<Exam>>((ref) async {
  return await ApiService.getExams();
});

/// Specific Exam by Slug Provider
/// Creates a provider for a specific exam by slug
final examBySlugProvider =
    FutureProvider.family<Exam?, String>((ref, slug) async {
  // return await ApiService.getExamBySlug(slug);
  return null;
});

/// Current Exam Provider
/// Returns the current exam based on currentExamIdProvider
final currentExamProvider = FutureProvider<Exam?>((ref) async {
  final examId = ref.watch(currentExamIdProvider);

  if (examId == null) {
    return null;
  }

  try {
    // Try to find the exam in the cached list first
    final exams = await ref.watch(examsProvider.future);
    return exams.firstWhere(
      (exam) => exam.id == examId || exam.slug == examId,
      orElse: () => throw Exception('Exam not found'),
    );
  } catch (e) {
    return null;
  }
});

/// User Exam Context Provider
final userExamMeProvider = FutureProvider<UserExam?>((ref) async {
  return await ApiService.getUserExamMe();
});

/// User Subjects Provider
final userSubjectsProvider = FutureProvider<List<Subject>>((ref) async {
  return await ApiService.getUserSubjects();
});

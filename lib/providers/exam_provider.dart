import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api/api_service.dart';
import '../models/exam_model.dart';
import '../models/user_exam_model.dart';
import 'app_init_provider.dart';

/// All Exams Provider
/// Loads and caches the list of all available exams
final examsProvider = FutureProvider<List<Exam>>((ref) async {
  try {
    final userExam = await ref.watch(userExamMeProvider.future);
    if (userExam != null && userExam.examDetails != null) {
      return [userExam.examDetails!];
    }
  } catch (e) {}
  return [];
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

/// Assessment Completion Provider
/// Checks if the user has completed the assessment template
final assessmentCompletionProvider = FutureProvider<bool>((ref) async {
  final userExam = await ref.watch(userExamMeProvider.future);
  if (userExam == null || userExam.examDetails == null) {
    return false;
  }
  
  // Use the Template ID '69ab8b4165c494ac914a2c39' as the Single Source of Truth
  return await ApiService.checkIfAssessmentCompleted(
    examId: userExam.examDetails!.id,
    templateId: '69ab8b4165c494ac914a2c39',
  );
});


import '../models/models.dart';
import 'api_service.dart';

// ─────────────────────────────────────────────────────────────
// COURSES SERVICE
// ─────────────────────────────────────────────────────────────
class CoursesService {
  final _api = ApiService();

  Future<List<CourseModel>> getCourses() async {
    final res = await _api.get('/courses');
    if (res['success'] == true) {
      return (res['data'] as List).map((c) => CourseModel.fromJson(c)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> createCourse(Map<String, dynamic> body) =>
      _api.post('/courses', body);

  Future<Map<String, dynamic>> updateCourse(String id, Map<String, dynamic> body) =>
      _api.put('/courses/$id', body);

  Future<Map<String, dynamic>> deleteCourse(String id) =>
      _api.delete('/courses/$id');
}

// ─────────────────────────────────────────────────────────────
// ENROLLMENTS SERVICE
// ─────────────────────────────────────────────────────────────
class EnrollmentsService {
  final _api = ApiService();

  /// Student: get my enrollments + fee summary
  Future<EnrollmentSummary?> getMyEnrollments() async {
    final res = await _api.get('/enrollments/my');
    if (res['success'] == true) return EnrollmentSummary.fromJson(res);
    return null;
  }

  /// Admin: get all enrolled courses for a specific student
  Future<Map<String, dynamic>> getStudentEnrollments(String studentId) =>
      _api.get('/enrollments/student/$studentId');

  /// Enroll in a course
  Future<Map<String, dynamic>> enroll(String courseId) =>
      _api.post('/enrollments', {'courseId': courseId});

  /// Cancel enrollment
  Future<Map<String, dynamic>> cancelEnrollment(String enrollmentId) =>
      _api.delete('/enrollments/$enrollmentId');
}

// ─────────────────────────────────────────────────────────────
// STUDENTS SERVICE
// ─────────────────────────────────────────────────────────────
class StudentsService {
  final _api = ApiService();

  Future<List<StudentSummary>> getStudents() async {
    final res = await _api.get('/students');
    if (res['success'] == true) {
      return (res['data'] as List).map((s) => StudentSummary.fromJson(s)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> getStudentDetail(String id) =>
      _api.get('/students/$id');

  Future<Map<String, dynamic>> deleteStudent(String id) =>
      _api.delete('/students/$id');
}

// ─────────────────────────────────────────────────────────────
// PAYMENTS SERVICE
// ─────────────────────────────────────────────────────────────
class PaymentsService {
  final _api = ApiService();

  Future<List<PaymentModel>> getAllPayments() async {
    final res = await _api.get('/payments');
    if (res['success'] == true) {
      return (res['data'] as List).map((p) => PaymentModel.fromJson(p)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> getStudentPayments(String studentId) =>
      _api.get('/payments/student/$studentId');

  Future<Map<String, dynamic>> recordPayment({
    required String studentId,
    required double amount,
    String note = '',
  }) =>
      _api.post('/payments', {
        'studentId': studentId,
        'amount': amount,
        'note': note,
      });

  Future<Map<String, dynamic>> deletePayment(String id) =>
      _api.delete('/payments/$id');
}

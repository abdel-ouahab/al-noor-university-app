// ─────────────────────────────────────────────────────────────
// USER MODEL
// ─────────────────────────────────────────────────────────────
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'student',
        createdAt: json['createdAt'],
      );

  bool get isAdmin => role == 'admin';
}

// ─────────────────────────────────────────────────────────────
// COURSE MODEL
// ─────────────────────────────────────────────────────────────
class CourseModel {
  final String id;
  final String name;
  final String startDate;
  final String endDate;
  final double price;
  final int enrolledCount;
  final String? createdAt;

  CourseModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.price,
    this.enrolledCount = 0,
    this.createdAt,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        startDate: json['startDate'] ?? '',
        endDate: json['endDate'] ?? '',
        price: (json['price'] ?? 0).toDouble(),
        enrolledCount: json['enrolledCount'] ?? 0,
        createdAt: json['createdAt'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startDate': startDate,
        'endDate': endDate,
        'price': price,
      };
}

// ─────────────────────────────────────────────────────────────
// ENROLLMENT MODEL
// ─────────────────────────────────────────────────────────────
class EnrollmentModel {
  final String enrollmentId;
  final String enrolledAt;
  final CourseModel? course;

  EnrollmentModel({
    required this.enrollmentId,
    required this.enrolledAt,
    this.course,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) => EnrollmentModel(
        enrollmentId: json['enrollmentId'] ?? '',
        enrolledAt: json['enrolledAt'] ?? '',
        course: json['course'] != null ? CourseModel.fromJson(json['course']) : null,
      );
}

// ─────────────────────────────────────────────────────────────
// ENROLLMENT SUMMARY MODEL
// ─────────────────────────────────────────────────────────────
class EnrollmentSummary {
  final List<EnrollmentModel> enrollments;
  final double totalFees;
  final double totalPaid;
  final double remaining;
  final int totalCourses;

  EnrollmentSummary({
    required this.enrollments,
    required this.totalFees,
    required this.totalPaid,
    required this.remaining,
    required this.totalCourses,
  });

  factory EnrollmentSummary.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    final summaryRaw = data['summary'] ?? {};
    final enrollmentsRaw = data['enrollments'] as List? ?? [];

    return EnrollmentSummary(
      enrollments: enrollmentsRaw.map((e) => EnrollmentModel.fromJson(e)).toList(),
      totalFees: (summaryRaw['totalFees'] ?? 0).toDouble(),
      totalPaid: (summaryRaw['totalPaid'] ?? 0).toDouble(),
      remaining: (summaryRaw['remaining'] ?? 0).toDouble(),
      totalCourses: summaryRaw['totalCourses'] ?? 0,
    );
  }
}

// ─────────────────────────────────────────────────────────────
// PAYMENT MODEL
// ─────────────────────────────────────────────────────────────
class PaymentModel {
  final String id;
  final String studentId;
  final double amount;
  final String note;
  final String paidAt;
  final String? studentName;

  PaymentModel({
    required this.id,
    required this.studentId,
    required this.amount,
    required this.note,
    required this.paidAt,
    this.studentName,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
        id: json['id'] ?? '',
        studentId: json['studentId'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        note: json['note'] ?? '',
        paidAt: json['paidAt'] ?? '',
        studentName: json['studentName'],
      );
}

// ─────────────────────────────────────────────────────────────
// STUDENT SUMMARY (admin view)
// ─────────────────────────────────────────────────────────────
class StudentSummary {
  final String id;
  final String name;
  final String email;
  final int enrolledCoursesCount;
  final double totalFees;
  final double totalPaid;
  final double remaining;

  StudentSummary({
    required this.id,
    required this.name,
    required this.email,
    required this.enrolledCoursesCount,
    required this.totalFees,
    required this.totalPaid,
    required this.remaining,
  });

  factory StudentSummary.fromJson(Map<String, dynamic> json) => StudentSummary(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        enrolledCoursesCount: json['enrolledCoursesCount'] ?? 0,
        totalFees: (json['totalFees'] ?? 0).toDouble(),
        totalPaid: (json['totalPaid'] ?? 0).toDouble(),
        remaining: (json['remaining'] ?? 0).toDouble(),
      );
}

class QuizResult {
  final String studentName;
  final String subject;
  final String topic;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int timeTaken;
  final DateTime date;

  QuizResult({
    required this.studentName,
    required this.subject,
    required this.topic,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.timeTaken,
    required this.date,
  });

  double get percentage => (correctAnswers / totalQuestions) * 100;

  String get grade {
    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B';
    if (percentage >= 60) return 'C';
    if (percentage >= 50) return 'D';
    return 'F';
  }
}

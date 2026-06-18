class QuizQuestion {
  final String id;
  final String subject;
  final String topic;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final int timeInSeconds;

  QuizQuestion({
    required this.id,
    required this.subject,
    required this.topic,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.timeInSeconds,
  });
}

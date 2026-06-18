import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quiz_question.dart';

class QuizService {
  static List<QuizQuestion> allQuestions = [];
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _loadQuestions();
    if (allQuestions.isEmpty) {
      _addSampleQuestions();
      await _saveQuestions();
    }
  }

  static void _addSampleQuestions() {
    allQuestions = [
      QuizQuestion(
        id: '1',
        subject: 'Mathematics',
        topic: 'Algebra',
        question: 'What is the value of x in: 2x + 5 = 13?',
        options: ['x = 3', 'x = 4', 'x = 5', 'x = 6'],
        correctAnswerIndex: 1,
        timeInSeconds: 30,
      ),
      QuizQuestion(
        id: '2',
        subject: 'Mathematics',
        topic: 'Algebra',
        question: 'Solve: 3x - 7 = 14',
        options: ['x = 5', 'x = 6', 'x = 7', 'x = 8'],
        correctAnswerIndex: 2,
        timeInSeconds: 30,
      ),
      QuizQuestion(
        id: '3',
        subject: 'Science',
        topic: 'Physics',
        question: 'What is the SI unit of force?',
        options: ['Joule', 'Newton', 'Watt', 'Pascal'],
        correctAnswerIndex: 1,
        timeInSeconds: 20,
      ),
      QuizQuestion(
        id: '4',
        subject: 'Science',
        topic: 'Physics',
        question: 'What is the speed of light?',
        options: ['3 x 10^6 m/s', '3 x 10^8 m/s', '3 x 10^10 m/s', '3 x 10^4 m/s'],
        correctAnswerIndex: 1,
        timeInSeconds: 25,
      ),
      QuizQuestion(
        id: '5',
        subject: 'English',
        topic: 'Grammar',
        question: 'Which is correct?',
        options: ['They is going', 'They are going', 'They am going', 'They be going'],
        correctAnswerIndex: 1,
        timeInSeconds: 15,
      ),
    ];
  }

  static Future<void> _saveQuestions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<Map<String, dynamic>> data = allQuestions.map((q) => {
        'id': q.id,
        'subject': q.subject,
        'topic': q.topic,
        'question': q.question,
        'options': q.options,
        'correctAnswerIndex': q.correctAnswerIndex,
        'timeInSeconds': q.timeInSeconds,
      }).toList();
      await prefs.setString('quiz_questions', jsonEncode(data));
    } catch (e) {
      print('Error saving: $e');
    }
  }

  static Future<void> _loadQuestions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? jsonString = prefs.getString('quiz_questions');
      if (jsonString != null) {
        List<dynamic> data = jsonDecode(jsonString);
        allQuestions = data.map((d) => QuizQuestion(
          id: d['id'],
          subject: d['subject'],
          topic: d['topic'],
          question: d['question'],
          options: List<String>.from(d['options']),
          correctAnswerIndex: d['correctAnswerIndex'],
          timeInSeconds: d['timeInSeconds'],
        )).toList();
      }
    } catch (e) {
      print('Error loading: $e');
    }
  }

  static List<QuizQuestion> getQuestionsBySubject(String subject) {
    return allQuestions.where((q) => q.subject == subject).toList();
  }

  static List<QuizQuestion> getQuestionsByTopic(String subject, String topic) {
    return allQuestions.where((q) => q.subject == subject && q.topic == topic).toList();
  }

  static List<String> getSubjects() {
    return allQuestions.map((q) => q.subject).toSet().toList();
  }

  static List<String> getTopics(String subject) {
    return allQuestions.where((q) => q.subject == subject).map((q) => q.topic).toSet().toList();
  }

  static Future<void> addQuestion(QuizQuestion question) async {
    allQuestions.add(question);
    await _saveQuestions();
  }

  static Future<void> deleteQuestion(String id) async {
    allQuestions.removeWhere((q) => q.id == id);
    await _saveQuestions();
  }

  static Future<void> clearAll() async {
    allQuestions.clear();
    await _saveQuestions();
  }
}
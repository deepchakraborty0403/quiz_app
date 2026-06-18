import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/quiz_question.dart';
import '../models/quiz_result.dart';
import '../services/quiz_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String subject;
  final String topic;
  final String studentName;

  const QuizScreen(
      {super.key,
      required this.subject,
      required this.topic,
      required this.studentName});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> questions;
  int _currentQuestion = 0;
  int _score = 0;
  int _wrong = 0;
  int? _selectedAnswer;
  late Timer _timer;
  int _timeLeft = 0;
  bool _isAnswered = false;

  @override
  void initState() {
    super.initState();
    questions = QuizService.getQuestionsByTopic(widget.subject, widget.topic);
    _startTimer();
  }

  void _startTimer() {
    _timeLeft = questions[_currentQuestion].timeInSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _nextQuestion();
        }
      });
    });
  }

  void _answerQuestion(int index) {
    if (_isAnswered) return;
    setState(() {
      _isAnswered = true;
      _selectedAnswer = index;
      if (index == questions[_currentQuestion].correctAnswerIndex) {
        _score++;
      } else {
        _wrong++;
      }
    });
    Future.delayed(const Duration(milliseconds: 800), () => _nextQuestion());
  }

  void _nextQuestion() {
    _timer.cancel();
    if (_currentQuestion < questions.length - 1) {
      setState(() {
        _currentQuestion++;
        _selectedAnswer = null;
        _isAnswered = false;
      });
      _startTimer();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            result: QuizResult(
              studentName: widget.studentName,
              subject: widget.subject,
              topic: widget.topic,
              totalQuestions: questions.length,
              correctAnswers: _score,
              wrongAnswers: _wrong,
              timeTaken: 0,
              date: DateTime.now(),
            ),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var question = questions[_currentQuestion];
    double progress = (_currentQuestion + 1) / questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
          title: Text(widget.topic, style: GoogleFonts.poppins()),
          backgroundColor: const Color(0xFF16213E)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade800,
                color: Colors.blue),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Q ${_currentQuestion + 1}/${questions.length}',
                    style: GoogleFonts.poppins(color: Colors.white70)),
                Row(
                  children: [
                    const Icon(Icons.timer, color: Colors.orange, size: 20),
                    const SizedBox(width: 5),
                    Text('$_timeLeft s',
                        style: GoogleFonts.poppins(
                            color: _timeLeft < 10 ? Colors.red : Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 18)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          color: const Color(0xFF16213E),
                          borderRadius: BorderRadius.circular(15)),
                      child: Text(question.question,
                          style: GoogleFonts.poppins(
                              color: Colors.white, fontSize: 18)),
                    ),
                    const SizedBox(height: 20),
                    ...List.generate(question.options.length, (index) {
                      Color bgColor = const Color(0xFF16213E);
                      if (_isAnswered) {
                        if (index == question.correctAnswerIndex) {
                          bgColor = Colors.green.shade700;
                        } else if (index == _selectedAnswer) {
                          bgColor = Colors.red.shade700;
                        }
                      }
                      return GestureDetector(
                        onTap: () => _answerQuestion(index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: _selectedAnswer == index
                                      ? Colors.blue
                                      : Colors.transparent,
                                  width: 2)),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _selectedAnswer == index
                                        ? Colors.blue
                                        : Colors.grey.shade700),
                                child: Center(
                                    child: Text(String.fromCharCode(65 + index),
                                        style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold))),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                  child: Text(question.options[index],
                                      style: GoogleFonts.poppins(
                                          color: Colors.white))),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

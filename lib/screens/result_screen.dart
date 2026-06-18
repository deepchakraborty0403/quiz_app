import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/quiz_result.dart';
import 'student_dashboard.dart';

class ResultScreen extends StatelessWidget {
  final QuizResult result;
  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
          title: Text('Result', style: GoogleFonts.poppins()),
          backgroundColor: const Color(0xFF16213E),
          automaticallyImplyLeading: false),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                  result.percentage >= 60 ? 'Congratulations!' : 'Keep Trying!',
                  style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const SizedBox(height: 30),
              Text('${result.percentage.toStringAsFixed(0)}%',
                  style: GoogleFonts.poppins(
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                      color:
                          result.percentage >= 60 ? Colors.green : Colors.red)),
              Text('Grade: ${result.grade}',
                  style:
                      GoogleFonts.poppins(fontSize: 24, color: Colors.orange)),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(15)),
                child: Column(
                  children: [
                    _buildRow('Student', result.studentName),
                    _buildRow('Subject', result.subject),
                    _buildRow('Topic', result.topic),
                    _buildRow('Total Questions', '${result.totalQuestions}'),
                    _buildRow(
                        'Correct', '${result.correctAnswers}', Colors.green),
                    _buildRow('Wrong', '${result.wrongAnswers}', Colors.red),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            StudentDashboard(studentName: result.studentName)),
                    (route) => false),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 15)),
                child: Text('BACK TO DASHBOARD',
                    style:
                        GoogleFonts.poppins(fontSize: 16, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, [Color? color]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.white70)),
          Text(value,
              style: GoogleFonts.poppins(
                  color: color ?? Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

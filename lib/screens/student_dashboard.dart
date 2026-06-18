import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/quiz_service.dart';
import 'login_screen.dart';
import 'quiz_screen.dart';

class StudentDashboard extends StatefulWidget {
  final String studentName;
  const StudentDashboard({super.key, required this.studentName});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await QuizService.init();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<String> subjects = QuizService.getSubjects();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: Text('Welcome, ${widget.studentName}',
            style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF16213E),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await _loadData();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (context) => const LoginScreen())),
          ),
        ],
      ),
      body: subjects.isEmpty
          ? Center(
              child: Text('No quizzes available yet!',
                  textAlign: TextAlign.center,
                  style:
                      GoogleFonts.poppins(color: Colors.white54, fontSize: 18)))
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                String subject = subjects[index];
                List<String> topics = QuizService.getTopics(subject);
                return Card(
                  color: const Color(0xFF16213E),
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ExpansionTile(
                    leading:
                        Icon(Icons.book, color: Colors.blue.shade300, size: 30),
                    title: Text(subject,
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${topics.length} topic(s) | ${QuizService.getQuestionsBySubject(subject).length} questions',
                        style: GoogleFonts.poppins(color: Colors.white54)),
                    children: topics.map((topic) {
                      int questionCount =
                          QuizService.getQuestionsByTopic(subject, topic)
                              .length;
                      return ListTile(
                        leading: const Icon(Icons.quiz, color: Colors.orange),
                        title: Text(topic,
                            style: GoogleFonts.poppins(color: Colors.white)),
                        subtitle: Text('$questionCount questions',
                            style: GoogleFonts.poppins(color: Colors.white54)),
                        trailing: const Icon(Icons.arrow_forward_ios,
                            color: Colors.white54, size: 16),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => QuizScreen(
                                      subject: subject,
                                      topic: topic,
                                      studentName: widget.studentName)));
                        },
                      );
                    }).toList(),
                  ),
                );
              },
            ),
    );
  }
}

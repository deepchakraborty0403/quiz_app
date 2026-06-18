import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/quiz_question.dart';
import '../services/quiz_service.dart';
import 'login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await QuizService.init();
    setState(() {});
  }

  void _addQuestion() {
    showDialog(
      context: context,
      builder: (context) => AddQuestionDialog(onAdd: () async {
        await _loadData();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: Text('Admin Panel', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF16213E),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              await QuizService.clearAll();
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (context) => const LoginScreen())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue.shade600,
        onPressed: _addQuestion,
        child: const Icon(Icons.add),
      ),
      body: QuizService.allQuestions.isEmpty
          ? Center(
              child: Text('No questions yet!\nTap + to add',
                  textAlign: TextAlign.center,
                  style:
                      GoogleFonts.poppins(color: Colors.white54, fontSize: 18)))
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: QuizService.allQuestions.length,
              itemBuilder: (context, index) {
                var q = QuizService.allQuestions[index];
                return Card(
                  color: const Color(0xFF16213E),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(q.question,
                        style: GoogleFonts.poppins(color: Colors.white)),
                    subtitle: Text('Subject: ${q.subject} | Topic: ${q.topic}',
                        style: GoogleFonts.poppins(color: Colors.white54)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await QuizService.deleteQuestion(q.id);
                        setState(() {});
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class AddQuestionDialog extends StatefulWidget {
  final VoidCallback onAdd;
  const AddQuestionDialog({super.key, required this.onAdd});

  @override
  State<AddQuestionDialog> createState() => _AddQuestionDialogState();
}

class _AddQuestionDialogState extends State<AddQuestionDialog> {
  final _subjectController = TextEditingController();
  final _topicController = TextEditingController();
  final _questionController = TextEditingController();
  final _optionControllers = List.generate(4, (_) => TextEditingController());
  final _timeController = TextEditingController(text: '60');
  int _correctAnswer = 0;
  final _formKey = GlobalKey<FormState>();

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    await QuizService.addQuestion(QuizQuestion(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: _subjectController.text.trim(),
      topic: _topicController.text.trim(),
      question: _questionController.text.trim(),
      options: _optionControllers.map((c) => c.text.trim()).toList(),
      correctAnswerIndex: _correctAnswer,
      timeInSeconds: int.tryParse(_timeController.text) ?? 60,
    ));
    widget.onAdd();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF16213E),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Add Question',
                  style:
                      GoogleFonts.poppins(fontSize: 20, color: Colors.white)),
              const SizedBox(height: 15),
              _buildField(_subjectController, 'Subject (e.g., Math)'),
              _buildField(_topicController, 'Topic (e.g., Algebra)'),
              _buildField(_questionController, 'Question'),
              ...List.generate(4,
                  (i) => _buildField(_optionControllers[i], 'Option ${i + 1}')),
              _buildField(_timeController, 'Time (seconds)', isNumber: true),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: _correctAnswer,
                dropdownColor: const Color(0xFF0F3460),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Correct Answer',
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF0F3460),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none),
                ),
                items: List.generate(
                    4,
                    (i) => DropdownMenuItem(
                        value: i,
                        child: Text('Option ${i + 1}',
                            style: const TextStyle(color: Colors.white)))),
                onChanged: (v) => setState(() => _correctAnswer = v!),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600),
                child: Text('SAVE',
                    style: GoogleFonts.poppins(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        validator: (v) => v!.trim().isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFF0F3460),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }
}

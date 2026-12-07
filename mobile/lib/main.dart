import 'package:flutter/material.dart';

import 'form_screen.dart';

void main() => runApp(const StudentRiskApp());

class StudentRiskApp extends StatelessWidget {
  const StudentRiskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Risk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF2A78D6)),
      home: const FormScreen(),
    );
  }
}

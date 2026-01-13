
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app/modules/auth/controllers/auth_controller.dart';
import 'app/modules/auth/views/auth_view.dart';
import 'app/modules/home/views/home_view.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Attendance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF137FEC),
        scaffoldBackgroundColor: const Color(0xFFF6F7F8),
        textTheme: GoogleFonts.interTextTheme(),
      ),
      home: FutureBuilder<bool>(
        future: AuthController().isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.data == true) {
            return FutureBuilder<String?>(
              future: AuthController().getEmployeeName(),
              builder: (context, nameSnapshot) {
                if (nameSnapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                String employeeName = 'Employee';
                if (nameSnapshot.hasData && nameSnapshot.data!.isNotEmpty) {
                  employeeName = nameSnapshot.data!;
                }
                return HomeView(employeeName: employeeName);
              },
            );
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login_page.dart';

class AuthPage extends StatelessWidget {
  final Widget homePage;

  const AuthPage({super.key, required this.homePage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return homePage;
          } else {
            return const LoginPage();
          }
        },
      ),
    );
  }
}

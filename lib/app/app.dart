
import 'package:flutter/material.dart';

class ZeropyApp extends StatelessWidget {
  const ZeropyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zeropy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF071426),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF1687FF),
          secondary: Color(0xFF42A5FF),
          surface: Color(0xFF10243D),
        ),
      ),
      home: const ZeropyStartupScreen(),
    );
  }
}

class ZeropyStartupScreen extends StatelessWidget {
  const ZeropyStartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

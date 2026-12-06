
import 'package:flutter/material.dart';

import 'app_theme.dart';

class ZeropyApp extends StatelessWidget {
  const ZeropyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zeropy',
      debugShowCheckedModeBanner: false,
      theme: ZeropyTheme.darkTheme,
      home: const ZeropyStartupScreen(),
    );
  }
}

class ZeropyStartupScreen extends StatelessWidget {
  const ZeropyStartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF10243D),
              Color(0xFF071426),
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shield_rounded,
                size: 76,
                color: ZeropyTheme.primary,
              ),
              SizedBox(height: 20),
              Text(
                'ZEROPY',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  color: ZeropyTheme.textPrimary,
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: ZeropyTheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

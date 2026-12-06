
import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'app_theme.dart';

class ZeropyApp extends StatelessWidget {
  const ZeropyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Zeropy',
      debugShowCheckedModeBanner: false,
      theme: ZeropyTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}

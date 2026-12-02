import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  if (kDebugMode) {
    FlutterError.onError = (details) => FlutterError.presentError(details);
    ErrorWidget.builder = (details) => Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: const Color(0xFF160B0B),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Text(
            'Errore durante il rendering\n\n${details.exceptionAsString()}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  runApp(
    const ProviderScope(
      child: MatchCoachApp(),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provides the current ThemeMode (light, dark, or system).
// In a full production app, this would be backed by SharedPreferences 
// so the user's choice persists across app restarts.
final themeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.system; // Default to system preference
});

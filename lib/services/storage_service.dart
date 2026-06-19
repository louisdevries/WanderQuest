import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/journey_progress.dart';

class StorageService {
  static const _progressKey = 'journey_progress';

  Future<void> saveProgress(JourneyProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_progressKey, jsonEncode(progress.toJson()));
  }

  Future<JourneyProgress?> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_progressKey);
    if (json == null) return null;
    try {
      return JourneyProgress.fromJson(
          jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
  }
}

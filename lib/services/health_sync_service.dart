import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

class HealthSyncService {
  static final Health _health = Health();

  static bool _configured = false;

  static Future<void> _configure() async {
    if (_configured) return;

    await _health.configure();
    _configured = true;
  }

  static Future<bool> _ensureAuthorization() async {
    await _configure();

    final types = <HealthDataType>[
      HealthDataType.STEPS,
    ];

    final permissions = <HealthDataAccess>[
      HealthDataAccess.READ,
    ];

    try {
      final existingPermissions = await _health.hasPermissions(
        types,
        permissions: permissions,
      );

      if (existingPermissions == true) {
        return true;
      }
    } catch (e) {
      debugPrint('Health permission check error: $e');
    }

    try {
      final authorized = await _health.requestAuthorization(
        types,
        permissions: permissions,
      );

      return authorized;
    } catch (e) {
      debugPrint('Health authorization request error: $e');
      return false;
    }
  }

  // ============================================================
  // STEPS
  // ============================================================

  static Future<int> getStepsForDate(DateTime date) async {
    try {
      if (!await _ensureAuthorization()) {
        debugPrint('Health authorization unavailable for steps.');
        return 0;
      }

      final start = DateTime(date.year, date.month, date.day);
      final now = DateTime.now();
      final isToday =
          start.year == now.year &&
          start.month == now.month &&
          start.day == now.day;
      final end = isToday ? now : start.add(const Duration(days: 1));

      final totalSteps = await _health.getTotalStepsInInterval(
        start,
        end,
      );

      final steps = totalSteps ?? 0;

      debugPrint(
        'Health Connect steps for ${start.toIso8601String().split("T").first}: $steps',
      );

      return steps;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('READ_HEALTH_DATA_IN_BACKGROUND') ||
          msg.contains('must be in foreground')) {
        debugPrint('Health Connect skipped: app not in foreground.');
      } else {
        debugPrint('Health steps read error for $date: $e');
      }
      return 0;
    }
  }

  static Future<int> getTodaySteps() async {
    return getStepsForDate(DateTime.now());
  }

  // ============================================================
  // USER 1 HEALTH SYNC
  // ============================================================

  static Future<Map<String, dynamic>?> syncUser1Health() async {
    try {
      if (!await _ensureAuthorization()) {
        debugPrint('Health Connect authorization not available.');
        return null;
      }

      final steps = await getTodaySteps();

      debugPrint('FitTrack Health Sync -> steps=$steps');

      return {
        'steps': steps,
      };
    } catch (e) {
      debugPrint('Health sync error: $e');
      return null;
    }
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class SleepService {
  static const int bufferMinutes = 15;

  static String dayKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static Future<File> _storageFile(String userId) async {
    final dir = await getApplicationDocumentsDirectory();
    return File(
      '${dir.path}${Platform.pathSeparator}fittrack_sleep_$userId.json',
    );
  }

  static Future _readMap(String userId) async {
    final file = await _storageFile(userId);
    if (!await file.exists()) return {};
    try {
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  static Future<void> _writeMap(String userId, Map map) async {
    final file = await _storageFile(userId);
    await file.writeAsString(jsonEncode(map));
  }

  /// 11:00 PM (23:00) through 6:50 AM (06:50).
  static bool isInSleepPromptWindow(DateTime now) {
    final minutesOfDay = now.hour * 60 + now.minute;
    const elevenPm = 23 * 60;
    const sixFiftyAm = 6 * 60 + 50;
    return minutesOfDay >= elevenPm || minutesOfDay <= sixFiftyAm;
  }

  /// 7:00 AM (07:00) onwards.
  static bool isAfter7Am(DateTime now) => now.hour >= 7;

  /// Night anchor key: if opened between 00:00 and 06:50, anchor to yesterday's night.
  static String anchorNightKey(DateTime now) {
    if (now.hour < 7) {
      return dayKey(now.subtract(const Duration(days: 1)));
    }
    return dayKey(now);
  }

  static Future<String?> activeSleepKey(String userId) async {
    final map = await _readMap(userId);
    String? latestActiveKey;
    for (final rawKey in map.keys) {
      final k = rawKey.toString();
      final entry = map[rawKey];
      if (entry is Map && entry['start'] != null && entry['end'] == null) {
        if (latestActiveKey == null || k.compareTo(latestActiveKey) > 0) {
          latestActiveKey = k;
        }
      }
    }
    return latestActiveKey;
  }

  static Future<bool> shouldShowSleepPrompt({
    required String userId,
    DateTime? nowOverride,
  }) async {
    final now = nowOverride ?? DateTime.now();
    if (!isInSleepPromptWindow(now)) return false;
    if (await activeSleepKey(userId) != null) return false;

    final map = await _readMap(userId);
    final key = anchorNightKey(now);
    final entry = map[key];
    if (entry is Map && (entry['start'] != null || entry['end'] != null)) {
      return false;
    }
    return true;
  }

  static Future<bool> shouldBlockWakeUp({
    required String userId,
    DateTime? nowOverride,
  }) async {
    final now = nowOverride ?? DateTime.now();
    final active = await activeSleepKey(userId);
    if (active == null) return false;
    return isAfter7Am(now);
  }

  static Future<void> markSleepOnBed({
    required String userId,
    DateTime? nowOverride,
  }) async {
    final now = nowOverride ?? DateTime.now();
    final key = anchorNightKey(now);
    final map = Map.from(await _readMap(userId));
    final entry = map[key] is Map ? Map.from(map[key] as Map) : {};
    entry['start'] =
        now.add(const Duration(minutes: bufferMinutes)).toIso8601String();
    entry.remove('dismissed');
    map[key] = entry;
    await _writeMap(userId, map);
  }

  static Future<void> dismissSleepPrompt({
    required String userId,
    DateTime? nowOverride,
  }) async {
    final now = nowOverride ?? DateTime.now();
    final key = anchorNightKey(now);
    final map = Map.from(await _readMap(userId));
    final entry = map[key] is Map ? Map.from(map[key] as Map) : {};
    entry['dismissed'] = now.toIso8601String();
    map[key] = entry;
    await _writeMap(userId, map);
  }

  static Future<void> markWakeUp({
    required String userId,
    DateTime? nowOverride,
  }) async {
    final now = nowOverride ?? DateTime.now();
    final key = await activeSleepKey(userId);
    if (key == null) return;

    final map = Map.from(await _readMap(userId));
    final entry = Map.from(map[key] as Map);
    final start = DateTime.parse(entry['start'].toString());
    final endCandidate = now.subtract(const Duration(minutes: bufferMinutes));
    entry['end'] =
        (endCandidate.isAfter(start) ? endCandidate : start).toIso8601String();
    map[key] = entry;
    await _writeMap(userId, map);
  }

  static Future<double?> getSleepHours(String userId, DateTime date) async {
    final map = await _readMap(userId);
    final entry = map[dayKey(date)];
    if (entry is! Map) return null;
    final startRaw = entry['start'];
    final endRaw = entry['end'];
    if (startRaw == null || endRaw == null) return null;
    final mins = DateTime.parse(endRaw.toString())
        .difference(DateTime.parse(startRaw.toString()))
        .inMinutes;
    if (mins <= 0) return 0;
    return mins / 60.0;
  }

  static String formatSleepHours(double? hours) {
    if (hours == null) return '--';
    return '${hours.toStringAsFixed(1)}h';
  }
}
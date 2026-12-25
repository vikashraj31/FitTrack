import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

typedef CustomExerciseMap = Map<String, String>;

class CustomExerciseStorage {
  static const String _fileName = 'fittrack_custom_exercises_v1.json';

  static Future _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  static Future _readAll() async {
    try {
      final File file = await _file();
      if (!await file.exists()) return <String, String>{};
      final String raw = await file.readAsString();
      if (raw.trim().isEmpty) return <String, String>{};
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, String>{};
      final CustomExerciseMap result = {};
      decoded.forEach((key, value) {
        result[key.toString()] = value.toString();
      });
      return result;
    } catch (_) {
      return <String, String>{};
    }
  }

  static Future loadNames() async {
    final CustomExerciseMap map = await _readAll();
    final List<String> names = List<String>.from(map.keys);
    names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return names;
  }

  static Future loadDetails() async {
    return _readAll();
  }

  static Future addExercise({
    required String name,
    String details = '',
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) return;

    final CustomExerciseMap map = await _readAll();
    String existingKey = cleanName;
    for (final key in map.keys) {
      if (key.toLowerCase() == cleanName.toLowerCase()) {
        existingKey = key;
        break;
      }
    }

    final String previousDetails = map[existingKey] ?? '';
    if (existingKey != cleanName) {
      map.remove(existingKey);
    }

    final String trimmedDetails = details.trim();
    map[cleanName] = trimmedDetails.isNotEmpty ? trimmedDetails : previousDetails;

    final File file = await _file();
    await file.writeAsString(jsonEncode(map));
  }
}
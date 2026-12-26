import 'dart:io';
import 'package:flutter/foundation.dart';
import 'sleep_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

typedef GymReportRow = Map<String, dynamic>;

class GymReportSetEntry {
  final int setNumber;
  final double weight;
  final int reps;

  const GymReportSetEntry({
    required this.setNumber,
    required this.weight,
    required this.reps,
  });

  double get volume => weight * reps;
}

class GymReportDayRow {
  final DateTime date;
  final List<GymReportSetEntry> sets;

  const GymReportDayRow({required this.date, required this.sets});

  double get totalVolume =>
      sets.fold<double>(0, (sum, item) => sum + item.volume);

  GymReportSetEntry get bestSet {
    var best = sets.first;
    for (final s in sets.skip(1)) {
      if (s.weight > best.weight ||
          (s.weight == best.weight && s.reps > best.reps)) {
        best = s;
      }
    }
    return best;
  }
}

class GymReportExerciseSection {
  final String exerciseName;
  final String details;
  final List<GymReportDayRow> days;

  const GymReportExerciseSection({
    required this.exerciseName,
    this.details = '',
    required this.days,
  });

  int get totalSets => days.fold<int>(0, (sum, d) => sum + d.sets.length);
  double get totalVolume =>
      days.fold<double>(0, (sum, d) => sum + d.totalVolume);
}

class GymReportDaySummary {
  final DateTime date;
  final int steps;
  final bool attendedGym;
  final int messCalories;
  final int extraCalories;
  final double effortScore;
  final double? sleepHours;

  const GymReportDaySummary({
    required this.date,
    required this.steps,
    required this.attendedGym,
    required this.messCalories,
    required this.extraCalories,
    this.effortScore = 0,
    this.sleepHours,
  });
}

class GymProgressReportData {
  final String userId;
  final DateTime fromDate;
  final DateTime toDate;
  final List<GymReportExerciseSection> exercises;
  final List<GymReportDaySummary> daySummaries;

  const GymProgressReportData({
    required this.userId,
    required this.fromDate,
    required this.toDate,
    required this.exercises,
    required this.daySummaries,
  });

  int get totalSessions {
    final days = <String>{};
    for (final ex in exercises) {
      for (final d in ex.days) {
        days.add(_iso(d.date));
      }
    }
    return days.length;
  }

  int get totalSets => exercises.fold<int>(0, (sum, ex) => sum + ex.totalSets);
  double get totalVolume =>
      exercises.fold<double>(0, (sum, ex) => sum + ex.totalVolume);

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class GymReportSavedFiles {
  final File pdfFile;
  final List<String> publicDownloadPaths;

  const GymReportSavedFiles({
    required this.pdfFile,
    required this.publicDownloadPaths,
  });
}

class _DateExerciseGroup {
  final DateTime date;
  final String exerciseName;
  final List<GymReportSetEntry> sets;

  _DateExerciseGroup({
    required this.date,
    required this.exerciseName,
    required this.sets,
  });
}

class GymProgressReportService {
  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _displayDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year.toString().substring(2)}';

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  static String _formatWeightAndReps(List<GymReportSetEntry> sets) {
    if (sets.isEmpty) return '';
    final byWeight = <String, List<int>>{};
    final order = <String>[];
    for (final s in sets) {
      final w = _num(s.weight);
      if (!byWeight.containsKey(w)) {
        order.add(w);
        byWeight[w] = <int>[];
      }
      byWeight[w]!.add(s.reps);
    }
    return order.map((w) => '$w - ${byWeight[w]!.join(', ')}').join(' | ');
  }

  static Future<GymProgressReportData> attachSleepHours(
    GymProgressReportData report,
  ) async {
    final updated = <GymReportDaySummary>[];
    for (final s in report.daySummaries) {
      final day = _dayOnly(s.date);
      final serviceHours = await SleepService.getSleepHours(report.userId, day);
      debugPrint(
        'SLEEP_PDF_DEBUG day=${_iso(day)} serviceHours=$serviceHours old=${s.sleepHours}',
      );
      final hours = serviceHours ?? s.sleepHours;
      updated.add(
        GymReportDaySummary(
          date: s.date,
          steps: s.steps,
          attendedGym: s.attendedGym,
          messCalories: s.messCalories,
          extraCalories: s.extraCalories,
          effortScore: s.effortScore,
          sleepHours: hours,
        ),
      );
    }
    return GymProgressReportData(
      userId: report.userId,
      fromDate: report.fromDate,
      toDate: report.toDate,
      exercises: report.exercises,
      daySummaries: updated,
    );
  }

  static Future<GymProgressReportData> buildReport({
    required String userId,
    required DateTime fromDate,
    required DateTime toDate,
    required List<GymReportRow> rawSets,
    List<GymReportDaySummary> daySummaries = const [],
  }) async {
    final a = _dayOnly(fromDate);
    final b = _dayOnly(toDate);
    final start = a.isAfter(b) ? b : a;
    final end = a.isAfter(b) ? a : b;

    final names = <String, String>{};
    final grouped = <String, Map<String, List<GymReportSetEntry>>>{};

    for (final row in rawSets) {
      final name = (row['exerciseName'] ?? '').toString().trim();
      if (name.isEmpty) continue;
      final dt = row['date'];
      if (dt is! DateTime) continue;
      final day = _dayOnly(dt);
      if (day.isBefore(start) || day.isAfter(end)) continue;

      final w = (row['weight'] as num? ?? 0).toDouble();
      final r = (row['reps'] as num? ?? 0).toInt();
      if (!w.isFinite || w <= 0 || r <= 0) continue;

      final key = name.toLowerCase();
      names.putIfAbsent(key, () => name);

      final dayMap =
          grouped.putIfAbsent(key, () => <String, List<GymReportSetEntry>>{});
      final setsForDay =
          dayMap.putIfAbsent(_iso(day), () => <GymReportSetEntry>[]);
      setsForDay.add(
        GymReportSetEntry(
          setNumber: setsForDay.length + 1,
          weight: w,
          reps: r,
        ),
      );
    }

    final keys = grouped.keys.toList()
      ..sort(
        (x, y) => (names[x] ?? x)
            .toLowerCase()
            .compareTo((names[y] ?? y).toLowerCase()),
      );

    final sections = <GymReportExerciseSection>[];
    for (final key in keys) {
      final name = names[key] ?? key;
      final dayMap = grouped[key]!;
      final dates = dayMap.keys.toList()..sort();
      final rows = <GymReportDayRow>[];
      for (final iso in dates) {
        final p = iso.split('-');
        rows.add(
          GymReportDayRow(
            date: DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2])),
            sets: dayMap[iso]!,
          ),
        );
      }
      sections.add(GymReportExerciseSection(exerciseName: name, days: rows));
    }

    final filteredSummaries = daySummaries
        .where((s) {
          final d = _dayOnly(s.date);
          return !d.isBefore(start) && !d.isAfter(end);
        })
        .toList()
      ..sort((x, y) => _dayOnly(x.date).compareTo(_dayOnly(y.date)));

    final summaries = <GymReportDaySummary>[];
    for (final s in filteredSummaries) {
      final sleepHours = s.sleepHours ??
          await SleepService.getSleepHours(userId, _dayOnly(s.date));
      summaries.add(
        GymReportDaySummary(
          date: s.date,
          steps: s.steps,
          attendedGym: s.attendedGym,
          messCalories: s.messCalories,
          extraCalories: s.extraCalories,
          effortScore: s.effortScore,
          sleepHours: sleepHours,
        ),
      );
    }

    return GymProgressReportData(
      userId: userId,
      fromDate: start,
      toDate: end,
      exercises: sections,
      daySummaries: summaries,
    );
  }

  static List<_DateExerciseGroup> _dateWiseGroups(GymProgressReportData report) {
    final groups = <_DateExerciseGroup>[];
    for (final ex in report.exercises) {
      for (final day in ex.days) {
        groups.add(
          _DateExerciseGroup(
            date: _dayOnly(day.date),
            exerciseName: ex.exerciseName,
            sets: day.sets,
          ),
        );
      }
    }
    groups.sort((a, b) {
      final cmpDate = a.date.compareTo(b.date);
      if (cmpDate != 0) return cmpDate;
      return a.exerciseName.toLowerCase().compareTo(b.exerciseName.toLowerCase());
    });
    return groups;
  }

  static Future<Uint8List> buildPdfBytes(
    GymProgressReportData report, {
    bool includeDaySummary = false,
  }) async {
    final doc = pw.Document();
    final groups = _dateWiseGroups(report);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Text(
            'FitTrack Gym Progress Report',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'User: ${report.userId}   |   Range: ${_displayDate(report.fromDate)} to ${_displayDate(report.toDate)}',
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Sessions: ${report.totalSessions}'),
                pw.Text('Sets: ${report.totalSets}'),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          if (groups.isEmpty)
            pw.Text('No workout sets logged in this date range.')
          else
            pw.TableHelper.fromTextArray(
              headers: const ['Date', 'Exercise', 'Sets & Reps'],
              columnWidths: const {
                0: pw.FlexColumnWidth(1.2),
                1: pw.FlexColumnWidth(2.2),
                2: pw.FlexColumnWidth(2.6),
              },
              data: [
                for (final g in groups)
                  [
                    _displayDate(g.date),
                    g.exerciseName,
                    _formatWeightAndReps(g.sets),
                  ],
              ],
            ),
          if (includeDaySummary) ...[
            pw.SizedBox(height: 18),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                border: pw.Border.all(color: PdfColors.blue300),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                'Day Summary (${_displayDate(report.fromDate)} to ${_displayDate(report.toDate)})',
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue900,
                ),
              ),
            ),
            pw.SizedBox(height: 6),
            if (report.daySummaries.isEmpty)
              pw.Text(
                'No daily metrics logged in this date range.',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              )
            else
              pw.TableHelper.fromTextArray(
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue100),
                headers: const [
                  'Date',
                  'Steps',
                  'Mess kcal',
                  'Extra kcal',
                  'Total',
                  'Effort',
                  'Sleep',
                ],
                data: [
                  for (final s in report.daySummaries)
                    [
                      _displayDate(s.date),
                      s.steps.toString(),
                      s.messCalories.toString(),
                      s.extraCalories.toString(),
                      (s.messCalories + s.extraCalories).toString(),
                      '${s.effortScore.toStringAsFixed(0)}%',
                      s.sleepHours == null
                          ? '-'
                          : '${_num(s.sleepHours!)}h',
                    ],
                ],
              ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static Future<GymReportSavedFiles> saveReportPdf({
    required GymProgressReportData report,
    bool includeDaySummary = false,
  }) async {
    final enrichedReport = await attachSleepHours(report);

    final dir = await getApplicationDocumentsDirectory();
    final outDir =
        Directory('${dir.path}${Platform.pathSeparator}FitTrackReports');
    if (!await outDir.exists()) await outDir.create(recursive: true);

    final base =
        'fittrack_${enrichedReport.userId}_${_iso(enrichedReport.fromDate)}_to_${_iso(enrichedReport.toDate)}';
    final pdfFile = File('${outDir.path}${Platform.pathSeparator}$base.pdf');

    final pdfBytes = await buildPdfBytes(
      enrichedReport,
      includeDaySummary: includeDaySummary,
    );
    await pdfFile.writeAsBytes(pdfBytes);

    final publicPaths = <String>[];
    if (Platform.isAndroid) {
      final downloadsDir = Directory('/storage/emulated/0/Download');
      if (await downloadsDir.exists()) {
        final dest =
            File('${downloadsDir.path}${Platform.pathSeparator}$base.pdf');
        try {
          await pdfFile.copy(dest.path);
          publicPaths.add(dest.path);
        } catch (_) {}
      }
    }

    debugPrint('SLEEP_PDF_SAVED path=${pdfFile.path} downloads=$publicPaths');

    return GymReportSavedFiles(
      pdfFile: pdfFile,
      publicDownloadPaths: publicPaths,
    );
  }
}
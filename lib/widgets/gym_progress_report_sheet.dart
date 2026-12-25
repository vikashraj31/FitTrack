import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/gym_progress_report_service.dart';

typedef LoadSetsRangeFn = Future<List<GymReportRow>> Function(
  DateTime from,
  DateTime to,
);
typedef LoadSummariesRangeFn = Future<List<GymReportDaySummary>> Function(
  DateTime from,
  DateTime to,
);

class GymProgressReportSheet extends StatefulWidget {
  final String userId;
  final LoadSetsRangeFn loadSetsForRange;
  final LoadSummariesRangeFn? loadDaySummariesForRange;

  const GymProgressReportSheet({
    super.key,
    required this.userId,
    required this.loadSetsForRange,
    this.loadDaySummariesForRange,
  });

  @override
  State<GymProgressReportSheet> createState() => _GymProgressReportSheetState();
}

class _GymProgressReportSheetState extends State<GymProgressReportSheet> {
  late DateTime _from = DateTime.now().subtract(const Duration(days: 6));
  late DateTime _to = DateTime.now();
  bool _includeSummary = false;
  bool _loading = false;
  bool _saving = false;
  GymProgressReportData? _report;
  GymReportSavedFiles? _saved;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _loadPreview() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rawSets = await widget.loadSetsForRange(_from, _to);
      final summaries = widget.loadDaySummariesForRange != null
          ? await widget.loadDaySummariesForRange!(_from, _to)
          : const <GymReportDaySummary>[];
      final data = await GymProgressReportService.buildReport(
        userId: widget.userId,
        fromDate: _from,
        toDate: _to,
        rawSets: rawSets,
        daySummaries: summaries,
      );
      if (mounted) setState(() => _report = data);
    } catch (e) {
      if (mounted) setState(() => _error = 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _savePdf() async {
    final report = _report;
    if (report == null || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await GymProgressReportService.saveReportPdf(
        report: report,
        includeDaySummary: _includeSummary,
      );
      if (!mounted) return;
      _saved = saved;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Downloaded'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (e) {
      if (mounted) setState(() => _error = 'Download failed: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sharePdf() async {
    var saved = _saved;
    if (saved == null && _report != null) {
      saved = await GymProgressReportService.saveReportPdf(
        report: _report!,
        includeDaySummary: _includeSummary,
      );
      _saved = saved;
    }
    if (saved == null) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(saved.pdfFile.path)],
        text: 'FitTrack Gym Progress Report (${_fmt(_from)} to ${_fmt(_to)})',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Download Gym Progress Report',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final p = await showDatePicker(
                          context: context,
                          initialDate: _from,
                          firstDate: DateTime(2022),
                          lastDate: _to,
                        );
                        if (p != null) {
                          setState(() => _from = p);
                          await _loadPreview();
                        }
                      },
                      child: Text('From: ${_fmt(_from)}'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final p = await showDatePicker(
                          context: context,
                          initialDate: _to,
                          firstDate: _from,
                          lastDate: DateTime.now().add(const Duration(days: 1)),
                        );
                        if (p != null) {
                          setState(() => _to = p);
                          await _loadPreview();
                        }
                      },
                      child: Text('To: ${_fmt(_to)}'),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Include Day Summary',
                  style: TextStyle(color: Colors.white70),
                ),
                value: _includeSummary,
                onChanged: (v) => setState(() => _includeSummary = v),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: report?.exercises.length ?? 0,
                        itemBuilder: (_, i) {
                          final ex = report!.exercises[i];
                          return ListTile(
                            title: Text(
                              ex.exerciseName,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              '${ex.totalSets} sets',
                              style: const TextStyle(color: Colors.white60),
                            ),
                          );
                        },
                      ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _savePdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: Text(_saving ? 'SAVING...' : 'DOWNLOAD PDF'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _saving ? null : _sharePdf,
                    icon: const Icon(Icons.share),
                    label: const Text('SHARE PDF'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
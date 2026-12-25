import 'package:flutter/material.dart';

import '../services/sleep_service.dart';
import 'sleep_on_bed_circle_dialog.dart';
import 'wake_up_blocking_dialog.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class SleepGateWrapper extends StatefulWidget {
  final Widget child;
  final String userId;

  const SleepGateWrapper({
    super.key,
    required this.child,
    required this.userId,
  });

  @override
  State<SleepGateWrapper> createState() => _SleepGateWrapperState();
}

class _SleepGateWrapperState extends State<SleepGateWrapper>
    with WidgetsBindingObserver {
  bool _checking = false;
  bool _showWakeDialog = false;
  bool _showSleepDialog = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _evaluateGates());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _evaluateGates());
    }
  }

  Future<void> _evaluateGates() async {
    if (_checking || !mounted) return;
    _checking = true;

    try {
      final needsWake = await SleepService.shouldBlockWakeUp(
        userId: widget.userId,
      );
      debugPrint('SleepGateWrapper: needsWake=$needsWake');

      if (!mounted) return;
      if (needsWake) {
        setState(() {
          _showWakeDialog = true;
          _showSleepDialog = false;
        });
        return;
      }

      final needsSleep = await SleepService.shouldShowSleepPrompt(
        userId: widget.userId,
      );
      debugPrint('SleepGateWrapper: needsSleep=$needsSleep');

      if (!mounted) return;
      setState(() {
        _showWakeDialog = false;
        _showSleepDialog = needsSleep;
      });
    } finally {
      _checking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        widget.child,
        if (_showSleepDialog)
          Positioned.fill(
            child: SleepOnBedCircleDialog(
              onCancel: () async {
                await SleepService.dismissSleepPrompt(userId: widget.userId);
                if (mounted) {
                  setState(() => _showSleepDialog = false);
                }
              },
              onMarkSleep: () async {
                await SleepService.markSleepOnBed(userId: widget.userId);
                if (mounted) {
                  setState(() => _showSleepDialog = false);
                }
              },
            ),
          ),
        if (_showWakeDialog)
          Positioned.fill(
            child: WakeUpBlockingDialog(
              onWakeUp: () async {
                await SleepService.markWakeUp(userId: widget.userId);
                if (mounted) {
                  setState(() => _showWakeDialog = false);
                }
              },
            ),
          ),
      ],
    );
  }
}
import 'package:flutter/material.dart';

class WakeUpBlockingDialog extends StatefulWidget {
  final Future<void> Function() onWakeUp;

  const WakeUpBlockingDialog({
    super.key,
    required this.onWakeUp,
  });

  @override
  State<WakeUpBlockingDialog> createState() => _WakeUpBlockingDialogState();
}

class _WakeUpBlockingDialogState extends State<WakeUpBlockingDialog> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Material(
        color: Colors.black.withValues(alpha: 0.9),
        child: Center(
          child: GestureDetector(
            onTap: _saving
                ? null
                : () async {
                    setState(() => _saving = true);
                    await widget.onWakeUp();
                  },
            child: Container(
              width: 244,
              height: 244,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1F2B44),
                border: Border.all(color: const Color(0xFFFFC857), width: 3.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFC857).withValues(alpha: 0.28),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _saving ? Icons.hourglass_top : Icons.wb_sunny_rounded,
                    size: 56,
                    color: const Color(0xFFFFC857),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _saving ? 'Marking...' : 'I Wake Up',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Required to continue (-15m)',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
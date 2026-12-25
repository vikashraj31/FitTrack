import 'package:flutter/material.dart';

class SleepOnBedCircleDialog extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onMarkSleep;

  const SleepOnBedCircleDialog({
    super.key,
    required this.onCancel,
    required this.onMarkSleep,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.82),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: onMarkSleep,
              child: Container(
                width: 236,
                height: 236,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF172647),
                  border: Border.all(color: const Color(0xFF6F8CFF), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6F8CFF).withValues(alpha: 0.35),
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bedtime_rounded, size: 54, color: Colors.white),
                    SizedBox(height: 10),
                    Text(
                      'Sleep on Bed',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tap to mark (+15m)',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            TextButton(
              onPressed: onCancel,
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
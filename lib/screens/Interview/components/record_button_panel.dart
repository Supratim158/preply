import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:preply/theme/app_colors.dart';
import 'glass_container.dart';

class RecordButtonPanel extends StatelessWidget {
  const RecordButtonPanel({
    super.key,
    required this.isRecording,
    required this.isSending,
    required this.enabled,
    required this.levels,
    required this.recordingSeconds,
    required this.onRecord,
    required this.onSend,
  });

  final bool isRecording;
  final bool isSending;
  final bool enabled; // false while the question is being read aloud
  final List<double> levels; // 0.0 - 1.0, newest last
  final int recordingSeconds;
  final VoidCallback onRecord;
  final VoidCallback onSend;

  String get _time {
    final m = (recordingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (recordingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      radius: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: isRecording || isSending ? _buildRecording() : _buildIdle(),
      ),
    );
  }

  // ---------- Idle: mic button + hint text ----------
  Widget _buildIdle() {
    // Disabled = faded colors, enabled = actual colors.
    final fill = AppColors.gold.withOpacity(enabled ? 0.18 : 0.05);
    final border = AppColors.gold.withOpacity(enabled ? 0.85 : 0.18);
    final iconColor = AppColors.cream.withOpacity(enabled ? 1.0 : 0.30);

    return Row(
      key: const ValueKey('idle'),
      children: [
        GestureDetector(
          onTap: enabled ? onRecord : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: Border.all(color: border, width: 1.6),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.32),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ]
                  : const [],
            ),
            child: Icon(
              enabled ? Icons.mic_rounded : Icons.mic_off_rounded,
              color: iconColor,
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Column(
              key: ValueKey(enabled),
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  enabled ? 'Ready to answer?' : 'Listen to the question',
                  style: TextStyle(
                    color: Colors.white.withOpacity(enabled ? 1.0 : 0.75),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  enabled
                      ? 'Tap the mic and answer it'
                      : 'After listening to the question, answer it',
                  style: const TextStyle(
                    color: AppColors.mutedGold,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Recording: dot + timer + waveform + send ----------
  Widget _buildRecording() {
    return Row(
      key: const ValueKey('recording'),
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(
            color: AppColors.red,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _time,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: _Waveform(levels: levels)),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: isSending ? null : onSend,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.red.withOpacity(0.22),
              border: Border.all(
                  color: AppColors.red.withOpacity(0.85), width: 1.6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.red.withOpacity(0.30),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Center(
              child: isSending
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.redSoft),
                      ),
                    )
                  : const Icon(Icons.send_rounded,
                      color: AppColors.redSoft, size: 24),
            ),
          ),
        ),
      ],
    );
  }
}

class _Waveform extends StatelessWidget {
  const _Waveform({required this.levels});

  final List<double> levels;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (final level in levels)
            AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 3,
              height: 4 + level.clamp(0.0, 1.0) * 28,
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.55 + level * 0.45),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}
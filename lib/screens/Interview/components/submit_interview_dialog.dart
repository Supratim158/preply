import 'package:flutter/material.dart';
import 'package:preply/screens/Interview/components/glass_container.dart';
import 'package:preply/screens/Interview/result/interview_result.dart';
import 'package:preply/theme/app_colors.dart';
/// Shown after the last answer. Pops with the [InterviewResult] on success.
class SubmitInterviewDialog extends StatefulWidget {
  const SubmitInterviewDialog({super.key, required this.onSubmit});

  final Future<InterviewResult> Function() onSubmit;

  @override
  State<SubmitInterviewDialog> createState() => _SubmitInterviewDialogState();
}

class _SubmitInterviewDialogState extends State<SubmitInterviewDialog> {
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.onSubmit();
      if (mounted) Navigator.of(context).pop(result);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not get your results. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: GlassContainer(
          radius: 28,
          opacity: 0.10,
          glowColor: AppColors.gold,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withOpacity(0.16),
                  border: Border.all(
                      color: AppColors.gold.withOpacity(0.75), width: 1.6),
                ),
                child: const Icon(Icons.check_rounded,
                    color: AppColors.cream, size: 40),
              ),
              const SizedBox(height: 18),
              const Text(
                'Interview completed!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Submit your answers to get your score and detailed feedback.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.mutedGold,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.red, fontSize: 12),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: AppColors.gold.withOpacity(0.4),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.black),
                          ),
                        )
                      : Text(
                          _error != null ? 'Try again' : 'Submit & get details',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
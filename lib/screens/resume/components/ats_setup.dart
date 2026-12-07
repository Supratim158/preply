// lib/screens/resume/components/ats_setup.dart

import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:preply/screens/resume/components/ats_result_page.dart';
import 'package:preply/screens/resume/components/glass_card.dart';
import 'package:preply/services/ats_service.dart';
import 'package:preply/theme/app_colors.dart';

/// Shows the ATS resume bottom sheet. UI only: on submit it closes the sheet
/// and opens the ATS result page.
Future<void> showAtsResumeSheet({
  required BuildContext context,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.55),
    builder: (_) => const AtsResumeSheet(),
  );
}

class AtsResumeSheet extends StatefulWidget {
  const AtsResumeSheet({super.key});

  @override
  State<AtsResumeSheet> createState() => _AtsResumeSheetState();
}

class _AtsResumeSheetState extends State<AtsResumeSheet> {
  Color get _accent => context.goldColor;
  Color get _success => context.isDark ? AtsColors.goldSoft : const Color(0xFFD97706);

  PlatformFile? _selectedResume;
  bool _isPickingFile = false;
  bool _isAnalyzing = false;

  String? _selectedRole;
  final TextEditingController _customRoleController = TextEditingController();
  final TextEditingController _jobDescriptionController =
      TextEditingController();

  static const List<String> _roles = [
    'Software Developer',
    'Software Engineer',
    'Frontend Developer',
    'Backend Developer',
    'Full Stack Developer',
    'Flutter Developer',
    'Android Developer',
    'iOS Developer',
    'Mobile App Developer',
    'Web Developer',
    'Software Tester',
    'QA Engineer',
    'HR',
    'UI/UX Designer',
    'Product Designer',
    'Product Manager',
    'Business Analyst',
    'Data Analyst',
    'Data Scientist',
    'AI/ML Engineer',
    'Data Engineer',
    'DevOps Engineer',
    'Cloud Engineer',
    'Cybersecurity Engineer',
    'Network Engineer',
    'Database Administrator',
    'Embedded Systems Engineer',
    'Blockchain Developer',
    'Game Developer',
    'Technical Support Engineer',
    'Other',
  ];

  bool get _isOtherRole => _selectedRole == 'Other';

  String get _finalRole {
    if (_isOtherRole) return _customRoleController.text.trim();
    return _selectedRole ?? '';
  }

  bool get _canContinue {
    return _selectedResume != null &&
        _selectedRole != null &&
        _finalRole.isNotEmpty &&
        !_isPickingFile &&
        !_isAnalyzing;
  }

  @override
  void dispose() {
    _customRoleController.dispose();
    _jobDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickResume() async {
    setState(() => _isPickingFile = true);

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
        withData: false,
      );

      if (!mounted) return;
      if (result == null || result.files.isEmpty) return;

      setState(() => _selectedResume = result.files.single);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to select resume: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingFile = false);
    }
  }

  Future<void> _analyzeResume() async {
    if (!_canContinue || _isAnalyzing) return;

    setState(() => _isAnalyzing = true);

    try {
      final resumeFile = _selectedResume!;
      final result = await AtsService.analyzeResume(
        filePath: resumeFile.path,
        fileBytes: resumeFile.bytes,
        fileName: resumeFile.name,
        targetRole: _finalRole,
        jobDescription: _jobDescriptionController.text.trim(),
      );

      if (!mounted) return;

      final navigator = Navigator.of(context);
      navigator.pop(result); // close the sheet
      navigator.push(
        MaterialPageRoute(
          builder: (_) => AtsResultPage(
            analysisId:
                (result['_id'] ?? result['resumeId'])?.toString(),
            initialData: result,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.48,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                color: context.sheetBg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
                border: Border.all(color: context.sheetBorder),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
                children: [
                  _buildDragHandle(),
                  const SizedBox(height: 25),
                  _buildHeader(),
                  const SizedBox(height: 28),

                  // 1. Upload resume
                  _buildUploadArea(),
                  if (_selectedResume != null) ...[
                    const SizedBox(height: 18),
                    _buildSelectedResume(),
                  ],

                  // 2. Job role
                  const SizedBox(height: 24),
                  _buildSectionTitle(
                    icon: Icons.work_outline_rounded,
                    title: 'Job Role',
                    subtitle: 'Select the role you\'re applying for.',
                    isRequired: true,
                  ),
                  const SizedBox(height: 12),
                  _buildDropdown(
                    value: _selectedRole,
                    hint: 'Select a job role',
                    items: _roles,
                    onChanged: (value) {
                      setState(() {
                        _selectedRole = value;
                        if (value != 'Other') _customRoleController.clear();
                      });
                    },
                  ),
                  if (_isOtherRole) ...[
                    const SizedBox(height: 12),
                    _buildCustomRoleField(),
                  ],

                  // 3. Job description (optional)
                  const SizedBox(height: 22),
                  _buildSectionTitle(
                    icon: Icons.description_outlined,
                    title: 'Job Description',
                    subtitle:
                        'Paste the job description for a more accurate analysis.',
                    isRequired: false,
                  ),
                  const SizedBox(height: 12),
                  _buildJobDescriptionField(),

                  const SizedBox(height: 20),
                  _buildRequirements(),
                  const SizedBox(height: 28),
                  _buildContinueButton(),
                  const SizedBox(height: 13),
                  Text(
                    'Your resume will be analyzed for ATS compatibility, '
                    'skills, keywords, formatting, and improvement areas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.textMuted, fontSize: 11, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        width: 42,
        height: 5,
        decoration: BoxDecoration(
          color: context.isDark ? Colors.white.withOpacity(0.28) : Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            gradient: const LinearGradient(
              colors: [AtsColors.goldSoft, AtsColors.gold],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.25),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.analytics_rounded,
              color: Colors.black87, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Check your ATS score',
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Upload your resume and discover how to improve it.',
                style: TextStyle(color: context.textSecondary, fontSize: 12.5, height: 1.5),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Close',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.close_rounded, color: context.textSecondary),
        ),
      ],
    );
  }

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isRequired,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _accent, size: 21),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isRequired
                          ? _accent.withOpacity(0.15)
                          : (context.isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.05)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isRequired ? 'Required' : 'Optional',
                      style: TextStyle(
                        color: isRequired ? _accent : context.textMuted,
                        fontSize: 9,
                        fontWeight:
                            isRequired ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(color: context.textSecondary, fontSize: 11.5, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: context.innerCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.innerCardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: context.sheetBg,
          borderRadius: BorderRadius.circular(16),
          hint: Text(hint, style: TextStyle(color: context.textSecondary, fontSize: 13)),
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: context.textSecondary),
          style: TextStyle(color: context.textPrimary, fontSize: 13),
          items: items
              .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    Widget? prefix,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: context.textMuted, fontSize: 12, height: 1.5),
      prefixIcon: prefix,
      filled: true,
      fillColor: context.innerCardBg,
      contentPadding: padding,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: context.innerCardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _accent, width: 1.3),
      ),
    );
  }

  Widget _buildCustomRoleField() {
    return TextField(
      controller: _customRoleController,
      style: TextStyle(color: context.textPrimary, fontSize: 13),
      onChanged: (_) => setState(() {}),
      decoration: _fieldDecoration(
        hint: 'Enter your job role, e.g. AI Research Engineer',
        prefix: Icon(Icons.edit_outlined, color: _accent, size: 20),
      ),
    );
  }

  Widget _buildJobDescriptionField() {
    return TextField(
      controller: _jobDescriptionController,
      maxLines: 4,
      style: TextStyle(color: context.textPrimary, fontSize: 13, height: 1.5),
      decoration: _fieldDecoration(
        hint: 'Paste the job description here for better keyword matching...',
        padding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildUploadArea() {
    return GestureDetector(
      onTap: _isPickingFile ? null : _pickResume,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
        decoration: BoxDecoration(
          color: _accent.withOpacity(0.07),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _accent.withOpacity(0.55), width: 1.2),
        ),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: _isPickingFile
                    ? SizedBox(
                        width: 27,
                        height: 27,
                        child: CircularProgressIndicator(
                            color: _accent, strokeWidth: 2.5),
                      )
                    : Icon(Icons.cloud_upload_rounded,
                        color: _accent, size: 34),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _selectedResume == null
                  ? 'Upload your resume'
                  : 'Choose a different resume',
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap here to browse files on your device',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.textSecondary, fontSize: 11.5),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: context.innerCardBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.picture_as_pdf_rounded, color: _accent, size: 17),
                  const SizedBox(width: 7),
                  Text(
                    'PDF files only',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequirements() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: context.innerCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.innerCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What you will get',
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 13),
          _RequirementRow(
              icon: Icons.speed_rounded, text: 'ATS compatibility score'),
          const SizedBox(height: 10),
          _RequirementRow(
              icon: Icons.key_rounded, text: 'Skills and missing keywords'),
          const SizedBox(height: 10),
          _RequirementRow(
              icon: Icons.trending_up_rounded,
              text: 'Personalized improvement suggestions'),
        ],
      ),
    );
  }

  Widget _buildSelectedResume() {
    final resume = _selectedResume!;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _success.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _success.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.picture_as_pdf_rounded, color: _success, size: 27),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resume.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _formatFileSize(resume.size),
                  style: TextStyle(color: context.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove resume',
            onPressed: () => setState(() => _selectedResume = null),
            icon: const Icon(Icons.delete_outline_rounded,
                color: AtsColors.warn, size: 21),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    final enabled = _canContinue;

    final btnTextColor = context.isDark ? Colors.black87 : Colors.white;

    return SizedBox(
      height: 54,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: enabled
              ? (context.isDark
                  ? const LinearGradient(
                      colors: [AtsColors.goldSoft, AtsColors.gold])
                  : const LinearGradient(
                      colors: [Color(0xFFD97706), Color(0xFFB45309)]))
              : LinearGradient(
                  colors: [
                    context.isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08),
                    context.isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.04),
                  ]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: _accent.withOpacity(0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [],
        ),
        child: ElevatedButton(
          onPressed: enabled ? _analyzeResume : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _isAnalyzing
                ? [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(btnTextColor),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Analyzing with AI...',
                      style: TextStyle(
                        color: btnTextColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ]
                : [
                    Text(
                      'Analyze my resume',
                      style: TextStyle(
                        color: btnTextColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: btnTextColor,
                      size: 19,
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RequirementRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: context.goldColor, size: 17),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: context.textSecondary, fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}
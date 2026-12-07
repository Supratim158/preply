import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:preply/services/interview_service.dart';
import 'package:preply/theme/app_colors.dart';

import 'interview_question_page.dart';

/// Experience level shown in the dropdown.
enum ExperienceLevel {
  fresher('Fresher', '0–1 yr'),
  intermediate('Intermediate', '2–5 yrs'),
  senior('Senior', '5+ yrs');

  final String title;
  final String range;

  const ExperienceLevel(this.title, this.range);

  String get label => '$title ($range)';
}

/// Returned when the user presses Continue.
class InterviewSetupResult {
  final String role;
  final ExperienceLevel experience;

  /// Optional. Empty string when the user skipped it.
  final String jobDescription;

  final PlatformFile resume;

  const InterviewSetupResult({
    required this.role,
    required this.experience,
    required this.jobDescription,
    required this.resume,
  });

  bool get hasJobDescription => jobDescription.isNotEmpty;
}

Future<InterviewSetupResult?> showInterviewSetupSheet({
  required BuildContext context,
}) {
  return showModalBottomSheet<InterviewSetupResult>(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.6),
    builder: (_) => const InterviewSetupSheet(),
  );
}

class InterviewSetupSheet extends StatefulWidget {
  const InterviewSetupSheet({super.key});

  @override
  State<InterviewSetupSheet> createState() => _InterviewSetupSheetState();
}

class _InterviewSetupSheetState extends State<InterviewSetupSheet> {
  final TextEditingController _customRoleController = TextEditingController();
  final TextEditingController _jobDescController = TextEditingController();

  String? _selectedRole;
  ExperienceLevel? _selectedExperience;
  PlatformFile? _uploadedResume;
  bool _isPickingFile = false;
  bool _isStarting = false;

  Color get _gold => context.goldColor;
  Color get _goldSoft => context.goldSoftColor;

  // Low-opacity gold palette
  static const Color _sheetBackground = Color(0xFF0C0A06);
  static const Color _menuBackground = Color(0xFF14110A);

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

  String get _finalRole =>
      _isOtherRole ? _customRoleController.text.trim() : (_selectedRole ?? '');

  bool get _canContinue =>
      _finalRole.isNotEmpty &&
      _selectedExperience != null &&
      _uploadedResume != null &&
      !_isPickingFile &&
      !_isStarting;

  @override
  void dispose() {
    _customRoleController.dispose();
    _jobDescController.dispose();
    super.dispose();
  }

  // ---------------- Actions ----------------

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

      setState(() => _uploadedResume = result.files.single);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not select resume: $error');
    } finally {
      if (mounted) setState(() => _isPickingFile = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: _menuBackground,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _startInterview() async {
    if (!_canContinue || _isStarting) {
      if (!_canContinue) {
        String message = 'Please complete all required fields.';

        if (_selectedRole == null) {
          message = 'Please select an interview role.';
        } else if (_isOtherRole && _customRoleController.text.trim().isEmpty) {
          message = 'Please enter your desired role.';
        } else if (_uploadedResume == null) {
          message = 'Please upload your resume.';
        } else if (_selectedExperience == null) {
          message = 'Please select your experience level.';
        }

        _showMessage(message);
      }
      return;
    }

    setState(() => _isStarting = true);

    try {
      String backendExp = 'freshie';
      if (_selectedExperience == ExperienceLevel.intermediate) {
        backendExp = 'intermediate';
      } else if (_selectedExperience == ExperienceLevel.senior) {
        backendExp = 'senior';
      }

      final response = await InterviewService.startInterview(
        filePath: _uploadedResume!.path,
        fileBytes: _uploadedResume!.bytes,
        fileName: _uploadedResume!.name,
        targetRole: _finalRole,
        jobDescription: _jobDescController.text.trim(),
        experienceLevel: backendExp,
      );

      if (!mounted) return;

      final data = (response['data'] as Map<String, dynamic>?) ?? {};
      final interviewId = data['interviewId']?.toString() ?? '';
      final currentQ = data['currentQuestion'] as Map<String, dynamic>?;
      final firstQuestion = currentQ?['question']?.toString() ??
          'Tell me about yourself and your background.';

      final setup = InterviewSetupResult(
        role: _finalRole,
        experience: _selectedExperience!,
        jobDescription: _jobDescController.text.trim(),
        resume: _uploadedResume!,
      );

      final navigator = Navigator.of(context);

      // Close the sheet and return the result.
      navigator.pop(setup);

      // Open the interview page.
      navigator.push(
        MaterialPageRoute(
          builder: (_) => InterviewQuestionPage(
            interviewId: interviewId,
            jobRole: setup.role,
            initialQuestion: firstQuestion,
            totalQuestions: 10,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isStarting = false);
      }
    }
  }

  // ---------------- Build ----------------

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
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
                padding: EdgeInsets.fromLTRB(
                  22,
                  12,
                  22,
                  28 + MediaQuery.of(context).viewInsets.bottom,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _gold.withOpacity(context.isDark ? 0.28 : 0.45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildHeader(),
                  const SizedBox(height: 28),

                  // 1. Resume
                  _buildSectionTitle(
                    icon: Icons.description_outlined,
                    title: 'Upload your resume',
                    subtitle: 'Upload a PDF so we can personalise the questions.',
                  ),
                  const SizedBox(height: 14),
                  _buildResumeUpload(),
                  const SizedBox(height: 28),

                  // 2. Role
                  _buildSectionTitle(
                    icon: Icons.work_outline_rounded,
                    title: 'Choose your interview role',
                    subtitle: 'We will tailor the questions to your target role.',
                  ),
                  const SizedBox(height: 14),
                  _buildRoleDropdown(),
                  if (_isOtherRole) ...[
                    const SizedBox(height: 14),
                    _buildCustomRoleField(),
                  ],
                  const SizedBox(height: 28),

                  // 3. Experience
                  _buildSectionTitle(
                    icon: Icons.trending_up_rounded,
                    title: 'Experience level',
                    subtitle: 'Questions will match your seniority.',
                  ),
                  const SizedBox(height: 14),
                  _buildExperienceDropdown(),
                  const SizedBox(height: 28),

                  // 4. Job description (optional)
                  _buildSectionTitle(
                    icon: Icons.article_outlined,
                    title: 'Job description',
                    subtitle: 'Paste the job posting for more relevant questions.',
                    optional: true,
                  ),
                  const SizedBox(height: 14),
                  _buildJobDescriptionField(),
                  const SizedBox(height: 30),

                  _buildContinueButton(),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Your interview will be personalized to your role and resume.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.textMuted,
                        fontSize: 11.5,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------- Header / titles ----------------

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            color: _gold.withOpacity(0.12),
            border: Border.all(color: _gold.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: _gold.withOpacity(0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            Icons.record_voice_over_rounded,
            color: _gold.withOpacity(0.9),
            size: 26,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set up your interview',
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Let’s prepare you for your next opportunity.',
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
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
    bool optional = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _gold.withOpacity(0.85), size: 21),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (optional) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _gold.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: _gold.withOpacity(0.35)),
                      ),
                      child: Text(
                        'Optional',
                        style: TextStyle(
                          color: _goldSoft,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 11.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Resume upload ----------------

  Widget _buildResumeUpload() {
    final file = _uploadedResume;
    if (file == null) return _buildUploadCard();
    return _buildSelectedFileCard(file);
  }

  Widget _buildUploadCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: context.innerCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.innerCardBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _isPickingFile ? null : _pickResume,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  height: 43,
                  width: 43,
                  decoration: BoxDecoration(
                    color: _gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: _gold.withOpacity(0.85),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Upload resume',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Choose a PDF file from your device',
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _isPickingFile
                    ? SizedBox(
                        width: 21,
                        height: 21,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _gold.withOpacity(0.8),
                        ),
                      )
                    : Icon(
                        Icons.add_circle_outline_rounded,
                        color: _gold.withOpacity(0.7),
                        size: 23,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedFileCard(PlatformFile file) {
    final sizeInKb = file.size / 1024;
    final sizeLabel = sizeInKb >= 1024
        ? '${(sizeInKb / 1024).toStringAsFixed(2)} MB'
        : '${sizeInKb.toStringAsFixed(0)} KB';

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 12, 8, 12),
      decoration: BoxDecoration(
        color: _gold.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _gold.withOpacity(0.45)),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: _gold.withOpacity(0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.picture_as_pdf_rounded,
              color: _gold.withOpacity(0.9),
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sizeLabel,
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Change file',
            onPressed: _isPickingFile ? null : _pickResume,
            icon: Icon(
              Icons.swap_horiz_rounded,
              color: _gold.withOpacity(0.75),
              size: 21,
            ),
          ),
          IconButton(
            tooltip: 'Remove file',
            onPressed: () => setState(() => _uploadedResume = null),
            icon: Icon(
              Icons.close_rounded,
              color: context.textSecondary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Dropdowns / fields ----------------

  BoxDecoration get _fieldDecoration => BoxDecoration(
        color: context.innerCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.innerCardBorder),
      );

  Widget _buildRoleDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: _fieldDecoration,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedRole,
          isExpanded: true,
          dropdownColor: context.sheetBg,
          borderRadius: BorderRadius.circular(16),
          hint: Text(
            'Select a role',
            style: TextStyle(color: context.textSecondary, fontSize: 13),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _gold.withOpacity(0.7),
          ),
          style: TextStyle(color: context.textPrimary, fontSize: 13),
          items: _roles
              .map((role) =>
                  DropdownMenuItem<String>(value: role, child: Text(role)))
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedRole = value;
              if (value != 'Other') _customRoleController.clear();
            });
          },
        ),
      ),
    );
  }

  Widget _buildCustomRoleField() {
    return TextField(
      controller: _customRoleController,
      cursorColor: _gold,
      style: TextStyle(color: context.textPrimary, fontSize: 13),
      onChanged: (_) => setState(() {}),
      decoration: _inputDecoration(
        hint: 'Enter your role, e.g. AI Research Engineer',
        prefix: Icon(
          Icons.edit_outlined,
          color: _gold.withOpacity(0.75),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildExperienceDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: _fieldDecoration,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ExperienceLevel>(
          value: _selectedExperience,
          isExpanded: true,
          dropdownColor: context.sheetBg,
          borderRadius: BorderRadius.circular(16),
          hint: Text(
            'Select experience level',
            style: TextStyle(color: context.textSecondary, fontSize: 13),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _gold.withOpacity(0.7),
          ),
          style: TextStyle(color: context.textPrimary, fontSize: 13),
          items: ExperienceLevel.values
              .map(
                (level) => DropdownMenuItem<ExperienceLevel>(
                  value: level,
                  child: Text(level.label),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedExperience = value),
        ),
      ),
    );
  }

  Widget _buildJobDescriptionField() {
    return TextField(
      controller: _jobDescController,
      cursorColor: _gold,
      minLines: 4,
      maxLines: 7,
      maxLength: 2000,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: TextStyle(color: context.textPrimary, fontSize: 13, height: 1.45),
      decoration: _inputDecoration(
        hint: 'Paste the job description here (optional)',
      ).copyWith(
        counterStyle: TextStyle(
          color: context.textMuted,
          fontSize: 10.5,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, Widget? prefix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: context.textSecondary, fontSize: 12),
      prefixIcon: prefix,
      filled: true,
      fillColor: context.innerCardBg,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: context.innerCardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            BorderSide(color: _gold.withOpacity(0.65), width: 1.3),
      ),
    );
  }

  // ---------------- Continue button ----------------

  Widget _buildContinueButton() {
    final active = _canContinue;
    final isDark = context.isDark;
    final btnTextColor = active
        ? (isDark ? context.textPrimary : Colors.white)
        : context.textMuted;

    return GestureDetector(
      onTap: _startInterview,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 54,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: active
              ? (isDark
                  ? null
                  : const LinearGradient(
                      colors: [Color(0xFFD97706), Color(0xFFB45309)],
                    ))
              : null,
          color: active
              ? (isDark ? _gold.withOpacity(0.20) : null)
              : (isDark
                  ? Colors.white.withOpacity(0.06)
                  : Colors.black.withOpacity(0.04)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? (isDark ? _gold.withOpacity(0.65) : Colors.transparent)
                : (isDark
                    ? Colors.white.withOpacity(0.12)
                    : Colors.black.withOpacity(0.08)),
            width: 1.3,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: _gold.withOpacity(isDark ? 0.18 : 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ]
              : const [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _isStarting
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
                    'Setting up your interview...',
                    style: TextStyle(
                      color: btnTextColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ]
              : [
                  Text(
                    'Continue to interview',
                    style: TextStyle(
                      color: btnTextColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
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
    );
  }
}
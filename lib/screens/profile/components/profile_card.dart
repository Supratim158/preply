import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:preply/screens/profile/components/github_connect_card.dart';
import 'package:preply/screens/profile/components/profile_edit.dart';
import 'package:preply/theme/app_colors.dart';

class ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final String? profileImageUrl;
  final List<Map<String, dynamic>> education;
  final List<Map<String, dynamic>> experience;
  final List<String> skills;

  final Future<void> Function(
    Map<String, dynamic> data,
    XFile? image,
  )? onSave;

  final VoidCallback? onDelete;

  const ProfileCard({
    super.key,
    this.name = '',
    this.email = '',
    this.profileImageUrl,
    this.education = const [],
    this.experience = const [],
    this.skills = const [],
    this.onSave,
    this.onDelete,
  });

  Future<void> _openEditor(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => ProfileEditSheet(
        name: name,
        email: email,
        profileImageUrl: profileImageUrl,
        education: education,
        experience: experience,
        skills: skills,
        onSave: onSave,
      ),
    );
  }

  void _openImagePreview(BuildContext context) {
    if (profileImageUrl == null || profileImageUrl!.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (dialogCtx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: profileImageUrl!.startsWith('data:')
                      ? Image.memory(
                          base64Decode(profileImageUrl!.split(',')[1]),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => _avatarFallback(),
                        )
                      : Image.network(
                          profileImageUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => _avatarFallback(),
                        ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.6),
                  ),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: context.sheetBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: context.sheetBorder),
          ),
          title: Text(
            'Delete profile?',
            style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete your profile? '
            'This action cannot be undone.',
            style: TextStyle(color: context.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: context.textMuted),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      onDelete?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.isDark
                ? context.cardBg
                : Colors.white.withOpacity(0.20),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: context.cardBorder,
              width: 1,
            ),
            boxShadow: context.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User header row
              Row(
                children: [
                  _avatar(context, size: 82),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name.isEmpty ? 'Your Profile' : name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.textPrimary,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified_rounded,
                              color: Color(0xFF38BDF8),
                              size: 17,
                            ),
                          ],
                        ),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Three-dot menu (only, no external edit button)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: context.textSecondary,
                      size: 22,
                    ),
                    color: context.sheetBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: context.sheetBorder),
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _openEditor(context);
                      } else if (value == 'delete') {
                        _confirmDelete(context);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_rounded,
                                color: context.textPrimary, size: 18),
                            const SizedBox(width: 10),
                            Text(
                              'Edit Profile',
                              style: TextStyle(color: context.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded,
                                color: Color(0xFFEF4444), size: 18),
                            SizedBox(width: 10),
                            Text(
                              'Delete Profile',
                              style: TextStyle(color: Color(0xFFEF4444)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Education Section: Header and list inside the SAME container
              Builder(
                builder: (context) {
                  final eduColor = context.isDark
                      ? const Color(0xFF38BDF8)
                      : const Color(0xFF0284C7);
                  return _unifiedSectionContainer(
                    context,
                    icon: Icons.school_rounded,
                    iconColor: eduColor,
                    title: 'Education',
                    countLabel: education.isNotEmpty
                        ? '${education.length} ${education.length == 1 ? "Degree" : "Degrees"}'
                        : null,
                    isEmpty: education.isEmpty,
                    emptyText: 'No education details added yet.',
                    children: education.map((item) {
                      return _educationCard(
                        context,
                        degree: item['degree']?.toString() ?? '',
                        fieldOfStudy: item['fieldOfStudy']?.toString() ?? '',
                        institution: item['institution']?.toString() ?? '',
                        period:
                            '${item['startYear'] ?? ''} - ${item['endYear'] ?? ''}',
                        accentColor: eduColor,
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Experience Section: Header and list inside the SAME container
              Builder(
                builder: (context) {
                  final expColor = context.isDark
                      ? const Color(0xFFA855F7)
                      : const Color(0xFF7E22CE);
                  return _unifiedSectionContainer(
                    context,
                    icon: Icons.work_rounded,
                    iconColor: expColor,
                    title: 'Experience',
                    countLabel: experience.isNotEmpty
                        ? '${experience.length} ${experience.length == 1 ? "Position" : "Positions"}'
                        : null,
                    isEmpty: experience.isEmpty,
                    emptyText: 'No experience details added yet.',
                    children: experience.map((item) {
                      return _experienceCard(
                        context,
                        role: item['role']?.toString() ?? '',
                        company: item['company']?.toString() ?? '',
                        description: item['description']?.toString() ?? '',
                        period:
                            '${item['startDate'] ?? ''} - ${item['endDate'] ?? 'Present'}',
                        accentColor: expColor,
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Skills Section
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF34D399).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF34D399),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'Skills & Proficiencies',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (skills.isEmpty)
                _emptyNote(context, 'No skills added yet.')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: skills
                      .map((skill) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDark
                                  ? const Color(0xFF8B5CF6).withOpacity(0.12)
                                  : const Color(0xFF8B5CF6).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color:
                                    const Color(0xFF8B5CF6).withOpacity(0.28),
                                width: 0.9,
                              ),
                            ),
                            child: Text(
                              skill,
                              style: TextStyle(
                                color: context.isDark
                                    ? const Color(0xFFEDE9FE)
                                    : const Color(0xFF6D28D9),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ))
                      .toList(),
                ),

              const SizedBox(height: 20),

              // GitHub Sync Section (below skills)
              const GitHubConnectCard(),
            ],
          ),
        ),
      ),
    );
  }

  /// Avatar: Rounded rectangle, bigger size, no outer border, low golden glow, and tap to view
  Widget _avatar(BuildContext context, {required double size}) {
    return GestureDetector(
      onTap: () => _openImagePreview(context),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          // No outer border, only very low golden glow
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withOpacity(0.18),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: profileImageUrl != null && profileImageUrl!.isNotEmpty
              ? (profileImageUrl!.startsWith('data:')
                  ? Image.memory(
                      base64Decode(profileImageUrl!.split(',')[1]),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _avatarFallback(),
                    )
                  : Image.network(
                      profileImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _avatarFallback(),
                    ))
              : _avatarFallback(),
        ),
      ),
    );
  }

  Widget _avatarFallback() {
    return Container(
      color: const Color(0xFF1E1B4B),
      child: const Icon(
        Icons.person_rounded,
        color: Color(0xFFC4B5FD),
        size: 38,
      ),
    );
  }

  /// Unified container housing both the header (icon + title + count) and item cards
  Widget _unifiedSectionContainer(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? countLabel,
    required bool isEmpty,
    required String emptyText,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.isDark
            ? const Color(0xFF1E293B).withOpacity(0.50)
            : const Color(0xFFE2E8F0).withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.isDark
              ? Colors.white.withOpacity(0.08)
              : const Color(0xFFCBD5E1),
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      iconColor.withOpacity(0.22),
                      iconColor.withOpacity(0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: iconColor.withOpacity(0.25),
                    width: 0.8,
                  ),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
              const Spacer(),
              if (countLabel != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: iconColor.withOpacity(0.25),
                      width: 0.7,
                    ),
                  ),
                  child: Text(
                    countLabel,
                    style: TextStyle(
                      color: iconColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (isEmpty) _emptyNote(context, emptyText) else ...children,
        ],
      ),
    );
  }

  Widget _emptyNote(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: TextStyle(
          color: context.isDark ? context.textMuted : const Color(0xFF475569),
          fontSize: 12,
          fontWeight: FontWeight.w500,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _educationCard(
    BuildContext context, {
    required String degree,
    required String fieldOfStudy,
    required String institution,
    required String period,
    required Color accentColor,
  }) {
    final cleanPeriod = period.replaceAll('null', '').trim();
    final hasPeriod = cleanPeriod != '-' && cleanPeriod.isNotEmpty;
    final primaryTextColor = context.isDark ? Colors.white : const Color(0xFF0F172A);
    final accentTextColor = context.isDark ? accentColor : const Color(0xFF0284C7);
    final subTextColor = context.isDark ? context.textSecondary : const Color(0xFF1E293B);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: context.isDark
            ? const Color(0xFF090D16).withOpacity(0.80)
            : const Color(0xFFCBD5E1).withOpacity(0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.isDark
              ? Colors.white.withOpacity(0.06)
              : const Color(0xFF94A3B8).withOpacity(0.40),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.school_outlined,
                    color: accentColor, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      degree.isNotEmpty ? degree : 'Degree',
                      style: TextStyle(
                        color: primaryTextColor,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (fieldOfStudy.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        fieldOfStudy,
                        style: TextStyle(
                          color: accentTextColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasPeriod) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: accentColor.withOpacity(0.30),
                      width: 0.7,
                    ),
                  ),
                  child: Text(
                    cleanPeriod,
                    style: TextStyle(
                      color: accentTextColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (institution.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.account_balance_outlined,
                  size: 13,
                  color: context.isDark ? context.textMuted : const Color(0xFF475569),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    institution,
                    style: TextStyle(
                      color: subTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _experienceCard(
    BuildContext context, {
    required String role,
    required String company,
    required String description,
    required String period,
    required Color accentColor,
  }) {
    final cleanPeriod = period.replaceAll('null', '').trim();
    final hasPeriod = cleanPeriod != '-' && cleanPeriod.isNotEmpty;
    final primaryTextColor = context.isDark ? Colors.white : const Color(0xFF0F172A);
    final accentTextColor = context.isDark ? accentColor : const Color(0xFF7E22CE);
    final subTextColor = context.isDark ? context.textSecondary : const Color(0xFF1E293B);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: context.isDark
            ? const Color(0xFF090D16).withOpacity(0.80)
            : const Color(0xFFCBD5E1).withOpacity(0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.isDark
              ? Colors.white.withOpacity(0.06)
              : const Color(0xFF94A3B8).withOpacity(0.40),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.work_outline_rounded,
                    color: accentColor, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.isNotEmpty ? role : 'Position',
                      style: TextStyle(
                        color: primaryTextColor,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (company.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.business_rounded,
                            size: 12,
                            color: accentTextColor.withOpacity(0.85),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            company,
                            style: TextStyle(
                              color: accentTextColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (hasPeriod) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: accentColor.withOpacity(0.30),
                      width: 0.7,
                    ),
                  ),
                  child: Text(
                    cleanPeriod,
                    style: TextStyle(
                      color: accentTextColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: context.isDark ? Colors.white.withOpacity(0.025) : Colors.black.withOpacity(0.025),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                    color: accentColor.withOpacity(0.45),
                    width: 2.5,
                  ),
                ),
              ),
              child: Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: subTextColor,
                  fontSize: 11.5,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

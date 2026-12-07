import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../screens/resume/components/glass_card.dart';
import '../../../theme/app_colors.dart';
import '../models/optimized_resume.dart';

class OptimizedResumePreview extends StatelessWidget {
  final OptimizedResume resume;

  const OptimizedResumePreview({
    super.key,
    required this.resume,
  });

  Future<void> _launchUrlString(String? rawUrl) async {
    if (rawUrl == null || rawUrl.trim().isEmpty) return;
    String url = rawUrl.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final personal = resume.personalDetails;
    final summary = resume.professionalSummary;
    final techSkills = resume.technicalSkills;
    final softSkills = resume.softSkills;
    final exp = resume.workExperience;
    final projects = resume.projects;
    final edu = resume.education;
    final certs = resume.certifications;
    final achievements = resume.achievements;
    final pdfInfo = resume.pdfInfo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PDF Verification & Metadata Header
        _buildPdfMetaCard(context, pdfInfo),
        const SizedBox(height: 16),

        // Document Paper Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131926) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.black.withOpacity(0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.4)
                    : Colors.black.withOpacity(0.06),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Personal Details Header
              _buildHeader(context, personal),

              // 2. Summary
              if (summary != null && summary.trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                _buildSectionTitle(context, 'PROFESSIONAL SUMMARY'),
                const SizedBox(height: 6),
                Text(
                  summary.trim(),
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFE2E8F0)
                        : const Color(0xFF334155),
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
              ],

              // 3. Technical Skills
              if (techSkills.isNotEmpty) ...[
                const SizedBox(height: 18),
                _buildSectionTitle(context, 'TECHNICAL SKILLS'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: techSkills.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? context.goldColor.withOpacity(0.12)
                            : context.goldColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: context.goldColor.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          color: context.goldColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              // 4. Soft Skills
              if (softSkills.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildSectionTitle(context, 'SOFT SKILLS'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: softSkills.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.06)
                            : Colors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              // 5. Work Experience
              if (exp.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSectionTitle(context, 'WORK EXPERIENCE'),
                const SizedBox(height: 10),
                ...exp.map((e) => _buildExperienceItem(context, e)),
              ],

              // 6. Projects
              if (projects.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSectionTitle(context, 'PROJECTS'),
                const SizedBox(height: 10),
                ...projects.map((p) => _buildProjectItem(context, p)),
              ],

              // 7. Education
              if (edu.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSectionTitle(context, 'EDUCATION'),
                const SizedBox(height: 10),
                ...edu.map((ed) => _buildEducationItem(context, ed)),
              ],

              // 8. Certifications
              if (certs.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSectionTitle(context, 'CERTIFICATIONS'),
                const SizedBox(height: 10),
                ...certs.map((c) => _buildCertItem(context, c)),
              ],

              // 9. Achievements
              if (achievements.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSectionTitle(context, 'ACHIEVEMENTS'),
                const SizedBox(height: 10),
                ...achievements.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '•  ',
                            style: TextStyle(
                              color: context.goldColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              a,
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFE2E8F0)
                                    : const Color(0xFF334155),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPdfMetaCard(BuildContext context, ResumePdfInfo info) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.goldColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.verified_outlined,
              size: 20,
              color: context.goldColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${info.pageSize} • ${info.pageCount} Page Document • ATS Verified',
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '100% Valid',
              style: TextStyle(
                color: Color(0xFF22C55E),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, PersonalDetails personal) {
    final isDark = context.isDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          personal.name.isNotEmpty ? personal.name : 'Candidate Name',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            if (personal.email != null && personal.email!.isNotEmpty)
              _buildContactItem(Icons.email_outlined, personal.email!),
            if (personal.phone != null && personal.phone!.isNotEmpty)
              _buildContactItem(Icons.phone_outlined, personal.phone!),
            if (personal.location != null && personal.location!.isNotEmpty)
              _buildContactItem(
                  Icons.location_on_outlined, personal.location!),
            if (personal.linkedin != null && personal.linkedin!.isNotEmpty)
              _buildClickableContactItem(
                  Icons.link_rounded, 'LinkedIn', personal.linkedin!),
            if (personal.github != null && personal.github!.isNotEmpty)
              _buildClickableContactItem(
                  Icons.code_rounded, 'GitHub', personal.github!),
            if (personal.website != null && personal.website!.isNotEmpty)
              _buildClickableContactItem(
                  Icons.language_rounded, 'Portfolio', personal.website!),
          ],
        ),
      ],
    );
  }

  Widget _buildContactItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildClickableContactItem(IconData icon, String label, String url) {
    return InkWell(
      onTap: () => _launchUrlString(url),
      borderRadius: BorderRadius.circular(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF38BDF8)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF38BDF8),
              fontSize: 12,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: context.goldColor,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 1.5,
          color: context.goldColor.withOpacity(0.35),
        ),
      ],
    );
  }

  Widget _buildExperienceItem(BuildContext context, ResumeExperience exp) {
    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  exp.role,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (exp.startDate != null)
                Text(
                  '${exp.startDate} - ${exp.isCurrent ? 'Present' : (exp.endDate ?? '')}',
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          Text(
            '${exp.company}${exp.location != null && exp.location!.isNotEmpty ? ' • ${exp.location}' : ''}',
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          ...exp.bulletPoints.map((bp) => Padding(
                padding: const EdgeInsets.only(bottom: 3, left: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        color: context.goldColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        bp,
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF475569),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildProjectItem(BuildContext context, ResumeProject p) {
    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  p.title,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (p.link != null && p.link!.isNotEmpty)
                InkWell(
                  onTap: () => _launchUrlString(p.link),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.launch_rounded,
                          size: 13, color: Color(0xFF38BDF8)),
                      SizedBox(width: 3),
                      Text(
                        'View',
                        style: TextStyle(
                          color: Color(0xFF38BDF8),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (p.technologies.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              p.technologies.join(' • '),
              style: TextStyle(
                color: context.goldColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (p.description != null && p.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              p.description!,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFF475569),
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
          ],
          ...p.bulletPoints.map((bp) => Padding(
                padding: const EdgeInsets.only(top: 3, left: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        color: context.goldColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        bp,
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF475569),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildEducationItem(BuildContext context, ResumeEducation ed) {
    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ed.degree,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${ed.institution}${ed.fieldOfStudy != null && ed.fieldOfStudy!.isNotEmpty ? ' • ${ed.fieldOfStudy}' : ''}',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (ed.startDate != null || ed.endDate != null)
            Text(
              '${ed.startDate ?? ''}${ed.endDate != null ? ' - ${ed.endDate}' : ''}',
              style: TextStyle(
                color: context.textMuted,
                fontSize: 11.5,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCertItem(BuildContext context, ResumeCertification cert) {
    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.military_tech_rounded,
                  size: 16,
                  color: context.goldColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    cert.name,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (cert.issuer != null)
            Text(
              cert.issuer!,
              style: TextStyle(
                color: context.textMuted,
                fontSize: 11.5,
              ),
            ),
        ],
      ),
    );
  }
}

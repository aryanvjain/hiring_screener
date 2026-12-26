import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/job_store.dart';
import '../../core/models/application.dart';
import '../../core/models/score_item.dart';
import '../../core/theme.dart';
import 'company_mock_store.dart';
import 'company_widgets.dart';

class CandidateDetailScreen extends StatefulWidget {
  final String? applicationId;

  const CandidateDetailScreen({super.key, this.applicationId});

  @override
  State<CandidateDetailScreen> createState() => _CandidateDetailScreenState();
}

class _CandidateDetailScreenState extends State<CandidateDetailScreen> {
  final CompanyMockStore _store = CompanyMockStore.instance;

  String? get _resolvedApplicationId {
    if (widget.applicationId != null) return widget.applicationId;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is String) return routeArgs;
    if (routeArgs is Application) return routeArgs.id;
    return null;
  }

  Future<void> _copyText(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard')),
    );
  }

  Future<void> _openLink(String label, String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null &&
        await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
          webOnlyWindowName: '_blank',
        )) {
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not open $label: $url'),
        action: SnackBarAction(
          label: 'Copy',
          onPressed: () => _copyText(label, url),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final application = _store.getApplicationById(_resolvedApplicationId);
    if (application == null) {
      return Scaffold(
        body: ScreenEmptyState(
          icon: Icons.person_off_outlined,
          title: 'Candidate not found',
          subtitle: 'This submission could not be loaded.',
          actionLabel: 'Back',
          onAction: () => Navigator.pop(context),
        ),
      );
    }

    final job = JobStore.instance.getJobById(application.jobId);
    final jobApps = _store.applicationsForJob(application.jobId);
    final rankIndex = jobApps.indexWhere((a) => a.id == application.id);
    final rankLabel = rankIndex >= 0 ? 'Rank #${rankIndex + 1}' : 'Candidate';
    final isGraded = application.status == ApplicationStatus.graded &&
        application.score != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Color(0x0D0F172A), blurRadius: 8),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_rounded, size: 18),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Candidate Report',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      rankLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  // Gradient Hero Score Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF1E1B4B),
                          Color(0xFF3730A3),
                          Color(0xFF4F46E5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (job != null)
                                Text(
                                  job.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Text(
                                application.candidateName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isGraded
                                      ? const Color(0x3310B981)
                                      : Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isGraded ? '✓ AI Graded' : 'Evaluating',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isGraded
                                        ? const Color(0xFF6EE7B7)
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF6EE7B7),
                              width: 3.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isGraded
                                    ? '${application.score!.round()}'
                                    : '--',
                                style: AppTheme.mono.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1,
                                ),
                              ),
                              Text(
                                '/100',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Clickable GitHub & Resume Pills
                  Row(
                    children: [
                      if (application.repoUrl != null &&
                          application.repoUrl!.isNotEmpty)
                        Expanded(
                          child: _LinkPill(
                            icon: Icons.code_rounded,
                            iconBg: const Color(0xFF0F172A),
                            iconColor: Colors.white,
                            title: 'GitHub Repo',
                            subtitle: 'Open ↗',
                            onTap: () => _openLink(
                              'GitHub Repo',
                              application.repoUrl!,
                            ),
                            onLongPress: () => _copyText(
                              'GitHub Repo',
                              application.repoUrl!,
                            ),
                          ),
                        ),
                      if (application.repoUrl != null &&
                          application.resumeUrl != null)
                        const SizedBox(width: 10),
                      if (application.resumeUrl != null &&
                          application.resumeUrl!.isNotEmpty)
                        Expanded(
                          child: _LinkPill(
                            icon: Icons.description_outlined,
                            iconBg: const Color(0xFFEEF2FF),
                            iconColor: AppColors.indigo,
                            title: 'Resume PDF',
                            subtitle: 'Open ↗',
                            onTap: () => _openLink(
                              'Resume',
                              application.resumeUrl!,
                            ),
                            onLongPress: () => _copyText(
                              'Resume',
                              application.resumeUrl!,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // AI Usage Note
                  if (application.aiUsageNote != null &&
                      application.aiUsageNote!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CANDIDATE AI USAGE NOTE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.indigo,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '“${application.aiUsageNote!}”',
                            style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: Color(0xFF334155),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  // Rubric Breakdown Card
                  if (isGraded)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0F0F172A),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rubric Breakdown',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...application.breakdown
                              .map((item) => _RubricBar(item: item)),
                        ],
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
}

class _LinkPill extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _LinkPill({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D0F172A),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: iconBg,
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.indigo,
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
}

class _RubricBar extends StatelessWidget {
  final ScoreItem item;
  const _RubricBar({required this.item});

  @override
  Widget build(BuildContext context) {
    final ratio = item.maxPoints == 0
        ? 0.0
        : (item.points / item.maxPoints).clamp(0.0, 1.0);
    final color = ratio >= 0.85
        ? const Color(0xFF10B981)
        : ratio >= 0.65
            ? AppColors.indigo
            : const Color(0xFFF59E0B);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.criterion,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Text(
                '${item.points.round()}/${item.maxPoints.round()}',
                style: AppTheme.mono.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.reason,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
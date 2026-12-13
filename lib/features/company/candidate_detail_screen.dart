import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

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
        appBar: AppBar(title: const Text('Candidate Report')),
        body: ScreenEmptyState(
          icon: Icons.person_off_outlined,
          title: 'Candidate not found',
          subtitle: 'This submission could not be loaded.',
          actionLabel: 'Back to Shortlist',
          onAction: () => Navigator.pop(context),
        ),
      );
    }

    final job = _store.getJobById(application.jobId);
    final jobApps = _store.applicationsForJob(application.jobId);
    final rankIndex = jobApps.indexWhere((a) => a.id == application.id);
    final rankLabel = rankIndex >= 0 ? 'Rank #${rankIndex + 1}' : 'Candidate';
    final isGraded = application.status == ApplicationStatus.graded &&
        application.score != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Candidate Report'),
        actions: [
          if (isGraded)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.screen),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    rankLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.amber,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: AppColors.slate,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (job != null) ...[
                        Text(
                          job.title,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.white.withValues(
                                      alpha: 0.72,
                                    ),
                                  ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        application.candidateName,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(color: AppColors.white),
                      ),
                      const SizedBox(height: 6),
                      StatusPill.forApplication(application),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isGraded
                          ? AppColors.emerald.withValues(alpha: 0.5)
                          : AppColors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        isGraded ? '${application.score!.round()}' : '--',
                        style: AppTheme.mono.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: isGraded
                              ? AppColors.emerald
                              : AppColors.white,
                        ),
                      ),
                      Text(
                        '/ 100',
                        style: AppTheme.mono.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          if (application.repoUrl != null &&
              application.repoUrl!.isNotEmpty) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () =>
                    _openLink('GitHub Repository', application.repoUrl!),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.code_rounded,
                          size: 20, color: AppColors.indigo),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GitHub Repository',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              application.repoUrl!,
                              style: AppTheme.mono.copyWith(
                                fontSize: 12,
                                color: AppColors.indigo,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy repository link',
                        onPressed: () => _copyText(
                            'Repository URL', application.repoUrl!),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                      ),
                      const Icon(Icons.open_in_new_rounded,
                          size: 18, color: AppColors.indigo),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
          ],
          if (application.resumeUrl != null &&
              application.resumeUrl!.isNotEmpty) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _openLink('Resume', application.resumeUrl!),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.description_outlined,
                          size: 20, color: AppColors.slate),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Candidate Resume',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              application.resumeUrl!,
                              style: AppTheme.mono.copyWith(
                                fontSize: 12,
                                color: AppColors.indigo,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy resume link',
                        onPressed: () =>
                            _copyText('Resume URL', application.resumeUrl!),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                      ),
                      const Icon(Icons.open_in_new_rounded,
                          size: 18, color: AppColors.indigo),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
          ],
          if (application.aiUsageNote != null &&
              application.aiUsageNote!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.indigo.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                border: const Border(
                  left: BorderSide(color: AppColors.indigo, width: 3.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CANDIDATE AI USAGE NOTE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.indigo,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '“${application.aiUsageNote!}”',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.l),
          ],
          if (!isGraded)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Row(
                  children: [
                    const Icon(Icons.hourglass_top_rounded,
                        color: AppColors.amber),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Text(
                        application.status == ApplicationStatus.submitted
                            ? 'This repository is currently being evaluated by the AI grader. Detailed rubric scores will appear once complete.'
                            : 'This candidate has not submitted a repository yet.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Text(
              'Rubric Score Breakdown',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.m),
            ...application.breakdown.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: _BreakdownCard(item: item),
              ),
            ),
            if (application.feedback != null &&
                application.feedback!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.m),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Evaluation Summary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        application.feedback!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final ScoreItem item;

  const _BreakdownCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final ratio =
        item.maxPoints == 0 ? 0.0 : (item.points / item.maxPoints).clamp(0.0, 1.0);
    final barColor = ratio >= 0.85
        ? AppColors.emerald
        : ratio >= 0.65
            ? AppColors.indigo
            : AppColors.amber;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.criterion,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Text(
                  '${item.points.round()} / ${item.maxPoints.round()}',
                  style: AppTheme.mono.copyWith(
                    fontSize: 13,
                    color: barColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              item.reason,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
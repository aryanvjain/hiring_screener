import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  bool _isLoading = false;
  String? _errorMessage;

  String? get _resolvedApplicationId {
    if (widget.applicationId != null) return widget.applicationId;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is String) return routeArgs;
    if (routeArgs is Application) return routeArgs.id;
    return null;
  }

  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  void _copyLink(String label, String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final application = _store.getApplicationById(_resolvedApplicationId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Candidate Evaluation'),
        actions: [
          if (application != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.screen),
              child: Center(
                child: StatusPill.forApplication(application),
              ),
            ),
        ],
      ),
      body: _buildBody(application),
    );
  }

  Widget _buildBody(Application? app) {
    if (_isLoading) {
      return const ScreenLoadingState(
        message: 'Loading candidate evaluation...',
      );
    }
    if (_errorMessage != null) {
      return ScreenErrorState(message: _errorMessage!, onRetry: _reload);
    }
    if (app == null) {
      return ScreenEmptyState(
        icon: Icons.person_off_outlined,
        title: 'Candidate not found',
        subtitle: 'Return to the shortlist to select a candidate submission.',
        actionLabel: 'Back to Shortlist',
        onAction: () => Navigator.pop(context),
      );
    }

    final isGraded =
        app.status == ApplicationStatus.graded && app.score != null;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.l),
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
                    Text(
                      app.jobTitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.indigo,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app.candidateName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.white,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app.submittedAt != null
                          ? 'Submitted ${formatRelativeDate(app.submittedAt)}'
                          : 'Applied ${formatRelativeDate(app.appliedAt)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.7),
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: (isGraded ? AppColors.emerald : AppColors.amber)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  border: Border.all(
                    color: (isGraded ? AppColors.emerald : AppColors.amber)
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      isGraded ? '${app.score!.round()}/100' : '--/100',
                      style: AppTheme.mono.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isGraded ? AppColors.emerald : AppColors.amber,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isGraded ? 'Total Score' : 'Pending',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                isGraded ? AppColors.emerald : AppColors.amber,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        _LinkCard(
          icon: Icons.code_rounded,
          label: 'GitHub Repository',
          value: app.repoUrl ?? 'Not submitted yet',
          onCopy: app.repoUrl != null
              ? () => _copyLink('Repository URL', app.repoUrl!)
              : null,
        ),
        const SizedBox(height: AppSpacing.s),
        _LinkCard(
          icon: Icons.description_outlined,
          label: 'Candidate Resume',
          value: (app.resumeUrl != null && app.resumeUrl!.isNotEmpty)
              ? app.resumeUrl!
              : 'No resume provided',
          onCopy: (app.resumeUrl != null && app.resumeUrl!.isNotEmpty)
              ? () => _copyLink('Resume URL', app.resumeUrl!)
              : null,
        ),
        const SizedBox(height: AppSpacing.m),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.indigo.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            border: Border(
              left: const BorderSide(color: AppColors.indigo, width: 4),
              top: BorderSide(color: AppColors.indigo.withValues(alpha: 0.25)),
              right:
                  BorderSide(color: AppColors.indigo.withValues(alpha: 0.25)),
              bottom:
                  BorderSide(color: AppColors.indigo.withValues(alpha: 0.25)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI Usage Note',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.indigo,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                (app.aiUsageNote != null && app.aiUsageNote!.isNotEmpty)
                    ? app.aiUsageNote!
                    : 'No AI usage note submitted yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        Text(
          'Rubric Score Breakdown',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.s),
        if (app.breakdown.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(
                    Icons.hourglass_top_rounded,
                    color: AppColors.amber,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      app.status == ApplicationStatus.submitted
                          ? 'AI is reviewing your code. Criterion scores and explanations will appear here shortly.'
                          : 'Waiting for candidate repository submission before AI grading.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...app.breakdown.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: _CriterionScoreCard(item: item),
            ),
          ),
        if (app.feedback != null && app.feedback!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.m),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overall AI Evaluation',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    app.feedback!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LinkCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  const _LinkCard({
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final hasLink = onCopy != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                icon,
                size: 18,
                color: hasLink ? AppColors.indigo : AppColors.grey,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hasLink
                        ? AppTheme.mono.copyWith(
                            fontSize: 12,
                            color: AppColors.indigo,
                          )
                        : Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.grey,
                            ),
                  ),
                ],
              ),
            ),
            if (hasLink)
              IconButton(
                tooltip: 'Copy link',
                onPressed: onCopy,
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: AppColors.grey,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CriterionScoreCard extends StatelessWidget {
  final ScoreItem item;

  const _CriterionScoreCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final ratio = item.maxPoints <= 0
        ? 0.0
        : (item.points / item.maxPoints).clamp(0.0, 1.0);
    final scoreColor = ratio >= 0.75
        ? AppColors.emerald
        : (ratio >= 0.5 ? AppColors.indigo : AppColors.amber);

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
                Text(
                  '${item.points.round()} / ${item.maxPoints.round()}',
                  style: AppTheme.mono.copyWith(
                    fontSize: 13,
                    color: scoreColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.reason,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.slate,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
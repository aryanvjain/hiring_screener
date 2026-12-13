import 'package:flutter/material.dart';

import '../../core/models/application.dart';
import '../../core/models/job.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import 'company_mock_store.dart';
import 'company_widgets.dart';

class ShortlistScreen extends StatefulWidget {
  final String? jobId;

  const ShortlistScreen({super.key, this.jobId});

  @override
  State<ShortlistScreen> createState() => _ShortlistScreenState();
}

class _ShortlistScreenState extends State<ShortlistScreen> {
  final CompanyMockStore _store = CompanyMockStore.instance;
  bool _isLoading = false;
  String? _errorMessage;
  bool _onlyGraded = false;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  String? get _resolvedJobId {
    if (widget.jobId != null) return widget.jobId;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is String) return routeArgs;
    if (routeArgs is Job) return routeArgs.id;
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

  @override
  Widget build(BuildContext context) {
    final job = _store.getJobById(_resolvedJobId);
    final allApps = job == null
        ? const <Application>[]
        : _store.applicationsForJob(job.id);
    final displayedApps = _onlyGraded
        ? allApps.where((a) => a.status == ApplicationStatus.graded).toList()
        : allApps;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ranked Shortlist',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (job != null)
              Text(
                job.title,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.screen),
            child: FilterChip(
              label: const Text('Graded only'),
              selected: _onlyGraded,
              selectedColor: AppColors.emerald.withValues(alpha: 0.16),
              checkmarkColor: AppColors.emerald,
              labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _onlyGraded ? AppColors.emerald : AppColors.slate,
                    fontWeight: FontWeight.w600,
                  ),
              onSelected: (val) => setState(() => _onlyGraded = val),
            ),
          ),
        ],
      ),
      body: _buildBody(job, displayedApps),
    );
  }

  Widget _buildBody(Job? job, List<Application> applications) {
    if (_isLoading) {
      return const ScreenLoadingState(message: 'Loading ranked shortlist...');
    }
    if (_errorMessage != null) {
      return ScreenErrorState(message: _errorMessage!, onRetry: _reload);
    }
    if (job == null) {
      return ScreenEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Role not found',
        subtitle: 'Select a posted role from Company Home to view candidates.',
        actionLabel: 'Back to Company Home',
        onAction: () => Navigator.pop(context),
      );
    }
    if (applications.isEmpty) {
      return ScreenEmptyState(
        icon: Icons.people_outline_rounded,
        title: _onlyGraded ? 'No graded submissions yet' : 'No applicants yet',
        subtitle: _onlyGraded
            ? 'Submissions currently under AI review will appear here once graded.'
            : 'Candidates who apply to ${job.title} will appear in ranked order here.',
      );
    }

    return RefreshIndicator(
      color: AppColors.indigo,
      onRefresh: _reload,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.screen),
        itemCount: applications.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
        itemBuilder: (context, index) {
          final app = applications[index];
          final rank = index + 1;
          return _CandidateRankCard(
            rank: rank,
            application: app,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.candidateDetail,
              arguments: app.id,
            ),
          );
        },
      ),
    );
  }
}

class _CandidateRankCard extends StatelessWidget {
  final int rank;
  final Application application;
  final VoidCallback onTap;

  const _CandidateRankCard({
    required this.rank,
    required this.application,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isGraded = application.status == ApplicationStatus.graded &&
        application.score != null;
    final isTopRank = isGraded && rank == 1;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        side: BorderSide(
          color: isTopRank
              ? AppColors.emerald.withValues(alpha: 0.7)
              : AppColors.border,
          width: isTopRank ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isTopRank
                          ? AppColors.amber.withValues(alpha: 0.16)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isTopRank ? AppColors.amber : AppColors.border,
                      ),
                    ),
                    child: Text(
                      '#$rank',
                      style: AppTheme.mono.copyWith(
                        fontSize: 13,
                        color: isTopRank ? AppColors.amber : AppColors.slate,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          application.candidateName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          application.submittedAt != null
                              ? 'Submitted ${formatRelativeDate(application.submittedAt)}'
                              : 'Applied ${formatRelativeDate(application.appliedAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (isGraded)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.emerald,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${application.score!.round()}/100',
                        style: AppTheme.mono.copyWith(
                          color: AppColors.white,
                          fontSize: 13,
                        ),
                      ),
                    )
                  else
                    StatusPill.forApplication(application),
                ],
              ),
              if (application.feedback != null &&
                  application.feedback!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  application.feedback!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.slate,
                      ),
                ),
              ],
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  StatusPill.forApplication(application),
                  const Spacer(),
                  Text(
                    'View Evaluation →',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.indigo,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
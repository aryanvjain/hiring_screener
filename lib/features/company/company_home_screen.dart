import 'package:flutter/material.dart';

import '../../core/models/application.dart';
import '../../core/models/job.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import 'company_job_details_screen.dart';
import 'company_mock_store.dart';
import 'company_widgets.dart';

class CompanyHomeScreen extends StatefulWidget {
  const CompanyHomeScreen({super.key});

  @override
  State<CompanyHomeScreen> createState() => _CompanyHomeScreenState();
}

class _CompanyHomeScreenState extends State<CompanyHomeScreen> {
  final CompanyMockStore _store = CompanyMockStore.instance;
  bool _isLoading = false;
  String? _errorMessage;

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

  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  void _openJobDetails(Job job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CompanyJobDetailsScreen(jobId: job.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _store.jobs;
    final applications = _store.applications;
    final openRolesCount =
        jobs.where((j) => j.status == JobStatus.open).length;
    final gradedApps = applications
        .where((a) => a.status == ApplicationStatus.graded && a.score != null)
        .toList();
    final avgScore = gradedApps.isEmpty
        ? '--'
        : '${(gradedApps.map((a) => a.score!).reduce((a, b) => a + b) / gradedApps.length).round()}%';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.slate,
        foregroundColor: AppColors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Company Workspace',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.72),
                  ),
            ),
            Text(
              CompanyMockStore.currentCompanyName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.white,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              AppRoutes.login,
            ),
            icon: const Icon(Icons.logout_rounded, size: 20),
          ),
        ],
      ),
      body: _buildBody(
        jobs: jobs,
        openRolesCount: openRolesCount,
        totalSubmissions: applications.length,
        avgScore: avgScore,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.screen),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            width: double.infinity,
            height: AppSpacing.buttonHeight,
            child: ElevatedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.createRole),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Post New Role'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required List<Job> jobs,
    required int openRolesCount,
    required int totalSubmissions,
    required String avgScore,
  }) {
    if (_isLoading) {
      return const ScreenLoadingState(message: 'Loading posted roles...');
    }
    if (_errorMessage != null) {
      return ScreenErrorState(message: _errorMessage!, onRetry: _reload);
    }

    return RefreshIndicator(
      color: AppColors.indigo,
      onRefresh: _reload,
      child: ListView(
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
                  child: _KpiTile(
                    value: '$openRolesCount',
                    label: 'Open Roles',
                    valueColor: AppColors.white,
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: _KpiTile(
                    value: '$totalSubmissions',
                    label: 'Applicants',
                    valueColor: AppColors.indigo,
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: _KpiTile(
                    value: avgScore,
                    label: 'Avg Score',
                    valueColor: AppColors.emerald,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Posted Roles (${jobs.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Tap role for details',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.indigo,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          if (jobs.isEmpty)
            ScreenEmptyState(
              icon: Icons.work_outline_rounded,
              title: 'No roles posted yet',
              subtitle:
                  'Post your first role and the AI will automatically generate a take-home project.',
              actionLabel: 'Post New Role',
              onAction: () =>
                  Navigator.pushNamed(context, AppRoutes.createRole),
            )
          else
            ...jobs.map((job) {
              final jobApps = _store.applicationsForJob(job.id);
              final gradedCount = jobApps
                  .where((a) => a.status == ApplicationStatus.graded)
                  .length;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.m),
                child: _RoleCard(
                  job: job,
                  applicantCount: jobApps.length,
                  gradedCount: gradedCount,
                  onTap: () => _openJobDetails(job),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _KpiTile({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTheme.mono.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.72),
                ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final Job job;
  final int applicantCount;
  final int gradedCount;
  final VoidCallback onTap;

  const _RoleCard({
    required this.job,
    required this.applicantCount,
    required this.gradedCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusPill.forJob(job.status),
                  const SizedBox(width: AppSpacing.s),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      job.level,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.slate,
                          ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatRelativeDate(job.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                job.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (job.skills.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: job.skills
                      .map((skill) => SkillChip(label: skill))
                      .toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.m),
              const Divider(),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$applicantCount Applicants · $gradedCount Graded',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    'Manage Role →',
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
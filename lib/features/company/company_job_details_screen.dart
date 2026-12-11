import 'package:flutter/material.dart';

import '../../core/models/application.dart';
import '../../core/models/job.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import 'company_mock_store.dart';
import 'company_widgets.dart';

class CompanyJobDetailsScreen extends StatefulWidget {
  final String? jobId;

  const CompanyJobDetailsScreen({super.key, this.jobId});

  @override
  State<CompanyJobDetailsScreen> createState() =>
      _CompanyJobDetailsScreenState();
}

class _CompanyJobDetailsScreenState extends State<CompanyJobDetailsScreen> {
  final CompanyMockStore _store = CompanyMockStore.instance;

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

  Future<void> _confirmCloseOrDelete(Job job) async {
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        title: Text(
          'Close or Delete Role?',
          style: Theme.of(ctx).textTheme.titleMedium,
        ),
        content: Text(
          'Done hiring for ${job.title}? You can close this role to stop new applicants while keeping existing evaluations, or delete it permanently.',
          style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                color: AppColors.grey,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          if (job.status == JobStatus.open)
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'close'),
              child: const Text('Close Role'),
            ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.pop(ctx, 'delete'),
            child: const Text('Delete Role'),
          ),
        ],
      ),
    );

    if (!mounted || action == null) return;

    if (action == 'close') {
      _store.closeRole(job.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Role closed to new applicants.')),
      );
    } else if (action == 'delete') {
      _store.deleteRole(job.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Role deleted.')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = _store.getJobById(_resolvedJobId);

    if (job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Role Details')),
        body: ScreenEmptyState(
          icon: Icons.work_off_outlined,
          title: 'Role not found',
          subtitle: 'This role may have been deleted.',
          actionLabel: 'Back to Company Home',
          onAction: () => Navigator.pop(context),
        ),
      );
    }

    final project = _store.getProjectForJob(job.id);
    final applications = _store.applicationsForJob(job.id);
    final gradedCount = applications
        .where((a) => a.status == ApplicationStatus.graded)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Role Details'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.screen),
            child: Center(child: StatusPill.forJob(job.status)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          job.title,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.indigo.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${applications.length} Applicants',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.indigo,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    '${job.companyName} · Posted ${formatRelativeDate(job.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Level: ${job.level}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.slate,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        '$gradedCount Graded',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.emerald,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Role Description',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    job.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (job.skills.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.l),
                    Text(
                      'Required Skills',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: job.skills
                          .map((skill) => SkillChip(label: skill))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          if (project != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.indigo.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                border: Border.all(
                  color: AppColors.indigo.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        size: 16,
                        color: AppColors.indigo,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Assigned AI Take-Home Project',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.indigo,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    project.brief,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.m),
                    decoration: BoxDecoration(
                      color: AppColors.slate,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      project.folderStructure,
                      style: AppTheme.mono.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  if (project.starterRepoUrl != null &&
                      project.starterRepoUrl!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      'Starter Repo: ${project.starterRepoUrl}',
                      style: AppTheme.mono.copyWith(
                        fontSize: 11,
                        color: AppColors.indigo,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.screen),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: AppSpacing.buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.shortlist,
                    arguments: job.id,
                  ),
                  icon: const Icon(Icons.leaderboard_rounded, size: 18),
                  label: Text('View Ranked Shortlist (${applications.length})'),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              SizedBox(
                width: double.infinity,
                height: AppSpacing.inputHeight,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    backgroundColor: AppColors.red.withValues(alpha: 0.06),
                    side: const BorderSide(color: AppColors.red),
                  ),
                  onPressed: () => _confirmCloseOrDelete(job),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete Role (Hiring Complete)'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
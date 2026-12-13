import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
  bool _projectExpanded = false;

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

  Future<void> _openStarterRepo(String url) async {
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
      SnackBar(content: Text('Could not open $url')),
    );
  }

  Future<void> _confirmCloseRole(Job job) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        title: Text(
          'Close this role?',
          style: Theme.of(ctx).textTheme.titleMedium,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The role will no longer appear to candidates.',
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey,
                  ),
            ),
            const SizedBox(height: AppSpacing.m),
            _DialogBullet(text: 'No new applicants'),
            const SizedBox(height: 6),
            _DialogBullet(
              text: 'Current candidates can still submit before their deadline',
            ),
            const SizedBox(height: 6),
            _DialogBullet(text: 'Your shortlist stays available'),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.slate,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Close Role'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    _store.closeRole(job.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Role closed to new applicants.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = _store.getJobById(_resolvedJobId);

    if (job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Job Details')),
        body: ScreenEmptyState(
          icon: Icons.work_off_outlined,
          title: 'Role not found',
          subtitle: 'This role may no longer be available.',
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
    final isOpen = job.status == JobStatus.open;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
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
                          job.level,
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
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          value: '${applications.length}',
                          label: 'Applicants',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: _StatBox(
                          value: '$gradedCount',
                          label: 'Graded',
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
                  InkWell(
                    onTap: () =>
                        setState(() => _projectExpanded = !_projectExpanded),
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.assignment_outlined,
                            size: 18,
                            color: AppColors.indigo,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Take-Home Project',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.indigo,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              '3 days',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.indigo,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            _projectExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: AppColors.indigo,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_projectExpanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                            InkWell(
                              onTap: () =>
                                  _openStarterRepo(project.starterRepoUrl!),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.link_rounded,
                                        size: 16, color: AppColors.indigo),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        project.starterRepoUrl!,
                                        style: AppTheme.mono.copyWith(
                                          fontSize: 11,
                                          color: AppColors.indigo,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.open_in_new_rounded,
                                        size: 14, color: AppColors.indigo),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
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
                  label: Text('View Shortlist (${applications.length}) →'),
                ),
              ),
              if (isOpen) ...[
                const SizedBox(height: AppSpacing.s),
                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.inputHeight,
                  child: OutlinedButton(
                    onPressed: () => _confirmCloseRole(job),
                    child: const Text('Close Role'),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Closing stops new applicants. Candidates already applied can still finish.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTheme.mono.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.slate,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _DialogBullet extends StatelessWidget {
  final String text;

  const _DialogBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '• ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
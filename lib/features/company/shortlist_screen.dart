import 'package:flutter/material.dart';

import '../../core/job_store.dart';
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
  final JobStore _jobStore = JobStore.instance;

  String _selectedFilter = 'all';
  bool _sortHighToLow = true;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
    _jobStore.ensureStarted();
    _jobStore.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _jobStore.removeListener(_onStoreChanged);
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

  @override
  Widget build(BuildContext context) {
    final job = _jobStore.getJobById(_resolvedJobId);
    if (job == null) {
      return Scaffold(
        body: ScreenEmptyState(
          icon: Icons.people_outline,
          title: 'Role not found',
          subtitle: 'Could not load the shortlist for this role.',
          actionLabel: 'Back',
          onAction: () => Navigator.pop(context),
        ),
      );
    }

    final allApps = _store.applicationsForJob(job.id);
    final gradedCount =
        allApps.where((a) => a.status == ApplicationStatus.graded).length;
    final reviewCount =
        allApps.where((a) => a.status == ApplicationStatus.submitted).length;

    final filtered = allApps.where((app) {
      if (_selectedFilter == 'graded') {
        return app.status == ApplicationStatus.graded;
      }
      if (_selectedFilter == 'review') {
        return app.status == ApplicationStatus.submitted;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final aScore = a.score ?? -1;
      final bScore = b.score ?? -1;
      return _sortHighToLow
          ? bScore.compareTo(aScore)
          : aScore.compareTo(bScore);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Ranked Shortlist',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          job.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _sortHighToLow = !_sortHighToLow),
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
                      child: const Icon(Icons.swap_vert_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            // Filter Pills
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                children: [
                  _FilterPill(
                    label: 'All (${allApps.length})',
                    selected: _selectedFilter == 'all',
                    onTap: () => setState(() => _selectedFilter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Graded ($gradedCount)',
                    selected: _selectedFilter == 'graded',
                    onTap: () => setState(() => _selectedFilter = 'graded'),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'In Review ($reviewCount)',
                    selected: _selectedFilter == 'review',
                    onTap: () => setState(() => _selectedFilter = 'review'),
                  ),
                ],
              ),
            ),

            // Candidate List
            Expanded(
              child: filtered.isEmpty
                  ? const ScreenEmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'No candidates here',
                      subtitle: 'Try switching the filter pill above.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final app = filtered[index];
                        final isTop = index == 0 &&
                            app.status == ApplicationStatus.graded &&
                            (app.score ?? 0) >= 90;
                        final isGraded =
                            app.status == ApplicationStatus.graded &&
                                app.score != null;
                        final isReview =
                            app.status == ApplicationStatus.submitted;

                        return InkWell(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.candidateDetail,
                            arguments: app.id,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: isTop
                                  ? Border.all(
                                      color: const Color(0xFF34D399),
                                      width: 1.5,
                                    )
                                  : null,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0F0F172A),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: isTop
                                          ? const Color(0xFFFEF3C7)
                                          : const Color(0xFFF1F5F9),
                                      child: Text(
                                        '#${index + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: isTop
                                              ? const Color(0xFF92400E)
                                              : const Color(0xFF475569),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            app.candidateName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isGraded
                                                  ? const Color(0xFFECFDF5)
                                                  : isReview
                                                      ? const Color(0xFFFEF3C7)
                                                      : const Color(0xFFF1F5F9),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              isGraded
                                                  ? '✓ Graded · ${formatRelativeDate(app.submittedAt)}'
                                                  : isReview
                                                      ? '⏳ Evaluating'
                                                      : 'Applied',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: isGraded
                                                    ? const Color(0xFF047857)
                                                    : isReview
                                                        ? const Color(
                                                            0xFFB45309,
                                                          )
                                                        : const Color(
                                                            0xFF64748B,
                                                          ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isTop
                                            ? const Color(0xFF10B981)
                                            : isGraded
                                                ? const Color(0xFFECFDF5)
                                                : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        isGraded
                                            ? '${app.score!.round()}'
                                            : '--',
                                        style: AppTheme.mono.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: isTop
                                              ? Colors.white
                                              : isGraded
                                                  ? const Color(0xFF047857)
                                                  : const Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (app.feedback != null &&
                                    app.feedback!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    app.feedback!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF475569),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.indigo : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? AppColors.indigo.withValues(alpha: 0.25)
                  : const Color(0x0D0F172A),
              blurRadius: 8,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
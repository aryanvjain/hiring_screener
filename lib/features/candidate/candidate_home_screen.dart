
import 'package:flutter/material.dart';

import '../../core/models/job.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';

class CandidateHomeScreen extends StatefulWidget {
  const CandidateHomeScreen({super.key});

  @override
  State<CandidateHomeScreen> createState() =>
      _CandidateHomeScreenState();
}

class _CandidateHomeScreenState extends State<CandidateHomeScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';
  Set<String> _selectedLevels = {};
  Set<String> _selectedSkills = {};

  static const List<Job> _demoJobs = [
    Job(
      id: 'job001',
      companyId: 'company001',
      companyName: 'TechPulse Labs',
      title: 'Frontend React Engineer',
      description: 'Build responsive interfaces using React and TypeScript.',
      level: 'Mid-Level',
      skills: ['React', 'TypeScript', 'Tailwind CSS'],
      status: JobStatus.open,
    ),
    Job(
      id: 'job002',
      companyId: 'company002',
      companyName: 'NexaCloud',
      title: 'Backend Node.js Developer',
      description: 'Develop scalable backend services and APIs.',
      level: 'Senior',
      skills: ['Node.js', 'PostgreSQL', 'Redis'],
      status: JobStatus.open,
    ),
    Job(
      id: 'job003',
      companyId: 'company003',
      companyName: 'QuantAI',
      title: 'Applied AI Engineer',
      description: 'Build intelligent applications using machine learning.',
      level: 'Entry Level',
      skills: ['Python', 'Machine Learning', 'TensorFlow'],
      status: JobStatus.open,
    ),
    Job(
      id: 'job004',
      companyId: 'company004',
      companyName: 'PixelCraft',
      title: 'UI Design Systems Engineer',
      description: 'Build reusable and accessible design systems.',
      level: 'Junior',
      skills: ['Flutter', 'Dart', 'UI Design'],
      status: JobStatus.open,
    ),
  ];

  final Set<String> _appliedJobIds = {'job003'};

  List<Job> get _filteredJobs {
  final query = _searchQuery.trim().toLowerCase();

  return _demoJobs.where((job) {
    if (job.status != JobStatus.open) return false;

    final matchesSearch = query.isEmpty ||
        job.title.toLowerCase().contains(query) ||
        job.companyName.toLowerCase().contains(query) ||
        job.skills.any((skill) =>
            skill.toLowerCase().contains(query));

    final matchesLevel = _selectedLevels.isEmpty ||
        _selectedLevels.contains(job.level);

    final matchesSkills = _selectedSkills.isEmpty ||
        job.skills.any(_selectedSkills.contains);

    return matchesSearch && matchesLevel && matchesSkills;
  }).toList();
}

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _buildJobList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.myProject);
          } else if (index == 2) {
            Navigator.pushNamed(context, AppRoutes.myResults);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.laptop_outlined),
            selectedIcon: Icon(Icons.laptop),
            label: 'My Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'My Results',
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(AppSpacing.screen),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Welcome back 👋',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey,
                  ),
            ),
            CircleAvatar(
              backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
              child: const Text(
                'JM',
                style: TextStyle(
                  color: AppColors.indigo,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        Text(
          'Explore Open Roles',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.l),
        TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search roles, React, Python...',
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.grey,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  )
                : null,
          ),
        ),

        // Filter button
        const SizedBox(height: AppSpacing.m),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _showFilters,
            icon: const Icon(Icons.filter_list),
            label: Text(
              _selectedLevels.isEmpty && _selectedSkills.isEmpty
                  ? 'Filters'
                  : 'Filters (${_selectedLevels.length + _selectedSkills.length})',
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.l),
        Text(
          '${_filteredJobs.length} open roles available',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

void _showFilters() {
  final levels = _demoJobs.map((job) => job.level).toSet().toList()
    ..sort();

  final skills = _demoJobs
      .expand((job) => job.skills)
      .toSet()
      .toList()
    ..sort();

  var tempLevels = Set<String>.from(_selectedLevels);
  var tempSkills = Set<String>.from(_selectedSkills);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(20),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter roles',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.l),

                    const Text(
                      'Experience level',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: AppSpacing.s),

                    Wrap(
                      spacing: 8,
                      children: levels.map((level) {
                        return FilterChip(
                          label: Text(level),
                          selected: tempLevels.contains(level),
                          onSelected: (selected) {
                            setSheetState(() {
                              selected
                                  ? tempLevels.add(level)
                                  : tempLevels.remove(level);
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSpacing.l),

                    const Text(
                      'Required skills',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: AppSpacing.s),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skills.map((skill) {
                        return FilterChip(
                          label: Text(skill),
                          selected: tempSkills.contains(skill),
                          onSelected: (selected) {
                            setSheetState(() {
                              selected
                                  ? tempSkills.add(skill)
                                  : tempSkills.remove(skill);
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSpacing.l),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(() {
                                tempLevels.clear();
                                tempSkills.clear();
                              });
                            },
                            child: const Text('Clear all'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.m),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedLevels = tempLevels;
                                _selectedSkills = tempSkills;
                              });
                              Navigator.pop(sheetContext);
                            },
                            child: const Text('Apply filters'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
  Widget _buildJobList() {
    final jobs = _filteredJobs;

    if (jobs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.search_off,
                size: 48,
                color: AppColors.grey,
              ),
              const SizedBox(height: AppSpacing.l),
              Text(
                'No matching roles found',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.s),
              const Text(
                'Try searching with a different title or skill.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.l,
      ),
      itemCount: jobs.length,
      separatorBuilder: (_, _) =>
    const SizedBox(height: AppSpacing.l),
      itemBuilder: (context, index) {
        final job = jobs[index];

        return _JobCard(
          job: job,
          isApplied: _appliedJobIds.contains(job.id),
          onTap: () async {
            debugPrint('JOB CARD TAPPED: ${job.id}');

            final result = await Navigator.pushNamed(
              context,
              AppRoutes.roleDetail,
              arguments: {
                'job': job,
                'isApplied': _appliedJobIds.contains(job.id),
              },
            );
            if (result == true && context.mounted) {
              setState(() {
                _appliedJobIds.add(job.id);
              });

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Application submitted successfully!'),
                ),
              );
            }
          },
        );
      },
    );
  }
}

class _JobCard extends StatelessWidget {
  final Job job;
  final bool isApplied;
  final VoidCallback onTap;

  const _JobCard({
    required this.job,
    required this.isApplied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
                    child: Text(
                      job.companyName.substring(0, 1),
                      style: const TextStyle(
                        color: AppColors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: Text(
                      job.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (isApplied)
                    const _StatusBadge(
                      label: 'Applied',
                      color: AppColors.emerald,
                    )
                  else
                    const _StatusBadge(
                      label: 'Open',
                      color: AppColors.indigo,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                job.companyName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey,
                    ),
              ),
              const SizedBox(height: AppSpacing.l),
              Text(
                job.level,
                style: const TextStyle(
                  color: AppColors.grey,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: job.skills.map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: AppColors.slate,
                        fontSize: 12,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.l),
              const Divider(),
              const SizedBox(height: AppSpacing.s),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'View role',
                    style: TextStyle(
                      color: AppColors.indigo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  const Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.indigo,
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

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

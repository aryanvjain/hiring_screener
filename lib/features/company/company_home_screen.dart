import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/job_store.dart';
import '../../core/models/application.dart';
import '../../core/models/job.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import 'company_mock_store.dart';
import 'company_widgets.dart';

class CompanyHomeScreen extends StatefulWidget {
  const CompanyHomeScreen({super.key});

  @override
  State<CompanyHomeScreen> createState() => _CompanyHomeScreenState();
}

class _CompanyHomeScreenState extends State<CompanyHomeScreen> {
  static const String _recentSearchesKey = 'company_recent_searches';
  final CompanyMockStore _store = CompanyMockStore.instance;
  final JobStore _jobStore = JobStore.instance;
  final List<String> _recentSearches = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
    _jobStore.ensureStarted();
    _jobStore.addListener(_onStoreChanged);
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_recentSearchesKey) ?? [];
    if (!mounted) return;
    setState(() {
      _recentSearches
        ..clear()
        ..addAll(saved);
    });
  }

  Future<void> _persistRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentSearchesKey, _recentSearches);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _jobStore.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _saveRecentSearch(String raw) {
    final query = raw.trim();
    if (query.isEmpty) return;
    setState(() {
      _recentSearches.removeWhere((s) => s.toLowerCase() == query.toLowerCase());
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 8) {
        _recentSearches.removeLast();
      }
    });
    _persistRecentSearches();
  }

  void _removeRecentSearch(String term) {
    setState(() => _recentSearches.remove(term));
    _persistRecentSearches();
  }

  void _clearRecentSearches() {
    setState(() => _recentSearches.clear());
    _persistRecentSearches();
  }

  void _openSearchPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CompanySearchPage(
          jobs: _jobStore.jobs,
          applications: _store.applications,
          recentSearches: List<String>.from(_recentSearches),
          onSaveSearch: _saveRecentSearch,
          onRemoveSearch: _removeRecentSearch,
          onClearSearches: _clearRecentSearches,
          onOpenJob: _openJobDetails,
          onOpenCandidate: _openCandidateDetail,
        ),
      ),
    );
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
    setState(() => _isLoading = false);
  }

  void _openJobDetails(Job job) {
    Navigator.pushNamed(
      context,
      AppRoutes.companyJobDetails,
      arguments: job.id,
    );
  }

  void _openCandidateDetail(Application app) {
    Navigator.pushNamed(
      context,
      AppRoutes.candidateDetail,
      arguments: app.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final allJobs = _jobStore.jobs;
    final allApplications = _store.applications;

    final openRolesCount =
        allJobs.where((j) => j.status == JobStatus.open).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: _isLoading
            ? const ScreenLoadingState(message: 'Loading Hiring Hub...')
            : _errorMessage != null
                ? ScreenErrorState(message: _errorMessage!, onRetry: _reload)
                : RefreshIndicator(
                    color: AppColors.indigo,
                    onRefresh: _reload,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: [
                        // Airy Editorial Header
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Hiring Hub',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '${_jobStore.companyName} · ',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECFDF5),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CircleAvatar(
                                              radius: 3,
                                              backgroundColor:
                                                  Color(0xFF10B981),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Active',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF047857),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.login,
                              ),
                              child: const CircleAvatar(
                                radius: 17,
                                backgroundColor: Color(0xFFE0E7FF),
                                child: Text(
                                  'AJ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF4338CA),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.createRole,
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF0F172A),
                                side: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                '+ Post Role',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Tappable Search Bar (opens dedicated Search Page)
                        GestureDetector(
                          onTap: _openSearchPage,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0A0F172A),
                                  blurRadius: 10,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.search_rounded,
                                  size: 20,
                                  color: Color(0xFF94A3B8),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Search roles, skills, or candidates...',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Side-by-Side Open Roles & Applicants Stat Tiles
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFE0E7FF),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '$openRolesCount',
                                          style: const TextStyle(
                                            fontSize: 26,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0F172A),
                                            height: 1,
                                          ),
                                        ),
                                        const CircleAvatar(
                                          radius: 4.5,
                                          backgroundColor: Color(0xFF10B981),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Open Roles',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFD1FAE5),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${allApplications.length}',
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0F172A),
                                        height: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Applicants',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Your Roles Carousel
                        const Text(
                          'Your Roles',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (allJobs.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'No roles posted yet.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 92,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: allJobs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final job = allJobs[index];
                                final isFirst = index == 0;
                                return InkWell(
                                  onTap: () => _openJobDetails(job),
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    width: 196,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isFirst
                                          ? const Color(0xFFF5F3FF)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: isFirst
                                            ? const Color(0xFF818CF8)
                                            : const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          job.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          job.level,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          job.skills.isNotEmpty
                                              ? job.skills.first
                                              : 'Engineering',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: isFirst
                                                ? AppColors.indigo
                                                : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: 22),

                        // Live Applicant Spotlight
                        const Text(
                          'Live Applicant Spotlight',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...allApplications.take(4).map((app) {
                          final job = _jobStore.getJobById(app.jobId);
                          final isTop = (app.score ?? 0) >= 90;
                          final initials = app.candidateName
                              .split(' ')
                              .where((p) => p.isNotEmpty)
                              .take(2)
                              .map((p) => p[0].toUpperCase())
                              .join();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              onTap: () => _openCandidateDetail(app),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x080F172A),
                                      blurRadius: 12,
                                      offset: Offset(0, 3),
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
                                              ? const Color(0xFFFFE4E6)
                                              : const Color(0xFFE0F2FE),
                                          child: Text(
                                            initials,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: isTop
                                                  ? const Color(0xFFBE123C)
                                                  : const Color(0xFF0369A1),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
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
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                              Text(
                                                '${app.score != null ? "${app.score!.round()}% Match · " : ""}${app.jobTitle}',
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
                                        if (isTop)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFECFDF5),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: const Text(
                                              'Top Grade',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF047857),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (job != null &&
                                        job.skills.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 46),
                                        child: Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: job.skills
                                              .take(3)
                                              .map(
                                                (skill) => Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFF1F5F9),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    skill,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Color(0xFF475569),
                                                    ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 4),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.shortlist,
                              arguments: 'all',
                            ),
                            child: const Text(
                              'View All Candidates →',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.indigo,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _CompanySearchPage extends StatefulWidget {
  final List<Job> jobs;
  final List<Application> applications;
  final List<String> recentSearches;
  final ValueChanged<String> onSaveSearch;
  final ValueChanged<String> onRemoveSearch;
  final VoidCallback onClearSearches;
  final ValueChanged<Job> onOpenJob;
  final ValueChanged<Application> onOpenCandidate;

  const _CompanySearchPage({
    required this.jobs,
    required this.applications,
    required this.recentSearches,
    required this.onSaveSearch,
    required this.onRemoveSearch,
    required this.onClearSearches,
    required this.onOpenJob,
    required this.onOpenCandidate,
  });

  @override
  State<_CompanySearchPage> createState() => _CompanySearchPageState();
}

class _CompanySearchPageState extends State<_CompanySearchPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late List<String> _recent;
  String _query = '';
  String _selectedFilter = 'all';

  static const List<({String id, String label, IconData icon})> _filters = [
    (id: 'all', label: 'All', icon: Icons.search_rounded),
    (id: 'roles', label: 'Roles', icon: Icons.work_outline_rounded),
    (id: 'applicants', label: 'Applicants', icon: Icons.people_outline_rounded),
    (id: 'skills', label: 'Skills', icon: Icons.code_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _recent = List<String>.from(widget.recentSearches);
    _controller.addListener(() {
      if (mounted) {
        setState(() => _query = _controller.text.trim().toLowerCase());
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _commitSearch(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    widget.onSaveSearch(trimmed);
    setState(() {
      _recent.removeWhere((s) => s.toLowerCase() == trimmed.toLowerCase());
      _recent.insert(0, trimmed);
      if (_recent.length > 8) _recent.removeLast();
    });
  }

  void _applyTerm(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: term.length),
    );
    _commitSearch(term);
  }

  @override
  Widget build(BuildContext context) {
    final matchingJobs = widget.jobs.where((j) {
      if (_selectedFilter == 'applicants') return false;
      if (_selectedFilter == 'skills') {
        return j.skills.any((s) => s.toLowerCase().contains(_query));
      }
      return j.title.toLowerCase().contains(_query) ||
          j.level.toLowerCase().contains(_query) ||
          j.skills.any((s) => s.toLowerCase().contains(_query));
    }).toList();

    final matchingApps = widget.applications.where((a) {
      if (_selectedFilter == 'roles' || _selectedFilter == 'skills') {
        return false;
      }
      return a.candidateName.toLowerCase().contains(_query) ||
          a.jobTitle.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Search Bar Row (WhatsApp / LinkedIn style)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppColors.indigo.withValues(alpha: 0.45),
                    width: 1.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F0F172A),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF0F172A),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _commitSearch,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search roles, skills, or applicants...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        onPressed: () => _controller.clear(),
                      ),
                  ],
                ),
              ),
            ),

            // Filter Pills
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final f = _filters[index];
                  final selected = _selectedFilter == f.id;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilter = f.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.indigo : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppColors.indigo
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            f.icon,
                            size: 15,
                            color: selected
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            f.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Body: Recent Searches (when empty) OR Live Results
            Expanded(
              child: _query.isEmpty
                  ? _buildRecentSearchesSection()
                  : _buildResultsList(matchingJobs, matchingApps),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearchesSection() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent searches',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Color(0xFF334155),
              ),
            ),
            if (_recent.isNotEmpty)
              GestureDetector(
                onTap: () {
                  widget.onClearSearches();
                  setState(() => _recent.clear());
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.indigo,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_recent.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Center(
              child: Text(
                'No recent searches yet.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
          )
        else
          ..._recent.map(
            (term) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFEEF2FF),
                child: Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: AppColors.indigo,
                ),
              ),
              title: Text(
                term,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Color(0xFF94A3B8),
                ),
                onPressed: () {
                  widget.onRemoveSearch(term);
                  setState(() => _recent.remove(term));
                },
              ),
              onTap: () => _applyTerm(term),
            ),
          ),
      ],
    );
  }

  Widget _buildResultsList(
    List<Job> matchingJobs,
    List<Application> matchingApps,
  ) {
    if (matchingJobs.isEmpty && matchingApps.isEmpty) {
      return const Center(
        child: Text(
          'No matching roles or applicants found.',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (matchingJobs.isNotEmpty) ...[
          const Text(
            'Roles',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          ...matchingJobs.map(
            (job) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEEF2FF),
                  child: Icon(
                    Icons.work_outline_rounded,
                    size: 18,
                    color: AppColors.indigo,
                  ),
                ),
                title: Text(
                  job.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${job.level}${job.skills.isNotEmpty ? " · ${job.skills.take(3).join(", ")}" : ""}',
                  style: const TextStyle(fontSize: 11),
                ),
                onTap: () {
                  _commitSearch(_controller.text);
                  widget.onOpenJob(job);
                },
              ),
            ),
          ),
        ],
        if (matchingApps.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text(
            'Applicants',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          ...matchingApps.map(
            (app) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFECFDF5),
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: Color(0xFF047857),
                  ),
                ),
                title: Text(
                  app.candidateName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  app.jobTitle,
                  style: const TextStyle(fontSize: 11),
                ),
                onTap: () {
                  _commitSearch(_controller.text);
                  widget.onOpenCandidate(app);
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}
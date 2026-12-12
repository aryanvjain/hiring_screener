import 'package:flutter/material.dart';

import '../../core/models/project.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import 'company_mock_store.dart';
import 'company_widgets.dart';

class CreateRoleScreen extends StatefulWidget {
  const CreateRoleScreen({super.key});

  @override
  State<CreateRoleScreen> createState() => _CreateRoleScreenState();
}

class _CreateRoleScreenState extends State<CreateRoleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skillController = TextEditingController();

  static const List<String> _levels = ['Junior', 'Mid-Senior', 'Senior'];
  static const List<String> _commonTechSkills = [
    'React',
    'React Native',
    'TypeScript',
    'JavaScript',
    'Next.js',
    'Node.js',
    'Express.js',
    'Python',
    'Django',
    'FastAPI',
    'Flask',
    'Flutter',
    'Dart',
    'Firebase',
    'PostgreSQL',
    'MongoDB',
    'MySQL',
    'Redis',
    'GraphQL',
    'REST API',
    'Docker',
    'Kubernetes',
    'AWS',
    'Google Cloud',
    'Tailwind CSS',
    'HTML/CSS',
    'Java',
    'Spring Boot',
    'Kotlin',
    'Swift',
    'Go',
    'Rust',
    'C++',
    'Git',
    'CI/CD',
  ];

  String _selectedLevel = 'Mid-Senior';
  final List<String> _skills = ['React', 'TypeScript'];
  String _skillQuery = '';

  bool _projectCreated = false;
  bool _projectExpanded = true;
  bool _isGeneratingProject = false;
  bool _isPublishing = false;
  String? _publishError;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onInputsChanged);
    _skillController.addListener(_onSkillQueryChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onInputsChanged);
    _skillController.removeListener(_onSkillQueryChanged);
    _titleController.dispose();
    _descriptionController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  void _onInputsChanged() {
    if (mounted) setState(() {});
  }

  void _onSkillQueryChanged() {
    if (!mounted) return;
    setState(() {
      _skillQuery = _skillController.text.trim();
    });
  }

  List<String> get _filteredSkillSuggestions {
    if (_skillQuery.isEmpty) return const [];
    final q = _skillQuery.toLowerCase();
    return _commonTechSkills
        .where((skill) =>
            skill.toLowerCase().contains(q) &&
            !_skills.any((s) => s.toLowerCase() == skill.toLowerCase()))
        .take(6)
        .toList();
  }

  void _addSkill([String? raw]) {
    final value = (raw ?? _skillController.text).trim();
    if (value.isEmpty) return;
    final exists =
        _skills.any((s) => s.toLowerCase() == value.toLowerCase());
    if (!exists) {
      setState(() {
        _skills.add(value);
      });
    }
    _skillController.clear();
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  Project get _generatedProject => CompanyMockStore.generateProjectPreview(
        title: _titleController.text,
        level: _selectedLevel,
        skills: _skills,
      );

  Future<void> _handleCreateProject() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a role title first to create a project.'),
        ),
      );
      return;
    }

    setState(() => _isGeneratingProject = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _isGeneratingProject = false;
      _projectCreated = true;
      _projectExpanded = true;
    });
  }

  Future<void> _publishRole() async {
    if (!_formKey.currentState!.validate()) return;
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one required skill.'),
        ),
      );
      return;
    }

    setState(() {
      _isPublishing = true;
      _publishError = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    try {
      final createdJob = CompanyMockStore.instance.createRole(
        title: _titleController.text,
        description: _descriptionController.text,
        level: _selectedLevel,
        skills: List<String>.from(_skills),
        generatedProject: _generatedProject,
      );

      setState(() => _isPublishing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Role published! Take-home project is now active.'),
        ),
      );

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.companyJobDetails,
        arguments: createdJob.id,
      );
    } catch (e) {
      setState(() {
        _isPublishing = false;
        _publishError = 'Could not publish role. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _generatedProject;
    final suggestions = _filteredSkillSuggestions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Role'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            if (_publishError != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                margin: const EdgeInsets.only(bottom: AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  border: Border.all(
                    color: AppColors.red.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.red, size: 18),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Text(
                        _publishError!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.red,
                            ),
                      ),
                    ),
                    TextButton(
                      onPressed: _publishRole,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ],
            Text(
              'Role Title',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'e.g. Full-Stack Flutter Engineer',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Enter a role title';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Role Description',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Describe responsibilities, engineering standards, and impact...',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Enter a role description';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Level',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Row(
              children: _levels.map((level) {
                final selected = _selectedLevel == level;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: level == _levels.last ? 0 : AppSpacing.s,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedLevel = level),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.indigo.withValues(alpha: 0.1)
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                selected ? AppColors.indigo : AppColors.border,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          level,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: selected
                                        ? AppColors.indigo
                                        : AppColors.slate,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Required Skills',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _skillController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _addSkill,
                    decoration: const InputDecoration(
                      hintText: 'Search or type a skill (e.g. Fireb...)',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                SizedBox(
                  height: AppSpacing.inputHeight,
                  child: OutlinedButton(
                    onPressed: _addSkill,
                    child: const Text('Add'),
                  ),
                ),
              ],
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: suggestions
                      .map(
                        (suggestion) => ActionChip(
                          label: Text('+ $suggestion'),
                          labelStyle:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.indigo,
                                    fontWeight: FontWeight.w600,
                                  ),
                          backgroundColor:
                              AppColors.indigo.withValues(alpha: 0.07),
                          side: BorderSide(
                            color: AppColors.indigo.withValues(alpha: 0.25),
                          ),
                          onPressed: () => _addSkill(suggestion),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
            if (_skills.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _skills
                    .map(
                      (s) => SkillChip(
                        label: s,
                        onDeleted: () => _removeSkill(s),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.l),
            if (!_projectCreated)
              SizedBox(
                width: double.infinity,
                height: AppSpacing.buttonHeight,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.indigo,
                    side: const BorderSide(color: AppColors.indigo, width: 1.5),
                    backgroundColor: AppColors.indigo.withValues(alpha: 0.05),
                  ),
                  onPressed:
                      _isGeneratingProject ? null : _handleCreateProject,
                  icon: _isGeneratingProject
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome, size: 18),
                  label: Text(
                    _isGeneratingProject
                        ? 'Creating Project...'
                        : 'Create Take-Home Project',
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: AppColors.indigo.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  border: Border.all(
                    color: AppColors.indigo.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => setState(
                          () => _projectExpanded = !_projectExpanded),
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
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.m),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PROJECT BRIEF',
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    preview.brief,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.m),
                              decoration: BoxDecoration(
                                color: AppColors.slate,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'EXPECTED FOLDER STRUCTURE',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.white
                                              .withValues(alpha: 0.65),
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    preview.folderStructure,
                                    style: AppTheme.mono.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s),
                            Row(
                              children: [
                                const Icon(
                                  Icons.lock_outline,
                                  size: 14,
                                  color: AppColors.grey,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'A private grading rubric is automatically generated when you publish.',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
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
              onPressed: _isPublishing ? null : _publishRole,
              icon: _isPublishing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Icon(Icons.check_rounded, size: 20),
              label: Text(
                _isPublishing ? 'Publishing Role...' : 'Publish Role',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
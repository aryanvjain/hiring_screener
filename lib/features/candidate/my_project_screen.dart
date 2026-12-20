import '../../core/models/application.dart';
import 'package:flutter/material.dart';
import '../../core/theme.dart';

class MyProjectScreen extends StatefulWidget {
  final Application application;
  const MyProjectScreen({
    super.key,
    required this.application,
  });

  @override
  State<MyProjectScreen> createState() => _MyProjectScreenState();
}

class _MyProjectScreenState extends State<MyProjectScreen> {
  final TextEditingController _githubController = TextEditingController();
  final TextEditingController _aiUsageController = TextEditingController();

  late final DateTime _deadline;

  @override
  void initState() {
    super.initState();
    _deadline = widget.application.dueAt!;
  }

  @override
  void dispose() {
    _githubController.dispose();
    _aiUsageController.dispose();
    super.dispose();
  }

  String get _remainingTime {
    final difference = _deadline.difference(DateTime.now());

    if (difference.isNegative) return 'Expired';

    final days = difference.inDays;
    final hours = difference.inHours % 24;

    if (days > 0) return '$days days $hours hours left';
    return '$hours hours left';
  }

  String get _formattedDeadline {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${months[_deadline.month - 1]} ${_deadline.day}, ${_deadline.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProjectHeader(),
            const SizedBox(height: 20),
            _buildDeadlineCard(),
            const SizedBox(height: 24),

            _buildSectionTitle('Project brief'),
            const SizedBox(height: 10),
            _buildProjectBrief(),

            const SizedBox(height: 24),
            _buildSectionTitle('Requirements'),
            const SizedBox(height: 10),
            _buildRequirements(),

            const SizedBox(height: 24),
            _buildSectionTitle('Suggested folder structure'),
            const SizedBox(height: 10),
            _buildFolderStructure(),

            const SizedBox(height: 24),
            _buildSectionTitle('Project submission'),
            const SizedBox(height: 6),
            const Text(
              'Add your GitHub repository and tell us how you used AI.',
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),

            _buildInputLabel('GitHub repository URL'),
            const SizedBox(height: 8),
            TextField(
              controller: _githubController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'https://github.com/username/repository',
                prefixIcon: Icon(Icons.link),
              ),
            ),

            const SizedBox(height: 18),
            _buildInputLabel('AI usage note'),
            const SizedBox(height: 8),
            TextField(
              controller: _aiUsageController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'Describe how you used AI during this project...',
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.buttonHeight,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Submit project'),
              ),
            ),

            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Submission will be available soon.',
                style: TextStyle(
                  color: AppColors.grey,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: AppColors.indigo.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'IN PROGRESS',
                style: TextStyle(
                  color: AppColors.indigo,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          widget.application.jobTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 5),
        const Row(
          children: [
            Icon(
              Icons.business_outlined,
              size: 16,
              color: AppColors.grey,
            ),
            SizedBox(width: 6),
            Text(
              'QuantAI',
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeadlineCard() {
    final expired = _deadline.isBefore(DateTime.now());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (expired ? AppColors.red : AppColors.amber)
            .withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(
          color: (expired ? AppColors.red : AppColors.amber)
              .withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.access_time,
            color: expired ? AppColors.red : AppColors.amber,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _remainingTime,
                  style: TextStyle(
                    color: expired ? AppColors.red : AppColors.slate,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Deadline: $_formattedDeadline',
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildProjectBrief() {
    return _contentCard(
      child: const Text(
        'Build a small machine learning application that analyses '
        'input data and produces meaningful predictions. Your solution '
        'should demonstrate clean code, appropriate data processing, '
        'and a clear explanation of your approach.',
        style: TextStyle(
          fontSize: 14,
          height: 1.6,
          color: AppColors.slate,
        ),
      ),
    );
  }

  Widget _buildRequirements() {
    final requirements = [
      'Use Python for the implementation.',
      'Organise your code into clear modules.',
      'Include a README with setup instructions.',
      'Explain your approach and design decisions.',
      'Include instructions to run your project.',
    ];

    return _contentCard(
      child: Column(
        children: requirements.map((requirement) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.emerald,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    requirement,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.slate,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFolderStructure() {
    const folders = [
      ('📁', 'src/'),
      ('   📄', 'main.py'),
      ('   📄', 'model.py'),
      ('   📁', 'utils/'),
      ('      📄', 'preprocessing.py'),
      ('📁', 'tests/'),
      ('   📄', 'test_model.py'),
      ('📄', 'requirements.txt'),
      ('📄', 'README.md'),
    ];

    return _contentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: folders.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Text(
                  item.$1,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(width: 8),
                Text(
                  item.$2,
                  style: AppTheme.mono.copyWith(fontSize: 12),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.slate,
      ),
    );
  }

  Widget _contentCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/models/job.dart';
import '../../core/theme.dart';

class RoleDetailScreen extends StatefulWidget {
  const RoleDetailScreen({super.key});

  @override
  State<RoleDetailScreen> createState() => _RoleDetailScreenState();
}

class _RoleDetailScreenState extends State<RoleDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final job = args['job'] as Job;
    final isApplied = args['isApplied'] as bool;

    return Scaffold(
      appBar: AppBar(title: const Text('Role Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
              child: Text(
                job.companyName.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: AppColors.indigo,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.l),

            Text(job.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.s),

            Text(
              job.companyName,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.grey),
            ),
            const SizedBox(height: AppSpacing.l),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.indigo.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                job.level,
                style: const TextStyle(
                  color: AppColors.indigo,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'About the role',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              job.description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.6),
            ),

            const SizedBox(height: 28),

            Text(
              'Required skills',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.m),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: job.skills.map((skill) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    skill,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            Text(
              'Assessment process',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.m),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.schedule_outlined,
                      color: AppColors.indigo,
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '3-day completion window',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: AppSpacing.s),
                          Text(
                            'After applying, you will have 3 days '
                            'to complete and submit your take-home project.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.grey, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: AppSpacing.buttonHeight,
              child: ElevatedButton(
                onPressed: isApplied
                    ? null
                    : () {
                        Navigator.pop(context, true);
                      },
                child: Text(isApplied ? 'Applied' : 'Apply for this role'),
              ),
            ),
            const SizedBox(height: AppSpacing.l),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/routes.dart';

class ShortlistScreen extends StatelessWidget {
  const ShortlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shortlist')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Shortlist screen'),
          
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.candidateDetail),
              child: const Text('Candidate Detail'),
            ),
          ],
        ),
      ),
    );
  }
}

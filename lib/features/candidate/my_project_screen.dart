import 'package:flutter/material.dart';

import '../../core/routes.dart';

class MyProjectScreen extends StatelessWidget {
  const MyProjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Project')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('My Project screen'),
            const Text('Owner: Teammate 3'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.myResults),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

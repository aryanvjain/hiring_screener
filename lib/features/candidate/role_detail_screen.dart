import 'package:flutter/material.dart';

import '../../core/routes.dart';

class RoleDetailScreen extends StatelessWidget {
  const RoleDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Role Detail')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Role Detail screen'),
            
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.myProject),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class CreateRoleScreen extends StatelessWidget {
  const CreateRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Role')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Create Role screen'),
            
          ],
        ),
      ),
    );
  }
}

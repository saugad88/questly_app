import 'package:flutter/material.dart';

class SocialPage extends StatelessWidget {
  const SocialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Social – Quests & Friends')),
      body: const Center(
        child: Text('Here you’ll see other users and send quests!'),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crochet Studio'),
      ),
      body: const Center(
        child: Text('Welcome to Crochet Studio!'),
      ),
    );
  }
}


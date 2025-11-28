import 'package:flutter/material.dart';

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Feedback Page', style: Theme.of(context).textTheme.headlineMedium),
    );
  }
}
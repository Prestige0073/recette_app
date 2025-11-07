import 'package:flutter/material.dart';

class FilterScreen extends StatelessWidget {
  final String title;
  const FilterScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('Filtres pour: $title')),
    );
  }
}

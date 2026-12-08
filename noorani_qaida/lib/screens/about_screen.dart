import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('about'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 16),
          Text(context.tr('app_title'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.blue)),
          const SizedBox(height: 4),
          const Text('v1.0.0', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppCard(child: Text(context.tr('about_text'), style: const TextStyle(height: 1.6))),
          const SizedBox(height: 10),
          AppCard(child: Text(context.tr('about_source'), style: const TextStyle(height: 1.6, fontSize: 13))),
        ],
      ),
    );
  }
}

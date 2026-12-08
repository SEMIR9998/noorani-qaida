import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/islamic_pattern.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final state = context.read<AppState>();
    await Future.wait([state.init(), Future.delayed(const Duration(milliseconds: 1800))]);
    if (!mounted || !state.loaded) {
      if (mounted) setState(() {});
      return;
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = context.watch<AppState>().error;
    return Scaffold(
      backgroundColor: Colors.white,
      body: PatternBackground(
        color: Colors.white,
        patternColor: AppColors.blue.withAlpha(22),
        child: Center(
          child: error != null
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.bad),
                    const SizedBox(height: 12),
                    Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black87)),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        context.read<AppState>().error = null;
                        _start();
                      },
                      child: const Text('Retry'),
                    ),
                  ]),
                )
              : FadeTransition(
                  opacity: _c,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320, maxHeight: 320),
                      child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 24),
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.blue),
                    ),
                  ]),
                ),
        ),
      ),
    );
  }
}

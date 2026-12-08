import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _reset(BuildContext context) async {
    final state = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('reset_progress')),
        content: Text(ctx.tr('reset_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.tr('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.bad, minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('reset')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await state.resetProgress();
      if (context.mounted) showMessage(context, context.tr('reset_done'));
    } catch (e) {
      if (context.mounted) showMessage(context, '${context.tr('error')}: $e');
    }
  }

  Future<void> _import(BuildContext context) async {
    final state = context.read<AppState>();
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('import_lessons')),
        content: SizedBox(
          width: 420,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(ctx.tr('import_hint'), style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              minLines: 6,
              maxLines: 10,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '{ "lessons": [ ... ] }'),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(ctx.tr('import')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (text == null || text.trim().isEmpty) return;
    try {
      final n = await state.importLessons(text);
      if (context.mounted) showMessage(context, '${context.tr('import_done')}: $n');
    } on FormatException catch (e) {
      if (context.mounted) showMessage(context, '${context.tr('import_invalid')} (${e.message})');
    } catch (e) {
      if (context.mounted) showMessage(context, '${context.tr('import_invalid')} ($e)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('nav_settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(context.tr('language')),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'am', label: Text('አማርኛ')),
                ButtonSegment(value: 'ar', label: Text('العربية')),
              ],
              selected: {s.lang},
              onSelectionChanged: (v) => context.read<AppState>().setLang(v.first),
            ),
          ),
          SectionTitle(context.tr('theme')),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode), label: Text(context.tr('light'))),
                ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode), label: Text(context.tr('dark'))),
                ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.phone_android), label: Text(context.tr('system'))),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => context.read<AppState>().setTheme(v.first),
            ),
          ),
          SectionTitle(context.tr('content')),
          AppCard(
            onTap: () => _import(context),
            child: Row(children: [
              const Icon(Icons.file_download_outlined, color: AppColors.blue),
              const SizedBox(width: 12),
              Expanded(child: Text(context.tr('import_lessons'))),
            ]),
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: () => _reset(context),
            child: Row(children: [
              const Icon(Icons.restart_alt, color: AppColors.bad),
              const SizedBox(width: 12),
              Expanded(child: Text(context.tr('reset_progress'))),
            ]),
          ),
          SectionTitle(context.tr('about')),
          AppCard(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
            child: Row(children: [
              const Icon(Icons.info_outline, color: AppColors.blue),
              const SizedBox(width: 12),
              Expanded(child: Text(context.tr('about'))),
              const Icon(Icons.chevron_right),
            ]),
          ),
        ],
      ),
    );
  }
}

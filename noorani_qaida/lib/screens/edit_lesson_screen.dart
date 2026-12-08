import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../models/lesson.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class EditLessonScreen extends StatefulWidget {
  final Lesson lesson;
  const EditLessonScreen({super.key, required this.lesson});
  @override
  State<EditLessonScreen> createState() => _EditLessonScreenState();
}

class _EditLessonScreenState extends State<EditLessonScreen> {
  late final _am = TextEditingController(text: widget.lesson.titleAm);
  late final _ar = TextEditingController(text: widget.lesson.titleAr);
  late final _desc = TextEditingController(text: widget.lesson.descAm);
  bool _saving = false;

  @override
  void dispose() {
    _am.dispose();
    _ar.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_am.text.trim().isEmpty || _ar.text.trim().isEmpty) {
      showMessage(context, context.tr('title_required'));
      return;
    }
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    try {
      await context.read<AppState>().updateLesson(widget.lesson.copyWith(
            titleAm: _am.text.trim(),
            titleAr: _ar.text.trim(),
            descAm: _desc.text.trim(),
          ));
      if (mounted) nav.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showMessage(context, '${context.tr('error')}: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${context.tr('edit')} · ${context.tr('lesson')} ${widget.lesson.number}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _am,
            decoration: InputDecoration(labelText: context.tr('title_am'), border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _ar,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(labelText: context.tr('title_ar'), border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _desc,
            minLines: 5,
            maxLines: 12,
            decoration: InputDecoration(labelText: context.tr('explanation'), border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(context.tr('save')),
          ),
        ],
      ),
    );
  }
}

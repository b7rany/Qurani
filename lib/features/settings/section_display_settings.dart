import 'package:flutter/material.dart';

import '../../core/motion/qurani_motion.dart';

class SectionDisplaySettings extends StatefulWidget {
  const SectionDisplaySettings({super.key, required this.initialLayout});

  final String initialLayout;

  @override
  State<SectionDisplaySettings> createState() => _SectionDisplaySettingsState();
}

class _SectionDisplaySettingsState extends State<SectionDisplaySettings> {
  late String _layout = widget.initialLayout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final selectionDuration = reduceMotion
        ? Duration.zero
        : QuraniMotion.layoutDuration;
    return Scaffold(
      appBar: AppBar(title: const Text('ترتيب القوائم')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('طريقة عرض الأقسام', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('اختر الشكل الذي يناسبك. سيُحفظ اختيارك ويُستخدم عند فتح التطبيق لاحقاً.',
            style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          AnimatedContainer(
            duration: selectionDuration,
            curve: QuraniMotion.layoutCurve,
            decoration: BoxDecoration(
              color: _layout == 'grid'
                  ? theme.colorScheme.primaryContainer.withValues(alpha: 0.42)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _layout == 'grid'
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: _layout == 'grid' ? 1.5 : 1,
              ),
            ),
            child: Card(
              margin: EdgeInsets.zero,
              color: Colors.transparent,
              child: RadioListTile<String>(
              value: 'grid',
              groupValue: _layout,
              onChanged: (value) => setState(() => _layout = value!),
              secondary: const Icon(Icons.grid_view_rounded),
              title: const Text('شبكة — ثلاثة أقسام في كل صف'),
              subtitle: const Text('عرض مختصر ببطاقات وأيقونات.'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          AnimatedContainer(
            duration: selectionDuration,
            curve: QuraniMotion.layoutCurve,
            decoration: BoxDecoration(
              color: _layout == 'list'
                  ? theme.colorScheme.primaryContainer.withValues(alpha: 0.42)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _layout == 'list'
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: _layout == 'list' ? 1.5 : 1,
              ),
            ),
            child: Card(
              margin: EdgeInsets.zero,
              color: Colors.transparent,
              child: RadioListTile<String>(
              value: 'list',
              groupValue: _layout,
              onChanged: (value) => setState(() => _layout = value!),
              secondary: const Icon(Icons.view_list_rounded),
              title: const Text('قائمة — قسم في كل سطر'),
              subtitle: const Text('عرض أوسع لاسم القسم ووصفه.'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(_layout),
            icon: const Icon(Icons.check_rounded),
            label: const Text('حفظ الترتيب'),
          ),
        ],
      ),
    );
  }
}

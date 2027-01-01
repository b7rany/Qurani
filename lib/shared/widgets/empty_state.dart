import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// حالة فارغة قابلة للتمرير على الشاشات القصيرة ومع تكبير الخط.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.icon, required this.message});

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 58, color: q.textMuted),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: q.textStrong),
              ),
              const SizedBox(height: 10),
              Text(message, textAlign: TextAlign.center, style: TextStyle(color: q.textMuted, height: 1.7)),
            ],
          ),
        ),
      ),
    );
  }
}

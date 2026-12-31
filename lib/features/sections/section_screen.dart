import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mushaf/madinah_mushaf_screen.dart';
import '../quran/quran_study_screen.dart';
import '../quran/tafsir_muyassar_screen.dart';
import '../quran/quran_recitation_screen.dart';
import '../quran/quran_meaning_search_screen.dart';
import '../quran/quran_topics_screen.dart';
import '../quran/tajweed_rules_screen.dart';
import '../sciences/allah_names_screen.dart';
import '../quran/quran_index_screens.dart';
import '../settings/section_display_settings.dart';
import '../settings/appearance_settings.dart';
import '../library/personal_library_screen.dart';
import '../settings/data_transfer_screen.dart';
import '../statistics/qurani_statistics_screen.dart';
import '../../core/motion/qurani_motion.dart';

class QuraniSection {
  const QuraniSection({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    this.children,
  });

  final String id;
  final IconData icon;
  final String title;
  final String description;
  final List<QuraniSection>? children;
}

class SectionScreen extends StatelessWidget {
  const SectionScreen({super.key, required this.section});

  final QuraniSection section;

  Future<void> _openChild(
    BuildContext context,
    QuraniSection child,
  ) async {
    if (const {'bookmarks', 'favorites', 'collections'}.contains(child.id)) {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(builder: (_) => const PersonalLibraryScreen()),
      );
      return;
    }

    if (child.id == 'reading-stats' || child.id == 'memorization-stats') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(
          builder: (_) => QuraniStatisticsScreen(
            memorizationOnly: child.id == 'memorization-stats',
          ),
        ),
      );
      return;
    }

    if (child.id == 'export') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(builder: (_) => const DataTransferScreen()),
      );
      return;
    }

    if (child.id == 'tafsir-muyassar') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(builder: (_) => const TafsirMuyassarScreen()),
      );
      return;
    }

    const studySections = <String>{'tafsir-mukhtasar', 'tafsir-compare', 'asbab', 'word-meanings', 'irab-balagha', 'balagha', 'qiraat', 'reflection', 'waqf', 'mutashabihat', 'nasikh', 'munasabat'};
    if (studySections.contains(child.id)) {
      await Navigator.of(context).push<void>(QuraniMotion.pageRoute<void>(builder: (_) => const QuranStudyScreen()));
      return;
    }

    if (child.id == 'tajweed') {
      await Navigator.of(context).push<void>(QuraniMotion.pageRoute<void>(builder: (_) => const TajweedRulesScreen()));
      return;
    }

    if (child.id == 'topics-index' || child.id == 'sciences-topics') {
      await Navigator.of(context).push<void>(QuraniMotion.pageRoute<void>(builder: (_) => const QuranTopicsScreen()));
      return;
    }
    if (child.id == 'duas') {
      await Navigator.of(context).push<void>(QuraniMotion.pageRoute<void>(builder: (_) => const QuranTopicsScreen(initialQuery: 'الدعاء')));
      return;
    }

    if (child.id == 'search-meaning') {
      await Navigator.of(context).push<void>(QuraniMotion.pageRoute<void>(builder: (_) => const QuranMeaningSearchScreen()));
      return;
    }

    if (const {'readers', 'downloads', 'player'}.contains(child.id)) {
      await Navigator.of(context).push<void>(QuraniMotion.pageRoute<void>(builder: (_) => const QuranRecitationScreen()));
      return;
    }

    if (child.id == 'allah-names') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(builder: (_) => const AllahNamesScreen()),
      );
      return;
    }

    if (child.id == 'text-reading') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(
          builder: (_) => const QuranReadingScreen(surahNumber: 1, initialPage: 1),
        ),
      );
      return;
    }

    if (child.id == 'surah-index') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(
          builder: (_) => const QuranSurahIndexScreen(),
        ),
      );
      return;
    }

    if (child.id == 'ayah-index') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(
          builder: (_) => const QuranAyahIndexScreen(),
        ),
      );
      return;
    }

    if (child.id == 'madinah-mushaf') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(
          builder: (_) => const MadinahMushafScreen(),
        ),
      );
      return;
    }

    if (child.id == 'appearance') {
      await Navigator.of(context).push<void>(
        QuraniMotion.pageRoute<void>(
          builder: (_) => const AppearanceSettingsScreen(),
        ),
      );
      return;
    }

    if (child.id == 'display-order') {
      final prefs = await SharedPreferences.getInstance();

      if (!context.mounted) return;

      final current =
          prefs.getString('home_section_layout') ?? 'grid';

      final selected = await Navigator.of(context).push<String>(
        QuraniMotion.pageRoute(
          builder: (_) => SectionDisplaySettings(
            initialLayout: current,
          ),
        ),
      );

      if (!context.mounted) return;

      if (selected != null) {
        await prefs.setString('home_section_layout', selected);
      }

      return;
    }

    if (!context.mounted) return;

    await Navigator.of(context).push(
      QuraniMotion.pageRoute<void>(
        builder: (_) => SectionScreen(section: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = section.children ?? const <QuraniSection>[];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(section.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(
                    section.icon,
                    size: 36,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          section.description,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (children.isNotEmpty) ...[
            Text(
              'الفروع',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            for (final child in children)
              QuraniEntrance(
                child: QuraniPressable(
                  child: Card(
                    child: ListTile(
                      key: ValueKey('section-child-${child.id}'),
                      leading: Icon(
                        child.icon,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(child.title),
                      subtitle: Text(child.description),
                      trailing: const Icon(Icons.chevron_left_rounded),
                      onTap: () => _openChild(context, child),
                    ),
                  ),
                ),
              ),
          ] else ...[
            const SizedBox(height: 8),
            const _ContentPreparationNotice(),
          ],
        ],
      ),
    );
  }
}

class _ContentPreparationNotice extends StatelessWidget {
  const _ContentPreparationNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(
              Icons.verified_outlined,
              size: 34,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 10),
            Text(
              'هذا الفرع ضمن نطاق التطبيق.',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'سيُضاف المحتوى بعد اعتماد مصدره والتحقق من صحته واكتماله، ليعمل دون اتصال. لن نعرض نصوصاً قرآنية أو تفاسير تجريبية.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

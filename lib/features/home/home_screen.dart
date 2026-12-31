import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../sections/section_screen.dart';
import '../../core/motion/qurani_motion.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _layoutKey = 'home_section_layout';
  String _layout = 'grid';
  bool _loadingLayout = true;

  static const _sections = <QuraniSection>[
    QuraniSection(id: 'mushaf', icon: Icons.menu_book_rounded, title: 'المصحف', description: 'قراءة القرآن والتنقل بين السور والآيات', children: [
      QuraniSection(id: 'madinah-mushaf', icon: Icons.auto_stories_rounded, title: 'مصحف المدينة', description: 'عرض صفحات المصحف بالرسم المعتمد'),
      QuraniSection(id: 'surah-index', icon: Icons.list_alt_rounded, title: 'فهرس السور', description: 'قائمة السور ومعلوماتها'),
      QuraniSection(id: 'ayah-index', icon: Icons.format_list_numbered_rounded, title: 'فهرس الآيات', description: 'الوصول إلى الآيات وأرقامها'),
    ]),
    QuraniSection(id: 'tafsir', icon: Icons.auto_stories_rounded, title: 'التفسير', description: 'التفاسير والمقارنة وأسباب النزول', children: [
      QuraniSection(id: 'tafsir-muyassar', icon: Icons.menu_book_rounded, title: 'التفسير الميسر', description: 'شرح ميسر لمعاني الآيات — متاح دون اتصال'),
      QuraniSection(id: 'tafsir-mukhtasar', icon: Icons.auto_stories_rounded, title: 'المختصر في التفسير', description: 'تفسير موجز من مركز تفسير — يعمل دون اتصال بعد تنزيل المكتبة'),
      QuraniSection(id: 'tafsir-compare', icon: Icons.compare_rounded, title: 'مقارنة التفاسير', description: 'عرض التفاسير المعتمدة جنباً إلى جنب'),
      QuraniSection(id: 'asbab', icon: Icons.history_edu_rounded, title: 'أسباب النزول', description: 'بيانات أسباب النزول المحلية — دون اتصال بعد تنزيل المكتبة'),
      QuraniSection(id: 'word-meanings', icon: Icons.translate_rounded, title: 'معاني الكلمات', description: 'شرح المفردات وغريب القرآن'),
      QuraniSection(id: 'irab-balagha', icon: Icons.account_tree_rounded, title: 'الإعراب والبلاغة', description: 'الإعراب واللطائف البيانية من مصادرها'),
      QuraniSection(id: 'balagha', icon: Icons.auto_awesome_outlined, title: 'البلاغة والبيان', description: 'نصوص من الكشاف ومجاز القرآن'),
    ]),
    QuraniSection(id: 'search', icon: Icons.search_rounded, title: 'البحث', description: 'البحث في القرآن ومصادره', children: [
      QuraniSection(id: 'search-quran', icon: Icons.manage_search_rounded, title: 'البحث في القرآن', description: 'البحث بألفاظ الآيات'),
      QuraniSection(id: 'search-tafsir', icon: Icons.find_in_page_rounded, title: 'البحث في التفسير', description: 'البحث في مصادر التفسير وأسباب النزول'),
      QuraniSection(id: 'search-meaning', icon: Icons.lightbulb_outline_rounded, title: 'البحث بالمعنى', description: 'الوصول إلى الآيات بحسب موضوعها ومعناها'),
      QuraniSection(id: 'search-image', icon: Icons.document_scanner_outlined, title: 'التعرف على آية من صورة', description: 'استخراج نص الآية محلياً من الصور'),
    ]),
    QuraniSection(id: 'library', icon: Icons.bookmark_outline_rounded, title: 'مكتبتي', description: 'المحفوظات والعلامات والمجموعات', children: [
      QuraniSection(id: 'bookmarks', icon: Icons.bookmark_rounded, title: 'العلامات المرجعية', description: 'الآيات ومواضع القراءة المحفوظة'),
      QuraniSection(id: 'favorites', icon: Icons.favorite_border_rounded, title: 'المفضلة', description: 'الآيات التي أضفتها إلى المفضلة'),
      QuraniSection(id: 'collections', icon: Icons.folder_copy_outlined, title: 'مجموعات الآيات', description: 'إنشاء مجموعات شخصية وتنظيم الآيات'),
      QuraniSection(id: 'export', icon: Icons.import_export_rounded, title: 'تصدير واستعادة', description: 'نسخة يدوية من بياناتك واستعادتها'),
    ]),
    QuraniSection(id: 'recitations', icon: Icons.headphones_rounded, title: 'التلاوات', description: 'القراء والتنزيل والتشغيل', children: [
      QuraniSection(id: 'readers', icon: Icons.record_voice_over_rounded, title: 'اختيار القارئ', description: 'قائمة القراء والتلاوات المتاحة'),
      QuraniSection(id: 'downloads', icon: Icons.download_for_offline_outlined, title: 'التنزيلات', description: 'إدارة ملفات التلاوة للاستماع دون اتصال'),
      QuraniSection(id: 'player', icon: Icons.play_circle_outline_rounded, title: 'مشغل التلاوة', description: 'التشغيل والتكرار والتحكم بالتنقل'),
    ]),
    QuraniSection(id: 'sciences', icon: Icons.school_outlined, title: 'علوم القرآن', description: 'موضوعات قرآنية ومعارف مساندة', children: [
      QuraniSection(id: 'tajweed', icon: Icons.graphic_eq_rounded, title: 'أحكام التجويد', description: 'قواعد رواية حفص المضمّنة — متاحة دون اتصال'),
      QuraniSection(id: 'qiraat', icon: Icons.record_voice_over_rounded, title: 'القراءات القرآنية', description: 'مواضع اختلاف القراءات الواردة في المصدر'),
      QuraniSection(id: 'sciences-topics', icon: Icons.menu_book_rounded, title: 'موضوعات علوم القرآن', description: 'موضوعات ومباحث مختارة من علوم القرآن'),
      QuraniSection(id: 'topics-index', icon: Icons.category_outlined, title: 'الفهرس الموضوعي', description: 'تصنيف الآيات حسب الموضوعات'),
      QuraniSection(id: 'duas', icon: Icons.volunteer_activism_outlined, title: 'الأدعية القرآنية', description: 'فهرس الأدعية الواردة في القرآن'),
      QuraniSection(id: 'reflection', icon: Icons.spa_outlined, title: 'التدبر والفوائد', description: 'فوائد وإضاءات مرتبطة بالآيات'),
      QuraniSection(id: 'waqf', icon: Icons.pause_circle_outline_rounded, title: 'الوقف والابتداء', description: 'مصادر الوقف والابتداء على الآيات'),
      QuraniSection(id: 'mutashabihat', icon: Icons.compare_arrows_rounded, title: 'متشابهات القرآن', description: 'الآيات المتشابهة ونظائرها'),
      QuraniSection(id: 'nasikh', icon: Icons.history_edu_outlined, title: 'الناسخ والمنسوخ', description: 'المواضع والمصادر المتعلقة بالنسخ'),
      QuraniSection(id: 'munasabat', icon: Icons.link_rounded, title: 'مناسبات الآيات والسور', description: 'وجوه الارتباط بين الآيات والسور'),
      QuraniSection(id: 'allah-names', icon: Icons.auto_awesome_rounded, title: 'أسماء الله الحسنى', description: 'الأسماء التسعة والتسعون ومعانيها وشواهدها'),
    ]),
    QuraniSection(id: 'memorization', icon: Icons.psychology_alt_outlined, title: 'الحفظ والمراجعة', description: 'متابعة الحفظ وتنظيم المراجعة', children: [
      QuraniSection(id: 'memorization-plan', icon: Icons.event_note_rounded, title: 'خطة الحفظ', description: 'تنظيم تقدم الحفظ الشخصي'),
      QuraniSection(id: 'review', icon: Icons.replay_rounded, title: 'المراجعة', description: 'متابعة الآيات التي تحتاج إلى مراجعة'),
      QuraniSection(id: 'saved-position', icon: Icons.bookmark_added_outlined, title: 'آخر موضع قراءة', description: 'العودة إلى الموضع الذي توقفت عنده'),
    ]),
    QuraniSection(id: 'statistics', icon: Icons.insights_rounded, title: 'إحصائياتي', description: 'القراءة والحفظ والمراجعة', children: [
      QuraniSection(id: 'reading-stats', icon: Icons.auto_graph_rounded, title: 'إحصائيات القراءة', description: 'ملخص تقدم القراءة'),
      QuraniSection(id: 'memorization-stats', icon: Icons.stacked_bar_chart_rounded, title: 'إحصائيات الحفظ', description: 'متابعة ما أتممته من الحفظ'),
    ]),
    QuraniSection(id: 'settings', icon: Icons.tune_rounded, title: 'الإعدادات', description: 'المظهر والخط والتخزين والتنبيهات', children: [
      QuraniSection(id: 'display-order', icon: Icons.view_quilt_outlined, title: 'ترتيب القوائم', description: 'اختيار عرض الأقسام في شبكة من ثلاثة أو قائمة من سطر واحد'),
      QuraniSection(id: 'appearance', icon: Icons.palette_outlined, title: 'المظهر والخطوط', description: 'الوضع الفاتح والداكن وأحجام الخطوط'),
      QuraniSection(id: 'reminders', icon: Icons.notifications_active_outlined, title: 'التذكيرات', description: 'تخصيص التذكيرات اليومية والأسبوعية'),
      QuraniSection(id: 'storage', icon: Icons.storage_rounded, title: 'إدارة التخزين', description: 'عرض المحتوى والتنزيلات ومساحة التخزين'),
      QuraniSection(id: 'about', icon: Icons.info_outline_rounded, title: 'عن التطبيق', description: 'معلومات تطبيق قرآني وإعداد وتصميم طارق البحراني'),
    ]),
  ];

  @override
  void initState() {
    super.initState();
    _loadLayout();
  }

  Future<void> _loadLayout() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _layout = prefs.getString(_layoutKey) ?? 'grid';
      _loadingLayout = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('قرآني')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text('رفيقك للقراءة والتدبر', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('محتوى قرآني وأدوات دراسة تعمل دون اتصال.', style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            QuraniPressable(
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openSection(
                    context,
                    _sections.first.children!.firstWhere(
                      (child) => child.id == 'madinah-mushaf',
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.bookmark_added_outlined, size: 34),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'متابعة القراءة',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text('احفظ موضعك وتابع القراءة من حيث توقفت.'),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_left_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text('الأقسام الرئيسية', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            if (_loadingLayout)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else
              AnimatedSwitcher(
                duration: QuraniMotion.layoutDuration,
                switchInCurve: QuraniMotion.layoutCurve,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => QuraniMotion.fadeThrough(
                  child,
                  animation,
                  reduceMotion:
                      MediaQuery.maybeOf(context)?.disableAnimations ?? false,
                ),
                child: _layout == 'grid'
                    ? GridView.builder(
                        key: const ValueKey('home-grid'),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _sections.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 126,
                        ),
                        itemBuilder: (context, index) =>
                            _buildGridCard(context, _sections[index]),
                      )
                    : Column(
                        key: const ValueKey('home-list'),
                        children: _sections
                            .map((section) => _buildListCard(context, section))
                            .toList(),
                      ),
              ),
            const SizedBox(height: 20),
            Text(
              'سيُفعّل المحتوى بعد اعتماد مصادره والتحقق منها. يمكنك الآن استعراض الأقسام وفروعها.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(BuildContext context, QuraniSection section) {
    final theme = Theme.of(context);
    return QuraniPressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('section-main-${section.id}'),
          onTap: () => _openSection(context, section),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(section.icon, size: 27, color: theme.colorScheme.primary),
                const SizedBox(height: 7),
                Text(
                  section.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Text(
                    section.description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListCard(BuildContext context, QuraniSection section) {
    final theme = Theme.of(context);
    return QuraniPressable(
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          key: ValueKey('section-main-${section.id}'),
          leading: Icon(
            section.icon,
            size: 28,
            color: theme.colorScheme.primary,
          ),
          title: Text(
            section.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            section.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_left_rounded),
          onTap: () => _openSection(context, section),
        ),
      ),
    );
  }

  Future<void> _openSection(BuildContext context, QuraniSection section) async {
    await Navigator.of(context).push(QuraniMotion.pageRoute<void>(builder: (_) => SectionScreen(section: section)));
    if (mounted) await _loadLayout();
  }
}

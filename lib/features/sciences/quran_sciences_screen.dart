import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'gharib_quran_screen.dart';
import 'tajweed_screen.dart';

class _ScienceTopic {
  const _ScienceTopic(this.title, this.summary, this.points, this.reference);
  final String title;
  final String summary;
  final List<String> points;
  final String reference;
}

const _topics = <_ScienceTopic>[
  _ScienceTopic('مدخل إلى علوم القرآن', 'مباحث تتناول القرآن من جهات نزوله وجمعه وكتابته وقراءاته وتفسيره وإعجازه.', ['تعريف علوم القرآن ونشأتها', 'موضوع العلم وفوائده', 'أهم المصنفات ومناهج التأليف'], 'مقدمة في علوم القرآن — مناع القطان؛ مباحث في علوم القرآن — صبحي الصالح'),
  _ScienceTopic('الوحي ونزول القرآن', 'يتناول تلقي النبي ﷺ للوحي، ونزول القرآن مفرقاً، والحكمة من تنجيمه.', ['معنى الوحي وصوره الثابتة', 'نزول القرآن منجماً', 'الحكمة من تفريق النزول', 'أول ما نزل وآخر ما نزل: مسائل الرواية والترجيح'], 'مباحث في علوم القرآن — مناع القطان؛ الإتقان — السيوطي'),
  _ScienceTopic('المكي والمدني', 'بحث يميز ما نزل قبل الهجرة وما نزل بعدها، مع دراسة خصائص الخطاب والسياق.', ['ضابط المكي والمدني', 'طرق معرفته', 'فوائد العلم به', 'السور والآيات المستثناة ومواضع الخلاف'], 'مباحث في علوم القرآن — مناع القطان؛ البرهان — الزركشي'),
  _ScienceTopic('أسباب النزول', 'يعنى بالروايات التي تذكر حادثة أو سؤالاً ارتبط بنزول آية أو آيات.', ['طرق ثبوت سبب النزول', 'صيغ الرواية ومراتبها', 'تعدد الروايات والجمع والترجيح', 'العبرة بعموم اللفظ لا بخصوص السبب مع مراعاة الضوابط'], 'لباب النقول — السيوطي؛ كتب التخريج المعتمدة'),
  _ScienceTopic('جمع القرآن وكتابته', 'يدرس كتابة القرآن وحفظه وجمعه في العهود النبوية والراشدة، مع التمييز بين مراحل الجمع.', ['الكتابة في العهد النبوي', 'الجمع في عهد أبي بكر رضي الله عنه', 'نسخ المصاحف في عهد عثمان رضي الله عنه', 'نقل القرآن بالتواتر'], 'مباحث في علوم القرآن — مناع القطان؛ المصاحف — ابن أبي داود'),
  _ScienceTopic('ترتيب الآيات والسور', 'يبحث في ترتيب الآيات داخل السور وترتيب السور في المصحف، وما يتعلق بعدّ الآي.', ['ترتيب الآيات', 'ترتيب السور وأقوال العلماء', 'عدّ الآي والفواصل', 'أسماء السور ومناسباتها'], 'البرهان — الزركشي؛ الإتقان — السيوطي'),
  _ScienceTopic('الرسم العثماني وضبط المصحف', 'يتناول خصائص كتابة المصاحف العثمانية وعلامات الضبط التي تعين على القراءة الصحيحة.', ['قواعد الرسم العثماني', 'الضبط والشكل وعلامات الوقف', 'الفرق بين الرسم والضبط', 'رسم مصحف المدينة المعتمد'], 'المقنع في رسم مصاحف الأمصار — الداني؛ مصادر مجمع الملك فهد'),
  _ScienceTopic('القراءات القرآنية', 'علم يبحث في وجوه أداء ألفاظ القرآن المنقولة بالرواية، وأصول القراء وفرش الحروف.', ['القراءات والروايات والطرق', 'أركان القراءة المقبولة', 'أصول رواية حفص عن عاصم', 'اختلاف العدّ والرسم بين الروايات'], 'النشر في القراءات العشر — ابن الجزري؛ مصادر مجمع الملك فهد'),
  _ScienceTopic('التجويد ومخارج الحروف', 'يعرف بقواعد أداء الحروف وإعطائها صفاتها وأحكامها عند التلاوة برواية حفص.', ['مخارج الحروف وصفاتها', 'النون الساكنة والتنوين والميم الساكنة', 'المدود والقلقلة والتفخيم والترقيق', 'الوقف والابتداء'], 'المقدمة الجزرية — ابن الجزري؛ كتب التجويد المعتمدة'),
  _ScienceTopic('المحكم والمتشابه', 'يدرس دلالات الآيات المحكمة والمتشابهة، وضوابط فهم النصوص ورد المتشابه إلى المحكم.', ['المعنى اللغوي والاصطلاحي', 'أنواع التشابه', 'منهج العلماء في الفهم', 'أثر العلم في التفسير'], 'البرهان — الزركشي؛ الإتقان — السيوطي'),
  _ScienceTopic('الناسخ والمنسوخ', 'بحث يدرس النسخ وشروط ثبوته وطرائق التحقق من دعواه.', ['تعريف النسخ وشروطه', 'الفرق بين النسخ والتخصيص والتقييد', 'طرق معرفة الناسخ والمنسوخ', 'التحرز من دعاوى النسخ غير المحققة'], 'الإتقان — السيوطي؛ مباحث في علوم القرآن — مناع القطان'),
  _ScienceTopic('إعجاز القرآن', 'يدرس وجوه إعجاز القرآن ودلالتها، مع مراعاة مناهج العلماء وتنوع مباحث الإعجاز.', ['الإعجاز البياني', 'الإعجاز التشريعي', 'الإخبار بالغيب في مواضعه', 'ضوابط تناول الإعجاز العلمي'], 'إعجاز القرآن — الباقلاني؛ دلائل الإعجاز — الجرجاني'),
  _ScienceTopic('أمثال القرآن وأقسامه', 'يتناول الأساليب التي تقرب المعاني وتلفت النظر إلى الحقائق والهدايات.', ['الأمثال الصريحة والكامنة', 'الأقسام في القرآن', 'دلالات الأسلوب ومقاصده', 'نماذج للتدبر والفهم'], 'الأمثال في القرآن — ابن القيم؛ الإتقان — السيوطي'),
  _ScienceTopic('قصص القرآن', 'يدرس القصص القرآني وأهدافه وطرائق عرضه، مع التمييز بين النص القرآني والروايات التفسيرية.', ['مقاصد القصص', 'تكرار القصة وتنوع السياق', 'العبرة والهداية', 'الإسرائيليات وضوابط التعامل معها'], 'مباحث في علوم القرآن — مناع القطان؛ كتب التفسير'),
  _ScienceTopic('المناسبات بين الآيات والسور', 'بحث في وجوه الارتباط بين أجزاء القرآن وسياقاتها، مع اعتبار أن بعض وجوه المناسبة اجتهادية.', ['المناسبة بين الآيات', 'المناسبة بين السور', 'السياق ووحدة الموضوع', 'ضوابط القول بالمناسبة'], 'نظم الدرر — البقاعي؛ البرهان — الزركشي'),
  _ScienceTopic('غريب القرآن ووجوهه ونظائره', 'يعين على فهم المفردات القرآنية واستعمال اللفظ في سياقاته المختلفة.', ['غريب الألفاظ', 'الوجوه والنظائر', 'دلالة السياق', 'الرجوع إلى معاجم اللغة والتفسير'], 'مفردات ألفاظ القرآن — الراغب؛ غريب القرآن — ابن قتيبة'),
  _ScienceTopic('إعراب القرآن وبلاغته', 'يدرس وجوه الإعراب والبيان والنظم وأثرها في فهم دلالات الآيات.', ['إعراب المفردات والتراكيب', 'البيان والمعاني والبديع', 'أثر اختلاف الإعراب', 'مراعاة السياق وأقوال المفسرين'], 'إعراب القرآن — النحاس؛ دلائل الإعجاز — الجرجاني'),
  _ScienceTopic('الوقف والابتداء', 'يعنى بمواضع الوقف والابتداء التي تؤثر في تمام المعنى واتصاله أثناء التلاوة.', ['أنواع الوقف', 'مواضع الابتداء', 'علامات الوقف في مصحف المدينة', 'أثر الوقف في المعنى'], 'المكتفى — الداني؛ منار الهدى — الأشموني'),
];

class QuranSciencesScreen extends StatelessWidget {
  const QuranSciencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Scaffold(
      backgroundColor: q.background,
      appBar: AppBar(title: const Text('علوم القرآن الكريم'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF155B43), Color(0xFF0A382C)]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.school_rounded, color: Color(0xFFE7CF97), size: 34),
                SizedBox(height: 10),
                Text('موسوعة علوم القرآن', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('فهرس موضوعات أساسية مع تعريف موجز ومراجع للرجوع إليها. المحتوى التعليمي يعمل محلياً دون اتصال.', style: TextStyle(color: Color(0xFFE8D9B8), height: 1.6)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: q.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: q.border)),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: q.tintA, child: Icon(Icons.record_voice_over_rounded, color: q.accent)),
              title: Text('أحكام التجويد وعلامات الوقف', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900)),
              subtitle: Text('أحكام النون والميم والمدود وعلامات مصحف المدينة لحفص', style: TextStyle(color: q.textMuted, fontSize: 12)),
              trailing: Icon(Icons.chevron_left_rounded, color: q.textMuted),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TajweedScreen())),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            color: q.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: q.border)),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: q.tintB, child: Icon(Icons.translate_rounded, color: q.accent)),
              title: Text('معاني الكلمات وغريب القرآن', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900)),
              subtitle: Text('مفردات قرآنية موثقة من الراغب الأصفهاني وابن قتيبة', style: TextStyle(color: q.textMuted, fontSize: 12)),
              trailing: Icon(Icons.chevron_left_rounded, color: q.textMuted),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GharibQuranScreen())),
            ),
          ),
          const SizedBox(height: 14),
          Text('${_topics.length} مبحثاً من مباحث علوم القرآن', style: TextStyle(color: q.textMuted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (var i = 0; i < _topics.length; i++)
            Card(
              color: q.surface,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: q.border)),
              child: ExpansionTile(
                key: PageStorageKey('quran-science-$i'),
                leading: CircleAvatar(
                  backgroundColor: q.surfaceAlt,
                  child: Text('${i + 1}', style: TextStyle(color: q.accent, fontWeight: FontWeight.w900)),
                ),
                title: Text(_topics[i].title, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(_topics[i].summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: q.textMuted, height: 1.45)),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                children: [
                  Align(alignment: AlignmentDirectional.centerStart, child: Text('محاور المبحث', style: TextStyle(color: q.accent, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 6),
                  for (final point in _topics[i].points)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.circle, size: 6, color: q.accent),
                          const SizedBox(width: 9),
                          Expanded(child: Text(point, style: TextStyle(color: q.textStrong, height: 1.5))),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text('مراجع مقترحة: ${_topics[i].reference}', style: TextStyle(color: q.textMuted, fontSize: 11, height: 1.5)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Text('تنبيه علمي: هذا الفهرس مدخل تعريفي وليس بديلاً عن الرجوع إلى المصادر الأصلية. المسائل الخلافية، ولا سيما أسباب النزول والنسخ والقراءات، تحتاج إلى توثيق الروايات وأقوال أهل الاختصاص قبل عرضها بصيغة جازمة.', style: TextStyle(color: q.textMuted, fontSize: 11, height: 1.6)),
        ],
      ),
    );
  }
}

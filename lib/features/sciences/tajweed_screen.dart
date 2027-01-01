import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class TajweedRuleSection {
  const TajweedRuleSection({
    required this.title,
    required this.summary,
    required this.items,
    required this.reference,
  });

  final String title;
  final String summary;
  final List<TajweedItem> items;
  final String reference;
}

class TajweedItem {
  const TajweedItem({
    required this.name,
    required this.lettersOrMark,
    required this.explanation,
    required this.example,
  });

  final String name;
  final String lettersOrMark;
  final String explanation;
  final String example;
}

const List<TajweedRuleSection> tajweedSections = [
  TajweedRuleSection(
    title: 'أحكام النون الساكنة والتنوين',
    summary: 'أربعة أحكام أساسية عند التقاء النون الساكنة أو التنوين بحروف الهجاء.',
    reference: 'المقدمة الجزرية — ابن الجزري؛ غاية المريد في علم التجويد',
    items: [
      TajweedItem(
        name: 'الإظهار الحلقي',
        lettersOrMark: 'ء هـ ع ح غ خ',
        explanation: 'إخراج النون الساكنة أو التنوين من مخرجها بغير غنة زائدة إذا أتى بعدها حرف حلقي.',
        example: 'مِنْ خَوْفٍ • أَنْعَمْتَ',
      ),
      TajweedItem(
        name: 'الإدغام',
        lettersOrMark: 'ي ر م ل و ن (يرملون)',
        explanation: 'إدخال النون الساكنة أو التنوين في الحرف الذي يليها: بغنة في (ينمو)، وبغير غنة في (ل ر).',
        example: 'مَن يَعْمَلْ • مِن رَّبِّهِمْ',
      ),
      TajweedItem(
        name: 'الإقلاب',
        lettersOrMark: 'ب',
        explanation: 'قلب النون الساكنة أو التنوين ميماً مخفاة بغنة عند ملاقاة الباء، ويُشار إليه بميم صغيرة (مـۢ).',
        example: 'مِنۢ بَعْدِ • سَمِيعٌۢ بَصِيرٌ',
      ),
      TajweedItem(
        name: 'الإخفاء الحقيقي',
        lettersOrMark: 'بقية الحروف (١٥ حرفاً)',
        explanation: 'النطق بالنون الساكنة أو التنوين بصفة بين الإظهار والإدغام مع بقاء الغنة بمقدار حركتين.',
        example: 'مِن شَرِّ • كُنتُمْ',
      ),
    ],
  ),
  TajweedRuleSection(
    title: 'أحكام الميم الساكنة',
    summary: 'ثلاثة أحكام للميم الساكنة حسب الحرف الواقع بعدها.',
    reference: 'تحفة الأطفال — الجمزوري؛ المقدمة الجزرية',
    items: [
      TajweedItem(
        name: 'الإخفاء الشفوي',
        lettersOrMark: 'ب',
        explanation: 'إخفاء الميم الساكنة بغنة عند ملاقاة حرف الباء.',
        example: 'تَرْمِيهِم بِحِجَارَةٍ',
      ),
      TajweedItem(
        name: 'إدغام المتماثلين الصغير',
        lettersOrMark: 'م',
        explanation: 'إدغام الميم الساكنة في ميم متحركة بعدها بحيث تصيران ميماً مشددة بغنة.',
        example: 'لَهُم مَّغْفِرَةٌ',
      ),
      TajweedItem(
        name: 'الإظهار الشفوي',
        lettersOrMark: 'بقية الحروف عدا (ب، م)',
        explanation: 'إظهار الميم الساكنة من الشفتين بغير غنة زائدة، ويُشدد الإظهار عند الواو والفاء.',
        example: 'عَلَيْهِمْ وَلَا',
      ),
    ],
  ),
  TajweedRuleSection(
    title: 'أحكام المدود',
    summary: 'إطالة الصوت بحرف من حروف المد (الألف، الواو، الياء) وفق رواية حفص من طريق الشاطبية.',
    reference: 'الشاطبية؛ المنير في أحكام التجويد',
    items: [
      TajweedItem(
        name: 'المد الطبيعي',
        lettersOrMark: 'حركتان',
        explanation: 'لا تقوم ذات الحرف إلا به ولا يتوقف على سبب من همز أو سكون.',
        example: 'قَالَ • يَقُولُ • قِيلَ',
      ),
      TajweedItem(
        name: 'المد الواجب المتصل',
        lettersOrMark: '٤ أو ٥ حركات',
        explanation: 'أن يأتي حرف المد وبعده همز في كلمة واحدة.',
        example: 'السَّمَاءُ • جَاءَ',
      ),
      TajweedItem(
        name: 'المد الجائز المنفصل',
        lettersOrMark: '٤ أو ٥ حركات (من الشاطبية)',
        explanation: 'أن يأتي حرف المد في آخر كلمة والهمز في أول الكلمة التي تليها.',
        example: 'بِمَا أُنزِلَ • قُوا أَنفُسَكُمْ',
      ),
      TajweedItem(
        name: 'المد اللازم',
        lettersOrMark: '٦ حركات',
        explanation: 'أن يأتي بعد حرف المد سكون أصلي وصلاً ووقفاً، مثل الحروف المقطعة أو الكلمي المثقل.',
        example: 'الضَّالِّينَ • الم',
      ),
    ],
  ),
  TajweedRuleSection(
    title: 'القلقلة والتفخيم والترقيق',
    summary: 'صفات أساسية تُعنى بأداء الحروف ومخارجها في رواية حفص.',
    reference: 'المقدمة الجزرية — ابن الجزري',
    items: [
      TajweedItem(
        name: 'القلقلة',
        lettersOrMark: 'ق ط ب ج د (قطب جد)',
        explanation: 'اضطراب المخرج عند النطق بالحرف ساكناً حتى يُسمع له نبرة قوية (صغرى وسط الكلمة، وكبرى عند الوقف).',
        example: 'يَقْطَعُونَ • أَحَدْ',
      ),
      TajweedItem(
        name: 'حروف الاستعلاء (التفخيم دائماً)',
        lettersOrMark: 'خ ص ض غ ط ق ظ (خص ضغط قظ)',
        explanation: 'سِمنٌ يدخل على صوت الحرف فيمتلئ الفم بصداه، وأعلى مراتبه المفتوح وبعده ألف.',
        example: 'الصَّابِرِينَ • خَالِدِينَ',
      ),
      TajweedItem(
        name: 'أحكام الراء',
        lettersOrMark: 'تفخيم وترقيق',
        explanation: 'تُفخَّم الراء المفتوحة والمضمومة، وتُرقَّق المكسورة أو الساكنة بعد كسر أصلي غير متبوعة بحرف استعلاء.',
        example: 'رَبَّنَا (مفخمة) • فِرْعَوْنَ (مرققة)',
      ),
    ],
  ),
  TajweedRuleSection(
    title: 'علامات الوقف في مصحف المدينة',
    summary: 'رموز الضبط المعتمدة في مصحف المدينة النبوية للدلالة على مواضع الوقف والوصل.',
    reference: 'تعريف مصحف المدينة النبوية — مجمع الملك فهد',
    items: [
      TajweedItem(
        name: 'الوقف اللازم',
        lettersOrMark: 'مـ',
        explanation: 'يفيد لزوم الوقف؛ لأن وصله قد يوهم معنى غير المراد.',
        example: 'إِنَّمَا يَسْتَجِيبُ الَّذِينَ يَسْمَعُونَ مـ وَالْمَوْتَىٰ يَبْعَثُهُمُ اللَّهُ',
      ),
      TajweedItem(
        name: 'الوقف الجائز مع كونه أولى',
        lettersOrMark: 'قلى',
        explanation: 'يجوز الوصل، والوقف أولى.',
        example: 'قُل رَّبِّي أَعْلَمُ بِعِدَّتِهِم مَّا يَعْلَمُهُمْ إِلَّا قَلِيلٌ قلى',
      ),
      TajweedItem(
        name: 'الوقف الجائز مع كون الوصل أولى',
        lettersOrMark: 'صلى',
        explanation: 'يجوز الوقف، والوصل أولى.',
        example: 'وَإِن يَمْسَسْكَ اللَّهُ بِضُرٍّ فَلَا كَاشِفَ لَهُ إِلَّا هُوَ صلى',
      ),
      TajweedItem(
        name: 'الوقف الجائز مستوي الطرفين',
        lettersOrMark: 'ج',
        explanation: 'يستوي فيه الوقف والوصل.',
        example: 'نَّحْنُ نَقُصُّ عَلَيْكَ نَبَأَهُم بِالْحَقِّ ج',
      ),
      TajweedItem(
        name: 'علامة تعانق الوقف',
        lettersOrMark: '∴   ∴',
        explanation: 'إذا وُقِفَ على أحد الموضعين لا يُوقَفُ على الآخر.',
        example: 'ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ',
      ),
      TajweedItem(
        name: 'النهي عن الوقف',
        lettersOrMark: 'لا',
        explanation: 'تدل على عدم الوقف في هذا الموضع؛ لتعلق ما بعدها بما قبلها معنىً وإعراباً.',
        example: 'الَّذِينَ تَتَوَفَّاهُمُ الْمَلَائِكَةُ طَيِّبِينَ لا يَقُولُونَ سَلَامٌ عَلَيْكُمُ',
      ),
    ],
  ),
];

class TajweedScreen extends StatelessWidget {
  const TajweedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: q.background,
        appBar: AppBar(title: const Text('أحكام التجويد وعلاماته'), centerTitle: true),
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
                  Icon(Icons.record_voice_over_rounded, color: Color(0xFFE7CF97), size: 32),
                  SizedBox(height: 10),
                  Text(
                    'التجويد برواية حفص عن عاصم',
                    style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'ملخص منضبط لأحكام التلاوة وعلامات الوقف المعتمدة في مصحف المدينة النبوية.',
                    style: TextStyle(color: Color(0xFFE8D9B8), height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < tajweedSections.length; i++)
              Card(
                color: q.surface,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: q.border),
                ),
                child: ExpansionTile(
                  initiallyExpanded: i == 0,
                  title: Text(
                    tajweedSections[i].title,
                    style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900),
                  ),
                  subtitle: Text(
                    tajweedSections[i].summary,
                    style: TextStyle(color: q.textMuted, fontSize: 12),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    for (final item in tajweedSections[i].items)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: q.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: q.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: TextStyle(
                                      color: q.accent,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: q.surface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: q.border),
                                  ),
                                  child: Text(
                                    item.lettersOrMark,
                                    style: TextStyle(
                                      color: q.gold,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.explanation,
                              style: TextStyle(color: q.textStrong, height: 1.5, fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'مثال: ${item.example}',
                              style: TextStyle(color: q.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'المرجع: ${tajweedSections[i].reference}',
                        style: TextStyle(color: q.textMuted, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

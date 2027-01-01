class SurahMeta {
  const SurahMeta({
    required this.number,
    required this.name,
    required this.ayahCount,
    required this.startPage,
    required this.isMakki,
  });

  final int number;
  final String name;
  final int ayahCount;
  final int startPage;
  final bool isMakki;

  String get revelationType => isMakki ? 'مكية' : 'مدنية';
}

class JuzMeta {
  const JuzMeta({
    required this.number,
    required this.name,
    required this.startSurah,
    required this.startAyah,
    required this.startPage,
  });

  final int number;
  final String name;
  final int startSurah;
  final int startAyah;
  final int startPage;
}

class QuranTopicReference {
  const QuranTopicReference({
    required this.label,
    required this.surah,
    required this.ayah,
    required this.page,
  });

  final String label;
  final int surah;
  final int ayah;
  final int page;
}

class QuranTopicGroup {
  const QuranTopicGroup({
    required this.title,
    required this.description,
    required this.references,
  });

  final String title;
  final String description;
  final List<QuranTopicReference> references;
}

/// بيانات السور الـ114 والأجزاء الـ30 وفق مصحف المدينة النبوية (604 صفحات).
const List<SurahMeta> quranSurahs = [
  SurahMeta(number: 1, name: 'الفاتحة', ayahCount: 7, startPage: 1, isMakki: true),
  SurahMeta(number: 2, name: 'البقرة', ayahCount: 286, startPage: 2, isMakki: false),
  SurahMeta(number: 3, name: 'آل عمران', ayahCount: 200, startPage: 50, isMakki: false),
  SurahMeta(number: 4, name: 'النساء', ayahCount: 176, startPage: 77, isMakki: false),
  SurahMeta(number: 5, name: 'المائدة', ayahCount: 120, startPage: 106, isMakki: false),
  SurahMeta(number: 6, name: 'الأنعام', ayahCount: 165, startPage: 128, isMakki: true),
  SurahMeta(number: 7, name: 'الأعراف', ayahCount: 206, startPage: 151, isMakki: true),
  SurahMeta(number: 8, name: 'الأنفال', ayahCount: 75, startPage: 177, isMakki: false),
  SurahMeta(number: 9, name: 'التوبة', ayahCount: 129, startPage: 187, isMakki: false),
  SurahMeta(number: 10, name: 'يونس', ayahCount: 109, startPage: 208, isMakki: true),
  SurahMeta(number: 11, name: 'هود', ayahCount: 123, startPage: 221, isMakki: true),
  SurahMeta(number: 12, name: 'يوسف', ayahCount: 111, startPage: 235, isMakki: true),
  SurahMeta(number: 13, name: 'الرعد', ayahCount: 43, startPage: 249, isMakki: false),
  SurahMeta(number: 14, name: 'إبراهيم', ayahCount: 52, startPage: 255, isMakki: true),
  SurahMeta(number: 15, name: 'الحجر', ayahCount: 99, startPage: 262, isMakki: true),
  SurahMeta(number: 16, name: 'النحل', ayahCount: 128, startPage: 267, isMakki: true),
  SurahMeta(number: 17, name: 'الإسراء', ayahCount: 111, startPage: 282, isMakki: true),
  SurahMeta(number: 18, name: 'الكهف', ayahCount: 110, startPage: 293, isMakki: true),
  SurahMeta(number: 19, name: 'مريم', ayahCount: 98, startPage: 305, isMakki: true),
  SurahMeta(number: 20, name: 'طه', ayahCount: 135, startPage: 312, isMakki: true),
  SurahMeta(number: 21, name: 'الأنبياء', ayahCount: 112, startPage: 322, isMakki: true),
  SurahMeta(number: 22, name: 'الحج', ayahCount: 78, startPage: 332, isMakki: false),
  SurahMeta(number: 23, name: 'المؤمنون', ayahCount: 118, startPage: 342, isMakki: true),
  SurahMeta(number: 24, name: 'النور', ayahCount: 64, startPage: 350, isMakki: false),
  SurahMeta(number: 25, name: 'الفرقان', ayahCount: 77, startPage: 359, isMakki: true),
  SurahMeta(number: 26, name: 'الشعراء', ayahCount: 227, startPage: 367, isMakki: true),
  SurahMeta(number: 27, name: 'النمل', ayahCount: 93, startPage: 377, isMakki: true),
  SurahMeta(number: 28, name: 'القصص', ayahCount: 88, startPage: 385, isMakki: true),
  SurahMeta(number: 29, name: 'العنكبوت', ayahCount: 69, startPage: 396, isMakki: true),
  SurahMeta(number: 30, name: 'الروم', ayahCount: 60, startPage: 404, isMakki: true),
  SurahMeta(number: 31, name: 'لقمان', ayahCount: 34, startPage: 411, isMakki: true),
  SurahMeta(number: 32, name: 'السجدة', ayahCount: 30, startPage: 415, isMakki: true),
  SurahMeta(number: 33, name: 'الأحزاب', ayahCount: 73, startPage: 418, isMakki: false),
  SurahMeta(number: 34, name: 'سبأ', ayahCount: 54, startPage: 428, isMakki: true),
  SurahMeta(number: 35, name: 'فاطر', ayahCount: 45, startPage: 434, isMakki: true),
  SurahMeta(number: 36, name: 'يس', ayahCount: 83, startPage: 440, isMakki: true),
  SurahMeta(number: 37, name: 'الصافات', ayahCount: 182, startPage: 446, isMakki: true),
  SurahMeta(number: 38, name: 'ص', ayahCount: 88, startPage: 453, isMakki: true),
  SurahMeta(number: 39, name: 'الزمر', ayahCount: 75, startPage: 458, isMakki: true),
  SurahMeta(number: 40, name: 'غافر', ayahCount: 85, startPage: 467, isMakki: true),
  SurahMeta(number: 41, name: 'فصلت', ayahCount: 54, startPage: 477, isMakki: true),
  SurahMeta(number: 42, name: 'الشورى', ayahCount: 53, startPage: 483, isMakki: true),
  SurahMeta(number: 43, name: 'الزخرف', ayahCount: 89, startPage: 489, isMakki: true),
  SurahMeta(number: 44, name: 'الدخان', ayahCount: 59, startPage: 496, isMakki: true),
  SurahMeta(number: 45, name: 'الجاثية', ayahCount: 37, startPage: 499, isMakki: true),
  SurahMeta(number: 46, name: 'الأحقاف', ayahCount: 35, startPage: 502, isMakki: true),
  SurahMeta(number: 47, name: 'محمد', ayahCount: 38, startPage: 507, isMakki: false),
  SurahMeta(number: 48, name: 'الفتح', ayahCount: 29, startPage: 511, isMakki: false),
  SurahMeta(number: 49, name: 'الحجرات', ayahCount: 18, startPage: 515, isMakki: false),
  SurahMeta(number: 50, name: 'ق', ayahCount: 45, startPage: 518, isMakki: true),
  SurahMeta(number: 51, name: 'الذاريات', ayahCount: 60, startPage: 520, isMakki: true),
  SurahMeta(number: 52, name: 'الطور', ayahCount: 49, startPage: 523, isMakki: true),
  SurahMeta(number: 53, name: 'النجم', ayahCount: 62, startPage: 526, isMakki: true),
  SurahMeta(number: 54, name: 'القمر', ayahCount: 55, startPage: 528, isMakki: true),
  SurahMeta(number: 55, name: 'الرحمن', ayahCount: 78, startPage: 531, isMakki: false),
  SurahMeta(number: 56, name: 'الواقعة', ayahCount: 96, startPage: 534, isMakki: true),
  SurahMeta(number: 57, name: 'الحديد', ayahCount: 29, startPage: 537, isMakki: false),
  SurahMeta(number: 58, name: 'المجادلة', ayahCount: 22, startPage: 542, isMakki: false),
  SurahMeta(number: 59, name: 'الحشر', ayahCount: 24, startPage: 545, isMakki: false),
  SurahMeta(number: 60, name: 'الممتحنة', ayahCount: 13, startPage: 549, isMakki: false),
  SurahMeta(number: 61, name: 'الصف', ayahCount: 14, startPage: 551, isMakki: false),
  SurahMeta(number: 62, name: 'الجمعة', ayahCount: 11, startPage: 553, isMakki: false),
  SurahMeta(number: 63, name: 'المنافقون', ayahCount: 11, startPage: 554, isMakki: false),
  SurahMeta(number: 64, name: 'التغابن', ayahCount: 18, startPage: 556, isMakki: false),
  SurahMeta(number: 65, name: 'الطلاق', ayahCount: 12, startPage: 558, isMakki: false),
  SurahMeta(number: 66, name: 'التحريم', ayahCount: 12, startPage: 560, isMakki: false),
  SurahMeta(number: 67, name: 'الملك', ayahCount: 30, startPage: 562, isMakki: true),
  SurahMeta(number: 68, name: 'القلم', ayahCount: 52, startPage: 564, isMakki: true),
  SurahMeta(number: 69, name: 'الحاقة', ayahCount: 52, startPage: 566, isMakki: true),
  SurahMeta(number: 70, name: 'المعارج', ayahCount: 44, startPage: 568, isMakki: true),
  SurahMeta(number: 71, name: 'نوح', ayahCount: 28, startPage: 570, isMakki: true),
  SurahMeta(number: 72, name: 'الجن', ayahCount: 28, startPage: 572, isMakki: true),
  SurahMeta(number: 73, name: 'المزمل', ayahCount: 20, startPage: 574, isMakki: true),
  SurahMeta(number: 74, name: 'المدثر', ayahCount: 56, startPage: 575, isMakki: true),
  SurahMeta(number: 75, name: 'القيامة', ayahCount: 40, startPage: 577, isMakki: true),
  SurahMeta(number: 76, name: 'الإنسان', ayahCount: 31, startPage: 578, isMakki: false),
  SurahMeta(number: 77, name: 'المرسلات', ayahCount: 50, startPage: 580, isMakki: true),
  SurahMeta(number: 78, name: 'النبأ', ayahCount: 40, startPage: 582, isMakki: true),
  SurahMeta(number: 79, name: 'النازعات', ayahCount: 46, startPage: 583, isMakki: true),
  SurahMeta(number: 80, name: 'عبس', ayahCount: 42, startPage: 585, isMakki: true),
  SurahMeta(number: 81, name: 'التكوير', ayahCount: 29, startPage: 586, isMakki: true),
  SurahMeta(number: 82, name: 'الانفطار', ayahCount: 19, startPage: 587, isMakki: true),
  SurahMeta(number: 83, name: 'المطففين', ayahCount: 36, startPage: 587, isMakki: true),
  SurahMeta(number: 84, name: 'الانشقاق', ayahCount: 25, startPage: 589, isMakki: true),
  SurahMeta(number: 85, name: 'البروج', ayahCount: 22, startPage: 590, isMakki: true),
  SurahMeta(number: 86, name: 'الطارق', ayahCount: 17, startPage: 591, isMakki: true),
  SurahMeta(number: 87, name: 'الأعلى', ayahCount: 19, startPage: 591, isMakki: true),
  SurahMeta(number: 88, name: 'الغاشية', ayahCount: 26, startPage: 592, isMakki: true),
  SurahMeta(number: 89, name: 'الفجر', ayahCount: 30, startPage: 593, isMakki: true),
  SurahMeta(number: 90, name: 'البلد', ayahCount: 20, startPage: 594, isMakki: true),
  SurahMeta(number: 91, name: 'الشمس', ayahCount: 15, startPage: 595, isMakki: true),
  SurahMeta(number: 92, name: 'الليل', ayahCount: 21, startPage: 595, isMakki: true),
  SurahMeta(number: 93, name: 'الضحى', ayahCount: 11, startPage: 596, isMakki: true),
  SurahMeta(number: 94, name: 'الشرح', ayahCount: 8, startPage: 596, isMakki: true),
  SurahMeta(number: 95, name: 'التين', ayahCount: 8, startPage: 597, isMakki: true),
  SurahMeta(number: 96, name: 'العلق', ayahCount: 19, startPage: 597, isMakki: true),
  SurahMeta(number: 97, name: 'القدر', ayahCount: 5, startPage: 598, isMakki: true),
  SurahMeta(number: 98, name: 'البينة', ayahCount: 8, startPage: 598, isMakki: false),
  SurahMeta(number: 99, name: 'الزلزلة', ayahCount: 8, startPage: 599, isMakki: false),
  SurahMeta(number: 100, name: 'العاديات', ayahCount: 11, startPage: 599, isMakki: true),
  SurahMeta(number: 101, name: 'القارعة', ayahCount: 11, startPage: 600, isMakki: true),
  SurahMeta(number: 102, name: 'التكاثر', ayahCount: 8, startPage: 600, isMakki: true),
  SurahMeta(number: 103, name: 'العصر', ayahCount: 3, startPage: 601, isMakki: true),
  SurahMeta(number: 104, name: 'الهمزة', ayahCount: 9, startPage: 601, isMakki: true),
  SurahMeta(number: 105, name: 'الفيل', ayahCount: 5, startPage: 601, isMakki: true),
  SurahMeta(number: 106, name: 'قريش', ayahCount: 4, startPage: 602, isMakki: true),
  SurahMeta(number: 107, name: 'الماعون', ayahCount: 7, startPage: 602, isMakki: true),
  SurahMeta(number: 108, name: 'الكوثر', ayahCount: 3, startPage: 602, isMakki: true),
  SurahMeta(number: 109, name: 'الكافرون', ayahCount: 6, startPage: 603, isMakki: true),
  SurahMeta(number: 110, name: 'النصر', ayahCount: 3, startPage: 603, isMakki: false),
  SurahMeta(number: 111, name: 'المسد', ayahCount: 5, startPage: 603, isMakki: true),
  SurahMeta(number: 112, name: 'الإخلاص', ayahCount: 4, startPage: 604, isMakki: true),
  SurahMeta(number: 113, name: 'الفلق', ayahCount: 5, startPage: 604, isMakki: true),
  SurahMeta(number: 114, name: 'الناس', ayahCount: 6, startPage: 604, isMakki: true),
];

SurahMeta surahMetaByNumber(int number) =>
    quranSurahs[(number.clamp(1, 114)) - 1];

const List<JuzMeta> quranJuzs = [
  JuzMeta(number: 1, name: 'الجزء الأول', startSurah: 1, startAyah: 1, startPage: 1),
  JuzMeta(number: 2, name: 'الجزء الثاني', startSurah: 2, startAyah: 142, startPage: 22),
  JuzMeta(number: 3, name: 'الجزء الثالث', startSurah: 2, startAyah: 253, startPage: 42),
  JuzMeta(number: 4, name: 'الجزء الرابع', startSurah: 3, startAyah: 93, startPage: 62),
  JuzMeta(number: 5, name: 'الجزء الخامس', startSurah: 4, startAyah: 24, startPage: 82),
  JuzMeta(number: 6, name: 'الجزء السادس', startSurah: 4, startAyah: 148, startPage: 102),
  JuzMeta(number: 7, name: 'الجزء السابع', startSurah: 5, startAyah: 82, startPage: 121),
  JuzMeta(number: 8, name: 'الجزء الثامن', startSurah: 6, startAyah: 111, startPage: 142),
  JuzMeta(number: 9, name: 'الجزء التاسع', startSurah: 7, startAyah: 88, startPage: 162),
  JuzMeta(number: 10, name: 'الجزء العاشر', startSurah: 8, startAyah: 41, startPage: 182),
  JuzMeta(number: 11, name: 'الجزء الحادي عشر', startSurah: 9, startAyah: 93, startPage: 201),
  JuzMeta(number: 12, name: 'الجزء الثاني عشر', startSurah: 11, startAyah: 6, startPage: 222),
  JuzMeta(number: 13, name: 'الجزء الثالث عشر', startSurah: 12, startAyah: 53, startPage: 242),
  JuzMeta(number: 14, name: 'الجزء الرابع عشر', startSurah: 15, startAyah: 1, startPage: 262),
  JuzMeta(number: 15, name: 'الجزء الخامس عشر', startSurah: 17, startAyah: 1, startPage: 282),
  JuzMeta(number: 16, name: 'الجزء السادس عشر', startSurah: 18, startAyah: 75, startPage: 302),
  JuzMeta(number: 17, name: 'الجزء السابع عشر', startSurah: 21, startAyah: 1, startPage: 322),
  JuzMeta(number: 18, name: 'الجزء الثامن عشر', startSurah: 23, startAyah: 1, startPage: 342),
  JuzMeta(number: 19, name: 'الجزء التاسع عشر', startSurah: 25, startAyah: 21, startPage: 362),
  JuzMeta(number: 20, name: 'الجزء العشرون', startSurah: 27, startAyah: 56, startPage: 382),
  JuzMeta(number: 21, name: 'الجزء الحادي والعشرون', startSurah: 29, startAyah: 46, startPage: 402),
  JuzMeta(number: 22, name: 'الجزء الثاني والعشرون', startSurah: 33, startAyah: 31, startPage: 422),
  JuzMeta(number: 23, name: 'الجزء الثالث والعشرون', startSurah: 36, startAyah: 28, startPage: 442),
  JuzMeta(number: 24, name: 'الجزء الرابع والعشرون', startSurah: 39, startAyah: 32, startPage: 462),
  JuzMeta(number: 25, name: 'الجزء الخامس والعشرون', startSurah: 41, startAyah: 47, startPage: 482),
  JuzMeta(number: 26, name: 'الجزء السادس والعشرون', startSurah: 46, startAyah: 1, startPage: 502),
  JuzMeta(number: 27, name: 'الجزء السابع والعشرون', startSurah: 51, startAyah: 31, startPage: 522),
  JuzMeta(number: 28, name: 'الجزء الثامن والعشرون', startSurah: 58, startAyah: 1, startPage: 542),
  JuzMeta(number: 29, name: 'الجزء التاسع والعشرون', startSurah: 67, startAyah: 1, startPage: 562),
  JuzMeta(number: 30, name: 'الجزء الثلاثون', startSurah: 78, startAyah: 1, startPage: 582),
];

const List<QuranTopicGroup> quranTopics = [
  QuranTopicGroup(
    title: 'التوحيد والعقيدة',
    description: 'آيات في توحيد الله وأسمائه الحسنى وصفاته.',
    references: [
      QuranTopicReference(label: 'آية الكرسي — البقرة ٢٥٥', surah: 2, ayah: 255, page: 42),
      QuranTopicReference(label: 'خواتيم سورة الحشر ٢٢–٢٤', surah: 59, ayah: 22, page: 548),
      QuranTopicReference(label: 'سورة الإخلاص ١–٤', surah: 112, ayah: 1, page: 604),
      QuranTopicReference(label: 'شهد الله أنه لا إله إلا هو — آل عمران ١٨', surah: 3, ayah: 18, page: 52),
    ],
  ),
  QuranTopicGroup(
    title: 'العبادة والذكر والدعاء',
    description: 'مواضع في الصلاة والذكر والدعاء والاستغفار.',
    references: [
      QuranTopicReference(label: 'فاذكروني أذكركم — البقرة ١٥٢', surah: 2, ayah: 152, page: 23),
      QuranTopicReference(label: 'وإذا سألك عبادي عني — البقرة ١٨٦', surah: 2, ayah: 186, page: 29),
      QuranTopicReference(label: 'ربنا لا تزغ قلوبنا — آل عمران ٨', surah: 3, ayah: 8, page: 50),
      QuranTopicReference(label: 'أدعية عباد الرحمن — الفرقان ٧٤', surah: 25, ayah: 74, page: 366),
    ],
  ),
  QuranTopicGroup(
    title: 'الأخلاق والآداب',
    description: 'وصايا قرآنية في الصدق والبر والعدل والأدب.',
    references: [
      QuranTopicReference(label: 'الوصايا في سورة الإسراء ٢٣–٣٨', surah: 17, ayah: 23, page: 284),
      QuranTopicReference(label: 'آداب المجتمع — الحجرات ١١–١٣', surah: 49, ayah: 11, page: 516),
      QuranTopicReference(label: 'وصايا لقمان لابنه — لقمان ١٢–١٩', surah: 31, ayah: 12, page: 412),
      QuranTopicReference(label: 'ليس البر أن تولوا وجوهكم — البقرة ١٧٧', surah: 2, ayah: 177, page: 27),
    ],
  ),
  QuranTopicGroup(
    title: 'التفكر والعلم',
    description: 'آيات تدعو إلى التدبر والنظر في آيات الله في الآفاق والأنفس.',
    references: [
      QuranTopicReference(label: 'أول ما نزل — العلق ١–٥', surah: 96, ayah: 1, page: 597),
      QuranTopicReference(label: 'إن في خلق السماوات والأرض — آل عمران ١٩٠', surah: 3, ayah: 190, page: 75),
      QuranTopicReference(label: 'أفلا يتدبرون القرآن — النساء ٨٢', surah: 4, ayah: 82, page: 91),
      QuranTopicReference(label: 'سنريهم آياتنا في الآفاق — فصلت ٥٣', surah: 41, ayah: 53, page: 482),
    ],
  ),
  QuranTopicGroup(
    title: 'القصص والعبرة',
    description: 'نماذج من قصص الأنبياء والصالحين في القرآن الكريم.',
    references: [
      QuranTopicReference(label: 'قصة أصحاب الكهف — الكهف ٩–٢٦', surah: 18, ayah: 9, page: 294),
      QuranTopicReference(label: 'قصة يوسف عليه السلام — يوسف ١–١١١', surah: 12, ayah: 1, page: 235),
      QuranTopicReference(label: 'قصة موسى والخضر — الكهف ٦٠–٨٢', surah: 18, ayah: 60, page: 300),
      QuranTopicReference(label: 'قصة مريم وعيسى عليهما السلام — مريم ١٦–٣٦', surah: 19, ayah: 16, page: 306),
    ],
  ),
];

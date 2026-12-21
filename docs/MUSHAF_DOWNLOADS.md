# تنزيل مصحف المدينة — حفص عن عاصم

## المصدر

- المصدر التقني المثبّت: https://github.com/yaqiin/quran-svg/tree/e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab/hafs
- صفحات `001.svg` إلى `604.svg`، بإجمالي 604 صفحة.
- الحجم الأصلي غير المضغوط: 431,742,827 بايت (431.74 MB / 411.74 MiB).
- مرجع الإتاحة الرسمي: [مجمع الملك فهد — مصحف المدينة لأعمال الطباعة](https://qurancomplex.gov.sa/mushaf-printing). يصرّح المجمع بإتاحة النسخة الرقمية مجاناً للاستخدام في البرامج والتطبيقات والمواقع داخل المملكة وخارجها.
- ملفات SVG في المستودع التقني موصوفة من ناشرها بأنها مولدة من ملفات Illustrator الأصلية المتاحة لدى المجمع. ينبغي أن تكون أي حزم منشورة مطابقة لهذه النسخة، دون تغيير الرسم القرآني.

## تقسيم الأجزاء

الأحجام التالية مجموع أحجام الملفات الأصلية قبل الضغط؛ أحجام ZIP النهائية ستظهر بعد تشغيل سير عمل التجميع.

| الجزء | الصفحات | عدد الصفحات | الحجم الأصلي |
|---|---:|---:|---:|
| 1 | 001–100 | 100 | 67.81 MB |
| 2 | 101–200 | 100 | 69.78 MB |
| 3 | 201–300 | 100 | 71.25 MB |
| 4 | 301–400 | 100 | 72.49 MB |
| 5 | 401–500 | 100 | 72.40 MB |
| 6 | 501–604 | 104 | 78.01 MB |
| **الإجمالي** | **001–604** | **604** | **431.74 MB** |

## روابط المصدر المباشرة

- [مجلد صفحات حفص المثبت](https://github.com/yaqiin/quran-svg/tree/e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab/hafs)
- [أرشيف المصدر الكامل](https://github.com/yaqiin/quran-svg/archive/e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab.zip)
- مثال الصفحة 001: https://raw.githubusercontent.com/yaqiin/quran-svg/e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab/hafs/001.svg

## روابط حزم التنزيل المنشورة

الإصدار المنشور: https://github.com/b7rany/Qurani/releases/tag/mushaf-hafs-v1

روابط ملفات ZIP المباشرة (كل رابط ينزّل جزءاً مستقلاً):

1. [الجزء الأول — الصفحات 001–100](https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1/qurani-mushaf-hafs-part-1.zip)
2. [الجزء الثاني — الصفحات 101–200](https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1/qurani-mushaf-hafs-part-2.zip)
3. [الجزء الثالث — الصفحات 201–300](https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1/qurani-mushaf-hafs-part-3.zip)
4. [الجزء الرابع — الصفحات 301–400](https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1/qurani-mushaf-hafs-part-4.zip)
5. [الجزء الخامس — الصفحات 401–500](https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1/qurani-mushaf-hafs-part-5.zip)
6. [الجزء السادس — الصفحات 501–604](https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1/qurani-mushaf-hafs-part-6.zip)

ملف بصمات التحقق: https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1/SHA256SUMS.txt

## سلوك التطبيق

ينزّل التطبيق الآن ملف ZIP الخاص بكل جزء من إصدار GitHub Releases، ثم يفك صفحات SVG مباشرة إلى مساحة التطبيق دون تحميل الصفحات الـ100 غير المضغوطة في الذاكرة دفعة واحدة. يتحقق من عدد الملفات وأسمائها وسلامة ZIP ومحتوى SVG قبل اعتماد الصفحة. يحتفظ بالصفحات الصحيحة ويعيد محاولة الجزء عند فشل الاتصال. بعد اكتمال التنزيل تبقى الصفحات محفوظة محلياً للقراءة دون إنترنت.

## التحقق

سير العمل يتحقق من عدد الملفات المتوقع لكل جزء، ومن أسماء الصفحات المتسلسلة، ثم يحسب SHA-256 لكل ملف ZIP ويحتفظ بملف checksums ضمن الإصدار. هذا فحص اكتمال وسلامة الملفات، وليس مراجعة علمية بديلة عن اعتماد المصدر الرسمي.

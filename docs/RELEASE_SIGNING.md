# توقيع إصدار Android (release)

بدون هذه الخطوات يُبنى `Qurani.apk` ويعمل، لكنه يُوقَّع بمفتاح debug ولا يصلح للنشر على المتاجر.

## 1) إنشاء مفتاح التوقيع (مرة واحدة)

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

احتفظ بملف `upload-keystore.jks` وكلمات المرور في مكان آمن خارج المستودع.
فقدانه يعني عدم القدرة على تحديث التطبيق المنشور بنفس التوقيع.

## 2) تحويل الملف إلى base64

```bash
base64 -w0 upload-keystore.jks
```

## 3) إضافة الأسرار في GitHub

من المستودع: Settings ← Secrets and variables ← Actions ← New repository secret

| الاسم | القيمة |
| --- | --- |
| `KEYSTORE_BASE64` | ناتج الأمر السابق |
| `KEYSTORE_PASSWORD` | كلمة مرور ملف المفتاح |
| `KEY_ALIAS` | `upload` (أو الاسم الذي اخترته) |
| `KEY_PASSWORD` | كلمة مرور المفتاح |

بعد إضافتها شغّل الـ workflow؛ ستظهر في سجل خطوة
`Configure release signing (optional)` رسالة "تم ضبط توقيع release".
إن لم تكتمل الأسرار أو تغيّر قالب Gradle يظهر تنبيه ويستمر البناء بتوقيع debug.

## ملاحظات

- لا تضع الملف `.jks` ولا `key.properties` في المستودع (مستثنيان في `.gitignore`).
- لا تعرض الأسرار في السجلات؛ GitHub يخفيها تلقائياً.

# عداد السعرات — Calorie Camera

تطبيق أندرويد بسيط لحساب سعرات الأكل بالكاميرا: تصوّر الطبق، تختار الأكلة من قائمة، والتطبيق يسجّل السعرات ويجمع لك سعرات اليوم.

- شغال **أوفلاين تمامًا**: مش بيطلب إنترنت ولا أي صلاحية على تليفونك.
- بياناتك محفوظة على تليفونك بس، ومفيش أي تتبّع.
- عربي بالكامل (RTL)، وبيتبع الوضع الليلي في التليفون.
- حوالي 130 أكلة مصرية وعالمية مع السعرات لكل 100 جرام وحصص جاهزة (طبق صغير/وسط/كبير، رغيف، كوباية...).

## صور من التطبيق

| اليوم | اختيار الأكلة | السجل |
|---|---|---|
| ![اليوم](https://github.com/Amrhossam0000/calorie-camera/releases/download/v1.0.0/screenshot-today.png) | ![اختيار الأكلة](https://github.com/Amrhossam0000/calorie-camera/releases/download/v1.0.0/screenshot-photo.png) | ![السجل](https://github.com/Amrhossam0000/calorie-camera/releases/download/v1.0.0/screenshot-history.png) |

## التنزيل

نزّل **[calorie-camera.apk](https://github.com/Amrhossam0000/calorie-camera/releases/download/v1.0.0/calorie-camera.apk)** (29 كيلوبايت) على تليفون أندرويد 6.0 أو أحدث. كل الإصدارات على صفحة [Releases](../../releases).

خطوات التثبيت:

1. افتح الملف اللي نزّلته.
2. لو ظهرت رسالة "التثبيت من مصدر غير معروف"، اسمح بيها.
3. اضغط **تثبيت**، ولو ظهر تحذير Play Protect اختار **Install anyway**.

## طريقة الاستخدام

1. **صوّر أكلتك**: بيفتح الكاميرا، تصوّر الطبق، وبعدين تختار الأكلة من القائمة (فيه بحث بالعربي والإنجليزي، والأكل اللي بتسجله كتير بيظهر فوق).
2. اختار الحصة: طبق صغير/وسط/كبير، أو اكتب الوزن بالجرام، والسعرات بتتحسب على طول.
3. اضغط **سجّل الأكلة**، وهتلاقي مجموع اليوم شغّال قدامك مع الهدف اليومي (تقدر تغيّره من الإعدادات).
4. **السجل** فيه أيامك السابقة ومجموع كل يوم. دوس على اليوم تشوف أكله، ودوس على أي أكلة تشوف صورتها أو تمسحها.
5. **الإعدادات** فيها الهدف اليومي، وزرار "مشاركة البيانات" لو عايز تحتفظ بنسخة من سجلك.

### عن دقة الأرقام

السعرات أرقام تقريبية متوسطة من مراجع تغذية عامة (لكل 100 جرام من الأكل المطبوخ زي ما بيتقدم)، ومش بديل عن استشارة تغذية. كمية الأكل اللي انت بتحددها هي اللي بتحدد الرقم، فالتقدير بيبقى أدق كل ما توزن الأكل.

### ليه التطبيق مش بيتعرّف على الأكل لوحده؟

التعرّف التلقائي على الأكل من الصورة محتاج إما موديل ذكاء اصطناعي كبير جوّه التطبيق، أو خدمة إنترنت مدفوعة بمفتاح API. الاختيار هنا إن التطبيق يفضل خفيف (30 كيلوبايت!) وشغال أوفلاين ومن غير أي تكلفة على اللي بيستخدمه، فالكاميرا بتستخدم كسجل مصوّر للأكلة وانت بتختار الصنف. لو عايز نسخة بتتعرّف تلقائيًا، ده يحتاج خدمة مدفوعة ومفتاح خاص.

### بياناتك

- مفيش صلاحية إنترنت في التطبيق خالص، فمفيش أي حاجة بتطلع من تليفونك.
- الصور والسجل بيتخزنوا في مساحة التطبيق على التليفون.
- **مهم:** لو مسحت التطبيق أو مسحت بياناته، السجل بيضيع. التحديثات بتتثبت فوق القديم وبياناتك بتفضل. خد نسخة من "مشاركة البيانات" لو السجل يهمك.

## البناء من المصدر

محتاج:

- JDK 17 أو أحدث
- Android SDK: build-tools (فيه `aapt2`, `d8`, `zipalign`, `apksigner`) و platform 34

```bash
ANDROID_HOME=$HOME/Android/Sdk bash build.sh
```

لو عندك keystore خاص بيك:

```bash
ANDROID_HOME=$HOME/Android/Sdk KEYSTORE=my.keystore KS_ALIAS=mykey KS_PASS=secret bash build.sh
```

من غير keystore السكربت بيطلع APK غير موقّع.

### ملفات المشروع

المشروع صغير عن قصد، فكله في جذر الريبو:

| الملف | إيه ده |
|---|---|
| `index.html` | التطبيق كله: الواجهة والمنطق وقاعدة بيانات الأكل (HTML/CSS/JS في ملف واحد) |
| `MainActivity.java` | شاشة أندرويد: WebView + فتح الكاميرا/المعرض + زر المشاركة |
| `PhotoProvider.java` | ContentProvider صغير بيسمح للكاميرا تكتب الصورة في مساحة التطبيق |
| `AndroidManifest.xml` | إعدادات التطبيق (من غير أي صلاحيات) |
| `ic_launcher.xml` | أيقونة التطبيق (vector) |
| `styles.xml` | ثيم الشاشة (فاتح/غامق) |
| `build.sh` | بناء APK من غير Gradle |

التطبيق كله صفحة واحدة جوّه WebView، وبيحفظ بياناته بـ `localStorage`. مفيش مكتبات خارجية ولا Gradle.

## English

A tiny offline Android calorie counter: take a photo of your plate, pick the dish from a built-in list of ~130 Egyptian and international foods, choose a portion, and the app logs the calories with the photo and tracks your daily total. No internet permission, no analytics, no accounts — everything stays on the device. It does not identify food automatically (that needs an on-device ML model or a paid vision API); the camera is the photo log and you pick the dish.

Build with `bash build.sh` (JDK 17 + Android SDK build-tools + platform 34). The whole app is a single `index.html` inside a WebView.

## License

MIT — see [LICENSE](LICENSE).

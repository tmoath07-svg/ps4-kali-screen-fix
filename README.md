# PS4 Kali Screen Fix

إصلاح شاشة كالي لينكس على PS4: تشغيل HDMI على 1920×1080، منع انطفاء الشاشة التلقائي، وإبقاؤها صاحية بمؤقّت كل 4 دقائق.

## التشغيل بسطر واحد في الطرفية

```bash
curl -fsSL https://raw.githubusercontent.com/tmoath07-svg/ps4-kali-screen-fix/main/install.sh | bash
```

بيطلب كلمة سر sudo مرة وحدة أثناء التثبيت.

## وش يسوي

- يعيد مزامنة HDMI مرة وحدة لتشغيل الشاشة السوداء.
- يضبط الدقة 1920×1080 على 60Hz مع Underscan لحواف التلفزيون المقصوصة.
- يصفّر مهلات إطفاء الشاشة DPMS ويعطّل حافظ الشاشة في XFCE.
- يثبّت مؤقّتًا كل 4 دقائق يعيد إيقاظ الشاشة لو فعّل أي برنامج الإطفاء من جديد.
- يشتغل تلقائيًا مع LightDM ومع دخول XFCE، بدون تغيير إعدادات تسجيل الدخول.

إذا حواف شاشتك تمام بدون Underscan، شغّله كذا:

```bash
curl -fsSL https://raw.githubusercontent.com/tmoath07-svg/ps4-kali-screen-fix/main/install.sh | UNDERSCAN=0 bash
```

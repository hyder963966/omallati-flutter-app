# تعليمات بناء واستخدام تطبيق عملتي

## المتطلبات الأساسية

1. **Flutter SDK** - الإصدار 3.24.0 أو أحدث
   - تحميل من: https://flutter.dev/docs/get-started/install

2. **Android SDK** - الإصدار 31 أو أحدث
   - يتم تثبيته تلقائياً مع Android Studio

3. **Java Development Kit (JDK)** - الإصدار 11 أو أحدث

## خطوات التثبيت

### 1. تثبيت Flutter

```bash
# تحميل Flutter
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.0-stable.tar.xz

# فك الضغط
tar xf flutter_linux_3.24.0-stable.tar.xz

# إضافة Flutter إلى المسار
export PATH="$PATH:$PWD/flutter/bin"

# التحقق من التثبيت
flutter --version
```

### 2. تثبيت المتطلبات

```bash
# الذهاب إلى مجلد المشروع
cd omallati_flutter

# تحميل المتطلبات
flutter pub get
```

### 3. البناء والتشغيل

#### لـ Android

```bash
# تشغيل على جهاز متصل أو محاكي
flutter run

# بناء APK للإصدار
flutter build apk --release

# بناء App Bundle
flutter build appbundle --release
```

#### لـ iOS

```bash
# تشغيل على جهاز أو محاكي
flutter run

# بناء للإصدار
flutter build ios --release
```

#### لـ Web

```bash
# تشغيل على المتصفح
flutter run -d chrome

# بناء للإصدار
flutter build web --release
```

## حل المشاكل الشائعة

### مشكلة: "Flutter SDK not found"

**الحل:**
```bash
# تأكد من تعيين متغير البيئة
export FLUTTER_SDK=/path/to/flutter
export PATH="$PATH:$FLUTTER_SDK/bin"
```

### مشكلة: "Android SDK not found"

**الحل:**
```bash
# تثبيت Android SDK
flutter doctor --android-licenses

# أو تعيين المسار يدوياً
export ANDROID_SDK_ROOT=/path/to/android/sdk
```

### مشكلة: "Gradle build failed"

**الحل:**
```bash
# تنظيف البناء
flutter clean

# إعادة الحصول على المتطلبات
flutter pub get

# محاولة البناء مرة أخرى
flutter build apk --release
```

## التوافقية

- **Android**: 5.1 (API 22) وما فوقه
- **iOS**: 12.0 وما فوقه
- **Web**: جميع المتصفحات الحديثة

## الملفات المهمة

- `pubspec.yaml` - تعريف المشروع والمتطلبات
- `lib/main.dart` - نقطة البداية
- `android/app/build.gradle` - إعدادات بناء Android
- `ios/Podfile` - إعدادات بناء iOS

## الدعم

للمزيد من المعلومات، زر:
- https://flutter.dev/docs
- https://dart.dev/guides


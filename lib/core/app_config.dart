/// Every app-wide value in one place: the identity, the developer, and the
/// links that must be the same on the store page and inside the app.
class AppConfig {
  AppConfig._();

  static const String packageName = 'com.roidnet.emergencybinder';
  static const String packageSuffix = 'emergencybinder';
  static const String appNameEn = 'Emergency File';
  static const String appNameAr = 'ملف الطوارئ';
  static const String developerName = 'RoidNet';

  static String get website => 'https://roidnet.com/?utm_source=$packageSuffix';
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';

  /// Support is a published address, not an invented one: it is the address on
  /// roidnet.com (read 2026-12-30).
  static const String supportEmail = 'Info@roidnet.com';

  /// In-app contact: a WhatsApp button only, and the number is never printed
  /// as text in the UI.
  static const String whatsappNumber = '963933025098';

  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق $appName وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from $appName app and I want to inquire about custom app development services.';
    return 'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(message)}';
  }

  static String get supportMailUrl {
    final subject = Uri.encodeComponent('$appNameEn · support');
    return 'mailto:$supportEmail?subject=$subject';
  }
}

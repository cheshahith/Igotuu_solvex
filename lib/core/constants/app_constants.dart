/// Application constants
class AppConstants {
  AppConstants._();

  static const String appName = 'igotuu';
  static const String prefSavedAddress = 'saved_user_address';
  static const String defaultAddress = '142, DB Road, RS Puram, Coimbatore - 641002';

  // Supported speech recognition languages
  static const List<Map<String, String>> supportedLanguages = [
    {'name': 'English (India)', 'code': 'en_IN'},
    {'name': 'Tamil', 'code': 'ta_IN'},
    {'name': 'Hindi', 'code': 'hi_IN'},
  ];
}

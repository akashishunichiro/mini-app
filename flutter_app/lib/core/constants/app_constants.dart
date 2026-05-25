class AppConstants {
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1'; // Android emulator
  // static const String baseUrl = 'http://localhost:8000/api/v1'; // iOS simulator
  // static const String baseUrl = 'https://yourdomain.com/api/v1'; // Production

  static const List<String> qualities = ['144p', '360p', '720p', '1080p', 'mp3'];

  static const String historyKey = 'download_history';
  static const String themeKey = 'theme_mode';
  static const String langKey = 'language';

  static const List<Map<String, String>> languages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'uz', 'name': "O'zbek"},
    {'code': 'ru', 'name': 'Русский'},
  ];
}

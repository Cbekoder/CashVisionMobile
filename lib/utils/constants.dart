class AppConstants {
  // App Info
  static const String appName = 'MoneyVision';
  static const String appVersion = '1.0.0';

  // Languages
  static const String languageEnglish = 'en';
  static const String languageUzbek = 'uz';

  // SharedPreferences Keys
  static const String settingsKey = 'app_settings';

  // ML Model
  static const String modelPath = 'assets/models/banknote_model.tflite';
  static const String labelsPath = 'assets/models/labels.txt';
  static const double confidenceThreshold = 0.7;

  // Camera
  static const int cameraFrameSkip = 15; // Process every 15th frame

  // Vibration patterns (in milliseconds)
  static const List<int> successVibration = [0, 100, 50, 100];
  static const List<int> errorVibration = [0, 50, 50, 50, 50, 50];

  // Currency
  static const String defaultCurrency = 'UZS'; // Uzbek Som

  // Denominations for Uzbek Som (you can customize this)
  static const List<String> uzsdenominations = [
    '2000',
    '5000',
    '10000',
    '20000',
    '50000',
    '100000',
  ];
}

class AppStrings {
  // English
  static const Map<String, String> en = {
    'appName': 'CashVision',
    'scanButton': 'Scan Banknote',
    'settings': 'Settings',
    'vibration': 'Vibration',
    'language': 'Language',
    'audioEnabled': 'Audio Feedback',
    'detecting': 'Detecting...',
    'tapToScan': 'Tap to start scanning',
    'cameraPermission': 'Camera permission required',
    'noCamera': 'No camera available',
    'detected': 'Detected:',
    'sum': 'so\'m',
    'scanningActive': 'Scanning active',
    'scanningInactive': 'Ready to scan',
    'captureImage': 'Capture Image',
    'capturing': 'Capturing...',
    'processing': 'Processing...',
    'cameraReady': 'Camera ready',
    'errorOccurred': 'Error occurred, please try again',
  };

  // Uzbek
  static const Map<String, String> uz = {
    'appName': 'CashVision',
    'scanButton': 'Pulni Skanerlash',
    'settings': 'Sozlamalar',
    'vibration': 'Tebranish',
    'language': 'Til',
    'audioEnabled': 'Ovozli Javob',
    'detecting': 'Aniqlanmoqda...',
    'tapToScan': 'Skanerlash uchun bosing',
    'cameraPermission': 'Kamera ruxsati kerak',
    'noCamera': 'Kamera mavjud emas',
    'detected': 'Aniqlandi:',
    'sum': 'so\'m',
    'scanningActive': 'Skanerlash faol',
    'scanningInactive': 'Skanerlash uchun tayyor',
    'captureImage': 'Suratga olish',
    'capturing': 'Suratga olinmoqda...',
    'processing': 'Qayta ishlanmoqda...',
    'cameraReady': 'Kamera tayyor',
    'errorOccurred': 'Xatolik yuz berdi, qayta urinib ko\'ring',
  };

  static Map<String, String> getStrings(String language) {
    return language == AppConstants.languageUzbek ? uz : en;
  }
}

abstract final class AppCurrencies {
  static const String defaultCurrency = 'INR';

  static const Map<String, String> supported = {
    'INR': 'Indian Rupee',
    'USD': 'US Dollar',
    'AED': 'UAE Dirham',
    'EUR': 'Euro',
    'GBP': 'British Pound',
  };

  static bool isSupported(String code) {
    return supported.containsKey(code);
  }

  static String label(String code) {
    return supported[code] ?? code;
  }
}

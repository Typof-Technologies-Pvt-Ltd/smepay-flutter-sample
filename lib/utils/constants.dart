class AppConstants {
  // SMEPay API Configuration
  static const String baseUrlDev = 'https://apps.typof.in/api';
  static const String baseUrlProd = 'https://apps.typof.com/api';
  
  // SMEPay Authentication Credentials
  static const String clientId = 'YOUR CLIENT ID';
  static const String clientSecret = 'YOU CLIENT SECRET';
  
  // Payment Configuration
  static const String currency = 'INR';
  static const int qrExpiryMinutes = 15;
  static const double minAmount = 1.0;
  static const double maxAmount = 100000.0;
  
  // UPI Configuration
  static const String upiScheme = 'upi://pay';
  
  // App Information
  static const String appName = 'SMEPay Payment';
  static const String appVersion = '1.0.0';
}

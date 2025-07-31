class UpiApp {
  final String name;
  final String packageName;
  final String iosScheme;
  final String iconPath;
  final String displayName;

  UpiApp({
    required this.name,
    required this.packageName,
    required this.iosScheme,
    required this.iconPath,
    required this.displayName,
  });

  static List<UpiApp> getAllApps() {
    return [
      UpiApp(
        name: 'phonepe',
        packageName: 'com.phonepe.app',
        iosScheme: 'phonepe://',
        iconPath: 'assets/images/phonepe.png',
        displayName: 'PhonePe',
      ),
      UpiApp(
        name: 'gpay',
        packageName: 'com.google.android.apps.nbu.paisa.user',
        iosScheme: 'tez://',
        iconPath: 'assets/images/gpay.png',
        displayName: 'Google Pay',
      ),
      UpiApp(
        name: 'paytm',
        packageName: 'net.one97.paytm',
        iosScheme: 'paytmmp://',
        iconPath: 'assets/images/paytm.png',
        displayName: 'Paytm',
      ),
      UpiApp(
        name: 'bhim',
        packageName: 'in.org.npci.upiapp',
        iosScheme: 'bhim://',
        iconPath: 'assets/images/bhim.png',
        displayName: 'BHIM',
      ),
      UpiApp(
        name: 'amazonpay',
        packageName: 'in.amazon.mShop.android.shopping',
        iosScheme: 'amazonpay://',
        iconPath: 'assets/images/amazonpay.png',
        displayName: 'Amazon Pay',
      ),
      UpiApp(
        name: 'mobikwik',
        packageName: 'com.mobikwik_new',
        iosScheme: 'mobikwik://',
        iconPath: 'assets/images/mobikwik.png',
        displayName: 'MobiKwik',
      ),
      UpiApp(
        name: 'freecharge',
        packageName: 'com.freecharge.android',
        iosScheme: 'freecharge://',
        iconPath: 'assets/images/freecharge.png',
        displayName: 'FreeCharge',
      ),
      UpiApp(
        name: 'whatsapp',
        packageName: 'com.whatsapp',
        iosScheme: 'whatsapp://',
        iconPath: 'assets/images/whatsapp.png',
        displayName: 'WhatsApp Pay',
      ),
    ];
  }
}

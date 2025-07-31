import 'dart:io';
import 'package:external_app_launcher/external_app_launcher.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/upi_app.dart';

class UpiService {
  static Future<bool> launchUpiApp(UpiApp app, String upiUrl) async {
    try {
      // Check if app is installed
      bool isInstalled = await _isAppInstalled(app);
      
      if (!isInstalled) {
        // Open app store if not installed
        await _openAppStore(app);
        return false;
      }

      // Launch the app with UPI URL
      return await _launchApp(app, upiUrl);
    } catch (e) {
      print('Error launching UPI app: $e');
      return false;
    }
  }

  static Future<bool> _isAppInstalled(UpiApp app) async {
    try {
      if (Platform.isAndroid) {
        return await LaunchApp.isAppInstalled(
          androidPackageName: app.packageName,
        );
      } else if (Platform.isIOS) {
        return await canLaunchUrl(Uri.parse(app.iosScheme));
      }
    } catch (e) {
      print('Error checking app installation: $e');
    }
    return false;
  }

  static Future<bool> _launchApp(UpiApp app, String upiUrl) async {
    try {
      if (Platform.isAndroid) {
        // Modify UPI URL for specific apps
        String modifiedUrl = _modifyUpiUrlForApp(app, upiUrl);
        
        return await LaunchApp.openApp(
          androidPackageName: app.packageName,
          openStore: false,
        );
      } else if (Platform.isIOS) {
        String iosUrl = upiUrl.replaceFirst('upi://', app.iosScheme);
        return await launchUrl(Uri.parse(iosUrl));
      }
    } catch (e) {
      print('Error launching app: $e');
    }
    return false;
  }

  static String _modifyUpiUrlForApp(UpiApp app, String upiUrl) {
    switch (app.name) {
      case 'phonepe':
        return upiUrl.replaceFirst('upi://', 'phonepe://');
      case 'gpay':
        return upiUrl.replaceFirst('upi://', 'tez://');
      case 'paytm':
        return upiUrl.replaceFirst('upi://', 'paytmmp://');
      case 'bhim':
        return upiUrl.replaceFirst('upi://', 'bhim://');
      default:
        return upiUrl;
    }
  }

  static Future<void> _openAppStore(UpiApp app) async {
    try {
      if (Platform.isAndroid) {
        await LaunchApp.openApp(
          androidPackageName: app.packageName,
          openStore: true,
        );
      } else if (Platform.isIOS) {
        // Open iOS App Store (you'll need to add specific App Store URLs)
        String appStoreUrl = _getAppStoreUrl(app);
        await launchUrl(Uri.parse(appStoreUrl));
      }
    } catch (e) {
      print('Error opening app store: $e');
    }
  }

  static String _getAppStoreUrl(UpiApp app) {
    switch (app.name) {
      case 'phonepe':
        return 'https://apps.apple.com/app/phonepe/id1170055821';
      case 'gpay':
        return 'https://apps.apple.com/app/google-pay/id1193357041';
      case 'paytm':
        return 'https://apps.apple.com/app/paytm/id473941634';
      default:
        return 'https://apps.apple.com/';
    }
  }

  static Future<List<UpiApp>> getInstalledUpiApps() async {
    List<UpiApp> allApps = UpiApp.getAllApps();
    List<UpiApp> installedApps = [];

    for (UpiApp app in allApps) {
      bool isInstalled = await _isAppInstalled(app);
      if (isInstalled) {
        installedApps.add(app);
      }
    }

    return installedApps;
  }
}

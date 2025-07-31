import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class AuthService {
  static const String _tokenKey = 'smepay_access_token';
  static const String _tokenExpiryKey = 'smepay_token_expiry';
  
  static String? _cachedToken;
  static DateTime? _tokenExpiry;

  static Future<String?> getAccessToken() async {
    if (_cachedToken != null && _tokenExpiry != null && DateTime.now().isBefore(_tokenExpiry!)) {
      return _cachedToken;
    }

    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString(_tokenKey);
    final storedExpiry = prefs.getInt(_tokenExpiryKey);
    
    if (storedToken != null && storedExpiry != null) {
      final expiryDate = DateTime.fromMillisecondsSinceEpoch(storedExpiry);
      if (DateTime.now().isBefore(expiryDate)) {
        _cachedToken = storedToken;
        _tokenExpiry = expiryDate;
        return storedToken;
      }
    }

    return await _generateNewToken();
  }

  static Future<String?> _generateNewToken() async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrlProd}/external/auth'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'client_id': AppConstants.clientId,
          'client_secret': AppConstants.clientSecret,
        }),
      );

      print('Auth API Response: ${response.statusCode}');
      print('Auth Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final accessToken = responseData['access_token'];
        final expiresIn = responseData['expires_in'] ?? 3600; // Default 1 hour
        
        if (accessToken != null) {
          final expiryDate = DateTime.now().add(Duration(seconds: expiresIn));
          
          _cachedToken = accessToken;
          _tokenExpiry = expiryDate;
          
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_tokenKey, accessToken);
          await prefs.setInt(_tokenExpiryKey, expiryDate.millisecondsSinceEpoch);
          
          return accessToken;
        }
      } else {
        print('Auth Error: ${response.body}');
      }
    } catch (e) {
      print('Auth Service Error: $e');
    }
    return null;
  }

  static Future<void> clearToken() async {
    _cachedToken = null;
    _tokenExpiry = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_tokenExpiryKey);
  }

  static Future<bool> isTokenValid() async {
    final token = await getAccessToken();
    return token != null;
  }
}
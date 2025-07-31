import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/payment_request.dart';
import '../models/payment_response.dart';
import '../utils/constants.dart';
import 'auth_service.dart';

class SMEPayService {
  static const String _baseUrl = AppConstants.baseUrlProd; // Change to baseUrlDev for testing
  
  Future<PaymentResponse> createOrder(PaymentRequest request) async {
    try {
      final accessToken = await AuthService.getAccessToken();
      if (accessToken == null) {
        return PaymentResponse.error('Failed to authenticate');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/external/create-order'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
        body: json.encode(request.toJson()),
      );

      print('Create Order API Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return PaymentResponse.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        return PaymentResponse.error(
          errorData['message'] ?? 'Failed to create payment order'
        );
      }
    } catch (e) {
      print('Create Order Error: $e');
      return PaymentResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<QRResponse> generateQR(String slug, String clientId) async {
    try {
      final accessToken = await AuthService.getAccessToken();
      if (accessToken == null) {
        return QRResponse.error('Failed to authenticate');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/external/generate-qr'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
        body: json.encode({
          'slug': slug,
          'client_id': clientId,
        }),
      );

      print('Generate QR API Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return QRResponse.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        return QRResponse.error(
          errorData['message'] ?? 'Failed to generate QR code'
        );
      }
    } catch (e) {
      print('Generate QR Error: $e');
      return QRResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<PaymentStatus> checkQRStatus(String clientId, String slug, String refId) async {
    try {
      final accessToken = await AuthService.getAccessToken();
      if (accessToken == null) {
        return PaymentStatus.error('Failed to authenticate');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/external/check-qr-status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
        body: json.encode({
          'client_id': clientId,
          'slug': slug,
          'ref_id': refId,
        }),
      );

      print('Check QR Status API Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return PaymentStatus.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        return PaymentStatus.error(
          errorData['message'] ?? 'Failed to check payment status'
        );
      }
    } catch (e) {
      print('Check Status Error: $e');
      return PaymentStatus.error('Network error: ${e.toString()}');
    }
  }

}

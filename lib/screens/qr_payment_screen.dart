import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/smepay_service.dart';
import '../models/payment_response.dart';
import '../utils/constants.dart';
import 'thank_you_screen.dart';

class QRPaymentScreen extends StatefulWidget {
  final String orderSlug;
  final String amount;
  final String orderId;

  const QRPaymentScreen({
    super.key,
    required this.orderSlug,
    required this.amount,
    required this.orderId,
  });

  @override
  State<QRPaymentScreen> createState() => _QRPaymentScreenState();
}

class _QRPaymentScreenState extends State<QRPaymentScreen> {
  final SMEPayService _smePayService = SMEPayService();
  
  QRResponse? _qrResponse;
  String? _refId; // This will come from generateQR response
  Timer? _statusCheckTimer;
  Timer? _countdownTimer;
  
  bool _isLoading = true;
  bool _isPaymentCompleted = false;
  String? _errorMessage;
  
  int _remainingSeconds = 120; // 2 minutes
  
  @override
  void initState() {
    super.initState();
    _generateQRCode();
    _startCountdownTimer();
  }
  
  @override
  void dispose() {
    _statusCheckTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }
  
  Future<void> _generateQRCode() async {
    try {
      final response = await _smePayService.generateQR(
        widget.orderSlug,
        AppConstants.clientId,
      );
      
      if (response.status && response.qrcode != null) {
        setState(() {
          _qrResponse = response;
          _refId = response.refId; // Get refId from generateQR response
          _isLoading = false;
        });
        _startStatusPolling();
      } else {
        setState(() {
          _errorMessage = response.error ?? 'Failed to generate QR code';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error generating QR code: $e';
        _isLoading = false;
      });
    }
  }
  
  void _startStatusPolling() {
    // Only start polling if we have refId from generateQR response
    if (_refId == null) {
      print('Cannot start polling: refId is null');
      return;
    }
    
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (_isPaymentCompleted || _remainingSeconds <= 0) {
        timer.cancel();
        return;
      }
      
      await _checkPaymentStatus();
    });
  }
  
  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0 || _isPaymentCompleted) {
        timer.cancel();
        if (!_isPaymentCompleted && _remainingSeconds <= 0) {
          _handleTimeout();
        }
        return;
      }
      
      setState(() {
        _remainingSeconds--;
      });
    });
  }
  
  Future<void> _checkPaymentStatus() async {
    // Ensure we have refId before checking status
    if (_refId == null) {
      print('Cannot check payment status: refId is null');
      return;
    }
    
    try {
      final status = await _smePayService.checkQRStatus(
        AppConstants.clientId,
        widget.orderSlug,
        _refId!, // Use refId from generateQR response
      );
      
      if (status.status && status.paymentStatus == 'paid') {
        setState(() {
          _isPaymentCompleted = true;
        });
        _statusCheckTimer?.cancel();
        _countdownTimer?.cancel();
        
        _navigateToThankYou();
      }
    } catch (e) {
      print('Status check error: $e');
    }
  }
  
  void _handleTimeout() {
    setState(() {
      _errorMessage = 'Payment timeout. Please try again.';
    });
    _statusCheckTimer?.cancel();
  }
  
  void _navigateToThankYou() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ThankYouScreen(
          orderId: widget.orderId,
          amount: widget.amount,
          refId: _refId ?? 'N/A', // Use refId from generateQR response
        ),
      ),
    );
  }
  
  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
  
  Widget _buildQRCode() {
    if (_qrResponse?.qrcode == null) return const SizedBox();
    
    try {
      final qrBytes = base64Decode(_qrResponse!.qrcode!);
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Image.memory(
          qrBytes,
          width: 250,
          height: 250,
          fit: BoxFit.contain,
        ),
      );
    } catch (e) {
      return Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text('QR Code Error'),
        ),
      );
    }
  }
  
  Widget _buildUPIButtons() {
    if (_qrResponse?.link == null) return const SizedBox();
    
    final links = _qrResponse!.link!;
    final upiApps = [
      if (links.gpay != null) {'name': 'Google Pay', 'url': links.gpay!, 'color': Colors.blue},
      if (links.phonepe != null) {'name': 'PhonePe', 'url': links.phonepe!, 'color': Colors.purple},
      if (links.paytm != null) {'name': 'Paytm', 'url': links.paytm!, 'color': Colors.indigo},
      if (links.bhim != null) {'name': 'BHIM', 'url': links.bhim!, 'color': Colors.orange},
    ];
    
    return Column(
      children: [
        const Text(
          'Or pay using UPI apps',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: upiApps.map((app) => _buildUPIButton(
            app['name'] as String,
            app['url'] as String,
            app['color'] as Color,
          )).toList(),
        ),
      ],
    );
  }
  
  Widget _buildUPIButton(String name, String url, Color color) {
    return ElevatedButton(
      onPressed: () {
        Clipboard.setData(ClipboardData(text: url));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name UPI link copied to clipboard')),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(name),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pay with QR'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.indigo.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Generating QR Code...'),
                    ],
                  ),
                )
              : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Go Back'),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _remainingSeconds > 30 
                                  ? Colors.green.shade100 
                                  : Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _remainingSeconds > 30 
                                    ? Colors.green 
                                    : Colors.orange,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.timer,
                                  color: _remainingSeconds > 30 
                                      ? Colors.green 
                                      : Colors.orange,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Time remaining: ${_formatTime(_remainingSeconds)}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: _remainingSeconds > 30 
                                        ? Colors.green.shade800 
                                        : Colors.orange.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '₹${widget.amount}',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Order ID: ${widget.orderId}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'Scan QR code to pay',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          _buildQRCode(),
                          const SizedBox(height: 32),
                          _buildUPIButtons(),
                          
                          const SizedBox(height: 32),
                          if (_isPaymentCompleted)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.green, width: 2),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green),
                                  SizedBox(width: 8),
                                  Text(
                                    'Payment Successful!',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}
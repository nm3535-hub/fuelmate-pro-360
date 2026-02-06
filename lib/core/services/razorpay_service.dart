import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayService {
  late Razorpay _razorpay;
  
  // Razorpay API Keys - Replace with your actual keys
  static const String keyId = 'rzp_test_XXXXXXXXXXXXXXXX'; // Test key
  static const String keySecret = 'XXXXXXXXXXXXXXXXXXXXXXXX';
  
  // Callbacks
  Function(PaymentSuccessResponse)? onPaymentSuccess;
  Function(PaymentFailureResponse)? onPaymentFailure;
  
  void initialize({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
  }) {
    _razorpay = Razorpay();
    onPaymentSuccess = onSuccess;
    onPaymentFailure = onFailure;
    
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }
  
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    onPaymentSuccess?.call(response);
  }
  
  void _handlePaymentError(PaymentFailureResponse response) {
    onPaymentFailure?.call(response);
  }
  
  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
  }
  
  /// Open Razorpay checkout for license purchase
  void openCheckout({
    required String roName,
    required String roCode,
    required double amount, // Amount in INR
  }) {
    final options = {
      'key': keyId,
      'amount': (amount * 100).toInt(), // Convert to paise
      'name': 'FuelMate Pro 360',
      'description': '1 Year License - $roName',
      'prefill': {
        'contact': '', // Optional: Can collect phone
        'email': '',   // Optional: Can collect email
      },
      'theme': {
        'color': '#1F3C88',
      },
      'notes': {
        'ro_name': roName,
        'ro_code': roCode,
        'product': 'FM-P-360',
        'plan': '1 Year',
      },
    };
    
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay Error: $e');
    }
  }
  
  void dispose() {
    _razorpay.clear();
  }
}

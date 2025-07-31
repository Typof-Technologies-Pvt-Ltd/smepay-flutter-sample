class PaymentRequest {
  final String clientId;
  final String amount;
  final String orderId;
  final String callbackUrl;
  final CustomerDetails customerDetails;

  PaymentRequest({
    required this.clientId,
    required this.amount,
    required this.orderId,
    required this.callbackUrl,
    required this.customerDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      'amount': amount,
      'order_id': orderId,
      'callback_url': callbackUrl,
      'customer_details': customerDetails.toJson(),
    };
  }

  factory PaymentRequest.fromJson(Map<String, dynamic> json) {
    return PaymentRequest(
      clientId: json['client_id'],
      amount: json['amount'],
      orderId: json['order_id'],
      callbackUrl: json['callback_url'],
      customerDetails: CustomerDetails.fromJson(json['customer_details']),
    );
  }
}

class CustomerDetails {
  final String email;
  final String mobile;
  final String name;

  CustomerDetails({
    required this.email,
    required this.mobile,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'mobile': mobile,
      'name': name,
    };
  }

  factory CustomerDetails.fromJson(Map<String, dynamic> json) {
    return CustomerDetails(
      email: json['email'],
      mobile: json['mobile'],
      name: json['name'],
    );
  }
}

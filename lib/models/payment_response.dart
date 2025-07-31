class PaymentResponse {
  final bool status;
  final String? orderSlug;
  final String? message;
  final String? error;

  PaymentResponse({
    required this.status,
    this.orderSlug,
    this.message,
    this.error,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      status: json['status'] ?? false,
      orderSlug: json['order_slug'],
      message: json['message'],
      error: json['error'],
    );
  }

  factory PaymentResponse.error(String errorMessage) {
    return PaymentResponse(
      status: false,
      error: errorMessage,
    );
  }
}

class QRResponse {
  final bool status;
  final String? qrcode;
  final UPILinks? link;
  final String? refId;
  final QRData? data;
  final String? error;

  QRResponse({
    required this.status,
    this.qrcode,
    this.link,
    this.refId,
    this.data,
    this.error,
  });

  factory QRResponse.fromJson(Map<String, dynamic> json) {
    return QRResponse(
      status: json['status'] ?? false,
      qrcode: json['qrcode'],
      link: json['link'] != null ? UPILinks.fromJson(json['link']) : null,
      refId: json['ref_id'],
      data: json['data'] != null ? QRData.fromJson(json['data']) : null,
      error: json['error'],
    );
  }

  factory QRResponse.error(String errorMessage) {
    return QRResponse(
      status: false,
      error: errorMessage,
    );
  }
}

class UPILinks {
  final String? bhim;
  final String? phonepe;
  final String? paytm;
  final String? gpay;

  UPILinks({
    this.bhim,
    this.phonepe,
    this.paytm,
    this.gpay,
  });

  factory UPILinks.fromJson(Map<String, dynamic> json) {
    return UPILinks(
      bhim: json['bhim'],
      phonepe: json['phonepe'],
      paytm: json['paytm'],
      gpay: json['gpay'],
    );
  }
}

class QRData {
  final String? companyName;
  final double? amount;
  final String? type;
  final String? paymentStatus;

  QRData({
    this.companyName,
    this.amount,
    this.type,
    this.paymentStatus,
  });

  factory QRData.fromJson(Map<String, dynamic> json) {
    return QRData(
      companyName: json['company_name'],
      amount: json['amount']?.toDouble(),
      type: json['type'],
      paymentStatus: json['payment_status'],
    );
  }
}

class PaymentStatus {
  final bool status;
  final String? paymentStatus; // 'paid', 'unpaid'
  final String? orderId;
  final String? callbackUrl;
  final String? error;

  PaymentStatus({
    required this.status,
    this.paymentStatus,
    this.orderId,
    this.callbackUrl,
    this.error,
  });

  factory PaymentStatus.fromJson(Map<String, dynamic> json) {
    return PaymentStatus(
      status: json['status'] ?? false,
      paymentStatus: json['payment_status'],
      orderId: json['order_id'],
      callbackUrl: json['callback_url'],
      error: json['error'],
    );
  }

  factory PaymentStatus.error(String errorMessage) {
    return PaymentStatus(
      status: false,
      error: errorMessage,
    );
  }
}

class PaymentModel {
  final String? id;
  final String paymentCode;
  final dynamic booking; // bisa String ID atau Map (booking object)
  final dynamic user;    // bisa String ID atau Map (user object)
  final double amount;
  final String method;
  final String status;
  final String? proofOfPayment;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transactionId;
  final String? notes;
  final DateTime? paidAt;

  PaymentModel({
    this.id,
    required this.paymentCode,
    required this.booking,
    required this.user,
    required this.amount,
    required this.method,
    required this.status,
    this.proofOfPayment,
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transactionId,
    this.notes,
    this.paidAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] as String?,
      paymentCode: json['paymentCode'] as String? ?? '',
      booking: json['booking'] ?? '',
      user: json['user'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      method: json['method'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      proofOfPayment: json['proofOfPayment'] as String?,
      bankName: json['bankName'] as String?,
      accountNumber: json['accountNumber'] as String?,
      accountName: json['accountName'] as String?,
      transactionId: json['transactionId'] as String?,
      notes: json['notes'] as String?,
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
    );
  }

  String get bookingId {
    if (booking is Map) {
      return (booking as Map)['_id']?.toString() ?? '';
    } else if (booking is String) {
      return booking;
    }
    return '';
  }

  String get userName {
    if (user is Map) {
      return (user as Map)['name']?.toString() ?? '';
    } else if (user is String) {
      return user;
    }
    return '';
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'method': method,
      if (bankName != null) 'bankName': bankName,
      if (accountNumber != null) 'accountNumber': accountNumber,
      if (accountName != null) 'accountName': accountName,
      if (transactionId != null) 'transactionId': transactionId,
      if (notes != null) 'notes': notes,
    };
  }
}
/// Invoice model representing an invoice in the database
class Invoice {
  final int? invoiceId;
  final int orderId;
  final String? invoiceDate;
  final String? invoiceData;
  final bool isSent;

  Invoice({
    this.invoiceId,
    required this.orderId,
    this.invoiceDate,
    this.invoiceData,
    this.isSent = false,
  });

  /// Convert Invoice to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'invoice_id': invoiceId,
      'order_id': orderId,
      'invoice_date': invoiceDate,
      'invoice_data': invoiceData,
      'is_sent': isSent ? 1 : 0,
    };
  }

  /// Create Invoice from Map (database result)
  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      invoiceId: map['invoice_id'] as int?,
      orderId: map['order_id'] as int,
      invoiceDate: map['invoice_date'] as String?,
      invoiceData: map['invoice_data'] as String?,
      isSent: (map['is_sent'] as int? ?? 0) == 1,
    );
  }

  /// Create a copy of Invoice with updated fields
  Invoice copyWith({
    int? invoiceId,
    int? orderId,
    String? invoiceDate,
    String? invoiceData,
    bool? isSent,
  }) {
    return Invoice(
      invoiceId: invoiceId ?? this.invoiceId,
      orderId: orderId ?? this.orderId,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      invoiceData: invoiceData ?? this.invoiceData,
      isSent: isSent ?? this.isSent,
    );
  }

  @override
  String toString() {
    return 'Invoice(invoiceId: $invoiceId, orderId: $orderId, isSent: $isSent)';
  }
}


class ReceiptSummary {
  const ReceiptSummary({
    required this.id,
    required this.receiptNumber,
    required this.receivingDate,
    required this.supplierId,
    required this.supplierName,
    required this.employeeId,
    required this.employeeName,
    required this.status,
    required this.itemCount,
  });

  final String id;
  final String receiptNumber;
  final DateTime receivingDate;
  final String? supplierId;
  final String? supplierName;
  final String employeeId;
  final String employeeName;
  final String status;
  final int itemCount;

  factory ReceiptSummary.fromJson(Map<String, dynamic> json) => ReceiptSummary(
    id: json['id'] as String,
    receiptNumber: json['receiptNumber'] as String,
    receivingDate: DateTime.parse(json['receivingDate'] as String),
    supplierId: json['supplierId'] as String?,
    supplierName: json['supplierName'] as String?,
    employeeId: json['employeeId'] as String,
    employeeName: json['employeeName'] as String,
    status: json['status'] as String,
    itemCount: (json['itemCount'] as num).toInt(),
  );
}

class ReceiptItem {
  const ReceiptItem({
    required this.id,
    required this.productId,
    required this.productCode,
    required this.productName,
    required this.weight,
    required this.measurementUnit,
    required this.notes,
    required this.inspectionStatus,
  });

  final String id;
  final String productId;
  final String productCode;
  final String productName;
  final num weight;
  final String measurementUnit;
  final String? notes;
  final String inspectionStatus;

  factory ReceiptItem.fromJson(Map<String, dynamic> json) => ReceiptItem(
    id: json['id'] as String,
    productId: json['productId'] as String,
    productCode: json['productCode'] as String,
    productName: json['productName'] as String,
    weight: json['weight'] as num,
    measurementUnit: json['measurementUnit'] as String,
    notes: json['notes'] as String?,
    inspectionStatus: json['inspectionStatus'] as String,
  );
}

class Receipt {
  const Receipt({
    required this.id,
    required this.receiptNumber,
    required this.receivingDate,
    required this.supplierId,
    required this.supplierName,
    required this.employeeId,
    required this.employeeName,
    required this.status,
    required this.notes,
    required this.items,
  });

  final String id;
  final String receiptNumber;
  final DateTime receivingDate;
  final String? supplierId;
  final String? supplierName;
  final String employeeId;
  final String employeeName;
  final String status;
  final String? notes;
  final List<ReceiptItem> items;

  factory Receipt.fromJson(Map<String, dynamic> json) => Receipt(
    id: json['id'] as String,
    receiptNumber: json['receiptNumber'] as String,
    receivingDate: DateTime.parse(json['receivingDate'] as String),
    supplierId: json['supplierId'] as String?,
    supplierName: json['supplierName'] as String?,
    employeeId: json['employeeId'] as String,
    employeeName: json['employeeName'] as String,
    status: json['status'] as String,
    notes: json['notes'] as String?,
    items: (json['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(ReceiptItem.fromJson)
        .toList(growable: false),
  );
}

class ReceiptAttachment {
  const ReceiptAttachment({
    required this.id,
    required this.receiptItemId,
    required this.originalFilename,
    required this.contentType,
    required this.sizeBytes,
    required this.uploadedByName,
    required this.uploadedAt,
  });

  final String id;
  final String receiptItemId;
  final String originalFilename;
  final String contentType;
  final int sizeBytes;
  final String uploadedByName;
  final DateTime uploadedAt;

  factory ReceiptAttachment.fromJson(Map<String, dynamic> json) =>
      ReceiptAttachment(
        id: json['id'] as String,
        receiptItemId: json['receiptItemId'] as String,
        originalFilename: json['originalFilename'] as String,
        contentType: json['contentType'] as String,
        sizeBytes: (json['sizeBytes'] as num).toInt(),
        uploadedByName: json['uploadedByName'] as String,
        uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      );
}

class ReceiptAuditEntry {
  const ReceiptAuditEntry({
    required this.id,
    required this.username,
    required this.userDisplayName,
    required this.action,
    required this.timestamp,
    required this.reason,
  });

  final String id;
  final String username;
  final String userDisplayName;
  final String action;
  final DateTime timestamp;
  final String? reason;

  factory ReceiptAuditEntry.fromJson(Map<String, dynamic> json) =>
      ReceiptAuditEntry(
        id: json['id'] as String,
        username: json['username'] as String,
        userDisplayName: json['userDisplayName'] as String,
        action: json['action'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        reason: json['reason'] as String?,
      );
}

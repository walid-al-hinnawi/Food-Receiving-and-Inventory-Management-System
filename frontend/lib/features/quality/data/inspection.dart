class PendingInspection {
  const PendingInspection({
    required this.receiptId,
    required this.receiptNumber,
    required this.receivedAt,
    required this.itemId,
    required this.productId,
    required this.productCode,
    required this.productName,
    required this.weight,
    required this.measurementUnit,
    required this.inspectionStatus,
    required this.inspectionCount,
  });

  final String receiptId;
  final String receiptNumber;
  final DateTime receivedAt;
  final String itemId;
  final String productId;
  final String productCode;
  final String productName;
  final num weight;
  final String measurementUnit;
  final String inspectionStatus;
  final int inspectionCount;

  factory PendingInspection.fromJson(Map<String, dynamic> json) =>
      PendingInspection(
        receiptId: json['receiptId'] as String,
        receiptNumber: json['receiptNumber'] as String,
        receivedAt: DateTime.parse(json['receivedAt'] as String),
        itemId: json['itemId'] as String,
        productId: json['productId'] as String,
        productCode: json['productCode'] as String,
        productName: json['productName'] as String,
        weight: json['weight'] as num,
        measurementUnit: json['measurementUnit'] as String,
        inspectionStatus: json['inspectionStatus'] as String,
        inspectionCount: (json['inspectionCount'] as num).toInt(),
      );
}

class QualityInspection {
  const QualityInspection({
    required this.id,
    required this.receiptItemId,
    required this.result,
    required this.quantityVerification,
    required this.qualityVerification,
    required this.inspectorId,
    required this.inspectorName,
    required this.inspectedAt,
    required this.notes,
  });

  final String id;
  final String receiptItemId;
  final String result;
  final String quantityVerification;
  final String qualityVerification;
  final String inspectorId;
  final String inspectorName;
  final DateTime inspectedAt;
  final String? notes;

  factory QualityInspection.fromJson(Map<String, dynamic> json) =>
      QualityInspection(
        id: json['id'] as String,
        receiptItemId: json['receiptItemId'] as String,
        result: json['result'] as String,
        quantityVerification: json['quantityVerification'] as String,
        qualityVerification: json['qualityVerification'] as String,
        inspectorId: json['inspectorId'] as String,
        inspectorName: json['inspectorName'] as String,
        inspectedAt: DateTime.parse(json['inspectedAt'] as String),
        notes: json['notes'] as String?,
      );
}

class InspectionInput {
  const InspectionInput({
    required this.quantityVerification,
    required this.qualityVerification,
    required this.notes,
  });

  final String quantityVerification;
  final String qualityVerification;
  final String notes;

  String get expectedResult {
    if (quantityVerification == 'INCORRECT' ||
        qualityVerification == 'UNACCEPTABLE') {
      return 'FAILED';
    }
    if (quantityVerification == 'REQUIRES_REVIEW' ||
        qualityVerification == 'REQUIRES_REVIEW') {
      return 'CONDITIONAL';
    }
    return 'PASSED';
  }
}

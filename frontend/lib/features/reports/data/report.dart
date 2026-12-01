import '../../../core/data/page_result.dart';

class WeightTotal {
  const WeightTotal({required this.unit, required this.totalWeight});

  final String unit;
  final double totalWeight;

  factory WeightTotal.fromJson(Map<String, dynamic> json) => WeightTotal(
    unit: json['unit'] as String,
    totalWeight: (json['totalWeight'] as num).toDouble(),
  );
}

class DashboardReport {
  const DashboardReport({
    required this.date,
    required this.totalProducts,
    required this.totalSuppliers,
    required this.totalReceipts,
    required this.rejectedReceipts,
    required this.receiptsToday,
    required this.weightReceivedToday,
    required this.itemsAwaitingInspection,
    required this.approvedReceiptsThisMonth,
    required this.rejectedItemsThisMonth,
    required this.monthlyReceiptCount,
    required this.monthlyWeightTotals,
  });

  final String date;
  final int totalProducts;
  final int totalSuppliers;
  final int totalReceipts;
  final int rejectedReceipts;
  final int receiptsToday;
  final List<WeightTotal> weightReceivedToday;
  final int itemsAwaitingInspection;
  final int approvedReceiptsThisMonth;
  final int rejectedItemsThisMonth;
  final int monthlyReceiptCount;
  final List<WeightTotal> monthlyWeightTotals;

  factory DashboardReport.fromJson(Map<String, dynamic> json) =>
      DashboardReport(
        date: json['date'] as String,
        totalProducts: (json['totalProducts'] as num).toInt(),
        totalSuppliers: (json['totalSuppliers'] as num).toInt(),
        totalReceipts: (json['totalReceipts'] as num).toInt(),
        rejectedReceipts: (json['rejectedReceipts'] as num).toInt(),
        receiptsToday: (json['receiptsToday'] as num).toInt(),
        weightReceivedToday: (json['weightReceivedToday'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .map(WeightTotal.fromJson)
            .toList(growable: false),
        itemsAwaitingInspection: (json['itemsAwaitingInspection'] as num)
            .toInt(),
        approvedReceiptsThisMonth: (json['approvedReceiptsThisMonth'] as num)
            .toInt(),
        rejectedItemsThisMonth: (json['rejectedItemsThisMonth'] as num).toInt(),
        monthlyReceiptCount: (json['monthlyReceiptCount'] as num).toInt(),
        monthlyWeightTotals: (json['monthlyWeightTotals'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .map(WeightTotal.fromJson)
            .toList(growable: false),
      );
}

class DashboardData {
  const DashboardData({
    required this.report,
    required this.dailyActivity,
    required this.monthlyActivity,
    required this.products,
    required this.quality,
  });

  final DashboardReport report;
  final List<ReceivingTrendPoint> dailyActivity;
  final List<ReceivingTrendPoint> monthlyActivity;
  final List<MonthlyProductTotal> products;
  final MonthlyQualityReport quality;
}

class ReceivingTrendPoint {
  const ReceivingTrendPoint({required this.period, required this.receipts});

  final DateTime period;
  final int receipts;

  factory ReceivingTrendPoint.fromJson(Map<String, dynamic> json) =>
      ReceivingTrendPoint(
        period: DateTime.parse(json['period'] as String),
        receipts: (json['receipts'] as num).toInt(),
      );
}

class MonthlyReceiptSummary {
  const MonthlyReceiptSummary({
    required this.year,
    required this.month,
    required this.totalReceipts,
    required this.totalReceivedItems,
  });

  final int year;
  final int month;
  final int totalReceipts;
  final int totalReceivedItems;

  factory MonthlyReceiptSummary.fromJson(Map<String, dynamic> json) =>
      MonthlyReceiptSummary(
        year: (json['year'] as num).toInt(),
        month: (json['month'] as num).toInt(),
        totalReceipts: (json['totalReceipts'] as num).toInt(),
        totalReceivedItems: (json['totalReceivedItems'] as num).toInt(),
      );
}

class MonthlyProductTotal {
  const MonthlyProductTotal({
    required this.productId,
    required this.productCode,
    required this.productName,
    required this.receiptCount,
    required this.totalsByUnit,
  });

  final String productId;
  final String productCode;
  final String productName;
  final int receiptCount;
  final List<WeightTotal> totalsByUnit;

  factory MonthlyProductTotal.fromJson(Map<String, dynamic> json) =>
      MonthlyProductTotal(
        productId: json['productId'] as String,
        productCode: json['productCode'] as String,
        productName: json['productName'] as String,
        receiptCount: (json['receiptCount'] as num).toInt(),
        totalsByUnit: (json['totalsByUnit'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .map(WeightTotal.fromJson)
            .toList(growable: false),
      );
}

class ReportProductOption {
  const ReportProductOption({
    required this.id,
    required this.code,
    required this.name,
  });

  final String id;
  final String code;
  final String name;
}

class ReportItem {
  const ReportItem({
    required this.receiptNumber,
    required this.receivedAt,
    required this.productName,
    required this.weight,
    required this.measurementUnit,
    required this.inspectionStatus,
  });

  final String receiptNumber;
  final DateTime receivedAt;
  final String productName;
  final double weight;
  final String measurementUnit;
  final String inspectionStatus;

  factory ReportItem.fromJson(Map<String, dynamic> json) => ReportItem(
    receiptNumber: json['receiptNumber'] as String,
    receivedAt: DateTime.parse(json['receivedAt'] as String).toLocal(),
    productName: json['productName'] as String,
    weight: (json['weight'] as num).toDouble(),
    measurementUnit: json['measurementUnit'] as String,
    inspectionStatus: json['inspectionStatus'] as String,
  );
}

class MonthlyQualityReport {
  const MonthlyQualityReport({
    required this.inspectedItems,
    required this.passedItems,
    required this.failedItems,
    required this.conditionalItems,
    required this.pendingItems,
    required this.exceptions,
  });

  final int inspectedItems;
  final int passedItems;
  final int failedItems;
  final int conditionalItems;
  final int pendingItems;
  final PageResult<ReportItem> exceptions;

  factory MonthlyQualityReport.fromJson(Map<String, dynamic> json) =>
      MonthlyQualityReport(
        inspectedItems: (json['inspectedItems'] as num).toInt(),
        passedItems: (json['passedItems'] as num).toInt(),
        failedItems: (json['failedItems'] as num).toInt(),
        conditionalItems: (json['conditionalItems'] as num).toInt(),
        pendingItems: (json['pendingItems'] as num).toInt(),
        exceptions: PageResult.fromJson(
          json['failedAndConditionalItems'] as Map<String, dynamic>,
          ReportItem.fromJson,
        ),
      );
}

class ReportReceipt {
  const ReportReceipt({
    required this.id,
    required this.receiptNumber,
    required this.receivedAt,
    required this.supplierName,
    required this.employeeName,
    required this.status,
    required this.itemCount,
  });

  final String id;
  final String receiptNumber;
  final DateTime receivedAt;
  final String supplierName;
  final String employeeName;
  final String status;
  final int itemCount;

  factory ReportReceipt.fromJson(Map<String, dynamic> json) => ReportReceipt(
    id: json['id'] as String,
    receiptNumber: json['receiptNumber'] as String,
    receivedAt: DateTime.parse(json['receivedAt'] as String).toLocal(),
    supplierName: json['supplierName'] as String? ?? '',
    employeeName: json['employeeName'] as String,
    status: json['status'] as String,
    itemCount: (json['itemCount'] as num).toInt(),
  );
}

class ReportEmployee {
  const ReportEmployee({required this.id, required this.displayName});

  final String id;
  final String displayName;

  factory ReportEmployee.fromJson(Map<String, dynamic> json) => ReportEmployee(
    id: json['id'] as String,
    displayName: json['displayName'] as String,
  );
}

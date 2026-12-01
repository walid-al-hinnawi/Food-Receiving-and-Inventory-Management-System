class Product {
  const Product({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.defaultMeasurementUnit,
    required this.category,
    required this.active,
  });

  final String id;
  final String code;
  final String name;
  final String? description;
  final String defaultMeasurementUnit;
  final String? category;
  final bool active;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    code: json['code'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    defaultMeasurementUnit: json['defaultMeasurementUnit'] as String,
    category: json['category'] as String?,
    active: json['active'] as bool,
  );
}

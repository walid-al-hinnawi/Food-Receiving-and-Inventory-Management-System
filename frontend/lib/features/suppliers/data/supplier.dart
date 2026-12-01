class Supplier {
  const Supplier({
    required this.id,
    required this.name,
    this.contactName,
    required this.phone,
    required this.address,
    required this.email,
    required this.notes,
    required this.active,
  });

  final String id;
  final String name;
  final String? contactName;
  final String phone;
  final String address;
  final String? email;
  final String? notes;
  final bool active;

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
    id: json['id'] as String,
    name: json['name'] as String,
    contactName: json['contactName'] as String?,
    phone: json['phone'] as String,
    address: json['address'] as String,
    email: json['email'] as String?,
    notes: json['notes'] as String?,
    active: json['active'] as bool,
  );
}

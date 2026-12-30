class Product {
  final int? id;
  final String name;
  final String? description;
  final int? categoryId;
  final int? baseUnitId;
  final double minimumStock;
  final bool hasExpiryDate;
  final String? barcode;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    this.id,
    required this.name,
    this.description,
    this.categoryId,
    this.baseUnitId,
    this.minimumStock = 0,
    this.hasExpiryDate = false,
    this.barcode,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    final map = {
      'name': name,
      'description': description,
      'category_id': categoryId,
      'base_unit_id': baseUnitId,
      'minimum_stock': minimumStock,
      'has_expiry_date': hasExpiryDate ? 1 : 0,
      'barcode': barcode,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };

    // Only include id if it's not null
    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      categoryId: map['category_id'] as int?,
      baseUnitId: map['base_unit_id'] as int?,
      minimumStock: (map['minimum_stock'] as num?)?.toDouble() ?? 0,
      hasExpiryDate: (map['has_expiry_date'] as int?) == 1,
      barcode: map['barcode'] as String?,
      isActive: (map['is_active'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Product copyWith({
    int? id,
    String? name,
    String? description,
    int? categoryId,
    int? baseUnitId,
    double? minimumStock,
    bool? hasExpiryDate,
    String? barcode,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      baseUnitId: baseUnitId ?? this.baseUnitId,
      minimumStock: minimumStock ?? this.minimumStock,
      hasExpiryDate: hasExpiryDate ?? this.hasExpiryDate,
      barcode: barcode ?? this.barcode,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

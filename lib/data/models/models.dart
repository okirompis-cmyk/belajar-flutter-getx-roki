class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final String? recoveryHash;
  final bool biometricEnabled;
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    this.recoveryHash,
    this.biometricEnabled = false,
  });
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    passwordHash: json['passwordHash'] as String,
    salt: json['salt'] as String,
    recoveryHash: json['recoveryHash'] as String?,
    biometricEnabled: json['biometricEnabled'] == true,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'salt': salt,
    if (recoveryHash != null) 'recoveryHash': recoveryHash,
    if (biometricEnabled) 'biometricEnabled': true,
  };
}

class CategoryModel {
  final String id;
  final String name;
  const CategoryModel({required this.id, required this.name});
  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      CategoryModel(id: json['id'] as String, name: json['name'] as String);
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

class ProductModel {
  final String id;
  final String name;
  final String sku;
  final String category;
  final double costPrice;
  final double salePrice;
  final int stock;
  final String unit;
  final int minimumStock;
  final String? photoBase64;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.costPrice,
    required this.salePrice,
    required this.stock,
    required this.unit,
    required this.minimumStock,
    this.photoBase64,
    required this.createdAt,
    required this.updatedAt,
  });
  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'] as String,
    name: json['name'] as String,
    sku: json['sku'] as String,
    category: json['category'] as String,
    costPrice: (json['costPrice'] as num).toDouble(),
    salePrice: (json['salePrice'] as num).toDouble(),
    stock: json['stock'] as int,
    unit: json['unit'] as String,
    minimumStock: json['minimumStock'] as int,
    photoBase64: json['photoBase64'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sku': sku,
    'category': category,
    'costPrice': costPrice,
    'salePrice': salePrice,
    'stock': stock,
    'unit': unit,
    'minimumStock': minimumStock,
    if (photoBase64 != null) 'photoBase64': photoBase64,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
  ProductModel copyWith({
    String? name,
    String? sku,
    String? category,
    double? costPrice,
    double? salePrice,
    int? stock,
    String? unit,
    int? minimumStock,
    DateTime? updatedAt,
  }) => ProductModel(
    id: id,
    name: name ?? this.name,
    sku: sku ?? this.sku,
    category: category ?? this.category,
    costPrice: costPrice ?? this.costPrice,
    salePrice: salePrice ?? this.salePrice,
    stock: stock ?? this.stock,
    unit: unit ?? this.unit,
    minimumStock: minimumStock ?? this.minimumStock,
    photoBase64: photoBase64,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

class TransactionItemModel {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double? unitCost;
  final String? category;
  const TransactionItemModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.unitCost,
    this.category,
  });
  factory TransactionItemModel.fromJson(Map<String, dynamic> json) =>
      TransactionItemModel(
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        quantity: json['quantity'] as int,
        price: (json['price'] as num).toDouble(),
        unitCost: (json['unitCost'] as num?)?.toDouble(),
        category: json['category'] as String?,
      );
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'price': price,
    if (unitCost != null) 'unitCost': unitCost,
    if (category != null) 'category': category,
  };
  double get subtotal => quantity * price;
}

class TransactionModel {
  final String id;
  final String invoice;
  final DateTime createdAt;
  final String cashierName;
  final List<TransactionItemModel> items;
  final double discount;
  final double paid;
  final String paymentMethod;
  final String? saleType;
  const TransactionModel({
    required this.id,
    required this.invoice,
    required this.createdAt,
    required this.cashierName,
    required this.items,
    required this.discount,
    required this.paid,
    required this.paymentMethod,
    this.saleType,
  });
  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] as String,
        invoice: json['invoice'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        cashierName: json['cashierName'] as String,
        items: (json['items'] as List)
            .map(
              (e) => TransactionItemModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
        discount: (json['discount'] as num).toDouble(),
        paid: (json['paid'] as num).toDouble(),
        paymentMethod: json['paymentMethod'] as String,
        saleType: json['saleType'] as String?,
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'invoice': invoice,
    'createdAt': createdAt.toIso8601String(),
    'cashierName': cashierName,
    'items': items.map((e) => e.toJson()).toList(),
    'discount': discount,
    'paid': paid,
    'paymentMethod': paymentMethod,
    if (saleType != null) 'saleType': saleType,
  };
  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  double get total =>
      (subtotal - discount).clamp(0, double.infinity).toDouble();
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  double get change => (paid - total).clamp(0, double.infinity).toDouble();
}

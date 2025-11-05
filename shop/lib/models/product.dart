import 'package:uuid/uuid.dart';

class Category {
  final String categoryName;
  String? categorySlug;
  final DateTime? categoryCreatedAt;
  final DateTime? categoryUpdatedAt;

  Category({
    required this.categoryName,
    this.categorySlug,
    this.categoryCreatedAt,
    this.categoryUpdatedAt,
  }) {
    categorySlug ??= _slugify(categoryName);
  }

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    categoryName: json['category_name'],
    categorySlug: json['category_slug'],
    categoryCreatedAt: json['category_created_at'] != null
        ? DateTime.parse(json['category_created_at'])
        : null,
    categoryUpdatedAt: json['category_updated_at'] != null
        ? DateTime.parse(json['category_updated_at'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'category_name': categoryName,
    'category_slug': categorySlug,
    'category_created_at': categoryCreatedAt?.toIso8601String(),
    'category_updated_at': categoryUpdatedAt?.toIso8601String(),
  };

  @override
  String toString() => categoryName;

  // Simple slugify function, can be improved
  String _slugify(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'\s+'), '-');
  }
}

class Brand {
  final String brandName;
  String? brandSlug;
  final DateTime? brandCreatedAt;
  final DateTime? brandUpdatedAt;

  Brand({
    required this.brandName,
    this.brandSlug,
    this.brandCreatedAt,
    this.brandUpdatedAt,
  }) {
    brandSlug ??= _slugify(brandName);
  }

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
    brandName: json['brand_name'],
    brandSlug: json['brand_slug'],
    brandCreatedAt: json['brand_created_at'] != null
        ? DateTime.parse(json['brand_created_at'])
        : null,
    brandUpdatedAt: json['brand_updated_at'] != null
        ? DateTime.parse(json['brand_updated_at'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'brand_name': brandName,
    'brand_slug': brandSlug,
    'brand_created_at': brandCreatedAt?.toIso8601String(),
    'brand_updated_at': brandUpdatedAt?.toIso8601String(),
  };

  @override
  String toString() => brandName;

  String _slugify(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'\s+'), '-');
  }
}

class Dealer {
  final String dealerName;
  final String? phoneNumber;
  final String? email;
  final String? address;
  final DateTime? joinedAt;

  Dealer({
    required this.dealerName,
    this.phoneNumber,
    this.email,
    this.address,
    this.joinedAt,
  });

  factory Dealer.fromJson(Map<String, dynamic> json) => Dealer(
    dealerName: json['dealer_name'],
    phoneNumber: json['phone_number'],
    email: json['email'],
    address: json['address'],
    joinedAt: json['joined_at'] != null
        ? DateTime.parse(json['joined_at'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'dealer_name': dealerName,
    'phone_number': phoneNumber,
    'email': email,
    'address': address,
    'joined_at': joinedAt?.toIso8601String(),
  };

  @override
  String toString() => dealerName;
}

class Product {
  final String productId;
  final String productName;
  String? slug;
  final Category category;
  final Brand brand;
  final Dealer? dealer;
  final String? description;
  final double price;
  final int stock;
  final String? imageUrl; // URL or path as String
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    String? productId,
    required this.productName,
    this.slug,
    required this.category,
    required this.brand,
    this.dealer,
    this.description,
    required this.price,
    this.stock = 0,
    this.imageUrl,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  }) : productId = productId ?? Uuid().v4() {
    slug ??= _generateSlug();
  }

  factory Product.fromJson(Map<String, dynamic> json, {String? baseUrl}) {
    String? rawImageUrl = json['image'];

    String? fullImageUrl;
    if (rawImageUrl != null) {
      if (rawImageUrl.startsWith('/') && baseUrl != null) {
        // Combine baseUrl and relative path, avoid double slashes
        fullImageUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1) + rawImageUrl
            : baseUrl + rawImageUrl;
      } else {
        fullImageUrl = rawImageUrl;
      }
    }

    return Product(
      productId: json['product_id'],
      productName: json['product_name'],
      slug: json['slug'],
      category: Category.fromJson(json['category']),
      brand: Brand.fromJson(json['brand']),
      dealer: json['dealer'] != null ? Dealer.fromJson(json['dealer']) : null,
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      stock: json['stock'] ?? 0,
      imageUrl: fullImageUrl,
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'product_name': productName,
    'slug': slug,
    'category': category.toJson(),
    'brand': brand.toJson(),
    'dealer': dealer?.toJson(),
    'description': description,
    'price': price,
    'stock': stock,
    'image': imageUrl,
    'is_active': isActive,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };

  @override
  String toString() => '$productName (${brand.brandName})';

  String _generateSlug() {
    final baseSlug =
        '${productName.toLowerCase().replaceAll(' ', '-')}-${brand.brandName.toLowerCase().replaceAll(' ', '-')}';
    // Uniqueness check would be done on backend or service layer in Flutter
    return baseSlug;
  }
}

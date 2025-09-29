import 'package:defender/storages/models/base_model.dart';

class Product extends BaseModel {
  final int? id; // Optional numeric id (may not be present in API)
  final String? _id; // MongoDB _id field
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final int stock;
  final double rating;
  final int reviewCount;
  final List<String> images;
  final Map<String, dynamic> specifications;
  final bool isFeatured;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    this.id,
    String? mongoId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.stock,
    required this.rating,
    required this.reviewCount,
    required this.images,
    required this.specifications,
    required this.isFeatured,
    required this.createdAt,
    required this.updatedAt,
  }) : _id = mongoId;

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle images array - extract URLs from image objects
    List<String> imageUrls = [];
    if (json['images'] != null && json['images'] is List) {
      for (var img in json['images']) {
        if (img is Map<String, dynamic> && img['url'] != null) {
          imageUrls.add(img['url'].toString());
        }
      }
    }
    
    // If no images from the array, use the main imageUrl
    if (imageUrls.isEmpty && json['imageUrl'] != null) {
      imageUrls.add(json['imageUrl'].toString());
    }

    // Extract MongoDB _id and numeric id
    String? mongoId = json['_id']?.toString();
    int? numericId; // Optional numeric id
    
    // Try to extract numeric id if it exists
    if (json['id'] != null) {
      numericId = json['id'] is int ? json['id'] : int.tryParse(json['id'].toString());
    }

    return Product(
      id: numericId, // Use numeric ID if present, null otherwise
      mongoId: mongoId, // Store the MongoDB _id
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      imageUrl: json['imageUrl']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      stock: json['stock']?.toInt() ?? 0,
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['reviewCount']?.toInt() ?? 0,
      images: imageUrls,
      specifications: json['specifications'] is Map 
          ? Map<String, dynamic>.from(json['specifications']) 
          : <String, dynamic>{},
      isFeatured: json['isFeatured'] == true,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      '_id': _id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'stock': stock,
      'rating': rating,
      'reviewCount': reviewCount,
      'images': images,
      'specifications': specifications,
      'isFeatured': isFeatured,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Product copyWith({
    int? id,
    String? mongoId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    int? stock,
    double? rating,
    int? reviewCount,
    List<String>? images,
    Map<String, dynamic>? specifications,
    bool? isFeatured,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      mongoId: mongoId ?? this._id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      images: images ?? this.images,
      specifications: specifications ?? this.specifications,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  String get stockStatus => stock > 0 ? 'In Stock' : 'Out of Stock';
  bool get isInStock => stock > 0;
  String get ratingText => '${rating.toStringAsFixed(1)} (${reviewCount} reviews)';
  
  // Get the ID to use for API calls (always use MongoDB _id if available, fallback to numeric id)
  String get apiId {
    final result = _id ?? (id?.toString() ?? '0');
    print('🔍 Product apiId: _id=$_id, id=$id, result=$result');
    return result;
  }
  
  // Getter to access _id field
  String? get mongoId => _id;

  @override
  String toString() {
    return 'Product(id: $id, name: $name, price: $formattedPrice, category: $category)';
  }
}

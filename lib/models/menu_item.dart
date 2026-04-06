// lib/models/menu_item.dart

class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final String categoryId;
  final String image;
  final bool isVeg;
  final bool isBestseller;
  final bool isSpicy;
  final double rating;
  final int reviewCount;
  final String prepTime;
  final int calories;
  final List<String> tags;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.categoryId,
    required this.image,
    required this.isVeg,
    required this.isBestseller,
    required this.isSpicy,
    required this.rating,
    required this.reviewCount,
    required this.prepTime,
    required this.calories,
    required this.tags,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      originalPrice: json['originalPrice'] != null
          ? (json['originalPrice'] as num).toDouble()
          : null,
      categoryId: json['categoryId'] as String,
      image: json['image'] as String,
      isVeg: json['isVeg'] as bool,
      isBestseller: json['isBestseller'] as bool,
      isSpicy: json['isSpicy'] as bool,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      prepTime: json['prepTime'] as String,
      calories: json['calories'] as int,
      tags: List<String>.from(json['tags'] as List),
    );
  }

  double get discount => originalPrice != null
      ? ((originalPrice! - price) / originalPrice! * 100).roundToDouble()
      : 0;
}

class MenuCategory {
  final String id;
  final String name;
  final String emoji;

  const MenuCategory({
    required this.id,
    required this.name,
    required this.emoji,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
    );
  }
}

class Restaurant {
  final String id;
  final String name;
  final String tagline;
  final double rating;
  final int reviewCount;
  final String deliveryTime;
  final double deliveryFee;
  final double minOrder;
  final String address;
  final String phone;
  final bool isOpen;
  final String coverImage;
  final String logoImage;
  final List<String> cuisine;
  final List<String> features;

  const Restaurant({
    required this.id,
    required this.name,
    required this.tagline,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.minOrder,
    required this.address,
    required this.phone,
    required this.isOpen,
    required this.coverImage,
    required this.logoImage,
    required this.cuisine,
    required this.features,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      name: json['name'] as String,
      tagline: json['tagline'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      deliveryTime: json['deliveryTime'] as String,
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      minOrder: (json['minOrder'] as num).toDouble(),
      address: json['address'] as String,
      phone: json['phone'] as String,
      isOpen: json['isOpen'] as bool,
      coverImage: json['coverImage'] as String,
      logoImage: json['logoImage'] as String,
      cuisine: List<String>.from(json['cuisine'] as List),
      features: List<String>.from(json['features'] as List),
    );
  }
}

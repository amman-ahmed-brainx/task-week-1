class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> images;
  final List<String> categories;
  final double rating;
  final int reviews;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.images,
    required this.categories,
    required this.rating,
    required this.reviews,
    required this.inStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      images: List<String>.from(json['images'] as List),
      categories: List<String>.from(json['categories'] as List),
      rating: (json['rating'] as num).toDouble(),
      reviews: json['reviews'] as int,
      inStock: json['inStock'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'images': images,
      'categories': categories,
      'rating': rating,
      'reviews': reviews,
      'inStock': inStock,
    };
  }
}

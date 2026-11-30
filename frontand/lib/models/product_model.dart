class ProductModel {
  final int id;
  final int storeId;
  final int sellerId;
  final int categoryId;
  final String name;
  final double price;
  final int stock;
  final String? description;
  final String? imageUrl;
  final bool isActive;
  final String? categoryName;
  final String? storeName;
  final String? storeAddress;

  ProductModel({
    required this.id,
    required this.storeId,
    required this.sellerId,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.stock,
    this.description,
    this.imageUrl,
    required this.isActive,
    this.categoryName,
    this.storeName,
    this.storeAddress,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      storeId: json['store_id'] is int ? json['store_id'] : int.parse(json['store_id'].toString()),
      sellerId: json['seller_id'] is int ? json['seller_id'] : int.parse(json['seller_id'].toString()),
      categoryId: json['category_id'] is int ? json['category_id'] : int.parse(json['category_id'].toString()),
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      stock: json['stock'] is int ? json['stock'] : int.tryParse(json['stock'].toString()) ?? 0,
      description: json['description'],
      imageUrl: json['image_url'],
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      categoryName: json['category_name'],
      storeName: json['store_name'],
      storeAddress: json['store_address'],
    );
  }
}


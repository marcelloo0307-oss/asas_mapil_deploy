class OrderModel {
  final int id;
  final String orderNumber;
  final int buyerId;
  final int storeId;
  final double totalAmount;
  final double shippingFee;
  final double grandTotal;
  final String status; // 'menunggu', 'diproses', 'dikirim', 'selesai', 'dibatalkan'
  final String shippingAddress;
  final String? notes;
  final String createdAt;
  final String? storeName;
  final String? buyerName;
  final String? buyerPhone;
  final int totalItems;
  final String? firstItemName;
  final List<OrderItemModel>? items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.buyerId,
    required this.storeId,
    required this.totalAmount,
    required this.shippingFee,
    required this.grandTotal,
    required this.status,
    required this.shippingAddress,
    this.notes,
    required this.createdAt,
    this.storeName,
    this.buyerName,
    this.buyerPhone,
    this.totalItems = 0,
    this.firstItemName,
    this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var itemsList = <OrderItemModel>[];
    if (json['items'] != null && json['items'] is List) {
      itemsList = (json['items'] as List)
          .map((i) => OrderItemModel.fromJson(i))
          .toList();
    }

    return OrderModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      orderNumber: json['order_number'] ?? '',
      buyerId: json['buyer_id'] is int ? json['buyer_id'] : int.parse(json['buyer_id'].toString()),
      storeId: json['store_id'] is int ? json['store_id'] : int.parse(json['store_id'].toString()),
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      shippingFee: double.tryParse(json['shipping_fee'].toString()) ?? 0.0,
      grandTotal: double.tryParse(json['grand_total'].toString()) ?? 0.0,
      status: json['status'] ?? 'menunggu',
      shippingAddress: json['shipping_address'] ?? '',
      notes: json['notes'],
      createdAt: json['created_at'] ?? '',
      storeName: json['store_name'],
      buyerName: json['buyer_name'],
      buyerPhone: json['buyer_phone'],
      totalItems: json['total_items'] is int ? json['total_items'] : int.tryParse(json['total_items'].toString()) ?? 0,
      firstItemName: json['first_item_name'],
      items: itemsList,
    );
  }
}

class OrderItemModel {
  final int id;
  final int? productId;
  final String productName;
  final double price;
  final int quantity;
  final double subtotal;
  final String? imageUrl;

  OrderItemModel({
    required this.id,
    this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
    this.imageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      productId: json['product_id'] != null ? int.tryParse(json['product_id'].toString()) : null,
      productName: json['product_name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      quantity: json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity'].toString()) ?? 1,
      subtotal: double.tryParse(json['subtotal'].toString()) ?? 0.0,
      imageUrl: json['image_url'],
    );
  }
}


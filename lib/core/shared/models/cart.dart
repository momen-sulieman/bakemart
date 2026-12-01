import 'package:bakemart/core/shared/models/product_model.dart';
import 'package:bakemart/core/shared/models/storage_process_model.dart';
import 'bakery_model.dart';

class Cart {
  final Map<String, BakeryModel> bakeries;
  final Map<String, ProductModel> products;
  final Map<String, int> quantities;
  final Map<String, StorageProcessModel> items;
  final double deliveryFee;
  final double orderPrice;
  final double userLat;
  final double userLng;
  final String? street;
  final String? building;
  final String? apartment;

  Cart({
    Map<String, BakeryModel>? bakeries,
    Map<String, ProductModel>? products,
    Map<String, int>? quantities,
    Map<String, StorageProcessModel>? items,
    this.deliveryFee = 0.0,
    this.orderPrice = 0.0,
    this.userLat = 0.0,
    this.userLng = 0.0,
    this.street,
    this.building,
    this.apartment,
  })  : bakeries = Map.unmodifiable(bakeries ?? {}),
        products = Map.unmodifiable(products ?? {}),
        quantities = Map.unmodifiable(quantities ?? {}),
        items = Map.unmodifiable(items ?? {});

  static String itemKey(String productId, String branchId) =>
      '$productId::$branchId';
  static String storageItemKey(String ownerId, String branchId, String item) =>
      '$ownerId::$branchId::$item';

  bool get isEmpty => products.isEmpty && items.isEmpty;
  List<({double lat, double lng})> get storagesLocations {
    final seen = <String>{};
    final uniqueLocations = <({double lat, double lng})>[];

    for (final item in items.values) {
      final locationKey = '${item.storageLat},${item.storageLng}';
      if (seen.add(locationKey)) {
        uniqueLocations.add((lat: item.storageLat, lng: item.storageLng));
      }
    }

    return uniqueLocations;
  }
  double get totalBill {
    return deliveryFee+orderPrice;
  }
  Cart copyWith({
    Map<String, BakeryModel>? bakeries,
    Map<String, ProductModel>? products,
    Map<String, int>? quantities,
    Map<String, StorageProcessModel>? items,
    double? deliveryFee,
    double? orderPrice,
    double? userLat,
    double? userLng,
    String? street,
    String? building,
    String? apartment,
  }) {
    return Cart(
      bakeries: bakeries != null ? Map.from(bakeries) : this.bakeries,
      products: products != null ? Map.from(products) : this.products,
      quantities: quantities != null ? Map.from(quantities) : this.quantities,
      items: items != null ? Map.from(items) : this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      orderPrice: orderPrice ?? this.orderPrice,
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      street: street ?? this.street,
      building: building ?? this.building,
      apartment: apartment ?? this.apartment,
    );
  }
}
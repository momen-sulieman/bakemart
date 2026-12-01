import 'package:bakemart/core/shared/models/packing_model.dart';

import '../../utils/enums/storage_item_columns.dart';

class StorageItemModel {
  final String id;
  final String nameEn;
  final String nameAr;
  final List<PackingModel>? quantity;
  final int? cardNumber;
  final List<PackingModel> packings;
  final bool enabled;
  final bool hasImage;

  const StorageItemModel({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    this.quantity,
    this.cardNumber,
    this.packings = const [],
    this.enabled = true,
    this.hasImage = false,
  });

  factory StorageItemModel.fromJson(Map<String, dynamic> json) {
    return StorageItemModel(
      id: json[StorageItemColumns.id] as String? ?? '',
      nameEn: json[StorageItemColumns.nameEn] as String? ?? '',
      nameAr: json[StorageItemColumns.nameAr] as String? ?? '',
      quantity: json[StorageItemColumns.quantity] != null
          ? (json[StorageItemColumns.quantity] as List<dynamic>)
          .map((e) => PackingModel.fromJson(e as Map<String, dynamic>))
          .toList()
          : null,
      cardNumber: (json[StorageItemColumns.cardNumber] as num?)?.toInt(),
      packings:
      (json[StorageItemColumns.packings] as List<dynamic>?)
          ?.map((e) => PackingModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      enabled: json[StorageItemColumns.enabled] as bool? ?? true,
      hasImage: json[StorageItemColumns.hasImage] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      StorageItemColumns.id: id,
      StorageItemColumns.nameEn: nameEn,
      StorageItemColumns.nameAr: nameAr,
      if (quantity != null && quantity!.isNotEmpty)
        StorageItemColumns.quantity: quantity!.map((e) => e.toJson()).toList(),
      if (cardNumber != null) StorageItemColumns.cardNumber: cardNumber,
      if (packings.isNotEmpty)
        StorageItemColumns.packings: packings.map((e) => e.toJson()).toList(),
      StorageItemColumns.enabled: enabled,
      StorageItemColumns.hasImage: hasImage,
    };
  }

  StorageItemModel copyWith({
    String? id,
    String? nameEn,
    String? nameAr,
    List<PackingModel>? quantity,
    int? cardNumber,
    List<PackingModel>? packings,
    bool? enabled,
    bool? hasImage,
  }) {
    return StorageItemModel(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      quantity: quantity ?? this.quantity,
      cardNumber: cardNumber ?? this.cardNumber,
      packings: packings ?? this.packings,
      enabled: enabled ?? this.enabled,
      hasImage: hasImage ?? this.hasImage,
    );
  }
}
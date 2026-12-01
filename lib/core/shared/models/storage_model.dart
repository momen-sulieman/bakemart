import 'package:bakemart/core/shared/models/storage_item_model.dart';

import '../../utils/enums/storages_table_columns.dart';

class StorageModel {
  final String? ownerId;
  final String? bakeryId;
  final String branchId;
  final String? branchName;
  final int? branchNumber;
  final String? storageName;
  final double? storageLat;
  final double? storageLng;
  final List<StorageItemModel> items;
  final bool verified;

  const StorageModel({
    this.ownerId,
    this.bakeryId,
    required this.branchId,
    this.branchName,
    this.branchNumber,
    this.storageName,
    this.storageLat,
    this.storageLng,
    this.items = const [],
    this.verified = false,
  });

  StorageModel copyWith({
    String? ownerId,
    String? bakeryId,
    String? branchId,
    String? branchName,
    int? branchNumber,
    String? storageName,
    double? storageLat,
    double? storageLng,
    List<StorageItemModel>? items,
    bool? verified,
  }) {
    return StorageModel(
      ownerId: ownerId ?? this.ownerId,
      bakeryId: bakeryId ?? this.bakeryId,
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      branchNumber: branchNumber ?? this.branchNumber,
      storageName: storageName ?? this.storageName,
      storageLat: storageLat ?? this.storageLat,
      storageLng: storageLng ?? this.storageLng,
      items: items ?? this.items,
      verified: verified ?? this.verified,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (ownerId != null) StoragesTableColumns.ownerId: ownerId,
      if (bakeryId != null) StoragesTableColumns.bakeryId: bakeryId,
      StoragesTableColumns.branchId: branchId,
      if (branchName != null) StoragesTableColumns.branchName: branchName,
      if (branchNumber != null) StoragesTableColumns.branchNumber: branchNumber,
      if (storageName != null) StoragesTableColumns.storageName: storageName,
      if (storageLat != null) StoragesTableColumns.storageLat: storageLat,
      if (storageLng != null) StoragesTableColumns.storageLng: storageLng,
      StoragesTableColumns.items: items.map((x) => x.toJson()).toList(),
      StoragesTableColumns.verified: verified,
    };
  }

  factory StorageModel.fromJson(Map<String, dynamic> json) {
    return StorageModel(
      ownerId: json[StoragesTableColumns.ownerId]?.toString(),
      bakeryId: json[StoragesTableColumns.bakeryId]?.toString(),
      branchId: json[StoragesTableColumns.branchId]?.toString() ?? '',
      branchName: json[StoragesTableColumns.branchName]?.toString(),
      branchNumber: (json[StoragesTableColumns.branchNumber] as num?)?.toInt(),
      storageName: json[StoragesTableColumns.storageName]?.toString(),
      storageLat: (json[StoragesTableColumns.storageLat] as num?)?.toDouble(),
      storageLng: (json[StoragesTableColumns.storageLng] as num?)?.toDouble(),
      items: (json[StoragesTableColumns.items] as List<dynamic>?)
          ?.map((x) => StorageItemModel.fromJson(x as Map<String, dynamic>))
          .toList() ??
          [],
      verified: json[StoragesTableColumns.verified] as bool? ?? false,
    );
  }
}
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import '../../utils/enums/storage_process_table_columns.dart';

class StorageProcessModel {
  final String ownerId;
  final String branchId;
  final String item;
  final StorageItemModel data;
  final bool sell;
  final double storageLat;
  final double storageLng;
  final DateTime? date;

  const StorageProcessModel({
    required this.ownerId,
    required this.branchId,
    required this.item,
    required this.data,
    required this.sell,
    required this.storageLat,
    required this.storageLng,
    this.date,
  });

  factory StorageProcessModel.fromJson(Map<String, dynamic> json) {
    return StorageProcessModel(
      ownerId: json[StorageProcessTableColumns.ownerId]?.toString() ?? '',
      branchId: json[StorageProcessTableColumns.branchId]?.toString() ?? '',
      item: json[StorageProcessTableColumns.item]?.toString() ?? '',
      data: StorageItemModel.fromJson(
        json[StorageProcessTableColumns.data] as Map<String, dynamic>,
      ),
      sell: json[StorageProcessTableColumns.sell] as bool? ?? false,
      storageLat: (json[StorageProcessTableColumns.storageLat] as num? ?? 0.0).toDouble(),
      storageLng: (json[StorageProcessTableColumns.storageLng] as num? ?? 0.0).toDouble(),
      date: json[StorageProcessTableColumns.date] != null
          ? DateTime.tryParse(json[StorageProcessTableColumns.date] as String)?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      StorageProcessTableColumns.ownerId: ownerId,
      StorageProcessTableColumns.branchId: branchId,
      StorageProcessTableColumns.item: item,
      StorageProcessTableColumns.data: data.toJson(),
      StorageProcessTableColumns.sell: sell,
      StorageProcessTableColumns.storageLat: storageLat,
      StorageProcessTableColumns.storageLng: storageLng,
      if (date != null) StorageProcessTableColumns.date: date!.toUtc().toIso8601String(),
    };
  }

  StorageProcessModel copyWith({
    String? ownerId,
    String? branchId,
    String? item,
    StorageItemModel? data,
    bool? sell,
    double? storageLat,
    double? storageLng,
    DateTime? date,
  }) {
    return StorageProcessModel(
      ownerId: ownerId ?? this.ownerId,
      branchId: branchId ?? this.branchId,
      item: item ?? this.item,
      data: data ?? this.data,
      sell: sell ?? this.sell,
      storageLat: storageLat ?? this.storageLat,
      storageLng: storageLng ?? this.storageLng,
      date: date ?? this.date,
    );
  }
}
import '../../utils/enums/packing_columns.dart';

class PackingModel {
  final String biggerUnit;
  final String smallerUnit;
  final double? quantity;
  final int smallPerBig;
  final double? price;
  final double? weight;

  const PackingModel({
    required this.biggerUnit,
    required this.smallerUnit,
    this.quantity,
    required this.smallPerBig,
    this.price,
    this.weight,
  });

  factory PackingModel.fromJson(Map<String, dynamic> json) {
    return PackingModel(
      biggerUnit: json[PackingColumns.biggerUnit] as String? ?? '',
      smallerUnit: json[PackingColumns.smallerUnit] as String? ?? '',
      quantity: (json[PackingColumns.quantity] as num?)?.toDouble(),
      smallPerBig: (json[PackingColumns.smallPerBig] as num?)?.toInt() ?? 0,
      price: (json[PackingColumns.price] as num?)?.toDouble(),
      weight: (json[PackingColumns.weight] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    PackingColumns.biggerUnit: biggerUnit,
    PackingColumns.smallerUnit: smallerUnit,
    if (quantity != null) PackingColumns.quantity: quantity,
    PackingColumns.smallPerBig: smallPerBig,
    if (price != null) PackingColumns.price: price,
    if (weight != null) PackingColumns.weight: weight,
  };

  PackingModel copyWith({
    String? biggerUnit,
    String? smallerUnit,
    double? quantity,
    int? smallPerBig,
    double? price,
    double? weight,
  }) {
    return PackingModel(
      biggerUnit: biggerUnit ?? this.biggerUnit,
      smallerUnit: smallerUnit ?? this.smallerUnit,
      quantity: quantity ?? this.quantity,
      smallPerBig: smallPerBig ?? this.smallPerBig,
      price: price ?? this.price,
      weight: weight ?? this.weight,
    );
  }
}
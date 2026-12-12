import 'package:bakemart/core/shared/models/packing_model.dart';

import '../../../../../../../core/shared/models/storage_item_model.dart';
import '../../../../../../../core/shared/models/storage_model.dart';
import '../../../../../../../core/utils/constants/constant_images.dart';
import '../../../../../../../core/utils/enums/storage_items.dart';

class StorageHelper {
  static const int baseFlourDeduction = 50000;

  static final List<String> allItems = [
    for (final group in groups) ...group.items,
  ];

  static int cardNumberOf(String itemName) => allItems.indexOf(itemName);

  static const List<String> _flours = [
    StorageItems.fineWheat,
    StorageItems.wholeWheat,
    StorageItems.corn,
    StorageItems.oats,
    StorageItems.barley,
    StorageItems.semolina,
  ];
  static bool isGramPack(PackingModel p) =>
      p.smallerUnit.trim().toLowerCase() == 'g';

  static bool hasGramStock(StorageItemModel? stored) =>
      (stored?.quantity ?? const <PackingModel>[]).any(
            (p) => isGramPack(p) && (p.weight ?? 0) > 0,
      );

  static double? unitWeightOf(
      PackingModel stocked,
      List<PackingModel> references,
      ) {
    for (final PackingModel r in references) {
      if (_samePacking(r, stocked) && r.weight != null && r.weight! > 0) {
        return r.weight;
      }
    }
    return null;
  }

  static int? lightestGramIndex(
      List<PackingModel> stock,
      List<PackingModel> references,
      ) {
    int? best;
    double bestUnit = double.infinity;
    for (final bool availableOnly in const [true, false]) {
      for (int j = 0; j < stock.length; j++) {
        final PackingModel p = stock[j];
        if (!isGramPack(p) || p.weight == null) continue;
        if (availableOnly && p.weight! <= 0) continue;
        final double unit = unitWeightOf(p, references) ?? double.infinity;
        if (best == null || unit < bestUnit) {
          best = j;
          bestUnit = unit;
        }
      }
      if (best != null) return best;
    }
    return null;
  }

  static int wholePacks(PackingModel p, List<PackingModel> references) {
    final double? unit = isGramPack(p) && p.weight != null
        ? unitWeightOf(p, references)
        : null;
    final double value = unit == null ? (p.quantity ?? 0) : p.weight! / unit;
    final int whole = (value.abs() + 1e-9).floor();
    return value < 0 ? -whole : whole;
  }

  static double leftoverGrams(StorageItemModel item) {
    final List<PackingModel> stock = item.quantity ?? const <PackingModel>[];
    final int? i = lightestGramIndex(stock, item.packings);
    if (i == null) return 0;
    final PackingModel p = stock[i];
    final double? unit = unitWeightOf(p, item.packings);
    if (unit == null) return 0;
    final double rest = p.weight! - wholePacks(p, item.packings) * unit;
    return rest.abs() < 0.005 ? 0 : rest;
  }

  static StorageModel deductGrams(
      StorageModel storage,
      Map<String, double> gramsByItemId,
      List<StorageItemModel> catalog,
      ) {
    if (gramsByItemId.isEmpty) return storage;
    final List<StorageItemModel> items = List<StorageItemModel>.from(
      storage.items,
    );
    for (int i = 0; i < items.length; i++) {
      final StorageItemModel item = items[i];
      final double grams = gramsByItemId[item.id] ?? 0;
      if (grams <= 0) continue;
      final List<PackingModel> stock = List<PackingModel>.from(
        item.quantity ?? const <PackingModel>[],
      );
      final List<PackingModel> references = [
        ...item.packings,
        for (final StorageItemModel c in catalog)
          if (c.id == item.id) ...c.packings,
      ];
      final int? target = lightestGramIndex(stock, references);
      if (target == null) continue;
      final PackingModel p = stock[target];
      final double newWeight = p.weight! - grams;
      final double? unit = unitWeightOf(p, references);
      stock[target] = p.copyWith(
        weight: newWeight,
        quantity: unit == null
            ? p.quantity
            : double.parse((newWeight / unit).toStringAsFixed(2)),
      );
      items[i] = item.copyWith(quantity: stock);
    }
    return storage.copyWith(items: items);
  }


  /// Returns the [StorageItemModel] for the requested item name.
  /// Defaults to a zero-quantity and zero-price item if null or not found.
  static StorageItemModel getItemValue(StorageModel storage, String itemName) {
    return getItemModel(storage, itemName) ??
        const StorageItemModel(id: '',nameEn: '', nameAr: '');
  }
  static StorageModel addItemQuantity(
      StorageModel storage,
      StorageItemModel item,
      PackingModel packing,
      double amount,
      ) {
    final double? addedWeight = packing.weight == null
        ? null
        : packing.weight! * amount;
    final List<StorageItemModel> items = List<StorageItemModel>.from(
      storage.items,
    );
    final int itemIndex = items.indexWhere((i) => i.id == item.id);
    if (itemIndex == -1) {
      items.add(
        item.copyWith(
          quantity: [packing.copyWith(quantity: amount, weight: addedWeight)],
        ),
      );
      return storage.copyWith(items: items);
    }
    final StorageItemModel current = items[itemIndex];
    final List<PackingModel> quantities = List<PackingModel>.from(
      current.quantity ?? [],
    );
    final int packingIndex = quantities.indexWhere(
          (q) => _samePacking(q, packing),
    );
    if (packingIndex == -1) {
      quantities.add(packing.copyWith(quantity: amount, weight: addedWeight));
    } else {
      final PackingModel q = quantities[packingIndex];
      quantities[packingIndex] = q.copyWith(
        quantity: (q.quantity ?? 0) + amount,
        weight: addedWeight == null ? null : (q.weight ?? 0) + addedWeight,
      );
    }
    items[itemIndex] = current.copyWith(quantity: quantities);
    return storage.copyWith(items: items);
  }


  static double _catalogUnitWeight(
      PackingModel stocked,
      List<PackingModel> references,
      ) {
    for (final PackingModel r in references) {
      if (_samePacking(r, stocked) && r.weight != null) return r.weight!;
    }
    return double.infinity;
  }

  static StorageItemModel? getItemModel(StorageModel storage, String itemName) {
    final int card = cardNumberOf(itemName);
    if (card == -1) return null;
    return storage.items.where((i) => i.cardNumber == card).firstOrNull;
  }
  static bool _samePacking(PackingModel a, PackingModel b) =>
      a.biggerUnit == b.biggerUnit &&
          a.smallerUnit == b.smallerUnit &&
          a.smallPerBig == b.smallPerBig;

//Todo review(updateItemValue/getItemValue)
  static StorageModel updateItemValue(
      StorageModel storage,
      String itemName,
      int addedAmount, {
        double? newPrice,
      }) {
    final currentItem = getItemValue(storage, itemName);
    return StorageModel(branchId: "");
  }

  static String getItemImage(String itemName) {
    switch (itemName) {
      case StorageItems.fineWheat:
        return ConstantImages.fineWheat;
      case StorageItems.wholeWheat:
        return ConstantImages.wholeWheat;
      case StorageItems.barley:
        return ConstantImages.barley;
      case StorageItems.semolina:
        return ConstantImages.semolina;
      case StorageItems.phyllo:
        return ConstantImages.phylloDough;
      case StorageItems.corn:
        return ConstantImages.corn;
      case StorageItems.oats:
        return ConstantImages.oats;
      case StorageItems.yeast:
        return ConstantImages.yeast;
      case StorageItems.sugar:
        return ConstantImages.sugar;
      case StorageItems.salt:
        return ConstantImages.salt;
      case StorageItems.eggs:
        return ConstantImages.egg;
      case StorageItems.oil:
        return ConstantImages.oil;
      case StorageItems.ghee:
        return ConstantImages.ghee;
      case StorageItems.butter:
        return ConstantImages.butter;
      case StorageItems.sesame:
        return ConstantImages.sesame;
      case StorageItems.blackSeeds:
        return ConstantImages.blackSeeds;
      case StorageItems.fennel:
        return ConstantImages.fennel;
      case StorageItems.anise:
        return ConstantImages.anise;
      case StorageItems.mahlab:
        return ConstantImages.mahlab;
      case StorageItems.cinnamon:
        return ConstantImages.cinnamon;
      case StorageItems.chia:
        return ConstantImages.chia;
      case StorageItems.flax:
        return ConstantImages.flax;
      case StorageItems.gardenCress:
        return ConstantImages.gardenCress;
      case StorageItems.pumpkinSeeds:
        return ConstantImages.pumpkinSeeds;
      case StorageItems.turmeric:
        return ConstantImages.turmeric;
      case StorageItems.hummus:
        return ConstantImages.hummus;
      case StorageItems.chocolate:
        return ConstantImages.chocolate;
      case StorageItems.cashew:
        return ConstantImages.cashews;
      case StorageItems.pistachio:
        return ConstantImages.pistachios;
      case StorageItems.peanut:
        return ConstantImages.peanuts;
      case StorageItems.almond:
        return ConstantImages.almond;
      case StorageItems.walnut:
        return ConstantImages.walnut;
      case StorageItems.hazelnut:
        return ConstantImages.hazelnut;
      case StorageItems.raisin:
        return ConstantImages.raisin;
      case StorageItems.olives:
        return ConstantImages.olive;
      case StorageItems.blackMolasses:
        return ConstantImages.blackMolasses;
      case StorageItems.jelly:
        return ConstantImages.jelly;
      case StorageItems.jam:
        return ConstantImages.jam;
      case StorageItems.lotus:
        return ConstantImages.lotus;
      case StorageItems.whiteCheese:
        return ConstantImages.whiteCheese;
      case StorageItems.roumyCheese:
        return ConstantImages.roumyCheese;
      case StorageItems.istanbouliCheese:
        return ConstantImages.istanbouliCheese;
      case StorageItems.milk:
        return ConstantImages.milk;
      case StorageItems.vanilla:
        return ConstantImages.vanilla;
      case StorageItems.datePaste:
        return ConstantImages.datePaste;
      case StorageItems.mozzarella:
        return ConstantImages.mozzarella;
      case StorageItems.milkPowder:
        return ConstantImages.milkPowder;
      case StorageItems.whippingCream:
        return ConstantImages.whippingCream;
      case StorageItems.condensedMilk:
        return ConstantImages.condensedMilk;
      case StorageItems.malban:
        return ConstantImages.malban;
      case StorageItems.custard:
        return ConstantImages.custard;
      case StorageItems.cocoa:
        return ConstantImages.cocoaPowder;
      case StorageItems.coconutPowder:
        return ConstantImages.coconutPowder;
      default:
        return ConstantImages.powder;
    }
  }

  static const List<({String title, List<String> items})> groups = [
    (
    title: 'storageFlours',
    items: [
      StorageItems.fineWheat,
      StorageItems.wholeWheat,
      StorageItems.corn,
      StorageItems.oats,
      StorageItems.barley,
      StorageItems.semolina,
    ],
    ),
    (
    title: 'storageBasics',
    items: [
      StorageItems.yeast,
      StorageItems.salt,
      StorageItems.sugar,
      StorageItems.eggs,
      StorageItems.bakingPowder,
      StorageItems.bakingSoda,
      StorageItems.conditioner,
      StorageItems.vanilla,
      StorageItems.spongeMix,
      StorageItems.basbousaMix,
      StorageItems.whippingCream,
    ],
    ),
    (
    title: 'storageFats',
    items: [StorageItems.ghee, StorageItems.oil, StorageItems.butter],
    ),
    (
    title: 'storageDairy',
    items: [
      StorageItems.milk,
      StorageItems.milkPowder,
      StorageItems.condensedMilk,
    ],
    ),
    (
    title: 'storageSeeds',
    items: [
      StorageItems.sesame,
      StorageItems.blackSeeds,
      StorageItems.fennel,
      StorageItems.anise,
      StorageItems.mahlab,
      StorageItems.cinnamon,
      StorageItems.chia,
      StorageItems.flax,
      StorageItems.gardenCress,
      StorageItems.pumpkinSeeds,
      StorageItems.turmeric,
      StorageItems.hummus,
      StorageItems.grains,
    ],
    ),
    (
    title: 'storageSweets',
    items: [
      StorageItems.chocolate,
      StorageItems.datePaste,
      StorageItems.malban,
      StorageItems.custard,
      StorageItems.cocoa,
      StorageItems.coconutPowder,
      StorageItems.blackMolasses,
      StorageItems.jelly,
      StorageItems.jam,
      StorageItems.lotus,
      StorageItems.dessertToppings,
      StorageItems.sprinkles,
      StorageItems.fondant,
      StorageItems.candiedFruits,
      StorageItems.biscuits,
    ],
    ),
    (
    title: 'storageSavories',
    items: [
      StorageItems.whiteCheese,
      StorageItems.roumyCheese,
      StorageItems.istanbouliCheese,
      StorageItems.mozzarella,
      StorageItems.olives,
      StorageItems.coldCuts,
      StorageItems.tomatoPaste,
      StorageItems.zaatar,
      StorageItems.soySauce,
      StorageItems.creamCheese,
    ],
    ),
    (
    title: 'storageNuts',
    items: [
      StorageItems.peanut,
      StorageItems.cashew,
      StorageItems.almond,
      StorageItems.pistachio,
      StorageItems.walnut,
      StorageItems.hazelnut,
      StorageItems.raisin,
    ],
    ),
    (
    title: 'storagePastryBases',
    items: [
      StorageItems.konafa,
      StorageItems.qatayef,
      StorageItems.phyllo,
    ],
    ),
    (
    title: 'storageFlavorings',
    items: [
      StorageItems.kahkEssence,
      StorageItems.foodColor,
      StorageItems.citricAcid,
    ],
    ),
    (
    title: 'storageStarches',
    items: [
      StorageItems.cornStarch,
      StorageItems.sahlab,
      StorageItems.gelatin,
    ],
    ),
    (
    title: 'storageSyrups',
    items: [
      StorageItems.honey,
      StorageItems.invertSyrup,
      StorageItems.glucoseSyrup,
    ],
    ),
  ];

  static const String allDivision = 'all';

  static List<String> get divisions => [
    allDivision,
    for (final group in groups) group.title,
  ];

  static bool isFlour(String itemName) {
    return _flours.contains(itemName);
  }
}
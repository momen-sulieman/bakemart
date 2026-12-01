import 'package:bakemart/core/shared/models/packing_model.dart';

import '../../../../../../../core/shared/models/recipe_model.dart';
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

  static StorageModel deductRecipeFromStorage({
    required StorageModel currentStorage,
    required RecipeModel recipe,
    required int numberOfBatches,
  }) {
    StorageItemModel? subtract(
        StorageItemModel? currentItem,
        int? recipeAmount,
        ) {
      if (recipeAmount == null || recipeAmount <= 0) return currentItem;
      final StorageItemModel base =
          currentItem ?? const StorageItemModel(id: '', nameEn: '', nameAr: '');
      return base.copyWith(
      );
    }

    final String selectedFlour = recipe.flourType.trim();
    final String flour = _flours.contains(selectedFlour)
        ? selectedFlour
        : StorageItems.fineWheat;

    final StorageModel afterFlour = updateItemValue(
      currentStorage,
      flour,
      -(numberOfBatches * baseFlourDeduction),
    );
    return StorageModel(branchId: "");
  }

  /// Returns the [StorageItemModel] for the requested item name.
  /// Defaults to a zero-quantity and zero-price item if null or not found.
  static StorageItemModel getItemValue(StorageModel storage, String itemName) {
    return getItemModel(storage, itemName) ??
        const StorageItemModel(id: '',nameEn: '', nameAr: '');
  }

  static StorageItemModel? getItemModel(StorageModel storage, String itemName) {
    return null;
  }
  static bool _samePacking(PackingModel a, PackingModel b) =>
      a.biggerUnit == b.biggerUnit &&
          a.smallerUnit == b.smallerUnit &&
          a.smallPerBig == b.smallPerBig;

  static StorageModel addItemQuantity(
      StorageModel storage,
      StorageItemModel item,
      PackingModel packing,
      double amount,
      ) {
    final List<StorageItemModel> items = List<StorageItemModel>.from(
      storage.items,
    );
    final int itemIndex = items.indexWhere((i) => i.id == item.id);
    if (itemIndex == -1) {
      items.add(item.copyWith(quantity: [packing.copyWith(quantity: amount)]));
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
      quantities.add(packing.copyWith(quantity: amount));
    } else {
      quantities[packingIndex] = quantities[packingIndex].copyWith(
        quantity: (quantities[packingIndex].quantity ?? 0) + amount,
      );
    }
    items[itemIndex] = current.copyWith(quantity: quantities);
    return storage.copyWith(items: items);
  }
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
import 'dart:async';

import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/bakery_model.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/features/home/tabs/bakery_tab/tabs/bakery_storage/data/storage_repo.dart';

import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../../core/shared/models/packing_model.dart';
import '../../../../../../../../core/shared/models/storage_helper.dart';
import '../../../../logic/bakery_tab_cubit/bakery_tab_cubit.dart';

part 'storage_state.dart';

class StorageCubit extends Cubit<StorageState> {
  final StorageRepo _repo;
  final BakeryTabCubit _bakeryTabCubit;
  late final StreamSubscription _bakerySubscription;

  StorageCubit(this._repo, this._bakeryTabCubit) : super(StorageLoading()) {
    getStorage();
    _bakerySubscription = _bakeryTabCubit.stream.listen((_) {
      if (!isClosed) getStorage();
    });
  }

  bool inputValidity = false;
  String storageViewedBranch = "";
  List<StorageItemModel> allItems = [];
  StorageModel storage = StorageModel(bakeryId: "", branchId: "");

  List<BakeryModel> get branches => _bakeryTabCubit.bakeries;

  final Map<String, bool> _expandedGroups = {};

  bool isGroupExpanded(String group) => _expandedGroups[group] ?? true;

  bool get anyExpanded =>
      StorageHelper.groups.any((group) => isGroupExpanded(group.title));
  bool addMode = false;

  void setAddMode(bool value) {
    if (addMode == value) return;
    addMode = value;
    emit(StorageSucces(storage, inputValidity: inputValidity));
  }
  static bool hasStock(StorageItemModel i) =>
      (i.quantity ?? <PackingModel>[]).any((p) => (p.quantity ?? 0) > 0);

  bool cardHasStock(String itemName) {
    final int card = StorageHelper.cardNumberOf(itemName);
    return storage.items.any((i) => i.cardNumber == card && hasStock(i));
  }

  List<String> visibleItems(List<String> itemNames) {
    if (deficitOnly) return itemNames.where(cardHasDeficit).toList();
    if (addMode) return itemNames;
    return itemNames.where(cardHasStock).toList();
  }

  bool groupHasVisible(List<String> itemNames) =>
      visibleItems(itemNames).isNotEmpty;

  void groupExpansionChanged(String group, bool expanded) {
    _expandedGroups[group] = expanded;
    emit(StorageSucces(storage, inputValidity: inputValidity));
  }

  Future<void> addToStorage({
    required StorageItemModel item,
    required PackingModel packing,
    required double amount,
  }) async {
    await _bakeryTabCubit.loadStorage();
    final StorageModel? latest = _bakeryTabCubit.storages.firstWhereOrNull(
          (storageItem) => storageItem.branchId == storageViewedBranch,
    );
    if (latest == null) {
      emit(StorageFailure("Storage not found"));
      return;
    }
    final StorageModel updatedStorage = StorageHelper.addItemQuantity(
      latest,
      item,
      packing,
      amount,
    );
    final updateResponse = await _repo.updateStorage(updatedStorage);
    if (updateResponse is SuccessResponse<bool>) {
      await _bakeryTabCubit.loadStorage();
      inputValidity = false;
      getStorage();
    } else {
      emit(StorageFailure((updateResponse as FailureResponse).error));
    }
  }

  void toggleAll() {
    final bool shouldExpand = !anyExpanded;
    for (final group in StorageHelper.groups) {
      _expandedGroups[group.title] = shouldExpand;
    }
    emit(StorageSucces(storage, inputValidity: inputValidity));
  }

  Future<void> getStorage() async {
    final List<BakeryModel> allBranches = _bakeryTabCubit.bakeries;
    final List<StorageModel> allStorages = _bakeryTabCubit.storages;
    if (!allBranches.any((branch) => branch.branchId == storageViewedBranch)) {
      storageViewedBranch = allBranches.isNotEmpty
          ? allBranches.first.branchId
          : "";
    }
    final StorageModel? viewedStorage = allStorages.firstWhereOrNull(
          (item) => item.branchId == storageViewedBranch,
    );
    if (viewedStorage != null) storage = viewedStorage;
    emit(StorageSucces(storage, inputValidity: inputValidity));
    if (allItems.isEmpty) {
      final ResponseResult<List<StorageItemModel>> itemsResponse = await _repo
          .fetchAllItems();
      if (itemsResponse is SuccessResponse<List<StorageItemModel>>) {
        allItems = itemsResponse.data;
      }
    }
  }

  void storageBranchChanged(String branchId) {
    storageViewedBranch = branchId;
    inputValidity = false;
    getStorage();
  }

  void inputValidityTrue() {
    inputValidity = true;
    emit(StorageSucces(storage, inputValidity: inputValidity));
  }

  void inputValidityFalse() {
    inputValidity = false;
    emit(StorageSucces(storage, inputValidity: inputValidity));
  }
  bool deficitOnly = false;

  static bool isDeficit(PackingModel p) => (p.quantity ?? 0) < 0;

  static bool itemHasDeficit(StorageItemModel i) =>
      (i.quantity ?? <PackingModel>[]).any(isDeficit);

  bool cardHasDeficit(String itemName) {
    final int card = StorageHelper.cardNumberOf(itemName);
    return storage.items.any((i) => i.cardNumber == card && itemHasDeficit(i));
  }

  bool groupHasDeficit(List<String> itemNames) =>
      itemNames.any(cardHasDeficit);


  void setDeficit(bool value) {
    if (deficitOnly == value) return;
    deficitOnly = value;
    emit(StorageSucces(storage, inputValidity: inputValidity));
  }



  @override
  Future<void> close() {
    _bakerySubscription.cancel();
    return super.close();
  }
}
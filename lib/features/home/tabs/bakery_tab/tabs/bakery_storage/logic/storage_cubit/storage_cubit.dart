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

  @override
  Future<void> close() {
    _bakerySubscription.cancel();
    return super.close();
  }
}
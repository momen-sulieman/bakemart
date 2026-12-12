import 'dart:convert';

import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/bakery_model.dart';
import 'package:bakemart/core/shared/models/packing_model.dart';
import 'package:bakemart/core/shared/models/product_model.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/models/user_model.dart';
import 'package:bakemart/features/administration/data/administration_repo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

part 'administration_state.dart';

enum PackingField { biggerUnit, smallPerBig, smallerUnit, price, weight }

class AdministrationCubit extends Cubit<AdministrationState> {
  final AdministrationRepo _repo;

  AdministrationCubit(this._repo) : super(AdministrationInitial()) {
    init();
  }

  List<StorageItemModel> allItems = [];
  List<StorageItemModel> editableAllItems = [];
  List<UserModel> pendingUsers = [];
  List<BakeryModel> pendingBakeries = [];
  List<StorageModel> pendingMarkets = [];
  List<String> bakeriesIds = [];
  List<ProductModel> bakeriesProducts = [];

  final Map<String, TextEditingController> _nameControllers = {};
  final Map<String, TextEditingController> _packingControllers = {};
  final Map<String, TextEditingController> _cardNumberControllers = {};
  final Set<String> _updatedIds = {};
  final Set<String> savingItemIds = {};
  bool get hasUpdates => _updatedIds.isNotEmpty;
  int imageRevision = 0;
  bool get isSaving => savingItemIds.isNotEmpty;
  bool isItemUpdated(String id) => _updatedIds.contains(id);
  final ItemScrollController itemScrollController = ItemScrollController();
  bool _inputDiffers(StorageItemModel base) {
    if (nameControllerFor(base, english: true).text.trim() != base.nameEn.trim()) {
      return true;
    }
    if (nameControllerFor(base, english: false).text.trim() != base.nameAr.trim()) {
      return true;
    }
    final int? number = base.cardNumber;
    final String card = number == null || number < 0 ? '' : number.toString();
    if (cardNumberControllerFor(base).text.trim() != card) return true;
    final String prefix = '${base.id}|';
    for (final MapEntry<String, TextEditingController> entry
    in _packingControllers.entries) {
      if (!entry.key.startsWith(prefix)) continue;
      final List<String> parts = entry.key.split('|');
      final int index = int.parse(parts[1]);
      final PackingField field = PackingField.values.byName(parts[2]);
      final String expected = index < base.packings.length
          ? _text(_packingValue(base.packings[index], field))
          : '';
      if (entry.value.text.trim() != expected) return true;
    }
    return false;
  }

  void _syncUpdated(String id) {
    final int editableIndex = editableAllItems.indexWhere(
          (item) => item.id == id,
    );
    final int originalIndex = allItems.indexWhere((item) => item.id == id);
    if (editableIndex == -1 || originalIndex == -1) {
      _updatedIds.remove(id);
      return;
    }
    final StorageItemModel original = allItems[originalIndex];
    final bool dirty =
        jsonEncode(editableAllItems[editableIndex].toJson()) !=
            jsonEncode(original.toJson()) ||
            _inputDiffers(original);
    if (dirty) {
      _updatedIds.add(id);
    } else {
      _updatedIds.remove(id);
    }
  }

  void editItem(String id, {bool? enabled}) {
    final int index = editableAllItems.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final StorageItemModel current = editableAllItems[index];
    final String nameEn = nameControllerFor(current, english: true).text.trim();
    final String nameAr = nameControllerFor(current, english: false).text.trim();
    final StorageItemModel updated = current.copyWith(
      nameEn: nameEn.isNotEmpty ? nameEn : current.nameEn,
      nameAr: nameAr.isNotEmpty ? nameAr : current.nameAr,
      cardNumber:
      int.tryParse(cardNumberControllerFor(current).text) ??
          current.cardNumber,
      packings: _collectPackings(current),
      enabled: enabled ?? current.enabled,
    );
    final bool modelChanged =
        jsonEncode(updated.toJson()) != jsonEncode(current.toJson());
    final bool wasDirty = _updatedIds.contains(id);
    if (modelChanged) editableAllItems[index] = updated;
    _syncUpdated(id);
    if (modelChanged || wasDirty != _updatedIds.contains(id)) {
      emit(AdministrationSuccess());
    }
  }

  Future<bool> saveItem(String id) async {
    if (savingItemIds.contains(id) || !_updatedIds.contains(id)) return false;
    final int index = editableAllItems.indexWhere((item) => item.id == id);
    if (index == -1) return false;
    final StorageItemModel pending = editableAllItems[index];
    final int originalIndex = allItems.indexWhere((item) => item.id == id);
    if (originalIndex != -1 &&
        jsonEncode(pending.toJson()) ==
            jsonEncode(allItems[originalIndex].toJson())) {
      _resetControllers(pending);
      _syncUpdated(id);
      emit(AdministrationSuccess());
      return true;
    }
    savingItemIds.add(id);
    emit(AdministrationSuccess());
    final result = await _repo.updateItem(item: pending);
    if (isClosed) return false;
    savingItemIds.remove(id);
    final bool success = result is SuccessResponse<bool>;
    if (success) {
      final int savedIndex = allItems.indexWhere((item) => item.id == id);
      if (savedIndex != -1) allItems[savedIndex] = pending;
      _resetControllers(pending);
      _syncUpdated(id);
    }
    emit(AdministrationSuccess());
    return success;
  }

  Future<void> scrollToItem(String id) async {
    final int index = editableAllItems.indexWhere((item) => item.id == id);
    if (index == -1 || !itemScrollController.isAttached) return;
    await itemScrollController.scrollTo(
      index: index,
      alignment: 0.45,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  List<StorageItemModel> get updatedItems {
    final List<StorageItemModel> result = [];
    for (final String id in _updatedIds) {
      final int index = editableAllItems.indexWhere((item) => item.id == id);
      if (index != -1) result.add(editableAllItems[index]);
    }
    return result;
  }


  void _resetEditable() {
    final Map<String, StorageItemModel> pending = {};
    for (final String id in List.of(_updatedIds)) {
      final int index = editableAllItems.indexWhere((item) => item.id == id);
      if (index != -1) pending[id] = editableAllItems[index];
    }
    _updatedIds.clear();
    editableAllItems = [
      for (final StorageItemModel item in allItems) pending[item.id] ?? item,
    ];
    for (final String id in pending.keys) {
      _syncUpdated(id);
    }
  }

  List<PackingModel> _collectPackings(StorageItemModel item) {
    final List<PackingModel> result = [];
    for (int i = 0; i <= item.packings.length; i++) {
      final String bigger = packingControllerFor(
        item,
        i,
        PackingField.biggerUnit,
      ).text.trim();
      final String smaller = packingControllerFor(
        item,
        i,
        PackingField.smallerUnit,
      ).text.trim();
      final int? perBig = int.tryParse(
        packingControllerFor(item, i, PackingField.smallPerBig).text.trim(),
      );
      final double? price = double.tryParse(
        packingControllerFor(item, i, PackingField.price).text.trim(),
      );
      final double? weight = double.tryParse(
        packingControllerFor(item, i, PackingField.weight).text.trim(),
      );
      final bool complete =
          bigger.isNotEmpty &&
              smaller.isNotEmpty &&
              perBig != null &&
              price != null &&
              weight != null;
      if (complete) {
        result.add(
          PackingModel(
            biggerUnit: bigger,
            smallPerBig: perBig,
            smallerUnit: smaller,
            price: price,
            weight: weight,
          ),
        );
      } else if (i < item.packings.length) {
        result.add(item.packings[i]);
      }
    }
    return result;
  }

  void _resetControllers(StorageItemModel item) {
    nameControllerFor(item, english: true).text = item.nameEn;
    nameControllerFor(item, english: false).text = item.nameAr;
    final int? number = item.cardNumber;
    cardNumberControllerFor(item).text = number == null || number < 0
        ? ''
        : number.toString();
    final String prefix = '${item.id}|';
    for (final MapEntry<String, TextEditingController> entry
    in _packingControllers.entries) {
      if (!entry.key.startsWith(prefix)) continue;
      final List<String> parts = entry.key.split('|');
      final int index = int.parse(parts[1]);
      final PackingField field = PackingField.values.byName(parts[2]);
      entry.value.text = index < item.packings.length
          ? _text(_packingValue(item.packings[index], field))
          : '';
    }
  }

  bool _cancel(String id) {
    if (savingItemIds.contains(id)) return false;
    final int editableIndex = editableAllItems.indexWhere(
          (item) => item.id == id,
    );
    final int originalIndex = allItems.indexWhere((item) => item.id == id);
    if (editableIndex == -1 || originalIndex == -1) return false;
    final StorageItemModel original = allItems[originalIndex];
    editableAllItems[editableIndex] = original;
    _resetControllers(original);
    _updatedIds.remove(id);
    return true;
  }

  void cancelItem(String id) {
    if (_cancel(id)) emit(AdministrationSuccess());
  }

  void cancelAll() {
    bool changed = false;
    for (final String id in List.of(_updatedIds)) {
      if (_cancel(id)) changed = true;
    }
    if (changed) emit(AdministrationSuccess());
  }

  Future<void> saveAll() async {
    await Future.wait([
      for (final String id in List.of(_updatedIds)) saveItem(id),
    ]);
  }

  void _applyHasImage(List<StorageItemModel> list, String id, bool hasImage) {
    final int index = list.indexWhere((item) => item.id == id);
    if (index != -1) list[index] = list[index].copyWith(hasImage: hasImage);
  }

  Future<bool> setItemImage(String id, bool hasImage) async {
    final result = await _repo.setItemHasImage(
      itemId: id,
      hasImage: hasImage,
    );
    if (isClosed || result is! SuccessResponse<bool>) return false;
    _applyHasImage(allItems, id, hasImage);
    _applyHasImage(editableAllItems, id, hasImage);
    imageRevision++;
    emit(AdministrationSuccess());
    return true;
  }

  Future<bool> removeItemImage(StorageItemModel item) async {
    final result = await _repo.removeItemImage(itemId: item.id);
    if (result is! SuccessResponse<bool>) return false;
    return setItemImage(item.id, false);
  }

  TextEditingController cardNumberControllerFor(StorageItemModel item) {
    return _cardNumberControllers.putIfAbsent(item.id, () {
      final int? number = item.cardNumber;
      return TextEditingController(
        text: number == null || number < 0 ? '' : number.toString(),
      );
    });
  }

  TextEditingController nameControllerFor(
      StorageItemModel item, {
        required bool english,
      }) {
    return _nameControllers.putIfAbsent(
      '${item.id}|${english ? 'en' : 'ar'}',
          () => TextEditingController(text: english ? item.nameEn : item.nameAr),
    );
  }

  String _text(dynamic value) {
    if (value == null) return '';
    if (value is num && value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  dynamic _packingValue(PackingModel packing, PackingField field) {
    return switch (field) {
      PackingField.biggerUnit => packing.biggerUnit,
      PackingField.smallPerBig => packing.smallPerBig,
      PackingField.smallerUnit => packing.smallerUnit,
      PackingField.price => packing.price,
      PackingField.weight => packing.weight,
    };
  }

  TextEditingController packingControllerFor(
      StorageItemModel item,
      int index,
      PackingField field,
      ) {
    return _packingControllers.putIfAbsent('${item.id}|$index|${field.name}', () {
      if (index >= item.packings.length) return TextEditingController();
      return TextEditingController(
        text: _text(_packingValue(item.packings[index], field)),
      );
    });
  }

  Future<String?> _fetchAll() async {
    final usersResponse = await _repo.fetchUsers();
    final bakeriesResponse = await _repo.fetchBakeries();
    final marketsResponse = await _repo.fetchMarkets();
    final itemsResponse = await _repo.fetchItems();
    if (isClosed) return null;
    if (usersResponse is SuccessResponse<List<UserModel>>) {
      pendingUsers = usersResponse.data;
    } else if (usersResponse is FailureResponse<List<UserModel>>) {
      return usersResponse.error;
    }
    if (bakeriesResponse is SuccessResponse<List<BakeryModel>>) {
      pendingBakeries = bakeriesResponse.data;
      bakeriesIds = pendingBakeries
          .map((bakery) => bakery.bakeryId)
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();
      final productsResponse = await _repo.fetchProducts(
        bakeriesIds: bakeriesIds,
      );
      if (productsResponse is SuccessResponse<List<ProductModel>>) {
        bakeriesProducts = productsResponse.data;
      }
    }
    if (marketsResponse is SuccessResponse<List<StorageModel>>) {
      pendingMarkets = marketsResponse.data;
    }
    if (itemsResponse is SuccessResponse<List<StorageItemModel>>) {
      allItems = itemsResponse.data;
      _resetEditable();
    }
    return null;
  }

  Future<void> init() async {
    emit(AdministrationLoading());
    final String? error = await _fetchAll();
    if (isClosed) return;
    if (error != null) {
      emit(AdministrationFailure(error));
      return;
    }
    emit(AdministrationSuccess());
  }

  Future<void> _runVerification({
    required String targetId,
    required AdministrationAction action,
    required bool verify,
    required Future<ResponseResult<bool>> Function() request,
  }) async {
    if (state is AdministrationActionLoading) return;
    emit(
      AdministrationActionLoading(
        targetId: targetId,
        action: action,
        verify: verify,
      ),
    );
    final response = await request();
    if (isClosed) return;
    if (response is SuccessResponse<bool>) {
      await _fetchAll();
      if (isClosed) return;
      emit(AdministrationActionSuccess());
    } else {
      emit(AdministrationActionFailure());
    }
  }

  Future<void> setUserVerification({
    required String userId,
    required bool verify,
  }) {
    return _runVerification(
      targetId: userId,
      action: AdministrationAction.user,
      verify: verify,
      request: () => _repo.setUserVerification(userId: userId, verify: verify),
    );
  }

  Future<void> setBakeryVerification({
    required String bakeryId,
    required bool verify,
  }) {
    return _runVerification(
      targetId: bakeryId,
      action: AdministrationAction.bakery,
      verify: verify,
      request: () =>
          _repo.setBakeryVerification(bakeryId: bakeryId, verify: verify),
    );
  }

  Future<void> setMarketVerification({
    required String marketId,
    required bool verify,
  }) {
    return _runVerification(
      targetId: marketId,
      action: AdministrationAction.market,
      verify: verify,
      request: () =>
          _repo.setMarketVerification(marketId: marketId, verify: verify),
    );
  }

  @override
  Future<void> close() {
    for (final controller in _nameControllers.values) {
      controller.dispose();
    }
    for (final controller in _packingControllers.values) {
      controller.dispose();
    }
    for (final controller in _cardNumberControllers.values) {
      controller.dispose();
    }
    return super.close();
  }
}
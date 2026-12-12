import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/packing_model.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/utils/extensions/string_extension.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../../core/shared/models/product_model.dart';
import '../../../../../../../../core/shared/models/shift_model.dart';
import '../../../../../../../../core/shared/models/storage_helper.dart';
import '../../../../../../../../core/shared/models/storage_model.dart';
import '../../data/worker_repo.dart';
import '../worker_cubit/worker_cubit.dart';

part 'production_state.dart';

class ProductionCubit extends Cubit<ProductionState> {
  final WorkerRepo _repo;
  final WorkerCubit _workerCubit;

  ProductionCubit(this._repo, this._workerCubit) : super(ProductionInitial());
  List<ShiftModel> workersSheet = [];
  bool addingWorker = false;
  bool formInputValidity = false;
  bool workerInputValidity = false;
  bool formValidity = false;
  bool recipeChecked = false;

  final ValueNotifier<int> recipeTick = ValueNotifier<int>(0);
  final Map<String, TextEditingController> _recipeControllers = {};
  final Map<String, TextEditingController> _gramControllers = {};
  ProductModel? _recipeProduct;
  List<StorageItemModel> _recipeItems = [];
  List<StorageItemModel> _recipe = [];
  Set<String> recipeBingoIds = {};

  String _recipeKey(String itemId, int index) => '$itemId|$index';

  void _notifyRecipeChanged() => recipeTick.value++;

  TextEditingController _newRecipeController() {
    final TextEditingController controller = TextEditingController();
    controller.addListener(_notifyRecipeChanged);
    return controller;
  }

  TextEditingController recipeControllerFor(String itemId, int index) =>
      _recipeControllers.putIfAbsent(
        _recipeKey(itemId, index),
        _newRecipeController,
      );

  TextEditingController gramControllerFor(String itemId) =>
      _gramControllers.putIfAbsent(itemId, _newRecipeController);

  String recipeTextFor(String itemId, int index) =>
      _recipeControllers[_recipeKey(itemId, index)]?.text.trim() ?? '';

  double? _enteredAmount(String itemId, int index) {
    final String text =
        _recipeControllers[_recipeKey(itemId, index)]?.text.trim() ?? '';
    final double? value = double.tryParse(text.toEnglishDigits());
    return value != null && value > 0 ? value : null;
  }

  double gramsFor(String itemId) {
    final String text = _gramControllers[itemId]?.text.trim() ?? '';
    final double? value = double.tryParse(text.toEnglishDigits());
    return value != null && value > 0 ? value : 0;
  }

  bool hasGramStock(StorageItemModel catalogItem) {
    final StorageItemModel? stored = _workerCubit.storage.items
        .where((i) => i.id == catalogItem.id)
        .firstOrNull;
    return StorageHelper.hasGramStock(stored);
  }

  void _clearGrams() {
    for (final TextEditingController c in _gramControllers.values) {
      c.clear();
    }
  }

  bool isItemFilled(StorageItemModel item) {
    if (gramsFor(item.id) > 0) return true;
    final int count = item.packings.length;
    for (int i = 0; i < count; i++) {
      if (_enteredAmount(item.id, i) != null) return true;
    }
    return false;
  }

  bool isAnyFilled(Iterable<StorageItemModel> items) => items.any(isItemFilled);

  bool isInRecipePill(StorageItemModel item) =>
      recipeBingoIds.contains(item.id) || isItemFilled(item);

  void _disposeRecipeControllers() {
    for (final controller in _recipeControllers.values) {
      controller.dispose();
    }
    _recipeControllers.clear();
    for (final controller in _gramControllers.values) {
      controller.dispose();
    }
    _gramControllers.clear();
  }

  void prepareRecipe({
    required ProductModel product,
    required List<StorageItemModel> items,
  }) {
    _disposeRecipeControllers();
    _recipeProduct = product;
    _recipeItems = items;
    _recipe = [];
    recipeBingoIds = _repo.fetchRecipeItemIds(product).toSet();
    for (final item in items) {
      for (int i = 0; i < item.packings.length; i++) {
        _recipeControllers[_recipeKey(item.id, i)] = _newRecipeController();
      }
    }
    emit(ProductionInitial());
  }

  Future<void> saveRecipe() async {
    recipeChecked = true;
    final ProductModel? product = _recipeProduct;
    final List<StorageItemModel> recipe = [];
    for (final item in _recipeItems) {
      final List<PackingModel> used = [];
      for (int i = 0; i < item.packings.length; i++) {
        final double? value = _enteredAmount(item.id, i);
        if (value == null) continue;
        used.add(item.packings[i].copyWith(quantity: value));
      }
      if (used.isNotEmpty) {
        recipe.add(item.copyWith(quantity: used, packings: const []));
      }
    }
    _recipe = recipe;
    recipeBingoIds = recipe.map((e) => e.id).toSet();
    emit(ProductionInitial());
    if (product == null) return;
    final result = await _repo.saveRecipeItemIds(
      product: product,
      ids: recipeBingoIds.toList(),
    );
    if (result is FailureResponse) {
      emit(
        ProductionFailure(
          "Recipe error: ${(result as FailureResponse).error}",
        ),
      );
      emit(ProductionInitial());
    }
  }

  void setRecipe(bool status) {
    recipeChecked = status;
    emit(ProductionInitial());
  }

  void emptyWorkersSheet() {
    workersSheet = [];
    emit(ProductionInitial());
  }

  void removeWorkerFromWorkersSheet(int index) {
    workersSheet = workersSheet..removeAt(index);
    emit(ProductionInitial());
  }

  void addWorkerToWorkersSheet({required ShiftModel newWorker}) {
    final updatedWorkersSheet = [...workersSheet, newWorker];
    workersSheet = updatedWorkersSheet;
    formValidity = formInputValidity && workersSheet.isNotEmpty;
    emit(ProductionInitial());
  }

  void setAddingWorker(bool status) {
    addingWorker = status;
    emit(ProductionInitial());
  }

  void setInputValidity(bool status) {
    formInputValidity = status;
    if (!_workerCubit.payrollMethod) {
      formValidity = formInputValidity && workersSheet.isNotEmpty;
    } else {
      formValidity = formInputValidity;
    }
    emit(ProductionInitial());
  }

  void setWorkerInputValidity(bool status) {
    workerInputValidity = status;
    emit(ProductionInitial());
  }

  Future<void> postProduction({
    required int manufacturingWasteCounter,
    required int treysPerSack,
    required int productPerTrey,
    required ProductModel product,
  }) async {
    emit(ProductionLoading());
    await _workerCubit.updateStorage(product.bakeryId, product.branchId);
    final Map<String, double> grams = {
      for (final StorageItemModel item in _recipeItems)
        if (gramsFor(item.id) > 0) item.id: gramsFor(item.id),
    };
    final StorageModel latestStorage = StorageHelper.deductGrams(
      _workerCubit.storage,
      grams,
      _recipeItems,
    );
    final salesUpdateResult = await _repo.produce(
      manufacturingWasteCounter: manufacturingWasteCounter,
      treys: treysPerSack,
      productPerTrey: productPerTrey,
      recipe: _recipe,
      product: product,
      currentStorage: latestStorage,
      storageChanged: grams.isNotEmpty,
    );
    if (salesUpdateResult is FailureResponse) {
      emit(
        ProductionFailure(
          "Sales error: ${(salesUpdateResult as FailureResponse).error}",
        ),
      );
      emit(ProductionInitial());
      return;
    }
    _clearGrams();
    await _workerCubit.updateProducts(product.bakeryId, product.branchId);
    await _workerCubit.updateStorage(product.bakeryId, product.branchId);
    final payrollMethod = _workerCubit.payrollMethod;
    if (!payrollMethod) {
      final now = DateTime.now();

      final List<ShiftModel> existingShifts =
          _workerCubit.shifts?.where((shift) {
            if (shift.date == null) return false;
            return shift.date!.year == now.year &&
                shift.date!.month == now.month &&
                shift.date!.day == now.day;
          }).toList() ??
              [];
      final updatedShiftTable = _repo.mergeShifts(
        existingShifts: existingShifts,
        newBatchShift: workersSheet,
        payroll: _workerCubit.payroll!,
      );
      final shiftsUpdateResult = await _repo.upsertShiftsTable(
        shiftTable: updatedShiftTable,
      );
      if (shiftsUpdateResult is FailureResponse) {
        emit(
          ProductionFailure(
            "Shifts error: ${(shiftsUpdateResult as FailureResponse).error}",
          ),
        );
        emit(ProductionInitial());
        return;
      }
      await _workerCubit.updateShifts(product.bakeryId, product.branchId);
      final double payrollExpenses = updatedShiftTable.fold(
        0.0,
            (sum, shift) => sum + shift.wage,
      );
      final DateTime date = DateTime.now();
      final payrollExpensesPostingResult = await _repo.postPayrollExpenses(
        bakeryId: product.bakeryId,
        branchId: product.branchId,
        payrollExpenses: payrollExpenses,
        date: date,
      );
      if (payrollExpensesPostingResult is! SuccessResponse<bool>) {
        final errorMsg =
            (payrollExpensesPostingResult as FailureResponse).error;
        emit(ProductionFailure("Expenses error: $errorMsg"));
        ProductionInitial();
      } else {
        await _workerCubit.updateFinance(product.bakeryId, product.branchId);
      }
    }
    emit(ProductionSuccess());
    emit(ProductionInitial());
  }

  @override
  Future<void> close() {
    _disposeRecipeControllers();
    recipeTick.dispose();
    return super.close();
  }
}
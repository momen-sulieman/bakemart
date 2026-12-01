import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/packing_model.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/utils/extensions/string_extension.dart';
import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../../core/shared/models/product_model.dart';
import '../../../../../../../../core/shared/models/shift_model.dart';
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

  final Map<String, TextEditingController> _recipeControllers = {};
  ProductModel? _recipeProduct;
  List<StorageItemModel> _recipeItems = [];
  int _recipeSacks = 1;

  String _recipeKey(String itemId, int index) => '$itemId|$index';

  String _formatAmount(double value) {
    final double rounded = double.parse(value.toStringAsFixed(3));
    return rounded == rounded.truncateToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
  }

  TextEditingController recipeControllerFor(String itemId, int index) =>
      _recipeControllers.putIfAbsent(
        _recipeKey(itemId, index),
            () => TextEditingController(),
      );

  double? _enteredAmount(String itemId, int index) {
    final String text =
        _recipeControllers[_recipeKey(itemId, index)]?.text.trim() ?? '';
    final double? value = double.tryParse(text.toEnglishDigits());
    return value != null && value > 0 ? value : null;
  }

  bool isItemFilled(StorageItemModel item) {
    final int count = item.quantity?.length ?? 0;
    for (int i = 0; i < count; i++) {
      if (_enteredAmount(item.id, i) != null) return true;
    }
    return false;
  }

  bool isAnyFilled(Iterable<StorageItemModel> items) =>
      items.any(isItemFilled);

  void _disposeRecipeControllers() {
    for (final controller in _recipeControllers.values) {
      controller.dispose();
    }
    _recipeControllers.clear();
  }

  void syncRecipeSacks(int? sacks) {
    final int newSacks = sacks != null && sacks > 0 ? sacks : 1;
    if (newSacks == _recipeSacks) return;
    for (final controller in _recipeControllers.values) {
      final double? value = double.tryParse(
        controller.text.trim().toEnglishDigits(),
      );
      if (value == null) continue;
      controller.text = _formatAmount(value / _recipeSacks * newSacks);
    }
    _recipeSacks = newSacks;
  }

  void prepareRecipe({
    required ProductModel product,
    required List<StorageItemModel> items,
  }) {
    _disposeRecipeControllers();
    _recipeSacks = 1;
    _recipeProduct = product;
    _recipeItems = items;
    final ProductModel? saved = _repo.fetchSavedRecipe(product);
    for (final item in items) {
      final StorageItemModel? savedItem = saved?.productRecipe.firstWhereOrNull(
            (e) => e.id == item.id,
      );
      final List<PackingModel> savedQuantities = savedItem?.quantity ?? [];
      final int count = item.quantity?.length ?? 0;
      for (int i = 0; i < count; i++) {
        final double? value = i < savedQuantities.length
            ? savedQuantities[i].quantity
            : null;
        _recipeControllers[_recipeKey(item.id, i)] = TextEditingController(
          text: value == null ? '' : _formatAmount(value),
        );
      }
    }
    emit(ProductionInitial());
  }

  Future<void> saveRecipe() async {
    recipeChecked = true;
    emit(ProductionInitial());
    final ProductModel? product = _recipeProduct;
    if (product == null) return;
    final List<StorageItemModel> recipe = [];
    for (final item in _recipeItems) {
      final List<PackingModel> quantities = item.quantity ?? [];
      final List<PackingModel> entered = [];
      bool filled = false;
      for (int i = 0; i < quantities.length; i++) {
        final double? value = _enteredAmount(item.id, i);
        if (value != null) filled = true;
        entered.add(
          PackingModel(
            biggerUnit: quantities[i].biggerUnit,
            smallerUnit: quantities[i].smallerUnit,
            smallPerBig: quantities[i].smallPerBig,
            price: quantities[i].price,
            weight: quantities[i].weight,
            quantity: value == null
                ? null
                : double.parse((value / _recipeSacks).toStringAsFixed(6)),
          ),
        );
      }
      if (filled) recipe.add(item.copyWith(quantity: entered));
    }
    final result = await _repo.saveRecipe(product: product, recipe: recipe);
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
    required int batchCounter,
    required int manufacturingWasteCounter,
    required int treysPerSack,
    required int productPerTrey,
    required ProductModel product,
  }) async {
    emit(ProductionLoading());
    await _workerCubit.updateStorage(product.bakeryId, product.branchId);
    final StorageModel latestStorage = _workerCubit.storage;
    final salesUpdateResult = await _repo.produce(
      batchCounter: batchCounter,
      manufacturingWasteCounter: manufacturingWasteCounter,
      treysPerSack: treysPerSack,
      productPerTrey: productPerTrey,
      product: product,
      currentStorage: latestStorage,
    );
    if (salesUpdateResult is FailureResponse) {
      emit(ProductionFailure("Sales error: ${salesUpdateResult.toString()}"));
      emit(ProductionInitial());
      return;
    }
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
          ProductionFailure("Shifts error: ${shiftsUpdateResult.toString()}"),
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
    return super.close();
  }
}
import 'dart:io';

import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/packing_model.dart';
import 'package:bakemart/core/shared/models/storage_helper.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/logic/supabase_image_cubit/supabase_image_cubit.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:bakemart/core/utils/extensions/string_extension.dart';
import 'package:bakemart/features/home/tabs/market_tab/data/market_tab_repo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../../../core/shared/models/storage_process_model.dart';

part 'market_tab_state.dart';

typedef UserLocation = ({double lat, double lng});

enum MarketSortMode { distance, cheapest }

class MarketTabCubit extends Cubit<MarketTabState> {
  final MarketTabRepo _repo;
  final String? Function() _currentUserId;
  final SupabaseImageCubit Function(String bucket) _imageCubitFactory;
  final Uuid _uuid = const Uuid();
  final Future<UserLocation?> Function() _userLocationProvider;

  MarketTabCubit(
      this._repo, {
        String? Function()? currentUserId,
        SupabaseImageCubit Function(String bucket)? imageCubitFactory,
        Future<UserLocation?> Function()? userLocationProvider,
      }) : _currentUserId =
      currentUserId ??
          (() => Supabase.instance.client.auth.currentUser?.id),
        _imageCubitFactory =
            imageCubitFactory ?? ((bucket) => SupabaseImageCubit(bucket, null)),
        _userLocationProvider = userLocationProvider ?? _deviceLocation,
        super(MarketTabInitial()) {
    init();
    _loadUserLocation();
  }

  List<StorageModel> allStorages = [];
  List<StorageModel> myStorages = [];
  List<StorageModel> editableMyStorages = [];
  List<StorageProcessModel> myStoragesRecords = [];
  List<StorageItemModel> allItems = [];
  String? myShopViewedBranch;
  bool editMode = false;
  bool storageUpdated = false;
  final Map<String, TextEditingController> _packingControllers = {};
  final Map<String, TextEditingController> _priceControllers = {};
  bool isUpdatingStorage = false;

  MarketSortMode sortMode = MarketSortMode.distance;
  String? sortItemId;
  bool sortDropdownOpen = false;
  String? sortExpandedCard;
  UserLocation? userLocation;

  bool isCreatingShop = false;
  String shopBranchId = '';
  final TextEditingController shopNameController = TextEditingController();
  final TextEditingController shopBranchNameController =
  TextEditingController();
  final PageController shopItemsPageController = PageController();
  int shopItemsPage = 0;
  bool shopNameValidity = false;
  bool shopBranchNameValidity = false;
  bool isShopLocationEditing = false;
  double shopLat = 0;
  double shopLng = 0;
  File? pendingShopCertificateImage;

  final Map<String, TextEditingController> _settingsControllers = {};
  final TextEditingController newBranchNameController = TextEditingController();
  bool isSavingSettings = false;
  bool isBranchLocationEditing = false;
  bool addBranchNameExists = false;
  bool addBranchNameValid = false;
  bool isCreatingBranch = false;
  double newBranchInitialLat = 0;
  double newBranchInitialLng = 0;
  double newBranchLat = 0;
  double newBranchLng = 0;

  static Future<UserLocation?> _deviceLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final Position position = await Geolocator.getCurrentPosition();
      return (lat: position.latitude, lng: position.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadUserLocation() async {
    final UserLocation? location = await _userLocationProvider();
    if (isClosed || location == null) return;
    userLocation = location;
    _refreshSort();
  }

  void _refreshSort() {
    if (isClosed) return;
    if (state is MarketTabSuccess || state is MarketTabEditUpdated) {
      emit(MarketTabEditUpdated());
    }
  }

  bool get sortIsOverall =>
      sortMode == MarketSortMode.cheapest && sortItemId == null;

  StorageItemModel? get sortItem => sortItemId == null
      ? null
      : allItems.where((i) => i.id == sortItemId).firstOrNull;

  List<StorageItemModel> sortCardItems(String card) {
    final int number = StorageHelper.cardNumberOf(card);
    return allItems.where((i) => i.cardNumber == number).toList();
  }

  void resetSortMenu() {
    sortDropdownOpen = false;
    sortExpandedCard = null;
  }

  Future<void> selectSortDistance() async {
    sortMode = MarketSortMode.distance;
    sortDropdownOpen = false;
    sortExpandedCard = null;
    _refreshSort();
    if (userLocation == null) await _loadUserLocation();
  }

  void toggleSortDropdown() {
    sortDropdownOpen = !sortDropdownOpen;
    final int? number = sortItem?.cardNumber;
    sortExpandedCard =
    sortDropdownOpen &&
        number != null &&
        number >= 0 &&
        number < StorageHelper.allItems.length
        ? StorageHelper.allItems[number]
        : null;
    _refreshSort();
  }

  void selectSortOverall() {
    sortMode = MarketSortMode.cheapest;
    sortItemId = null;
    sortDropdownOpen = false;
    sortExpandedCard = null;
    _refreshSort();
  }

  void sortCardTapped(String card) {
    sortExpandedCard = card;
    _refreshSort();
  }

  void selectSortItem(StorageItemModel item) {
    sortMode = MarketSortMode.cheapest;
    sortItemId = item.id;
    sortDropdownOpen = false;
    sortExpandedCard = null;
    _refreshSort();
  }

  double _distanceTo(UserLocation location, StorageModel s) {
    final double? lat = s.storageLat;
    final double? lng = s.storageLng;
    if (lat == null || lng == null) return double.infinity;
    return Geolocator.distanceBetween(location.lat, location.lng, lat, lng);
  }

  double _cheapestKey(StorageModel s) {
    final String? id = sortItemId;
    if (id == null) {
      final double total = s.items.fold<double>(
        0,
            (sum, item) =>
        sum +
            item.packings.fold<double>(
              0,
                  (p, packing) => p + (packing.price ?? 0),
            ),
      );
      return total > 0 ? total : double.infinity;
    }
    final StorageItemModel? item =
        s.items.where((i) => i.id == id).firstOrNull;
    if (item == null) return double.infinity;
    final List<double> prices = [
      for (final PackingModel p in item.packings)
        if ((p.price ?? 0) > 0) p.price!.toDouble(),
    ];
    if (prices.isEmpty) return double.infinity;
    return prices.reduce((a, b) => a < b ? a : b);
  }

  List<StorageModel> get sortedStorages {
    final List<StorageModel> list = List<StorageModel>.of(allStorages);
    final UserLocation? location = userLocation;
    if (sortMode == MarketSortMode.distance && location == null) return list;
    final Map<String, double> keys = {
      for (final StorageModel s in list)
        s.branchId: sortMode == MarketSortMode.distance
            ? _distanceTo(location!, s)
            : _cheapestKey(s),
    };
    list.sort((a, b) => keys[a.branchId]!.compareTo(keys[b.branchId]!));
    return list;
  }

  void _refreshDialog() {
    if (isClosed || state is MarketTabLoading) return;
    emit(MarketTabEditUpdated());
  }

  TextEditingController packingControllerFor(
      String key, {
        String? initialText,
      }) {
    return _packingControllers.putIfAbsent(
      key,
          () => TextEditingController(text: initialText),
    );
  }

  String _priceKey(String branchId, String itemId, int index) =>
      '$branchId|$itemId|$index';

  String _priceText(double? price) {
    if (price == null) return '';
    return price % 1 == 0 ? price.toInt().toString() : price.toStringAsFixed(2);
  }

  double? shopPrice(String branchId, StorageItemModel item, int index) {
    final List<StorageModel> source = editMode ? editableMyStorages : myStorages;
    final StorageModel? storage = source
        .where((s) => s.branchId == branchId)
        .firstOrNull;
    final StorageItemModel? own = storage?.items
        .where((i) => i.id == item.id)
        .firstOrNull;
    final List<PackingModel> packings = (own ?? item).packings;
    if (index >= packings.length) return null;
    return packings[index].price;
  }

  TextEditingController shopPriceController(
      String branchId,
      StorageItemModel item,
      int index,
      ) {
    return _priceControllers.putIfAbsent(
      _priceKey(branchId, item.id, index),
          () => TextEditingController(
        text: _priceText(shopPrice(branchId, item, index)),
      ),
    );
  }

  void _syncPriceControllers() {
    for (final StorageModel s in myStorages) {
      for (final StorageItemModel item in [...allItems, ...s.items]) {
        for (int i = 0; i < item.packings.length; i++) {
          final TextEditingController? controller =
          _priceControllers[_priceKey(s.branchId, item.id, i)];
          if (controller == null) continue;
          final String text = _priceText(shopPrice(s.branchId, item, i));
          if (controller.text != text) controller.text = text;
        }
      }
    }
  }

  void shopPriceEdited({
    required String branchId,
    required StorageItemModel item,
    required int index,
    required String text,
  }) {
    final double? value = double.tryParse(text.trim().toEnglishDigits());
    if (value == null || value <= 0) return;
    setItemPrice(
      branchId: branchId,
      itemId: item.id,
      packingIndex: index,
      price: value,
    );
  }

  void setItemPrice({
    required String branchId,
    required String itemId,
    required int packingIndex,
    required double price,
  }) {
    final int storageIndex = editableMyStorages.indexWhere(
          (s) => s.branchId == branchId,
    );
    if (storageIndex == -1) return;
    final StorageModel storage = editableMyStorages[storageIndex];
    final int itemIndex = storage.items.indexWhere((i) => i.id == itemId);
    if (itemIndex == -1) return;
    final StorageItemModel item = storage.items[itemIndex];
    if (packingIndex >= item.packings.length) return;
    final List<PackingModel> packings = List<PackingModel>.of(item.packings);
    packings[packingIndex] = packings[packingIndex].copyWith(price: price);
    final List<StorageItemModel> items = List<StorageItemModel>.of(
      storage.items,
    );
    items[itemIndex] = item.copyWith(packings: packings);
    editableMyStorages[storageIndex] = storage.copyWith(items: items);
    checkUpdate();
  }

  String _branchLabel(StorageModel s) => s.branchName ?? s.storageName ?? '';

  List<StorageModel> get settingsBranches =>
      List<StorageModel>.of(myStorages)
        ..sort((a, b) => (a.branchNumber ?? 0).compareTo(b.branchNumber ?? 0));

  TextEditingController shopSettingsController(String branchId) {
    return _settingsControllers.putIfAbsent(branchId, () {
      final StorageModel? branch = myStorages
          .where((s) => s.branchId == branchId)
          .firstOrNull;
      return TextEditingController(
        text: branch == null ? '' : _branchLabel(branch),
      );
    });
  }

  String _settingsName(String branchId) =>
      shopSettingsController(branchId).text.trim().toLowerCase();

  bool isSettingsNameDuplicate(String branchId) {
    final String name = _settingsName(branchId);
    if (name.isEmpty) return false;
    return myStorages.where((s) => _settingsName(s.branchId) == name).length >
        1;
  }

  Map<String, String> get shopSettingsChanges {
    final Map<String, String> changes = {};
    for (final StorageModel s in myStorages) {
      final String text = shopSettingsController(s.branchId).text.trim();
      if (text != _branchLabel(s)) {
        changes[s.branchId] = text.capitalize();
      }
    }
    return changes;
  }

  bool get shopSettingsValid => myStorages.every(
        (s) =>
    shopSettingsController(s.branchId).text.trim().isNotEmpty &&
        !isSettingsNameDuplicate(s.branchId),
  );

  bool get canSaveShopSettings =>
      shopSettingsChanges.isNotEmpty && shopSettingsValid;

  void beginShopSettings() {
    isSavingSettings = false;
    for (final StorageModel s in myStorages) {
      shopSettingsController(s.branchId).text = _branchLabel(s);
    }
  }

  void shopSettingsNameEdited() => _refreshDialog();

  Future<bool> saveShopSettings() async {
    if (isSavingSettings || !canSaveShopSettings) return false;
    isSavingSettings = true;
    _refreshDialog();
    final bool ok = await renameShopBranches(shopSettingsChanges);
    isSavingSettings = false;
    if (!ok) _refreshDialog();
    return ok;
  }

  void beginBranchLocation() {
    isBranchLocationEditing = false;
  }

  void branchLocationEditingMode(bool editing) {
    isBranchLocationEditing = editing;
    _refreshDialog();
  }

  void beginAddBranch({double? lat, double? lng}) {
    final StorageModel? main =
        myStorages.where((s) => s.branchNumber == 1).firstOrNull ??
            myStorages.firstOrNull;
    newBranchNameController.clear();
    addBranchNameExists = false;
    addBranchNameValid = false;
    isCreatingBranch = false;
    newBranchInitialLat = lat ?? main?.storageLat ?? 0;
    newBranchInitialLng = lng ?? main?.storageLng ?? 0;
    newBranchLat = newBranchInitialLat;
    newBranchLng = newBranchInitialLng;
  }

  void newBranchNameEdited(String text) {
    final String name = text.trim().toLowerCase();
    final bool duplicate =
        name.isNotEmpty && myStorages.any((s) => _settingsName(s.branchId) == name);
    addBranchNameExists = duplicate;
    addBranchNameValid = name.isNotEmpty && !duplicate;
    _refreshDialog();
  }

  void setNewBranchLocation({required double lat, required double lng}) {
    newBranchLat = lat;
    newBranchLng = lng;
  }

  Future<bool> addShopBranch() async {
    if (isCreatingBranch || !addBranchNameValid) return false;
    isCreatingBranch = true;
    _refreshDialog();
    final StorageModel? created = await createShopBranch(
      branchName: newBranchNameController.text.trim().capitalize(),
      branchNumber: myStorages.length + 1,
      lat: newBranchLat,
      lng: newBranchLng,
    );
    isCreatingBranch = false;
    if (created == null) {
      _refreshDialog();
      return false;
    }
    return true;
  }

  List<StorageModel> _mapStorages(
      List<StorageModel> source,
      StorageModel Function(StorageModel) transform,
      String branchId,
      ) => source.map((s) => s.branchId == branchId ? transform(s) : s).toList();

  Future<bool> renameShopBranches(Map<String, String> names) async {
    final ResponseResult<bool> response = await _repo.updateBranchNames(names);
    if (response is! SuccessResponse<bool>) return false;
    for (final MapEntry<String, String> entry in names.entries) {
      StorageModel rename(StorageModel s) => s.copyWith(branchName: entry.value);
      myStorages = _mapStorages(myStorages, rename, entry.key);
      editableMyStorages = _mapStorages(editableMyStorages, rename, entry.key);
      allStorages = _mapStorages(allStorages, rename, entry.key);
      shopSettingsController(entry.key).text = entry.value;
    }
    _refresh();
    return true;
  }

  Future<StorageModel?> createShopBranch({
    required String branchName,
    required int branchNumber,
    required double lat,
    required double lng,
  }) async {
    final StorageModel? main =
        myStorages.where((s) => s.branchNumber == 1).firstOrNull ??
            myStorages.firstOrNull;
    if (main == null) return null;

    final StorageModel branch = StorageModel(
      ownerId: _currentUserId(),
      branchId: _uuid.v4(),
      branchName: branchName,
      branchNumber: branchNumber,
      storageName: main.storageName,
      storageLat: lat,
      storageLng: lng,
      items: List<StorageItemModel>.of(main.items),
      verified: true,
    );

    final ResponseResult<bool> response = await _repo.createStorage(branch);
    if (response is! SuccessResponse<bool>) return null;

    myStorages = [...myStorages, branch];
    editableMyStorages = [
      ...editableMyStorages,
      branch.copyWith(items: List<StorageItemModel>.of(branch.items)),
    ];
    allStorages = [...allStorages, branch];
    _refresh();
    return branch;
  }

  Future<bool> updateShopBranchLocation({
    required String branchId,
    required double lat,
    required double lng,
  }) async {
    final ResponseResult<bool> response = await _repo.updateBranchLocation(
      branchId: branchId,
      lat: lat,
      lng: lng,
    );
    if (response is! SuccessResponse<bool>) return false;
    StorageModel relocate(StorageModel s) =>
        s.copyWith(storageLat: lat, storageLng: lng);
    myStorages = _mapStorages(myStorages, relocate, branchId);
    editableMyStorages = _mapStorages(editableMyStorages, relocate, branchId);
    allStorages = _mapStorages(allStorages, relocate, branchId);
    _refresh();
    return true;
  }

  StorageModel get shopCreationStorage => editableMyStorages.firstWhere(
        (s) => s.branchId == shopBranchId,
    orElse: () => StorageModel(branchId: shopBranchId),
  );

  bool get shopItemsValidity => shopCreationStorage.items.isNotEmpty;

  bool get shopFormValidity =>
      shopNameValidity &&
          shopBranchNameValidity &&
          shopItemsValidity &&
          pendingShopCertificateImage != null;
  final PageController shopOnboardingPageController = PageController();

  int get shopOnboardingPage => shopOnboardingPageController.hasClients
      ? (shopOnboardingPageController.page ?? 0).round()
      : 0;

  void onShopOnboardingPageChanged(int index) {
    _refresh();
  }

  void nextShopOnboardingPage() {
    shopOnboardingPageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void previousShopOnboardingPage() {
    shopOnboardingPageController.previousPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _refresh() {
    if (isClosed || state is MarketTabLoading) return;
    emit(MarketTabSuccess());
  }

  void beginShopCreation({double? lat, double? lng}) {
    shopNameController.clear();
    shopBranchNameController.clear();
    shopNameValidity = false;
    shopBranchNameValidity = false;
    isShopLocationEditing = false;
    pendingShopCertificateImage = null;
    shopItemsPage = 0;
    shopLat = lat ?? 0;
    shopLng = lng ?? 0;
    shopBranchId = _uuid.v4();
    isCreatingShop = true;
    editMode = true;
    storageUpdated = false;
    editableMyStorages = [
      StorageModel(
        ownerId: _currentUserId(),
        branchId: shopBranchId,
        branchNumber: 1,
        items: List<StorageItemModel>.of(allItems),
      ),
    ];
    _refresh();
  }

  void endShopCreation() {
    if (!isCreatingShop) return;
    _resetShopCreationState();
    _refresh();
  }

  void _resetShopCreationState() {
    isCreatingShop = false;
    isShopLocationEditing = false;
    editMode = false;
    storageUpdated = false;
    pendingShopCertificateImage = null;
    editableMyStorages = _copyStorages(myStorages);
  }

  void onShopNameSet(String text) {
    shopNameValidity = text.trim().isNotEmpty;
    _refresh();
  }

  void onShopBranchNameSet(String text) {
    shopBranchNameValidity = text.trim().isNotEmpty;
    _refresh();
  }

  void setShopCertificateImage(File? image) {
    pendingShopCertificateImage = image;
    _refresh();
  }

  void shopLocationEditingMode(bool editing) {
    isShopLocationEditing = editing;
    _refresh();
  }

  void updatePendingShopLocation({required double lat, required double lng}) {
    shopLat = lat;
    shopLng = lng;
    _refresh();
  }

  void onShopItemsPageChanged(int index) {
    shopItemsPage = index;
    _refresh();
  }

  String? defaultPriceText(StorageItemModel item, int packingIndex) {
    final num? price = item.packings[packingIndex].price;
    if (price == null) return null;
    return price % 1 == 0 ? price.toInt().toString() : price.toStringAsFixed(2);
  }

  double? _shopFormPrice(String key) {
    final TextEditingController? controller = _packingControllers[key];
    if (controller == null) return null;
    final double? value = double.tryParse(
      controller.text.trim().toEnglishDigits(),
    );
    return value != null && value > 0 ? value : null;
  }

  Future<void> createShop() async {
    final String? ownerId = _currentUserId();
    if (ownerId == null || !shopFormValidity) return;

    final List<StorageItemModel> items = shopCreationStorage.items.map((item) {
      final List<PackingModel> packings = [
        for (int i = 0; i < item.packings.length; i++)
          item.packings[i].copyWith(
            price:
            _shopFormPrice('$shopBranchId|${item.nameEn}|$i') ??
                item.packings[i].price,
          ),
      ];
      return item.copyWith(packings: packings);
    }).toList();

    final StorageModel storage = StorageModel(
      ownerId: ownerId,
      branchId: shopBranchId,
      branchName: shopBranchNameController.text.trim().capitalize(),
      branchNumber: 1,
      storageName: shopNameController.text.trim().capitalize(),
      storageLat: shopLat,
      storageLng: shopLng,
      items: items,
      verified: false,
    );

    final File? certificate = pendingShopCertificateImage;
    isCreatingShop = false;
    emit(MarketTabLoading());

    final ResponseResult<bool> response = await _repo.createStorage(storage);
    if (response is SuccessResponse<bool>) {
      if (certificate != null) {
        final SupabaseImageCubit certificateCubit = _imageCubitFactory(
          Buckets.marketConfirmationImages,
        );
        await certificateCubit.uploadImage(certificate, id: ownerId);
        await certificateCubit.close();
      }
      _resetShopCreationState();
      await init();
    } else {
      _resetShopCreationState();
      emit(MarketTabFailure((response as FailureResponse).error));
    }
  }

  List<StorageModel> _copyStorages(List<StorageModel> source) => source
      .map((s) => s.copyWith(items: List<StorageItemModel>.of(s.items)))
      .toList();

  bool isItemSelected(String branchId, String itemId) {
    final StorageModel? storage = editableMyStorages
        .where((s) => s.branchId == branchId)
        .firstOrNull;
    return storage?.items.any((i) => i.id == itemId) ?? false;
  }

  void addItemToStorage(String branchId, StorageItemModel item) {
    final int index = editableMyStorages.indexWhere(
          (s) => s.branchId == branchId,
    );
    if (index == -1) return;
    final StorageModel storage = editableMyStorages[index];
    final List<StorageItemModel> items = List<StorageItemModel>.of(
      storage.items,
    );
    if (items.any((i) => i.id == item.id)) return;
    items.add(item);
    editableMyStorages[index] = storage.copyWith(items: items);
    _syncPriceControllers();
    checkUpdate();
  }

  void removeItemFromStorage(String branchId, String itemId) {
    final int index = editableMyStorages.indexWhere(
          (s) => s.branchId == branchId,
    );
    if (index == -1) return;
    final StorageModel storage = editableMyStorages[index];
    final List<StorageItemModel> items = List<StorageItemModel>.of(
      storage.items,
    );
    items.removeWhere((i) => i.id == itemId);
    editableMyStorages[index] = storage.copyWith(items: items);
    _syncPriceControllers();
    checkUpdate();
  }

  bool _samePrices(List<PackingModel> a, List<PackingModel> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].price != b[i].price) return false;
    }
    return true;
  }

  bool _sameItems(List<StorageModel> a, List<StorageModel> b) {
    if (a.length != b.length) return false;
    for (final StorageModel original in a) {
      final StorageModel? other = b
          .where((s) => s.branchId == original.branchId)
          .firstOrNull;
      if (other == null) return false;
      if (original.items.length != other.items.length) return false;
      final Map<String, StorageItemModel> otherById = {
        for (final StorageItemModel i in other.items) i.id: i,
      };
      for (final StorageItemModel item in original.items) {
        final StorageItemModel? match = otherById[item.id];
        if (match == null) return false;
        if (!_samePrices(item.packings, match.packings)) return false;
      }
    }
    return true;
  }

  void checkUpdate() {
    storageUpdated = !_sameItems(myStorages, editableMyStorages);
    if (state is MarketTabSuccess) {
      emit(MarketTabEditUpdated());
    }
  }

  Future<void> updateStorages() async {
    isUpdatingStorage = true;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
    final updateResponse = await _repo.updateStorages(editableMyStorages);
    if (updateResponse is SuccessResponse<bool>) {
      final allStoragesResponse = await _repo.fetchStorages();
      if (allStoragesResponse is SuccessResponse<List<StorageModel>> &&
          allStoragesResponse.data.isNotEmpty) {
        allStorages = allStoragesResponse.data;
      }
      final myStoragesResponse = await _repo.fetchMyStorages();
      if (myStoragesResponse is SuccessResponse<List<StorageModel>> &&
          myStoragesResponse.data.isNotEmpty) {
        myStorages = myStoragesResponse.data;
      }
    }
    editableMyStorages = _copyStorages(myStorages);
    storageUpdated = false;
    isUpdatingStorage = false;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  Future<void> setEditMode(bool status) async {
    if (isUpdatingStorage) return;
    if (status) {
      editableMyStorages = _copyStorages(myStorages);
      storageUpdated = false;
      editMode = true;
      _syncPriceControllers();
      if (state is MarketTabSuccess) {
        emit(MarketTabSuccess());
      }
      return;
    }
    if (storageUpdated) {
      await updateStorages();
    }
    editMode = false;
    storageUpdated = false;
    _syncPriceControllers();
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  Future<void> init() async {
    emit(MarketTabLoading());
    final allItemsResponse = await _repo.fetchAllItems();
    if (allItemsResponse is SuccessResponse<List<StorageItemModel>>) {
      allItems = allItemsResponse.data;
    } else {
      emit(MarketTabFailure("Fetching failed"));
    }
    final allStoragesResponse = await _repo.fetchStorages();
    if (allStoragesResponse is SuccessResponse<List<StorageModel>> &&
        allStoragesResponse.data.isNotEmpty) {
      allStorages = allStoragesResponse.data;
    } else {
      emit(MarketTabFailure("Fetching failed"));
    }
    final myStoragesResponse = await _repo.fetchMyStorages();
    if (myStoragesResponse is SuccessResponse<List<StorageModel>> &&
        myStoragesResponse.data.isNotEmpty) {
      myStorages = myStoragesResponse.data;
      editableMyStorages = _copyStorages(myStorages);
      final recordsResponse = await _repo.fetchMyStoragesRecords();
      if (recordsResponse is SuccessResponse<List<StorageProcessModel>> &&
          recordsResponse.data.isNotEmpty) {
        myStoragesRecords = recordsResponse.data;
      }
    }
    _syncPriceControllers();
    emit(MarketTabSuccess());
  }

  final Map<String, bool> _myShopExpandedGroups = {};

  bool isMyShopGroupExpanded(String title) =>
      _myShopExpandedGroups[title] ?? true;

  bool get myShopAnyExpanded =>
      StorageHelper.groups.any((group) => isMyShopGroupExpanded(group.title));

  void myShopGroupExpansionChanged(String title, bool expanded) {
    _myShopExpandedGroups[title] = expanded;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  void toggleAllMyShop() {
    final bool shouldExpand = !myShopAnyExpanded;
    for (final group in StorageHelper.groups) {
      _myShopExpandedGroups[group.title] = shouldExpand;
    }
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  StorageModel? get myShopStorage {
    if (myStorages.isEmpty) return null;
    return myStorages.firstWhere(
          (storage) => storage.branchId == myShopViewedBranch,
      orElse: () => myStorages.first,
    );
  }

  void myShopBranchChanged(String branchId) {
    myShopViewedBranch = branchId;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  void goToShopItem(int index) {
    if (!shopItemsPageController.hasClients) return;
    shopItemsPageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void goToFirstShopItem() => goToShopItem(0);

  void goToLastShopItem() => goToShopItem(StorageHelper.allItems.length - 1);

  void previousShopItem() {
    if (shopItemsPage > 0) goToShopItem(shopItemsPage - 1);
  }

  void nextShopItem() {
    if (shopItemsPage < StorageHelper.allItems.length - 1) {
      goToShopItem(shopItemsPage + 1);
    }
  }

  @override
  Future<void> close() {
    for (final controller in _packingControllers.values) {
      controller.dispose();
    }
    for (final controller in _priceControllers.values) {
      controller.dispose();
    }
    shopNameController.dispose();
    shopBranchNameController.dispose();
    shopItemsPageController.dispose();
    shopOnboardingPageController.dispose();
    for (final controller in _settingsControllers.values) {
      controller.dispose();
    }
    newBranchNameController.dispose();
    return super.close();
  }
}
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/models/storage_process_model.dart';
import 'package:bakemart/core/utils/enums/storage_process_table_columns.dart';
import 'package:bakemart/core/utils/enums/storages_table_columns.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/network/response_result.dart';
import '../../../../../core/utils/enums/tables.dart';

class MarketTabRepo {
  final SupabaseClient _supabase;
  final Uuid _uuid = const Uuid();

  MarketTabRepo({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  Future<ResponseResult<bool>> updateBranchNames(
      Map<String, String> names,
      ) async {
    try {
      for (final MapEntry<String, String> entry in names.entries) {
        final List<Map<String, dynamic>> updated = await _supabase
            .from(Tables.storages)
            .update({StoragesTableColumns.branchName: entry.value})
            .eq(StoragesTableColumns.branchId, entry.key)
            .select();
        if (updated.isEmpty) {
          return FailureResponse("Update was not applied.");
        }
      }
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<bool>> updateBranchLocation({
    required String branchId,
    required double lat,
    required double lng,
  }) async {
    try {
      final List<Map<String, dynamic>> updated = await _supabase
          .from(Tables.storages)
          .update({
        StoragesTableColumns.storageLat: lat,
        StoragesTableColumns.storageLng: lng,
      })
          .eq(StoragesTableColumns.branchId, branchId)
          .select();
      if (updated.isEmpty) {
        return FailureResponse("Update was not applied.");
      }
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
  Future<ResponseResult<List<StorageItemModel>>> fetchAllItems() async {
    try {
      final List<Map<String, dynamic>> itemsResponse = await _supabase
          .from(Tables.storageItems)
          .select();

      final List<StorageItemModel> items = itemsResponse
          .map((json) => StorageItemModel.fromJson(json))
          .toList();

      return SuccessResponse(items);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<List<StorageModel>>> fetchStorages() async {
    try {
      final List<Map<String, dynamic>> storagesResponse = await _supabase
          .from(Tables.storages)
          .select()
          .eq(StoragesTableColumns.verified, true)
          .not(StoragesTableColumns.ownerId, 'is', null);

      final List<StorageModel> storages = storagesResponse
          .map((json) => StorageModel.fromJson(json))
          .toList();

      return SuccessResponse(storages);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<List<StorageModel>>> fetchMyStorages() async {
    try {
      final String? id = _supabase.auth.currentUser?.id;
      if (id == null) return FailureResponse("User is not authenticated.");

      final List<Map<String, dynamic>> myStoragesResponse = await _supabase
          .from(Tables.storages)
          .select()
          .eq(StoragesTableColumns.ownerId, id)
          .order(StoragesTableColumns.branchNumber, ascending: true);

      final List<StorageModel> storages = myStoragesResponse
          .map((json) => StorageModel.fromJson(json))
          .toList();

      return SuccessResponse(storages);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<List<StorageProcessModel>>>
  fetchMyStoragesRecords() async {
    try {
      final String? id = _supabase.auth.currentUser?.id;
      if (id == null) return FailureResponse("User is not authenticated.");

      final List<Map<String, dynamic>> recordsResponse = await _supabase
          .from(Tables.storageProcesses)
          .select()
          .eq(StorageProcessTableColumns.ownerId, id);

      final List<StorageProcessModel> records = recordsResponse
          .map((json) => StorageProcessModel.fromJson(json))
          .toList();

      return SuccessResponse(records);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
  Future<ResponseResult<bool>> updateStorages(List<StorageModel> storages) async {
    try {
      for (final StorageModel storage in storages) {
        final List<Map<String, dynamic>> updated = await _supabase
            .from(Tables.storages)
            .update({
          StoragesTableColumns.items: (storage.items)
              .map((item) => item.toJson())
              .toList(),
        })
            .eq(StoragesTableColumns.branchId, storage.branchId)
            .select();
        if (updated.isEmpty) {
          return FailureResponse("Update was not applied.");
        }
      }
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
  Future<ResponseResult<bool>> createStorage(StorageModel storage) async {
    try {
      final String? id = _supabase.auth.currentUser?.id;
      if (id == null) return FailureResponse("User is not authenticated.");

      await _supabase
          .from(Tables.storages)
          .insert(storage.copyWith(ownerId: id).toJson());

      return SuccessResponse(true);
    } on PostgrestException catch (error) {
      return FailureResponse(error.message);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
}

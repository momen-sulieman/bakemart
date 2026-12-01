import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/utils/enums/tables.dart';
import 'package:bakemart/core/utils/enums/storages_table_columns.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepo {
  final SupabaseClient _supabase;

  StorageRepo({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  Future<ResponseResult<List<StorageItemModel>>> fetchAllItems() async {
    try {
      final List<Map<String, dynamic>> itemsResponse = await _supabase
          .from(Tables.storageItems)
          .select();
      final List<StorageItemModel> items = itemsResponse
          .map((item) => StorageItemModel.fromJson(item))
          .toList();
      return SuccessResponse(items);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<bool>> updateStorage(
      StorageModel updatedStorage,
      ) async {
    try {
      if (updatedStorage.bakeryId == null) {
        return FailureResponse("Null ID");
      }
      await _supabase
          .from(Tables.storages)
          .update(updatedStorage.toJson())
          .eq(StoragesTableColumns.bakeryId, updatedStorage.bakeryId!)
          .eq(StoragesTableColumns.branchId, updatedStorage.branchId);
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
}
import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/bakery_model.dart';
import 'package:bakemart/core/shared/models/product_model.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/models/user_model.dart';
import 'package:bakemart/core/utils/enums/storages_table_columns.dart';
import 'package:bakemart/core/utils/enums/user_statuses.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/enums/bakeries_table_columns.dart';
import '../../../core/utils/enums/buckts.dart';
import '../../../core/utils/enums/products_table_columns.dart';
import '../../../core/utils/enums/storage_item_columns.dart';
import '../../../core/utils/enums/tables.dart';
import '../../../core/utils/enums/users_table_columns.dart';

class AdministrationRepo {
  final SupabaseClient _supabase;

  AdministrationRepo({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  Future<ResponseResult<List<UserModel>>> fetchUsers() async {
    try {
      final List<dynamic> response = await _supabase
          .from(Tables.users)
          .select()
          .eq(UsersTableColumns.status, UserStatuses.verificationPending);

      final List<UserModel> users = response
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();

      return SuccessResponse(users);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<List<BakeryModel>>> fetchBakeries() async {
    try {
      final List<dynamic> response = await _supabase
          .from(Tables.bakeries)
          .select()
          .eq(BakeriesTableColumns.verified, false);

      final List<BakeryModel> bakeries = response
          .map((item) => BakeryModel.fromJson(item as Map<String, dynamic>))
          .toList();

      return SuccessResponse(bakeries);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<List<StorageModel>>> fetchMarkets() async {
    try {
      final List<dynamic> response = await _supabase
          .from(Tables.storages)
          .select()
          .eq(StoragesTableColumns.verified, false)
          .not(StoragesTableColumns.ownerId, 'is', null);

      final List<StorageModel> markets = response
          .map((item) => StorageModel.fromJson(item as Map<String, dynamic>))
          .toList();

      return SuccessResponse(markets);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<List<StorageItemModel>>> fetchItems() async {
    try {
      final List<dynamic> response = await _supabase
          .from(Tables.storageItems)
          .select();

      final List<StorageItemModel> items = response
          .map(
            (item) => StorageItemModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();

      return SuccessResponse(items);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<List<ProductModel>>> fetchProducts({
    required List<String> bakeriesIds,
  }) async {
    try {
      if (bakeriesIds.isEmpty) {
        return SuccessResponse([]);
      }

      final List<dynamic> response = await _supabase
          .from(Tables.products)
          .select()
          .inFilter(ProductsTableColumns.bakeryId, bakeriesIds);

      final List<ProductModel> products = response
          .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
          .toList();

      return SuccessResponse(products);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<bool>> setUserVerification({
    required String userId,
    required bool verify,
  }) async {
    try {
      final Map<String, dynamic> updates;
      if (verify) {
        updates = {
          UsersTableColumns.verified: true,
          UsersTableColumns.status: UserStatuses.nothing,
        };
      } else {
        final Map<String, dynamic> current = await _supabase
            .from(Tables.users)
            .select(UsersTableColumns.verificationRejected)
            .eq(UsersTableColumns.id, userId)
            .single();
        final int rejected =
            (current[UsersTableColumns.verificationRejected] as num?)
                ?.toInt() ??
            0;
        updates = {
          UsersTableColumns.verificationRejected: rejected + 1,
          UsersTableColumns.status: UserStatuses.verificationRejected,
        };
      }

      await _supabase
          .from(Tables.users)
          .update(updates)
          .eq(UsersTableColumns.id, userId);

      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<bool>> setBakeryVerification({
    required String bakeryId,
    required bool verify,
  }) async {
    try {
      if (verify) {
        await _supabase
            .from(Tables.bakeries)
            .update({BakeriesTableColumns.verified: true})
            .eq(BakeriesTableColumns.bakeryId, bakeryId);
      } else {
        await _supabase
            .from(Tables.bakeries)
            .delete()
            .eq(BakeriesTableColumns.bakeryId, bakeryId);
      }
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
  Future<ResponseResult<bool>> setMarketVerification({
    required String marketId,
    required bool verify,
  }) async {
    try {
      if (verify) {
        await _supabase
            .from(Tables.storages)
            .update({BakeriesTableColumns.verified: true})
            .eq(StoragesTableColumns.ownerId, marketId);
      } else {
        await _supabase
            .from(Tables.storages)
            .delete()
            .eq(StoragesTableColumns.ownerId, marketId);
      }
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<bool>> updateItem({
    required StorageItemModel item,
  }) async {
    try {
      await _supabase
          .from(Tables.storageItems)
          .update(item.toJson())
          .eq(StorageItemColumns.id, item.id);
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }

  Future<ResponseResult<bool>> addItem({required StorageItemModel item}) async {
    try {
      await _supabase.from(Tables.storageItems).insert(item.toJson());
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
  Future<ResponseResult<bool>> removeItemImage({required String itemId}) async {
    try {
      final removed = await _supabase.storage.from(Buckets.itemsImages).remove([
        "$itemId.jpg",
      ]);
      if (removed.isEmpty) return FailureResponse("Image was not deleted");
      return SuccessResponse(true);
    } on StorageException catch (error) {
      return FailureResponse(error.message);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
  Future<ResponseResult<bool>> setItemHasImage({
    required String itemId,
    required bool hasImage,
  }) async {
    try {
      await _supabase
          .from(Tables.storageItems)
          .update({StorageItemColumns.hasImage: hasImage})
          .eq(StorageItemColumns.id, itemId);
      return SuccessResponse(true);
    } catch (error) {
      return FailureResponse(error.toString());
    }
  }
}

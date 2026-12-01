import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/shared/models/storage_helper.dart';

class SupplierDivisionCubit extends Cubit<String> {
  SupplierDivisionCubit() : super(StorageHelper.allDivision);

  void select(String divisionId) {
    if (divisionId != state) emit(divisionId);
  }
}
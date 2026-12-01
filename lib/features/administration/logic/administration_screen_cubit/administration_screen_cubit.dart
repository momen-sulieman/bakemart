import 'package:flutter_bloc/flutter_bloc.dart';

class AdministrationScreenCubit extends Cubit<int> {
  AdministrationScreenCubit() : super(0);

  void changeTab(int index) => emit(index);
}

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchCubit extends Cubit<String> {
  final TextEditingController controller = TextEditingController();

  SearchCubit() : super('');

  void changed(String text) => emit(text);

  void clear() {
    controller.clear();
    emit('');
  }

  @override
  Future<void> close() {
    controller.dispose();
    return super.close();
  }
}
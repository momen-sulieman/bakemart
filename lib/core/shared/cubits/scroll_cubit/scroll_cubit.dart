import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef ScrollArrows = ({bool start, bool end});

class ScrollCubit extends Cubit<ScrollArrows> {
  ScrollCubit({
    required this.itemCount,
    this.axis = Axis.horizontal,
    this.minItems = 3,
    this.scrollStep = 120,
  }) : super((start: false, end: false)) {
    controller.addListener(_onScroll);
  }

  final int itemCount;
  final Axis axis;
  final int minItems;
  final double scrollStep;
  final ScrollController controller = ScrollController();

  void _onScroll() {
    if (!controller.hasClients) return;
    updateFromMetrics(controller.position);
  }

  void updateFromMetrics(ScrollMetrics metrics) {
    final bool scrollable =
        itemCount >= minItems && metrics.maxScrollExtent > 0;
    final ScrollArrows next = (
    start: scrollable && metrics.pixels > 1,
    end: scrollable && metrics.pixels < metrics.maxScrollExtent - 1,
    );
    if (next != state && !isClosed) emit(next);
  }

  void scrollForward() => _scrollBy(scrollStep);

  void scrollBackward() => _scrollBy(-scrollStep);

  void _scrollBy(double delta) {
    if (!controller.hasClients) return;
    final double target = (controller.offset + delta)
        .clamp(0.0, controller.position.maxScrollExtent)
        .toDouble();
    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Future<void> close() {
    controller.removeListener(_onScroll);
    controller.dispose();
    return super.close();
  }
}
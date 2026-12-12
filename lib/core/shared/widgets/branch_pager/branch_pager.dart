
import 'package:bakemart/core/shared/models/bakery_model.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

typedef PagerOption = ({String id, String label});
typedef PagerTitleBuilder =
Widget Function(BuildContext context, int index, ValueChanged<int> onSelect);

class _PagerDragState {
  final double offset;
  final bool animate;

  const _PagerDragState(this.offset, this.animate);
}

class _PagerDragCubit extends Cubit<_PagerDragState> {
  _PagerDragCubit() : super(const _PagerDragState(0, false));

  bool busy = false;
  int dotStart = 0;

  int resolveDotStart(int active, int count, int visible) {
    final int last = count - visible;
    if (last <= 0) {
      dotStart = 0;
      return 0;
    }
    int start = dotStart.clamp(0, last);
    if (active > start + visible - 2) {
      start = active - (visible - 2);
    } else if (active < start + 1) {
      start = active - 1;
    }
    dotStart = start.clamp(0, last);
    return dotStart;
  }

  void drag(double delta, {required bool canLeft, required bool canRight}) {
    if (busy) return;
    final double raw = state.offset + delta;
    final bool blocked = (raw < 0 && !canLeft) || (raw > 0 && !canRight);
    emit(_PagerDragState(blocked ? state.offset + delta * 0.3 : raw, false));
  }

  void animateTo(double value) => emit(_PagerDragState(value, true));

  void jumpTo(double value) => emit(_PagerDragState(value, false));
}

class _PagerArrow extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PagerArrow({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  static const double slot = 26;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: slot,
        height: 24,
        child: Icon(
          icon,
          size: 14,
          fontWeight: .bold,
          color: ThemingColors.primaryColor.withAlpha(enabled ? 255 : 70),
        ),
      ),
    );
  }
}

class _PagerDots extends StatelessWidget {
  final int count;
  final int activeIndex;
  final int start;
  final double maxWidth;

  const _PagerDots({
    required this.count,
    required this.activeIndex,
    required this.start,
    required this.maxWidth,
  });

  static const double _dotWidth = 10;
  static const double _dotHeight = 5;
  static const double _activeWidth = 20;
  static const double _edgeWidth = 5;
  static const double _edgeHeight = 5;
  static const double _spacing = 8;
  static const double _slot = _dotWidth + _spacing;
  static const double _rowHeight = 12;

  static int visibleFor(double maxWidth) {
    final int visible = (maxWidth / _slot).floor();
    return visible < 4 ? 4 : visible;
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = Colors.blueGrey;
    final Color inactiveColor = Colors.blueGrey.withAlpha((0.3 * 255).toInt());

    final int visible = visibleFor(maxWidth);
    final bool scrolls = count > visible;
    final int shown = scrolls ? visible : count;
    final int first = scrolls ? start : 0;
    final bool hiddenBefore = scrolls && first > 0;
    final bool hiddenAfter = scrolls && first + shown < count;

    bool isEdge(int i) =>
        (hiddenBefore && i == first) ||
            (hiddenAfter && i == first + shown - 1);

    double widthOf(int i) {
      if (i == activeIndex) return _activeWidth;
      return isEdge(i) ? _edgeWidth : _dotWidth;
    }

    double heightOf(int i) =>
        (isEdge(i) && i != activeIndex) ? _edgeHeight : _dotHeight;

    double scrollOffset = 0;
    for (int i = 0; i < first; i++) {
      scrollOffset += widthOf(i) + _spacing;
    }

    double windowWidth = 0;
    for (int i = first; i < first + shown; i++) {
      windowWidth += widthOf(i);
    }
    windowWidth += _spacing * (shown - 1);

    final List<Widget> dots = [
      for (int i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          width: widthOf(i),
          height: heightOf(i),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: i == activeIndex ? activeColor : inactiveColor,
          ),
        ),
    ];

    return SizedBox(
      width: maxWidth,
      child: Center(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: windowWidth,
            height: _rowHeight,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: 0,
                maxWidth: double.infinity,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: scrollOffset),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  builder: (context, offset, child) => Transform.translate(
                    offset: Offset(-offset, 0),
                    child: child,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: _spacing,
                    children: dots,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BranchPager extends StatelessWidget {
  final List<BakeryModel> branches;
  final String selectedBranchId;
  final ValueChanged<String> onBranchChanged;
  final Widget child;
  final bool storage;
  final bool showIndicator;
  final bool enabled;
  final bool expandChild;
  final bool floatingIndicator;
  final double floatingTopOffset;

  const BranchPager({
    required this.branches,
    required this.selectedBranchId,
    required this.onBranchChanged,
    required this.child,
    this.storage = false,
    this.showIndicator = true,
    this.enabled = true,
    this.expandChild = false,
    this.floatingIndicator = false,
    this.floatingTopOffset = 0,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SwipePager(
      options: [
        for (final branch in branches)
          (id: branch.branchId, label: branch.branchName),
      ],
      selectedId: selectedBranchId,
      onChanged: onBranchChanged,
      storage: storage,
      showIndicator: showIndicator,
      enabled: enabled,
      expandChild: expandChild,
      floatingIndicator: floatingIndicator,
      floatingTopOffset: floatingTopOffset,
      child: child,
    );
  }
}

class SwipePager extends StatelessWidget {
  final List<PagerOption> options;
  final String selectedId;
  final ValueChanged<String> onChanged;
  final Widget child;
  final bool storage;
  final bool showIndicator;
  final bool enabled;
  final bool expandChild;
  final bool floatingIndicator;
  final double floatingTopOffset;
  final bool showArrows;
  final bool showDots;
  final PagerTitleBuilder? titleBuilder;

  const SwipePager({
    required this.options,
    required this.selectedId,
    required this.onChanged,
    required this.child,
    this.storage = false,
    this.showIndicator = true,
    this.enabled = true,
    this.expandChild = false,
    this.floatingIndicator = false,
    this.floatingTopOffset = 0,
    this.showArrows = true,
    this.showDots = true,
    this.titleBuilder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return child;
    final int foundIndex = options.indexWhere(
          (option) => option.id == selectedId,
    );
    final int index = foundIndex < 0 ? 0 : foundIndex;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double width = MediaQuery.of(context).size.width;
    final double indicatorWidth = width * 0.5;
    final bool hasNext = index + 1 < options.length;
    final bool hasPrevious = index - 1 >= 0;
    final bool canLeft = isRtl ? hasPrevious : hasNext;
    final bool canRight = isRtl ? hasNext : hasPrevious;
    final double dotsMaxWidth =
        (floatingIndicator ? indicatorWidth - 10 : indicatorWidth) -
            (showArrows ? _PagerArrow.slot * 2 : 0);
    return BlocProvider(
      create: (_) => _PagerDragCubit(),
      child: Builder(
        builder: (context) {
          final dragCubit = context.read<_PagerDragCubit>();
          Future<void> slideTo(int target) async {
            if (dragCubit.busy ||
                target == index ||
                target < 0 ||
                target >= options.length) {
              return;
            }
            final bool leftward = (target > index) != isRtl;
            dragCubit.busy = true;
            dragCubit.animateTo(leftward ? -width : width);
            await Future.delayed(const Duration(milliseconds: 250));
            if (dragCubit.isClosed) return;
            onChanged(options[target].id);
            dragCubit.jumpTo(leftward ? width : -width);
            await Future.delayed(const Duration(milliseconds: 30));
            if (dragCubit.isClosed) return;
            dragCubit.animateTo(0);
            await Future.delayed(const Duration(milliseconds: 250));
            if (!dragCubit.isClosed) dragCubit.busy = false;
          }

          final Widget content = BlocBuilder<_PagerDragCubit, _PagerDragState>(
            builder: (context, drag) {
              return ClipRect(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: drag.offset),
                  duration: drag.animate
                      ? const Duration(milliseconds: 100)
                      : Duration.zero,
                  curve: Curves.easeOutCubic,
                  builder: (context, value, widget) {
                    final double fade =
                        1 - (value.abs() / width).clamp(0.0, 1.0) * 0.6;
                    return Transform.translate(
                      offset: Offset(value, 0),
                      child: Opacity(opacity: fade, child: widget),
                    );
                  },
                  child: child,
                ),
              );
            },
          );

          final Widget label = titleBuilder != null
              ? titleBuilder!(context, index, (target) => slideTo(target))
              : Padding(
            padding: EdgeInsets.symmetric(
              vertical: floatingIndicator ? 4 : 10,
            ),
            child: Text(
              options[index].label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.audiowide(
                fontSize: 12,
                color: Colors.blueGrey,
              ),
            ),
          );

          final Widget dots = Padding(
            padding: EdgeInsets.only(
              top: storage ? 0 : 15,
              bottom: storage ? (floatingIndicator ? 2 : 10) : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              textDirection: TextDirection.ltr,
              children: [
                if (showArrows)
                  _PagerArrow(
                    icon: Icons.arrow_back_ios,
                    enabled: enabled && hasPrevious,
                    onTap: () => slideTo(index - 1),
                  ),
                Expanded(
                  child: _PagerDots(
                    count: options.length,
                    activeIndex: index,
                    start: dragCubit.resolveDotStart(
                      index,
                      options.length,
                      _PagerDots.visibleFor(dotsMaxWidth),
                    ),
                    maxWidth: dotsMaxWidth,
                  ),
                ),
                if (showArrows)
                  _PagerArrow(
                    icon: Icons.arrow_forward_ios,
                    enabled: enabled && hasNext,
                    onTap: () => slideTo(index + 1),
                  ),
              ],
            ),
          );

          final Widget indicatorColumn = Column(
            mainAxisSize: MainAxisSize.min,
            children: storage
                ? [label, if (showDots) dots]
                : [if (showDots) dots, label],
          );

          final Widget indicator = AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: showIndicator
                ? (floatingIndicator
                ? Container(
              width: indicatorWidth,
              padding: const EdgeInsets.only(
                top: 5,
                bottom: 10,
                left: 5,
                right: 5,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: (isDark ? Colors.black : Colors.white)
                    .withAlpha((0.8 * 255).toInt()),
                border: .all(
                  width: 1,
                  color: Colors.blueGrey.withAlpha(
                    (0.26 * 255).toInt(),
                  ),
                ),
              ),
              child: indicatorColumn,
            )
                : SizedBox(width: indicatorWidth, child: indicatorColumn))
                : const SizedBox(width: double.infinity),
          );

          final Widget body = floatingIndicator
              ? Stack(
            children: [
              Positioned.fill(child: content),
              Positioned(
                top: floatingTopOffset,
                left: 0,
                right: 0,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: indicator,
                ),
              ),
            ],
          )
              : Column(
            children: [
              if (!storage)
                (expandChild ? Expanded(child: content) : content),
              indicator,
              if (storage)
                (expandChild ? Expanded(child: content) : content),
            ],
          );

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragUpdate: enabled
                ? (details) {
              dragCubit.drag(
                details.delta.dx,
                canLeft: canLeft,
                canRight: canRight,
              );
            }
                : null,
            onHorizontalDragEnd: enabled
                ? (details) async {
              if (dragCubit.busy) return;
              final double velocity = details.primaryVelocity ?? 0;
              final double offset = dragCubit.state.offset;
              final bool leftward = offset < 0;
              final bool velocityAgrees =
                  velocity.abs() > 700 && (velocity < 0) == leftward;
              final bool passed =
                  offset.abs() > width * 0.3 || velocityAgrees;
              final bool allowed = leftward ? canLeft : canRight;
              if (offset == 0 || !passed || !allowed) {
                dragCubit.animateTo(0);
                return;
              }
              await slideTo((leftward != isRtl) ? index + 1 : index - 1);
            }
                : null,
            child: body,
          );
        },
      ),
    );
  }
}

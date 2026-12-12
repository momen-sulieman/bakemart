import 'package:bakemart/core/dependency_injection/dependency_injection.dart';
import 'package:bakemart/core/shared/cubits/search_cubit/search_cubit.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const int searchBarMinItems = 7;
const double _searchHeight = 40;
const double _listMaxHeight = 220;
const double _borderWidth = 0.7;

class CardSearchMenu extends StatelessWidget {
  final List<String> cards;
  final int selectedIndex;
  final Color borderColor;

  const CardSearchMenu({
    required this.cards,
    required this.selectedIndex,
    required this.borderColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool showSearch = cards.length > searchBarMinItems;
    final Color menuColor = context.isDark
        ? ThemingColors.darkGrey
        : ThemingColors.white;
    return BlocProvider(
      create: (_) => DependencyInjection.getIt<SearchCubit>(),
      child: Builder(
        builder: (context) {
          final SearchCubit searchCubit = context.read<SearchCubit>();
          final Widget list = Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: menuColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(width: _borderWidth, color: borderColor),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _listMaxHeight),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: BlocBuilder<SearchCubit, String>(
                  builder: (context, query) {
                    final String q = showSearch
                        ? query.trim().toLowerCase()
                        : '';
                    final List<int> visible = [
                      for (int i = 0; i < cards.length; i++)
                        if (q.isEmpty ||
                            cards[i].tr().toLowerCase().contains(q))
                          i,
                    ];
                    if (visible.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            "noData".tr(),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      );
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int n = 0; n < visible.length; n++) ...[
                          if (n > 0) const Divider(height: 1),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.pop(context, visible[n]),
                            child: Container(
                              height: 37,
                              width: double.infinity,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Text(
                                cards[visible[n]].tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: visible[n] == selectedIndex
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: visible[n] == selectedIndex
                                      ? ThemingColors.primaryColor
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showSearch) ...[
                _CardSearchField(
                  controller: searchCubit.controller,
                  onChanged: searchCubit.changed,
                  borderColor: borderColor,
                  color: menuColor,
                ),
                Transform.translate(
                  offset: const Offset(0, -_borderWidth),
                  child: list,
                ),
              ] else
                list,
            ],
          );
        },
      ),
    );
  }
}

class _CardSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final Color borderColor;
  final Color color;

  const _CardSearchField({
    required this.controller,
    required this.onChanged,
    required this.borderColor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color hintColor = context.isDark
        ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
        : ThemingColors.black.withAlpha((0.4 * 255).toInt());
    return Container(
      height: _searchHeight,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(width: _borderWidth, color: borderColor),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        cursorHeight: 12,
        cursorColor: hintColor,
        style: const TextStyle(fontSize: 12),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: "search".tr(),
          hintStyle: TextStyle(fontSize: 12, color: hintColor),
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          prefixIcon: Icon(
            Icons.search,
            size: 14,
            color: ThemingColors.primaryColor,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 34,
            minHeight: _searchHeight,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                controller.clear();
                onChanged('');
              },
              child: Icon(Icons.close, size: 14, color: Colors.redAccent),
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 34,
            minHeight: _searchHeight,
          ),
        ),
      ),
    );
  }
}
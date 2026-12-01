import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/constants/constant_icons.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/delivery_sales_cubit/delivery_sales_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/expenses_cubit/expenses_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/expenses_filter_cubit/expenses_filter_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/production_cubit/production_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/shifts_cubit/shifts_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/shifts_filter_cubit/shifts_filter_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/window_sales_cubit/window_sales_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/worker_cubit/worker_cubit.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/ui/worker_tab_screen.dart';
import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../core/dependency_injection/dependency_injection.dart';
import '../tabs/delivery_tab/logic/delivery_cubit/delivery_cubit.dart';
import '../tabs/delivery_tab/ui/delivery_tab_screen.dart';

class WorkTabScreen extends StatelessWidget {
  const WorkTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        extendBody: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: ButtonsTabBar(
            duration: 0,
            buttonMargin: .symmetric(vertical: 6, horizontal: 4),
            splashColor: Colors.transparent,
            backgroundColor: Colors.transparent,
            unselectedBackgroundColor: context.isDark
                ? ThemingColors.lightGrey.withAlpha((0.15 * 255).toInt())
                : ThemingColors.darkGrey.withAlpha((0.09 * 255).toInt()),
            contentPadding: .symmetric(horizontal: 15),
            radius: 50,
            borderWidth: 3,
            borderColor: ThemingColors.primaryColor.withAlpha((0.3*255).toInt()),
            unselectedBorderColor: Colors.transparent,
            labelStyle: TextStyle(
              fontSize: context.locale.languageCode=="ar"? 15:13,
              color: ThemingColors.primaryColor,
              fontWeight: .bold,
            ),
            unselectedLabelStyle: TextStyle(
                fontSize: context.locale.languageCode=="ar"? 15:13,
              color: context.isDark
                  ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                  : ThemingColors.darkGrey.withAlpha((0.5 * 255).toInt()),
            ),
            tabs: [
              Tab(
                icon: Padding(
                  padding: .only(right: 5),
                  child: Icon(Icons.delivery_dining_outlined, size: 22),
                ),
                text: "deliveryTab".tr(),
              ),
              Tab(
                icon: Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: Builder(
                    builder: (context) => SvgPicture.asset(
                      ConstantIcons.bakeryOutlined,
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        IconTheme.of(context).color ?? ThemingColors.primaryColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                text: "bakeryTab".tr(),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocProvider.value(
              value: DependencyInjection.getIt<DeliveryCubit>(),
              child: DeliveryTabScreen(),
            ),
            MultiBlocProvider(
              providers: [
                BlocProvider.value(
                  value: DependencyInjection.getIt<WorkerCubit>(),
                ),
                BlocProvider(
                  create: (context) =>
                      DependencyInjection.getIt<WindowSalesCubit>(),
                ),
                BlocProvider(
                  create: (context) =>
                      DependencyInjection.getIt<DeliverySalesCubit>(),
                ),
                BlocProvider(
                  create: (context) =>
                      DependencyInjection.getIt<ExpensesCubit>(),
                ),
                BlocProvider(
                  create: (context) =>
                      DependencyInjection.getIt<ExpensesFilterCubit>(),
                ),
                BlocProvider(
                  create: (context) =>
                      DependencyInjection.getIt<ProductionCubit>(),
                ),
                BlocProvider(
                  create: (context) => DependencyInjection.getIt<ShiftsCubit>(),
                ),
                BlocProvider(
                  create: (context) =>
                      DependencyInjection.getIt<ShiftsFilterCubit>(),
                ),
              ],
              child: WorkerTabScreen(),
            ),
          ],
        ),
      ),
    );
  }
}

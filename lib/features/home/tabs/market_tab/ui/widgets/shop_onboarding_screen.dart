import 'dart:ui' as ui;
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/home/tabs/market_tab/data/shop_onboarding_pages.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/create_shop_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class ShopOnboardingScreen extends StatelessWidget {
  const ShopOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final MarketTabCubit cubit = context.read<MarketTabCubit>();
    final bool isAr = context.locale.languageCode == 'ar';
    final ui.TextDirection direction = isAr ? ui.TextDirection.rtl : ui.TextDirection.ltr;    final pages = shopOnboardingPages;

    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Directionality(
              textDirection: direction,
              child: PageView.builder(
                controller: cubit.shopOnboardingPageController,
                itemCount: pages.length,
                onPageChanged: cubit.onShopOnboardingPageChanged,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(top: 190),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      image: DecorationImage(
                        image: AssetImage(
                          context.isDark
                              ? pages[index].darkImage
                              : pages[index].lightImage,
                        ),
                        fit: BoxFit.fill,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 30, bottom: 50),
            child: Directionality(
              textDirection: direction,
              child: SmoothPageIndicator(
                controller: cubit.shopOnboardingPageController,
                count: pages.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: ThemingColors.primaryColor,
                  dotColor: ThemingColors.primaryColor.withAlpha(
                    (0.25 * 255).toInt(),
                  ),
                  dotHeight: 4,
                  dotWidth: 8,
                ),
              ),
            ),
          ),
          BlocBuilder<MarketTabCubit, MarketTabState>(
            builder: (context, state) {
              final int currentPage = cubit.shopOnboardingPage;
              return Container(
                height: 100,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    Text(
                      pages[currentPage].title,
                      style: GoogleFonts.audiowide(
                        fontSize: 20,
                        color: ThemingColors.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pages[currentPage].description,
                      textAlign: TextAlign.center,
                      textDirection: direction,
                      style: TextStyle(fontSize: isAr ? 16 : 14),
                    ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 140, top: 40),
            child: SizedBox(
              width: screenWidth * 0.65,
              child: Directionality(
                textDirection: direction,
                child: BlocBuilder<MarketTabCubit, MarketTabState>(
                  builder: (context, state) {
                    final int currentPage = cubit.shopOnboardingPage;
                    final bool isLastPage = currentPage == pages.length - 1;
                    return Row(
                      children: [
                        if (currentPage >= 1)
                          InkWell(
                            splashColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: cubit.previousShopOnboardingPage,
                            child: GlassCard(
                              margin: isAr
                                  ? const EdgeInsets.only(left: 10)
                                  : const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5,
                              ),
                              dark: true,
                              child: const Icon(Icons.arrow_back, size: 18),
                            ),
                          ),
                        Expanded(
                          child: InkWell(
                            splashColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () {
                              if (isLastPage) {
                                CreateShopScreen.show(context);
                              } else {
                                cubit.nextShopOnboardingPage();
                              }
                            },
                            child: GlassCard(
                              margin: EdgeInsets.zero,
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              dark: !isLastPage,
                              green: isLastPage,
                              child: Text(
                                isLastPage
                                    ? "createYourShop".tr()
                                    : "next".tr(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
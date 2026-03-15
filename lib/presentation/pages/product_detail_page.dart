import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_flash_drop/presentation/widgets/app_bar.dart';
import 'package:luxury_flash_drop/presentation/widgets/section_divider.dart';
import 'package:luxury_flash_drop/presentation/widgets/sticky_buy_bar.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/providers/flash_drop_providers.dart';
import '../widgets/auth_badge.dart';
import '../widgets/chart/live_price_chart.dart';
import '../widgets/price/live_price_display.dart';
import '../widgets/price/live_ticker_bar.dart';
import '../widgets/product_hero.dart';

class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productInfoProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppTheme.background,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Column(
          children: [
            // Status bar area
            SafeArea(
              bottom: false,
              child: ProductAppBar(),
            ),
            // Live ticker
            const LiveTickerBar(),
            // Scrollable content
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Hero image + product info
                        ProductHero(product: product),
                        SizedBox(height: 28.h),
                        // Divider
                        SectionDivider(label: 'LIVE PRICING'),
                        SizedBox(height: 16.h),
                        // Live price with animated ticker
                        const LivePriceDisplay(),
                        SizedBox(height: 24.h),
                        // Chart
                        const LivePriceChart(),
                        SizedBox(height: 28.h),
                        // Divider
                        SectionDivider(label: 'SPECIFICATIONS'),
                        SizedBox(height: 16.h),
                        // Specs
                        ProductSpecsRow(product: product),
                        SizedBox(height: 28.h),
                        // Authentication badge
                        AuthBadge(),
                        SizedBox(height: 100.h), // Bottom padding for sticky button
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        // Sticky bottom buy button
        bottomNavigationBar: StickyBuyBar(),
      ),
    );
  }
}

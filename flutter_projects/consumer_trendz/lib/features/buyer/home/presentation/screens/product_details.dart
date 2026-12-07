import 'package:consumer_trendz/core/constants/app_constants.dart';
import 'package:consumer_trendz/core/theme/app_colors.dart';
import 'package:consumer_trendz/core/theme/app_radii.dart';
import 'package:consumer_trendz/core/theme/app_typography.dart';
import 'package:consumer_trendz/core/utils/formatters.dart';
import 'package:consumer_trendz/core/widgets/app_icon.dart';
import 'package:consumer_trendz/core/widgets/app_state_views.dart';
import 'package:consumer_trendz/core/widgets/app_top_bars.dart';
import 'package:consumer_trendz/features/buyer/home/domain/entities/product_entity.dart';
import 'package:flutter/material.dart';

class ProductDetails extends StatelessWidget {
  const ProductDetails({super.key,  this.product});

  final ProductEntity? product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.s16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBackTopBar(backLabel: 'Back'),
          const SizedBox(height: AppSpacing.s24),
          Text("Product Details ", style: AppTypography.title()),
          const SizedBox(height: AppSpacing.s8),
          AppNetworkImage(
            imagePath: product?.imagePath,
            height: 112,
            width: double.infinity,
            borderRadius: AppRadii.radius14,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product!.name,
                  style: AppTypography.h3(color: AppColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        Formatters.usd(product!.price),
                        style: AppTypography.bodyStrong(
                          color: AppColors.forest,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const AppIcon(
                      AppAssets.iconRight,
                      size: 17,
                      color: AppColors.ink,
                    ),
                  ],
                ),]),)
            ],
          ),

        ),

      ) );
  }
}
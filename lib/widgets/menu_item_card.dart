import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../state/cart_provider.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

class MenuItemCard extends StatelessWidget {
  final MenuItem item;
  final bool isHorizontal;

  const MenuItemCard({
    super.key,
    required this.item,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final qty = cart.getQuantity(item.id);
        return isHorizontal
            ? _HorizontalCard(item: item, quantity: qty, cart: cart)
            : _VerticalCard(item: item, quantity: qty, cart: cart);
      },
    );
  }
}

// ── Horizontal Card (list view) ───────────────────────────────────────────────
class _HorizontalCard extends StatelessWidget {
  final MenuItem item;
  final int quantity;
  final CartProvider cart;

  const _HorizontalCard({
    required this.item,
    required this.quantity,
    required this.cart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Veg + Bestseller row
                  Row(
                    children: [
                      VegBadge(isVeg: item.isVeg),
                      const SizedBox(width: 6),
                      if (item.isBestseller) ...[
                        TagChip(
                          label: '⭐ Bestseller',
                          backgroundColor: const Color(0xFFFFF3E0),
                          textColor: const Color(0xFFE65100),
                        ),
                      ],
                      if (item.tags.isNotEmpty && !item.isBestseller) ...[
                        TagChip(label: item.tags.first),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Name
                  Text(
                    item.name,
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Rating
                  StarRating(
                    rating: item.rating,
                    reviewCount: item.reviewCount,
                    fontSize: 11,
                  ),
                  const SizedBox(height: 6),

                  // Description
                  Text(
                    item.description,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Price + Stepper
                  Row(
                    children: [
                      PriceTag(
                        price: item.price,
                        originalPrice: item.originalPrice,
                      ),
                      const Spacer(),
                      QuantityStepper(
                        quantity: quantity,
                        isCompact: true,
                        onAdd: () {
                          HapticFeedback.lightImpact();
                          cart.addItem(item);
                        },
                        onRemove: () {
                          HapticFeedback.lightImpact();
                          cart.removeItem(item);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Image section
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: CachedNetworkImage(
                    imageUrl: item.image,
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 110,
                      height: 110,
                      color: AppColors.surfaceElevated,
                      child: const Icon(
                        Icons.restaurant,
                        color: AppColors.textTertiary,
                        size: 32,
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 110,
                      height: 110,
                      color: AppColors.surfaceElevated,
                      child: const Icon(
                        Icons.broken_image_rounded,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
                // Discount badge
                if (item.originalPrice != null)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${item.discount.toStringAsFixed(0)}% OFF',
                        style: GoogleFonts.dmSans(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Vertical Card (grid / featured) ──────────────────────────────────────────
class _VerticalCard extends StatelessWidget {
  final MenuItem item;
  final int quantity;
  final CartProvider cart;

  const _VerticalCard({
    required this.item,
    required this.quantity,
    required this.cart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.lg),
                  topRight: Radius.circular(AppRadius.lg),
                ),
                child: CachedNetworkImage(
                  imageUrl: item.image,
                  width: double.infinity,
                  height: 120,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 120,
                    color: AppColors.surfaceElevated,
                    child: const Icon(
                      Icons.restaurant,
                      color: AppColors.textTertiary,
                      size: 32,
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 120,
                    color: AppColors.surfaceElevated,
                    child: const Icon(
                      Icons.broken_image_rounded,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              if (item.originalPrice != null)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${item.discount.toStringAsFixed(0)}% OFF',
                      style: GoogleFonts.dmSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VegBadge(isVeg: item.isVeg, size: 14),
                const SizedBox(height: 4),
                Text(
                  item.name,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                StarRating(
                  rating: item.rating,
                  showCount: false,
                  fontSize: 10,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    PriceTag(price: item.price, fontSize: 13),
                    const Spacer(),
                    QuantityStepper(
                      quantity: quantity,
                      isCompact: true,
                      onAdd: () {
                        HapticFeedback.lightImpact();
                        cart.addItem(item);
                      },
                      onRemove: () {
                        HapticFeedback.lightImpact();
                        cart.removeItem(item);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

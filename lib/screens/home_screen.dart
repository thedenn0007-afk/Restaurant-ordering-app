import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../services/menu_data.dart';
import '../state/cart_provider.dart';
import '../state/order_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/floating_cart_bar.dart';
import '../widgets/common_widgets.dart';
import 'search_screen.dart';
import 'owner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late TabController _tabController;
  bool _isScrolled = false;
  String _selectedCategoryId = 'cat_all';
  List<MenuItem> _displayedItems = [];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(() {
        setState(() {
          _isScrolled = _scrollController.offset > 200;
        });
      });
    _tabController = TabController(
      length: MenuData.categories.length,
      vsync: this,
    );
    _displayedItems = MenuData.menuItems;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _selectCategory(String categoryId, int index) {
    setState(() {
      _selectedCategoryId = categoryId;
      _displayedItems = MenuData.getByCategory(categoryId);
    });
    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = MenuData.restaurant;
    final isOwner = context.watch<OrderProvider>().isOwnerMode;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Hero Header
              _buildSliverHeader(restaurant),

              // Restaurant Info
              SliverToBoxAdapter(child: _buildRestaurantInfo(restaurant)),

              // Category Tabs
              SliverPersistentHeader(
                pinned: true,
                delegate: _CategoryTabDelegate(
                  categories: MenuData.categories,
                  selectedId: _selectedCategoryId,
                  onSelect: _selectCategory,
                  tabController: _tabController,
                ),
              ),

              // Bestsellers (only in All category)
              if (_selectedCategoryId == 'cat_all') ...[
                SliverToBoxAdapter(child: _buildBestsellersSection()),
              ],

              // Menu Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: SectionHeader(
                    title: _selectedCategoryId == 'cat_all'
                        ? 'Full Menu'
                        : MenuData.categories
                            .firstWhere((c) => c.id == _selectedCategoryId)
                            .name,
                    subtitle: '${_displayedItems.length} items',
                  ),
                ),
              ),

              // Menu Items
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => MenuItemCard(
                    item: _displayedItems[index],
                    isHorizontal: true,
                  ),
                  childCount: _displayedItems.length,
                ),
              ),

              // Bottom Padding for cart bar
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // Floating top actions when scrolled
          if (_isScrolled) _buildScrolledAppBar(restaurant),

          // Owner Mode Toggle
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 16,
            child: _OwnerModeToggle(),
          ),

          // Floating Cart Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: const FloatingCartBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(Restaurant restaurant) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: false,
      floating: false,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: restaurant.coverImage,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppColors.surfaceElevated,
              ),
              errorWidget: (context, url, error) => Container(
                color: AppColors.surfaceElevated,
                child: const Icon(Icons.restaurant, size: 64, color: AppColors.textTertiary),
              ),
            ),
            // Gradient overlay
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x30000000),
                    Color(0x00000000),
                    Color(0x80000000),
                  ],
                  stops: [0.0, 0.4, 1.0],
                ),
              ),
            ),
            // Bottom restaurant name overlay
            Positioned(
              bottom: 20,
              left: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: GoogleFonts.fraunces(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: [
                        const Shadow(
                          blurRadius: 8,
                          color: Color(0x60000000),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    restaurant.tagline,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        // Search action (top right area)
        Padding(
          padding: const EdgeInsets.only(right: 72, top: 8),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.search_rounded, color: Colors.white, size: 20),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRestaurantInfo(Restaurant restaurant) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats row
          Row(
            children: [
              _InfoPill(
                icon: Icons.star_rounded,
                iconColor: const Color(0xFFFFC107),
                text: '${restaurant.rating} (${_formatCount(restaurant.reviewCount)})',
              ),
              const SizedBox(width: 10),
              _InfoPill(
                icon: Icons.access_time_rounded,
                iconColor: AppColors.accent,
                text: restaurant.deliveryTime,
              ),
              const SizedBox(width: 10),
              _InfoPill(
                icon: Icons.delivery_dining_rounded,
                iconColor: AppColors.info,
                text: restaurant.deliveryFee == 0
                    ? 'Free delivery'
                    : '₹${restaurant.deliveryFee.toStringAsFixed(0)} delivery',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Cuisine tags
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: restaurant.cuisine
                .map((c) => TagChip(
                      label: c,
                      backgroundColor: AppColors.surfaceElevated,
                      textColor: AppColors.textSecondary,
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),

          // Address
          Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  restaurant.address,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBestsellersSection() {
    final bestsellers = MenuData.getBestsellers();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: SectionHeader(
            title: '⭐ Bestsellers',
            subtitle: 'What everyone\'s ordering',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 240,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: bestsellers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => MenuItemCard(
              item: bestsellers[index],
              isHorizontal: false,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildScrolledAppBar(Restaurant restaurant) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          bottom: 8,
          left: 16,
          right: 80,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppShadows.bottom,
        ),
        child: Row(
          children: [
            Text(
              restaurant.name,
              style: GoogleFonts.fraunces(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.search_rounded, color: AppColors.textPrimary),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}

// ── Info Pill ─────────────────────────────────────────────────────────────────
class _InfoPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _InfoPill({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category Tab Persistent Header ────────────────────────────────────────────
class _CategoryTabDelegate extends SliverPersistentHeaderDelegate {
  final List<MenuCategory> categories;
  final String selectedId;
  final Function(String, int) onSelect;
  final TabController tabController;

  _CategoryTabDelegate({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
    required this.tabController,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 8,
              ),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = cat.id == selectedId;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelect(cat.id, index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accent
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text(
                          cat.name,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 53;

  @override
  double get minExtent => 53;

  @override
  bool shouldRebuild(_CategoryTabDelegate oldDelegate) =>
      oldDelegate.selectedId != selectedId;
}

// ── Owner Mode Toggle ─────────────────────────────────────────────────────────
class _OwnerModeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final isOwner = orderProvider.isOwnerMode;
        return GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            orderProvider.toggleOwnerMode();
            if (!isOwner) {
              // Navigate to owner screen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OwnerScreen()),
              );
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isOwner ? AppColors.accent : Colors.black.withOpacity(0.4),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isOwner ? Icons.storefront_rounded : Icons.storefront_outlined,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 5),
                Text(
                  isOwner ? 'Owner' : 'Owner?',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

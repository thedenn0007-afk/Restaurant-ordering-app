import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/order_provider.dart';
import '../theme/app_theme.dart';

class OwnerScreen extends StatefulWidget {
  const OwnerScreen({super.key});

  @override
  State<OwnerScreen> createState() => _OwnerScreenState();
}

class _OwnerScreenState extends State<OwnerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final pending = orderProvider.ownerPendingOrders;
        final active = orderProvider.ownerActiveOrders;
        final completed = orderProvider.ownerCompletedOrders;

        return Scaffold(
          backgroundColor: AppColors.ownerBg,
          body: SafeArea(
            child: Column(
              children: [
                // Owner Header
                _OwnerHeader(
                  pendingCount: pending.length,
                  activeCount: active.length,
                  onClose: () {
                    orderProvider.toggleOwnerMode();
                    Navigator.pop(context);
                  },
                ),

                // Stats Row
                _StatsRow(
                  pending: pending.length,
                  active: active.length,
                  completed: completed.length,
                ),

                const SizedBox(height: 12),

                // Tab Bar
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.ownerSurface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppColors.ownerBg,
                    unselectedLabelColor: AppColors.ownerTextSub,
                    indicator: BoxDecoration(
                      color: AppColors.ownerAccent,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    padding: const EdgeInsets.all(4),
                    labelStyle: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('New'),
                            if (pending.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              _TabBadge(count: pending.length),
                            ],
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Active'),
                            if (active.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              _TabBadge(count: active.length, color: AppColors.warning),
                            ],
                          ],
                        ),
                      ),
                      const Tab(text: 'Done'),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Tab Views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // New Orders
                      pending.isEmpty
                          ? _EmptyState(
                              icon: '📭',
                              title: 'No new orders',
                              subtitle: 'New orders will appear here',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: pending.length,
                              itemBuilder: (context, index) =>
                                  _NewOrderCard(order: pending[index]),
                            ),

                      // Active Orders
                      active.isEmpty
                          ? _EmptyState(
                              icon: '👨‍🍳',
                              title: 'No active orders',
                              subtitle: 'Accepted orders will appear here',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: active.length,
                              itemBuilder: (context, index) =>
                                  _ActiveOrderCard(order: active[index]),
                            ),

                      // Completed Orders
                      completed.isEmpty
                          ? _EmptyState(
                              icon: '✅',
                              title: 'No completed orders',
                              subtitle: 'Finished orders will appear here',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: completed.length,
                              itemBuilder: (context, index) =>
                                  _CompletedOrderCard(order: completed[index]),
                            ),
                    ],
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

// ── Owner Header ──────────────────────────────────────────────────────────────
class _OwnerHeader extends StatelessWidget {
  final int pendingCount;
  final int activeCount;
  final VoidCallback onClose;

  const _OwnerHeader({
    required this.pendingCount,
    required this.activeCount,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.ownerAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.ownerAccent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ember & Oak',
                  style: GoogleFonts.fraunces(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ownerText,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Restaurant Open',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: AppColors.ownerTextSub,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Notification bell
          if (pendingCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.notifications_active_rounded,
                      color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '$pendingCount new',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          GestureDetector(
            onTap: onClose,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.ownerSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.close_rounded,
                color: AppColors.ownerTextSub,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats Row ─────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int pending;
  final int active;
  final int completed;

  const _StatsRow({
    required this.pending,
    required this.active,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _StatChip(label: 'Pending', count: pending, color: AppColors.error),
          const SizedBox(width: 8),
          _StatChip(label: 'Active', count: active, color: AppColors.warning),
          const SizedBox(width: 8),
          _StatChip(label: 'Done', count: completed, color: AppColors.success),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.ownerSurface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: GoogleFonts.fraunces(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: AppColors.ownerTextSub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tab Badge ─────────────────────────────────────────────────────────────────
class _TabBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _TabBadge({required this.count, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withOpacity(0.25),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        '$count',
        style: GoogleFonts.dmSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

// ── New Order Card ────────────────────────────────────────────────────────────
class _NewOrderCard extends StatelessWidget {
  final Order order;

  const _NewOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.read<OrderProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.ownerCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.ownerAccent.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            decoration: BoxDecoration(
              color: AppColors.ownerAccent.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '🔴 NEW ORDER',
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  order.orderNumber,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ownerAccent,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer & time
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.ownerSurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: AppColors.ownerTextSub,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.customerName,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ownerText,
                            ),
                          ),
                          Text(
                            _timeAgo(order.createdAt),
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              color: AppColors.ownerTextSub,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.ownerSurface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        '₹${order.total.toStringAsFixed(0)}',
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ownerAccent,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Items list
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.ownerSurface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Column(
                    children: [
                      ...order.items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: AppColors.ownerAccent.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${item.quantity}',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ownerAccent,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.menuItem.name,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12,
                                      color: AppColors.ownerText,
                                    ),
                                  ),
                                ),
                                Text(
                                  '₹${item.totalPrice.toStringAsFixed(0)}',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: AppColors.ownerTextSub,
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),

                if (order.specialInstructions != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.notes_rounded, size: 14, color: AppColors.warning),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${order.specialInstructions}',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Payment badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: order.paymentMethod == PaymentMethod.onlinePayment
                            ? AppColors.success.withOpacity(0.15)
                            : AppColors.warning.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        order.paymentMethod == PaymentMethod.onlinePayment
                            ? '💳 Paid Online'
                            : '💵 Cash on Delivery',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: order.paymentMethod == PaymentMethod.onlinePayment
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Accept / Reject buttons
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          orderProvider.rejectOrder(order.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.error.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.close_rounded,
                                  color: AppColors.error, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Reject',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          orderProvider.acceptOrder(order.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.success.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Accept Order',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    return '${diff.inHours}h ago';
  }
}

// ── Active Order Card ─────────────────────────────────────────────────────────
class _ActiveOrderCard extends StatelessWidget {
  final Order order;

  const _ActiveOrderCard({required this.order});

  Color get _statusColor {
    switch (order.status) {
      case OrderStatus.confirmed:
        return const Color(0xFF9C27B0);
      case OrderStatus.preparing:
        return AppColors.warning;
      case OrderStatus.ready:
        return AppColors.success;
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.read<OrderProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ownerCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: _statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.status.emoji,
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ownerText,
                      ),
                    ),
                    Text(
                      '${order.orderNumber} · ${order.totalItems} items',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: AppColors.ownerTextSub,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: _statusColor.withOpacity(0.4)),
                ),
                child: Text(
                  order.status.label,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Items summary
          Text(
            order.items.map((i) => '${i.quantity}× ${i.menuItem.name}').join(', '),
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.ownerTextSub,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 12),

          // Action buttons based on status
          if (order.status == OrderStatus.confirmed)
            _OwnerActionButton(
              label: 'Mark as Preparing',
              icon: Icons.restaurant_rounded,
              color: AppColors.warning,
              onTap: () {
                HapticFeedback.mediumImpact();
                orderProvider.setPreparing(order.id);
              },
            ),
          if (order.status == OrderStatus.preparing)
            _OwnerActionButton(
              label: 'Mark as Ready',
              icon: Icons.done_all_rounded,
              color: AppColors.success,
              onTap: () {
                HapticFeedback.mediumImpact();
                orderProvider.setReady(order.id);
              },
            ),
          if (order.status == OrderStatus.ready)
            _OwnerActionButton(
              label: 'Mark as Delivered',
              icon: Icons.delivery_dining_rounded,
              color: AppColors.info,
              onTap: () {
                HapticFeedback.mediumImpact();
                orderProvider.updateOrderStatus(order.id, OrderStatus.delivered);
              },
            ),
        ],
      ),
    );
  }
}

// ── Owner Action Button ───────────────────────────────────────────────────────
class _OwnerActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _OwnerActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Completed Order Card ──────────────────────────────────────────────────────
class _CompletedOrderCard extends StatelessWidget {
  final Order order;

  const _CompletedOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final isRejected = order.status == OrderStatus.rejected;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ownerCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isRejected
              ? AppColors.error.withOpacity(0.2)
              : AppColors.success.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Text(
            order.status.emoji,
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ownerText,
                  ),
                ),
                Text(
                  '${order.orderNumber} · ${order.totalItems} items',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: AppColors.ownerTextSub,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${order.total.toStringAsFixed(0)}',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isRejected ? AppColors.error : AppColors.success,
                ),
              ),
              Text(
                isRejected ? 'Rejected' : 'Delivered',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: AppColors.ownerTextSub,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 52)),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.ownerText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: AppColors.ownerTextSub,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/cart_provider.dart';
import '../state/order_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _selectedPayment = PaymentMethod.onlinePayment;
  final _addressController = TextEditingController(
    text: '45, Koramangala 4th Block, Bengaluru - 560034',
  );
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    setState(() => _isPlacingOrder = true);

    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    // Simulate payment processing
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final order = orderProvider.placeOrder(
      items: cart.items,
      subtotal: cart.subtotal,
      tax: cart.tax,
      deliveryFee: cart.deliveryFee,
      total: cart.total,
      address: _addressController.text,
      paymentMethod: _selectedPayment,
    );

    cart.clear();

    setState(() => _isPlacingOrder = false);

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Checkout',
          style: GoogleFonts.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // Delivery Address
                _SectionCard(
                  title: 'Delivery Address',
                  icon: Icons.location_on_rounded,
                  iconColor: AppColors.error,
                  child: Column(
                    children: [
                      TextField(
                        controller: _addressController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Enter delivery address',
                          hintStyle: GoogleFonts.dmSans(color: AppColors.textTertiary),
                          filled: true,
                          fillColor: AppColors.surfaceElevated,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: GoogleFonts.dmSans(fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _AddressChip(label: 'Home', icon: Icons.home_rounded),
                          const SizedBox(width: 8),
                          _AddressChip(label: 'Work', icon: Icons.business_rounded),
                          const SizedBox(width: 8),
                          _AddressChip(label: 'Other', icon: Icons.location_on_rounded),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Order Summary
                _SectionCard(
                  title: 'Order Summary',
                  icon: Icons.receipt_long_rounded,
                  iconColor: AppColors.accent,
                  child: Column(
                    children: [
                      ...cart.items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${item.quantity}',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.menuItem.name,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                Text(
                                  '₹${item.totalPrice.toStringAsFixed(0)}',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const Divider(height: 20),
                      _CheckoutBillRow('Item Total', cart.subtotal),
                      const SizedBox(height: 4),
                      _CheckoutBillRow(
                        'Delivery',
                        cart.deliveryFee,
                        valuePrefix:
                            cart.deliveryFee == 0 ? '🎉 ' : '',
                        valueText: cart.deliveryFee == 0
                            ? 'FREE'
                            : '₹${cart.deliveryFee.toStringAsFixed(0)}',
                      ),
                      const SizedBox(height: 4),
                      _CheckoutBillRow('GST (5%)', cart.tax),
                      const Divider(height: 16),
                      Row(
                        children: [
                          Text(
                            'Total',
                            style: GoogleFonts.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '₹${cart.total.toStringAsFixed(0)}',
                            style: GoogleFonts.dmSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Payment Method
                _SectionCard(
                  title: 'Payment Method',
                  icon: Icons.payment_rounded,
                  iconColor: AppColors.success,
                  child: Column(
                    children: [
                      _PaymentOption(
                        label: 'Online Payment',
                        subtitle: 'UPI, Cards, Net Banking',
                        icon: Icons.flash_on_rounded,
                        iconColor: const Color(0xFF5C6BC0),
                        isSelected:
                            _selectedPayment == PaymentMethod.onlinePayment,
                        onTap: () => setState(() =>
                            _selectedPayment = PaymentMethod.onlinePayment),
                      ),
                      const SizedBox(height: 8),
                      _PaymentOption(
                        label: 'Cash on Delivery',
                        subtitle: 'Pay when order arrives',
                        icon: Icons.money_rounded,
                        iconColor: AppColors.success,
                        isSelected:
                            _selectedPayment == PaymentMethod.cashOnDelivery,
                        onTap: () => setState(() =>
                            _selectedPayment = PaymentMethod.cashOnDelivery),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),

          // Place Order Button
          _PlaceOrderButton(
            isLoading: _isPlacingOrder,
            total: cart.total,
            paymentMethod: _selectedPayment,
            onTap: _placeOrder,
          ),
        ],
      ),
    );
  }
}

// ── Section Card ──────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// ── Address Chip ──────────────────────────────────────────────────────────────
class _AddressChip extends StatefulWidget {
  final String label;
  final IconData icon;

  const _AddressChip({required this.label, required this.icon});

  @override
  State<_AddressChip> createState() => _AddressChipState();
}

class _AddressChipState extends State<_AddressChip> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _selected = !_selected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _selected ? AppColors.accent.withOpacity(0.1) : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: _selected ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.icon,
              size: 14,
              color: _selected ? AppColors.accent : AppColors.textTertiary,
            ),
            const SizedBox(width: 4),
            Text(
              widget.label,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _selected ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Checkout Bill Row ─────────────────────────────────────────────────────────
class _CheckoutBillRow extends StatelessWidget {
  final String label;
  final double amount;
  final String? valuePrefix;
  final String? valueText;

  const _CheckoutBillRow(
    this.label,
    this.amount, {
    this.valuePrefix,
    this.valueText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          '${valuePrefix ?? ""}${valueText ?? "₹${amount.toStringAsFixed(0)}"}',
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: valueText == 'FREE' ? AppColors.success : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// ── Payment Option ────────────────────────────────────────────────────────────
class _PaymentOption extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent.withOpacity(0.06)
              : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Place Order Button ────────────────────────────────────────────────────────
class _PlaceOrderButton extends StatelessWidget {
  final bool isLoading;
  final double total;
  final PaymentMethod paymentMethod;
  final VoidCallback onTap;

  const _PlaceOrderButton({
    required this.isLoading,
    required this.total,
    required this.paymentMethod,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppShadows.bottom,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 54),
          backgroundColor: AppColors.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        child: isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    paymentMethod == PaymentMethod.onlinePayment
                        ? 'Processing Payment...'
                        : 'Placing Order...',
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    paymentMethod == PaymentMethod.onlinePayment
                        ? Icons.flash_on_rounded
                        : Icons.money_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    paymentMethod == PaymentMethod.onlinePayment
                        ? 'Pay ₹${total.toStringAsFixed(0)}'
                        : 'Place Order · ₹${total.toStringAsFixed(0)}',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

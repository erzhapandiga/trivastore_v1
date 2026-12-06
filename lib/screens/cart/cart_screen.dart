import 'package:material_ui/material_ui.dart';
import '../../models/cart_item.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/topographic_header.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  void _showCheckoutBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: appState,
          builder: (_, _) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlack,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Ringkasan Checkout',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.inputFill.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _CheckoutRow(
                            label: 'Subtotal Produk',
                            value: formatRupiah(appState.selectedCartSubtotal),
                          ),
                          const SizedBox(height: 8),
                          _CheckoutRow(
                            label: 'Ongkos Kirim (COD)',
                            value: formatRupiah(appState.selectedCartShipping),
                          ),
                          const SizedBox(height: 8),
                          _CheckoutRow(
                            label: 'Pajak (PPN 11%)',
                            value: formatRupiah(appState.selectedCartTax),
                          ),
                          const SizedBox(height: 8),
                          _CheckoutRow(
                            label: 'Biaya Layanan',
                            value:
                                formatRupiah(appState.selectedCartServiceFee),
                          ),
                          const Divider(
                            height: 22,
                            color: AppColors.borderLight,
                          ),
                          _CheckoutRow(
                            label: 'Total',
                            value:
                                formatRupiah(appState.selectedCartGrandTotal),
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    PillButton(
                      label: 'BUAT PESANAN',
                      onPressed: () {
                        final paidTotal = appState.selectedCartGrandTotal;
                        appState.completeCheckout();
                        Navigator.of(sheetContext).pop();
                        _showOrderSuccessModal(context, paidTotal);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showOrderSuccessModal(BuildContext context, int paidTotal) {
    final orderNumber =
        '#TRV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlack,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pesanan Berhasil Dibuat!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Nomor Pesanan $orderNumber\nTotal COD: ${formatRupiah(paidTotal)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              PillButton(
                label: 'Lihat Belanja Lainnya',
                height: 46,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  appState.setTabIndex(0);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = appState.cartItems;

    return Column(
      children: [
        const TopographicWaveHeader(
          height: 132,
          waveDepth: 26,
          showSilverRibbon: false,
          child: Center(
            child: Text(
              'Keranjang',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.shopping_cart_outlined,
                          size: 54,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Keranjang kamu masih kosong',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Temukan iPhone Grade A pilihan dengan garansi 30 hari.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: 200,
                          child: PillButton(
                            label: 'Jelajahi Katalog',
                            height: 44,
                            onPressed: () => appState.setTabIndex(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    final item = items[index];
                    return _CartItemCard(
                      item: item,
                      isWishlisted: appState.isWishlisted(item.product.id),
                      onToggleSelect: () =>
                          appState.toggleCartSelection(item.id),
                      onToggleWishlist: () =>
                          appState.toggleWishlist(item.product.id),
                      onDecrement: () =>
                          appState.updateCartQuantity(item.id, -1),
                      onIncrement: () =>
                          appState.updateCartQuantity(item.id, 1),
                    );
                  },
                ),
        ),
        // Bottom dynamic summary + Checkout Sekarang
        Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Produk Terpilih',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    formatRupiah(appState.selectedCartSubtotal),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PillButton(
                label: 'Checkout Sekarang',
                backgroundColor: appState.hasCheckedCartItems
                    ? AppColors.primaryBlack
                    : AppColors.silverMid,
                onPressed: appState.hasCheckedCartItems
                    ? () => _showCheckoutBottomSheet(context)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.isWishlisted,
    required this.onToggleSelect,
    required this.onToggleWishlist,
    required this.onDecrement,
    required this.onIncrement,
  });

  final CartItem item;
  final bool isWishlisted;
  final VoidCallback onToggleSelect;
  final VoidCallback onToggleWishlist;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Rounded black checkbox
          GestureDetector(
            onTap: onToggleSelect,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: item.isSelected
                    ? AppColors.primaryBlack
                    : AppColors.inputFill,
                borderRadius: BorderRadius.circular(6),
              ),
              child: item.isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          // Product thumbnail
          Container(
            width: 72,
            height: 82,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: IPhoneDeviceGraphic(
                bodyColor: item.selectedColor,
                isPro: item.product.isProModel,
                hasDynamicIsland: item.product.hasDynamicIsland,
                height: 62,
                showDualView: true,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.product.series} ${item.selectedStorage}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onToggleWishlist,
                      child: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: isWishlisted
                            ? AppColors.badgeRed
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: AppColors.starAmber,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      item.product.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: [
                    _MiniGreyBadge('Battery ${item.product.batteryHealth}%'),
                    _MiniGreyBadge(item.product.grade),
                    _MiniGreyBadge(item.selectedColorName),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatRupiah(item.unitPrice),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepperBtn(icon: Icons.remove, onTap: onDecrement),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          _StepperBtn(icon: Icons.add, onTap: onIncrement),
                        ],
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
}

class _MiniGreyBadge extends StatelessWidget {
  const _MiniGreyBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  const _StepperBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Icon(icon, size: 15, color: AppColors.primaryBlack),
      ),
    );
  }
}

class _CheckoutRow extends StatelessWidget {
  const _CheckoutRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 13.5,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/theme.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../profile/addresses_screen.dart';
import '../profile/payment_methods_screen.dart';
import '../../models/user.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final int _currentStep = 2;
  String _selectedPayment = 'Card';
  int _selectedAddressIndex = -1;
  int _selectedCardIndex = 0;
  bool _isPlacingOrder = false;

  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preSelectDefaults();
    });
  }

  void _preSelectDefaults() {
    final user = context.read<AuthProvider>().user;
    if (user != null && user.addresses.isNotEmpty) {
      final defIndex =
          user.addresses.indexWhere((a) => a['isDefault'] == true);
      setState(() {
        _selectedAddressIndex = defIndex != -1 ? defIndex : 0;
      });
    }
  }

  void _navigateToAddresses() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddressesScreen()),
    );
    if (mounted) {
      _preSelectDefaults();
    }
  }

  void _navigateToPayments() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
    );
    if (mounted) {
      setState(() {
        // Reset card index if cards changed
        final user = context.read<AuthProvider>().user;
        if (user != null && _selectedCardIndex >= user.cards.length) {
          _selectedCardIndex = 0;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('CHECKOUT'),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: user == null
          ? const Center(child: Text('Please sign in to complete checkout'))
          : Column(
              children: [
                // Step Progress Indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 24, horizontal: 48),
                  color: Colors.white,
                  child: Row(
                    children: [
                      _buildStep(1, 'Bag', _currentStep >= 1),
                      _buildStepConnector(_currentStep >= 2),
                      _buildStep(2, 'Payment', _currentStep >= 2),
                      _buildStepConnector(_currentStep >= 3),
                      _buildStep(3, 'Review', _currentStep >= 3),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Shipping Address Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('SHIPPING ADDRESS',
                                style: theme.textTheme.labelMedium
                                    ?.copyWith(letterSpacing: 2)),
                            TextButton(
                              onPressed: _navigateToAddresses,
                              child: const Text('Manage',
                                  style: TextStyle(color: primaryColor)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (user.addresses.isEmpty)
                          _buildEmptyPlaceholder(
                            context,
                            'No shipping address found.',
                            'ADD ADDRESS',
                            _navigateToAddresses,
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: user.addresses.length,
                            itemBuilder: (context, index) {
                              final addr = user.addresses[index];
                              final isSelected =
                                  _selectedAddressIndex == index;
                              return GestureDetector(
                                onTap: () => setState(
                                    () => _selectedAddressIndex = index),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _buildAddressCard(
                                    addr['title'] ?? 'Address',
                                    '${addr['street'] ?? ''}, ${addr['city'] ?? ''}',
                                    isSelected,
                                  ),
                                ),
                              );
                            },
                          ),

                        const SizedBox(height: 24),

                        // Payment Method Section
                        Text('PAYMENT METHOD',
                            style: theme.textTheme.labelMedium
                                ?.copyWith(letterSpacing: 2)),
                        const SizedBox(height: 16),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1,
                          children: [
                            _buildPaymentItem('Card', Icons.credit_card),
                            _buildPaymentItem(
                                'Cash', Icons.payments_outlined),
                            _buildPaymentItem('Wallet',
                                Icons.account_balance_wallet_outlined),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Card Selection if payment is 'Card'
                        if (_selectedPayment == 'Card') ...[
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('SELECT CARD',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: textSecondary,
                                      letterSpacing: 1)),
                              TextButton(
                                onPressed: _navigateToPayments,
                                child: const Text('Manage',
                                    style:
                                        TextStyle(color: primaryColor)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (user.cards.isEmpty)
                            _buildEmptyPlaceholder(
                              context,
                              'No saved payment cards found.',
                              'ADD CARD',
                              _navigateToPayments,
                            )
                          else
                            _buildCardDropdown(user.cards),
                        ],

                        const SizedBox(height: 32),

                        // Summary section
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(24)),
                          child: Column(
                            children: [
                              _buildSummaryLine('Subtotal',
                                  'Rs. ${cart.totalAmount.toStringAsFixed(0)}'),
                              const SizedBox(height: 12),
                              _buildSummaryLine('Shipping', 'FREE'),
                              const Divider(
                                  height: 32, color: outlineVariant),
                              _buildSummaryLine('Grand Total',
                                  'Rs. ${cart.totalAmount.toStringAsFixed(0)}',
                                  isTotal: true),
                            ],
                          ),
                        ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomSheet: user == null
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              color: Colors.white,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isPlacingOrder
                      ? null
                      : () => _handlePlaceOrder(user, cart),
                  child: _isPlacingOrder
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          'CONFIRM ORDER (Rs. ${cart.totalAmount.toStringAsFixed(0)})'),
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyPlaceholder(BuildContext context, String text,
      String btnText, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(text,
              style:
                  const TextStyle(color: textSecondary, fontSize: 13)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              minimumSize: Size.zero,
            ),
            child: Text(btnText, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildCardDropdown(List<Map<String, dynamic>> cards) {
    // If index out of range reset it
    if (_selectedCardIndex >= cards.length) {
      _selectedCardIndex = 0;
    }
    final selectedCard = cards[_selectedCardIndex];

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: backgroundColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          builder: (context) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SELECT A PAYMENT CARD',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: cards.length,
                      itemBuilder: (context, index) {
                        final card = cards[index];
                        final isSel = index == _selectedCardIndex;
                        return ListTile(
                          leading: const Icon(Icons.credit_card,
                              color: primaryColor),
                          title: Text(card['cardNumber'] ?? ''),
                          subtitle:
                              Text(card['cardholderName'] ?? ''),
                          trailing: isSel
                              ? const Icon(Icons.check_circle,
                                  color: primaryColor)
                              : null,
                          onTap: () {
                            setState(() {
                              _selectedCardIndex = index;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: outlineVariant.withValues(alpha: 0.3))),
        child: Row(
          children: [
            const Icon(Icons.credit_card, color: primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      selectedCard['cardNumber'] ??
                          '•••• •••• •••• ••••',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(selectedCard['cardholderName'] ?? '',
                      style: const TextStyle(
                          color: textSecondary, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.expand_more, color: textSecondary),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePlaceOrder(
      AppUser user, CartProvider cart) async {
    final messenger = ScaffoldMessenger.of(context);

    if (cart.items.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Your bag is empty'),
            backgroundColor: Colors.red),
      );
      return;
    }

    if (_selectedAddressIndex == -1 ||
        _selectedAddressIndex >= user.addresses.length) {
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Please select or add a shipping address'),
            backgroundColor: Colors.red),
      );
      return;
    }

    if (_selectedPayment == 'Card' && user.cards.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Please select or add a payment card'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isPlacingOrder = true;
    });

    final address = user.addresses[_selectedAddressIndex];
    final cardDetail = _selectedPayment == 'Card'
        ? user.cards[_selectedCardIndex]
        : null;

    final orderData = {
      'userId': user.id,
      'items': cart.items.map((item) => item.toMap()).toList(),
      'total': cart.totalAmount,
      'status': 'Pending',
      'createdAt': DateTime.now().toIso8601String(),
      'deliveryAddress': {
        'id': address['id'],
        'title': address['title'],
        'street': address['street'],
        'city': address['city'],
        'postalCode': address['postalCode'],
        'phone': address['phone'],
      },
      'paymentMethod': _selectedPayment,
      if (cardDetail != null)
        'cardDetail': {
          'cardholderName': cardDetail['cardholderName'],
          'cardNumber': cardDetail['cardNumber'],
          'cardType': cardDetail['cardType'],
        }
    };

    bool ok = await _firestoreService.placeOrder(orderData);

    if (!mounted) return;

    setState(() {
      _isPlacingOrder = false;
    });

    if (ok) {
      cart.clearCart();
      _showSuccessDialog(context);
    } else {
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Failed to place order. Try again.'),
            backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isActive ? primaryColor : outlineVariant,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text('$step',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 10,
                fontWeight:
                    isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? primaryColor : textSecondary)),
      ],
    );
  }

  Widget _buildStepConnector(bool isActive) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(left: 8, right: 8, bottom: 12),
        height: 2,
        color: isActive
            ? primaryColor
            : outlineVariant.withValues(alpha: 0.3),
      ),
    );
  }

  Widget _buildAddressCard(
      String title, String address, bool isSelected) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isSelected
                ? primaryColor
                : outlineVariant.withValues(alpha: 0.3)),
        boxShadow: isSelected
            ? [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10)
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color:
                        isSelected ? primaryColor : outlineVariant)),
            child: CircleAvatar(
                radius: 6,
                backgroundColor:
                    isSelected ? primaryColor : Colors.transparent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(address,
                    style: const TextStyle(
                        color: textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentItem(String label, IconData icon) {
    bool isSelected = _selectedPayment == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedPayment = label),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isSelected
                  ? primaryColor
                  : outlineVariant.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: isSelected ? Colors.white : primaryColor),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                    color: isSelected ? Colors.white : textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryLine(String label, String value,
      {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isTotal ? textPrimary : textSecondary,
                fontWeight:
                    isTotal ? FontWeight.bold : FontWeight.w400)),
        Text(value,
            style: TextStyle(
                color: isTotal ? primaryColor : textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: isTotal ? 18 : 14)),
      ],
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 24),
            const Icon(Icons.check_circle,
                color: Colors.green, size: 80),
            const SizedBox(height: 24),
            Text('Order Placed!',
                style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 16),
            const Text('Your elegant selection is being prepared.',
                textAlign: TextAlign.center,
                style: TextStyle(color: textSecondary)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context)
                      .popUntil((route) => route.isFirst);
                },
                child: const Text('BACK TO SHOP'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

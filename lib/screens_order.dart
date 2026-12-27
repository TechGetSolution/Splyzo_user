import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'models.dart';
import 'screens_features.dart';
import 'screens_help.dart';
import 'location_service.dart';
import 'screens_shop.dart' show openCart;
import 'tracking.dart';
import 'theme.dart';
import 'widgets.dart';

// ---------------- Cart ----------------

class CartScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onContinueShopping;
  const CartScreen({
    super.key,
    required this.state,
    required this.onContinueShopping,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        final List<CartItem> items = state.cartItems;
        return Scaffold(
          appBar: AppBar(title: const Text('My Cart')),
          body: ResponsiveBody(
            maxWidth: 860,
            child: items.isEmpty
                ? Column(
                    children: <Widget>[
                      const EmptyState(
                        icon: Icons.shopping_cart_outlined,
                        title: 'Cart khaali hai',
                        subtitle:
                            'Cement, bricks, steel... jo chahiye add karo.',
                      ),
                      PrimaryButton(
                        label: 'Shopping shuru karo',
                        onPressed: onContinueShopping,
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.only(top: 16, bottom: 24),
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.mintSoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.location_on,
                                color: AppColors.orange),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text('Delivery location',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textDark)),
                                  Text(state.site,
                                      style: const TextStyle(
                                          color: AppColors.textGrey)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SectionTitle(
                        title: 'Items in your cart',
                        actionLabel:
                            '${items.length} products • ${state.cartCount} units',
                      ),
                      ..._groupedCartItems(context, state, items),
                      const SectionTitle(title: 'Price Details'),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: <Widget>[
                            _priceRow(
                                'MRP total',
                                money(items.fold<double>(
                                    0,
                                    (double sum, CartItem i) =>
                                        sum + i.mrpTotal))),
                            const SizedBox(height: 10),
                            _priceRow('Item subtotal (discount ke baad)',
                                money(state.cartSubtotal)),
                            if (items.fold<double>(
                                    0,
                                    (double sum, CartItem i) =>
                                        sum + i.savings) >
                                0) ...<Widget>[
                              const SizedBox(height: 10),
                              Row(children: <Widget>[
                                const Expanded(
                                  child: Text('Aapki bachat',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.green)),
                                ),
                                Text(
                                    '- ${money(items.fold<double>(0, (double sum, CartItem i) => sum + i.savings))}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.green)),
                              ]),
                            ],
                            const SizedBox(height: 10),
                            _priceRow('Delivery (estimate)',
                                '${money(49)} - ${money(99)}'),
                            const SizedBox(height: 4),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                  'Standard ${'₹49'}, Express 30 min ${'₹99'} — checkout par choose karo.',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.textGrey)),
                            ),
                            const Divider(height: 28),
                            _priceRow('Total (delivery ke saath approx)',
                                '${money(state.cartSubtotal + 49)} - ${money(state.cartSubtotal + 99)}',
                                bold: true),
                            const SizedBox(height: 12),
                            const Row(children: <Widget>[
                              SmallBadge(
                                  label: 'Instant Delivery',
                                  bg: Color(0xFFFFEFE0),
                                  fg: AppColors.orange,
                                  icon: Icons.bolt),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text('30 minute mein site par delivery',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey)),
                              ),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.mintSoft.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(Icons.check_circle_outline,
                                color: AppColors.green, size: 20),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text('Splyzo Store se delivery',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textDark)),
                                  SizedBox(height: 4),
                                  Text(
                                    'Saara material Splyzo ki taraf se ek saath deliver hoga.',
                                    style: TextStyle(
                                        color: AppColors.textGrey,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          bottomNavigationBar: items.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: PrimaryButton(
                      label: 'Proceed to Checkout →',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CheckoutScreen(state: state),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        );
      },
    );
  }

  /// Cart ki ek hi list (Splyzo Store), har item par delete + Undo.
  List<Widget> _groupedCartItems(
      BuildContext context, AppState state, List<CartItem> items) {
    final List<Widget> out = <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: Row(children: <Widget>[
          const Icon(Icons.storefront_outlined,
              size: 18, color: AppColors.orange),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Splyzo Store',
                style: TextStyle(
                    fontWeight: FontWeight.w900, color: AppColors.primary)),
          ),
          Text('${items.length} products',
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
        ]),
      ),
    ];
    for (final CartItem item in items) {
      out.add(Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 64,
              child: ProductVisual(product: item.product, height: 64),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(item.product.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark)),
                  if (item.variantLabel.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    SmallBadge(
                        label: item.variantLabel,
                        bg: const Color(0xFFFFEFE0),
                        fg: AppColors.orange,
                        icon: Icons.inventory_2_outlined),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '${item.quantity} ${item.unitLabel} × ${money(item.unitPrice)}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(money(item.total),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary)),
                        if (item.savings > 0)
                          Text('Bachat ${money(item.savings)}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.green)),
                      ]),
                  const SizedBox(height: 10),
                  QuantityStepper(
                    quantity: item.quantity,
                    onChanged: (int v) => state.setCartItemQuantity(item, v),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Cart se hatao',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () {
                final int qty = item.quantity;
                state.setCartItemQuantity(item, 0);
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.product.name} cart se hataya gaya'),
                    duration: const Duration(seconds: 4),
                    behavior: SnackBarBehavior.floating,
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () =>
                          state.addToCart(item.product, qty, item.variant),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ));
    }
    return out;
  }

  Widget _priceRow(String label, String value, {bool bold = false}) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
              color: AppColors.textDark,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}

// ---------------- Checkout ----------------

class CheckoutScreen extends StatefulWidget {
  final AppState state;
  const CheckoutScreen({super.key, required this.state});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _address;
  late final TextEditingController _name;
  late final TextEditingController _phone;
  String _payment = 'Cash on Delivery (COD)';
  bool _placing = false;
  String _deliveryOption = 'EXPRESS';
  DateTime? _scheduledAt;
  final TextEditingController _coupon = TextEditingController();
  bool _couponApplied = false;
  String? _couponMessage;

  double get _deliveryCharge => _deliveryOption == 'EXPRESS' ? 99 : 49;
  double get _discount {
    if (!_couponApplied) return 0;
    final double d = widget.state.cartSubtotal * 0.10;
    return d > 500 ? 500 : d;
  }

  double get _grandTotal =>
      widget.state.cartSubtotal - _discount + _deliveryCharge;

  @override
  void initState() {
    super.initState();
    _address = TextEditingController(text: '${widget.state.site}, India');
    _name = TextEditingController(
      text: widget.state.userName == 'Splyzo Customer'
          ? 'Site Manager'
          : widget.state.userName,
    );
    _phone = TextEditingController(text: widget.state.phone);
  }

  @override
  void dispose() {
    _address.dispose();
    _name.dispose();
    _phone.dispose();
    _coupon.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.state.cartItems.isEmpty) return;
    setState(() => _placing = true);
    final OrderModel order = await widget.state.placeOrder(
      address: _address.text.trim(),
      contactName: _name.text.trim(),
      contactPhone: _phone.text.trim(),
      paymentMethod: _payment,
      deliveryOption: _deliveryOption,
      couponCode: _couponApplied ? 'SPLYZO10' : null,
      discount: _discount,
      deliveryCharge: _deliveryCharge,
      scheduledAt: _scheduledAt?.toIso8601String(),
    );
    if (!mounted) return;
    setState(() => _placing = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrderPlacedScreen(state: widget.state, order: order),
      ),
    );
  }

  void _applyCoupon() {
    final String code = _coupon.text.trim().toUpperCase();
    setState(() {
      if (code == 'SPLYZO10') {
        _couponApplied = true;
        _couponMessage = 'Coupon lag gaya! 10% off milega (max Rs 500).';
      } else {
        _couponApplied = false;
        _couponMessage =
            'Ye coupon sahi nahi hai. Demo coupon SPLYZO10 try karo.';
      }
    });
  }

  Future<void> _pickSchedule() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (time == null) return;
    setState(() => _scheduledAt =
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        actions: const <Widget>[
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.lock_outline, color: AppColors.orange),
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 760,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: <Widget>[
              const SectionTitle(title: 'Delivery details'),
              TextFormField(
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Delivery site address *',
                  hintText: 'Lal Bazar, India',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty)
                    ? 'Address zaroori hai'
                    : null,
              ),
              const SectionTitle(title: 'Contact details'),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Receiver name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (String? v) =>
                    (v == null || v.trim().isEmpty) ? 'Naam zaroori hai' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Mobile number *',
                  prefixText: '+91 ',
                  prefixIcon: Icon(Icons.phone_android_outlined),
                  counterText: '',
                ),
                validator: (String? v) => (v == null || v.trim().length != 10)
                    ? 'Sahi 10-digit number daalo'
                    : null,
              ),
              const SectionTitle(title: 'Delivery option'),
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Row(children: <Widget>[
                  Icon(Icons.check_circle_outline,
                      size: 17, color: AppColors.green),
                  SizedBox(width: 6),
                  Expanded(
                      child: Text(
                          'No minimum quantity - chhota order bhi chalega',
                          style: TextStyle(
                              color: AppColors.green,
                              fontWeight: FontWeight.w700,
                              fontSize: 13))),
                ]),
              ),
              ...<List<String>>[
                <String>['EXPRESS', 'Express - 30 minute delivery', 'Rs 99'],
                <String>['STANDARD', 'Standard - aaj shaam tak', 'Rs 49'],
                <String>[
                  'SCHEDULED',
                  'Scheduled - apni date/time par',
                  'Rs 49'
                ],
              ].map((List<String> opt) {
                final bool selected = _deliveryOption == opt[0];
                return InkWell(
                  onTap: () => setState(() => _deliveryOption = opt[0]),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color:
                                selected ? AppColors.orange : AppColors.border,
                            width: selected ? 1.8 : 1)),
                    child: Row(children: <Widget>[
                      Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color:
                              selected ? AppColors.orange : AppColors.textGrey),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(opt[1],
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark))),
                      Text(opt[2],
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary)),
                    ]),
                  ),
                );
              }),
              if (_deliveryOption == 'SCHEDULED')
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton.icon(
                    onPressed: _pickSchedule,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(_scheduledAt == null
                        ? 'Date aur time choose karo'
                        : 'Scheduled: ${_scheduledAt!.day}/${_scheduledAt!.month}/${_scheduledAt!.year} ${_scheduledAt!.hour}:${_scheduledAt!.minute.toString().padLeft(2, '0')}'),
                  ),
                ),
              const SectionTitle(title: 'Coupon code'),
              Row(children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _coupon,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'Coupon code daalo (demo: SPLYZO10)',
                      prefixIcon: Icon(Icons.local_offer_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _applyCoupon,
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(96, 52)),
                    child: const Text('Apply'),
                  ),
                ),
              ]),
              if (_couponMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_couponMessage!,
                      style: TextStyle(
                          color: _couponApplied ? AppColors.green : Colors.red,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ),
              const SectionTitle(title: 'Payment Modes'),
              ...<List<dynamic>>[
                <dynamic>[
                  'Cash on Delivery (COD)',
                  Icons.payments_outlined,
                  'Material milne par cash do'
                ],
                <dynamic>[
                  'UPI',
                  Icons.account_balance_wallet_outlined,
                  'GPay / PhonePe / Paytm'
                ],
                <dynamic>[
                  'Card',
                  Icons.credit_card_outlined,
                  'Debit / Credit card'
                ],
                <dynamic>[
                  'Bank Transfer',
                  Icons.account_balance_outlined,
                  'NEFT / IMPS se seedha transfer'
                ],
              ].map((List<dynamic> mode) {
                final String method = mode[0] as String;
                final bool selected = _payment == method;
                return InkWell(
                  onTap: () => setState(() => _payment = method),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFFFF8EC) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.orange : AppColors.border,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                              color: AppColors.mintSoft,
                              borderRadius: BorderRadius.circular(12)),
                          child: Icon(mode[1] as IconData,
                              color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(method,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark)),
                              Text(mode[2] as String,
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.textGrey)),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color:
                              selected ? AppColors.orange : AppColors.textGrey,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const Row(children: <Widget>[
                Icon(Icons.lock_outline, size: 16, color: AppColors.green),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'All payment methods are secure • 100% Safe payment',
                    style: TextStyle(
                        color: AppColors.green,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ]),
              const SectionTitle(title: 'Order summary'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                            child: Text(
                                '${state.cartItems.length} product types')),
                        Text(money(state.cartSubtotal),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_discount > 0) ...<Widget>[
                      Row(children: <Widget>[
                        const Expanded(
                            child: Text('Coupon discount (SPLYZO10)',
                                style: TextStyle(color: AppColors.green))),
                        Text('- ${money(_discount)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.green)),
                      ]),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: <Widget>[
                        Expanded(
                            child: Text(
                                'Delivery (${_deliveryOption == 'EXPRESS' ? 'Express 30 min' : _deliveryOption == 'SCHEDULED' ? 'Scheduled' : 'Standard'})')),
                        Text(money(_deliveryCharge),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const Divider(height: 28),
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text('Total dena hai',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w900)),
                        ),
                        Text(money(_grandTotal),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: PrimaryButton(
            label: 'Proceed to Pay →',
            loading: _placing,
            onPressed: _placeOrder,
          ),
        ),
      ),
    );
  }
}

// ---------------- Order Placed ----------------

class OrderPlacedScreen extends StatelessWidget {
  final AppState state;
  final OrderModel order;
  const OrderPlacedScreen({
    super.key,
    required this.state,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order placed')),
      body: ResponsiveBody(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.only(top: 32, bottom: 32),
          children: <Widget>[
            Center(
              child: Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2F5E9),
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.check, size: 58, color: AppColors.green),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Order request received!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Splyzo Store par aapka order pack ho raha hai.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: <Widget>[
                  _row('Order reference', order.id),
                  const SizedBox(height: 12),
                  _row('Items subtotal', money(order.total)),
                  const SizedBox(height: 12),
                  _row('Delivery site', order.address),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      const Expanded(child: Text('Status')),
                      StatusChip(label: order.statusLabel, positive: false),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'You can follow your order status from the Orders tab.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Track My Order →',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        TrackOrderScreen(state: state, order: order),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context)
                  .popUntil((Route<dynamic> r) => r.isFirst),
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: <Widget>[
        Expanded(
            child:
                Text(label, style: const TextStyle(color: AppColors.textGrey))),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.textDark)),
      ],
    );
  }
}

// ---------------- My Orders ----------------

class OrdersScreen extends StatefulWidget {
  final AppState state;
  const OrdersScreen({super.key, required this.state});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _filter = 'All';

  List<OrderModel> get _filtered {
    return widget.state.orders.where((OrderModel o) {
      if (_filter == 'Active') return o.isActive;
      if (_filter == 'Delivered') return o.status == 'DELIVERED';
      if (_filter == 'Cancelled') return o.status == 'CANCELLED';
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          appBar: AppBar(title: const Text('My Orders')),
          body: ResponsiveBody(
            maxWidth: 860,
            child: ListView(
              padding: const EdgeInsets.only(top: 16, bottom: 32),
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  children: <String>['All', 'Active', 'Delivered', 'Cancelled']
                      .map((String f) {
                    return ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                      labelStyle: TextStyle(
                        color: _filter == f ? Colors.white : AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }).toList(),
                ),
                const SectionTitle(title: 'Recent orders'),
                if (_filtered.isEmpty)
                  const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Is filter mein koi order nahi hai',
                    subtitle: 'Pehla order place karo, yahan dikhega.',
                  )
                else
                  ..._filtered.map((OrderModel order) {
                    return InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TrackOrderScreen(
                                state: widget.state, order: order),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    'Order #${order.id}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGrey,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusChip(
                                  label: order.statusLabel,
                                  positive: order.status == 'DELIVERED',
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: AppColors.mintSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.inventory_2_outlined,
                                      color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        order.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textDark),
                                      ),
                                      Text(
                                        '${order.itemTypes} product type(s) • ${order.address}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textGrey),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        money(order.total),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.primary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text(
                                  order.dateLabel,
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.textGrey),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    final int added =
                                        widget.state.reorder(order);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(added > 0
                                              ? '$added item(s) cart mein wapas add ho gaye'
                                              : 'Ye items abhi stock mein nahi hain')),
                                    );
                                  },
                                  icon: const Icon(Icons.replay, size: 16),
                                  label: const Text('Reorder'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 36),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  order.isActive
                                      ? 'Track order →'
                                      : 'View details →',
                                  style: const TextStyle(
                                    color: AppColors.orange,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------- Track Order (real Google Map + live status) ----------------
//
// Real map: google_maps_flutter (lib/tracking.dart mein
// TrackingGoogleMap). API key --dart-define=GOOGLE_MAPS_API_KEY se
// aati hai; key na ho to GoogleMap widget banta hi nahi, purana
// drawn map (_LiveRouteMap) fallback dikhta hai note ke saath.
// Live status: screen khuli ho to har 5 second backend
// GET /orders/:id/tracking poll hota hai (status/ETA/marker/timeline
// khud update). Backend na mile to demo simulation chalti hai.

/// Route ke normalized points (0..1), store se ghar tak.
const List<Offset> _routePoints = <Offset>[
  Offset(0.10, 0.82),
  Offset(0.10, 0.55),
  Offset(0.32, 0.55),
  Offset(0.32, 0.34),
  Offset(0.58, 0.34),
  Offset(0.58, 0.52),
  Offset(0.80, 0.52),
  Offset(0.80, 0.24),
];

/// Route par progress (0..1) par truck ki position.
Offset _pointOnRoute(double progress) {
  final double total = _routeLength();
  double target = total * progress.clamp(0.0, 1.0);
  for (int i = 0; i < _routePoints.length - 1; i++) {
    final Offset a = _routePoints[i];
    final Offset b = _routePoints[i + 1];
    final double seg = (b - a).distance;
    if (target <= seg) {
      final double t = seg == 0 ? 0 : target / seg;
      return Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t);
    }
    target -= seg;
  }
  return _routePoints.last;
}

double _routeLength() {
  double total = 0;
  for (int i = 0; i < _routePoints.length - 1; i++) {
    total += (_routePoints[i + 1] - _routePoints[i]).distance;
  }
  return total;
}

class TrackOrderScreen extends StatefulWidget {
  final AppState state;
  final OrderModel order;

  /// Test ke liye fake tracking; na diya jaye to backend API call hoti hai.
  final OrderTrackingFetcher? trackingFetcher;

  /// Test ke liye API key override; na diya jaye to --dart-define wali key.
  final String? googleMapsApiKeyOverride;

  /// Backend polling ka gap (default har 5 second).
  final Duration pollInterval;

  const TrackOrderScreen({
    super.key,
    required this.state,
    required this.order,
    this.trackingFetcher,
    this.googleMapsApiKeyOverride,
    this.pollInterval = const Duration(seconds: 5),
  });

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sim;
  Timer? _pollTimer;
  OrderTracking? _live;
  bool _fetching = false;
  int _lastDemoMapStep = -1;
  final DateTime _demoNow = DateTime.now();

  OrderModel get order => widget.order;

  String get _apiKey =>
      (widget.googleMapsApiKeyOverride ?? googleMapsApiKey).trim();
  bool get _hasMapKey => _apiKey.isNotEmpty;

  /// Status ke hisaab se demo truck kahan se shuru hoga.
  double get _baseProgress {
    switch (order.status) {
      case 'PLACED':
        return 0.06;
      case 'CONFIRMED':
        return 0.28;
      case 'PACKED':
        return 0.45;
      case 'OUT_FOR_DELIVERY':
        return 0.62;
      case 'DELIVERED':
        return 1.0;
      default:
        return 0.06;
    }
  }

  @override
  void initState() {
    super.initState();
    // Demo simulation: truck dheere-dheere route par aage badhta hai,
    // phir loop hota hai taaki live feel bana rahe.
    _sim =
        AnimationController(vsync: this, duration: const Duration(seconds: 24));
    if (order.status != 'DELIVERED' && order.status != 'CANCELLED') {
      _sim.repeat();
    }
    _sim.addListener(_onSimTick);
    // Real-time: pehle turant, phir har 5 second backend tracking.
    // Screen band (dispose) hote hi timer band ho jata hai.
    _refreshTracking();
    if (order.status != 'DELIVERED' && order.status != 'CANCELLED') {
      _pollTimer = Timer.periodic(widget.pollInterval, (_) {
        _refreshTracking();
      });
    }
  }

  /// Real map par demo truck ko har frame nahi, chhote steps mein
  /// aage badhao (map baar-baar redraw na ho).
  void _onSimTick() {
    if (_live != null || !_hasMapKey || !mounted) return;
    final int step = (_progress * 40).floor();
    if (step != _lastDemoMapStep) {
      _lastDemoMapStep = step;
      setState(() {});
    }
  }

  Future<void> _refreshTracking() async {
    if (_fetching) return;
    _fetching = true;
    try {
      final OrderTrackingFetcher fetch =
          widget.trackingFetcher ?? widget.state.api.fetchOrderTracking;
      final OrderTracking data = await fetch(order.id);
      if (!mounted) return;
      setState(() => _live = data);
      if (data.isDelivered || data.isCancelled) {
        _pollTimer?.cancel();
        _pollTimer = null;
        _sim.stop();
      }
    } catch (_) {
      // Backend band hai / tracking nahi mili: demo simulation chalti
      // rahegi, agli polling par phir koshish hogi.
    } finally {
      _fetching = false;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _sim.removeListener(_onSimTick);
    _sim.dispose();
    super.dispose();
  }

  double get _progress {
    final OrderTracking? live = _live;
    if (live != null) {
      if (live.isDelivered) return 1.0;
      if (live.isCancelled) return 0;
      final int? eta = live.etaMinutes;
      if (eta != null && live.status == 'OUT_FOR_DELIVERY') {
        return (1 - eta / 30).clamp(0.55, 0.97);
      }
      const List<double> byStep = <double>[0.08, 0.30, 0.50, 0.75, 1.0];
      return byStep[live.currentStepIndex.clamp(0, 4)];
    }
    if (order.status == 'DELIVERED') return 1.0;
    final double span = math.min(0.34, 1.0 - _baseProgress);
    return (_baseProgress + _sim.value * span).clamp(0.0, 0.98);
  }

  int get _etaMins {
    final OrderTracking? live = _live;
    if (live != null) {
      if (live.isDelivered) return 0;
      if (live.etaMinutes != null) return live.etaMinutes!;
    }
    if (order.status == 'DELIVERED') return 0;
    final int mins = ((1 - _progress) * 30).ceil();
    return mins < 2 ? 2 : mins;
  }

  /// Dikhane wali tracking: backend wali ho to wahi, warna demo.
  OrderTracking get _tracking {
    final OrderTracking? live = _live;
    if (live != null) return live;
    return demoTracking(
      orderId: order.id,
      status: order.status,
      progress: _progress,
      now: _demoNow,
      customerLocation: widget.state.hasUserLocation
          ? GeoPoint(widget.state.userLatitude!, widget.state.userLongitude!)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final OrderTracking tracking = _tracking;
    final bool cancelled = tracking.isCancelled;
    final bool delivered = tracking.isDelivered;
    final String partnerName =
        tracking.partnerName.isEmpty ? 'Ramesh Kumar' : tracking.partnerName;
    return Scaffold(
      appBar: AppBar(title: const Text('Track Order')),
      body: ResponsiveBody(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.only(top: 16, bottom: 32),
          children: <Widget>[
            // ---- Arriving pill (ETA live update hota hai) ----
            AnimatedBuilder(
              animation: _sim,
              builder: (BuildContext context, Widget? _) {
                return _ArrivingPill(
                  delivered: delivered,
                  cancelled: cancelled,
                  etaMins: _etaMins,
                  progress: _progress,
                  address: order.address,
                  remainingKm: tracking.remainingKm,
                );
              },
            ),
            const SizedBox(height: 12),
            // ---- Map: key ho to real Google Map, warna drawn fallback ----
            if (_hasMapKey)
              TrackingGoogleMap(
                tracking: tracking,
                myLocationEnabled: widget.state.hasUserLocation ||
                    widget.state.locationStatus == LocationStatus.granted,
              )
            else ...<Widget>[
              AnimatedBuilder(
                animation: _sim,
                builder: (BuildContext context, Widget? _) {
                  return _LiveRouteMap(
                      progress: _progress, delivered: delivered);
                },
              ),
              const SizedBox(height: 8),
              const Row(
                children: <Widget>[
                  Icon(Icons.map_outlined, size: 16, color: AppColors.textGrey),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      googleMapKeyNote,
                      style:
                          TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: <Widget>[
                _mapLegend(
                    Icons.storefront, tracking.storeName, AppColors.primary),
                _mapLegend(Icons.local_shipping, 'Truck', AppColors.orange),
                _mapLegend(Icons.home, 'Aapki site', AppColors.green),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(
                  tracking.isLive ? Icons.sensors : Icons.play_circle_outline,
                  size: 16,
                  color: tracking.isLive ? AppColors.green : AppColors.textGrey,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tracking.isLive
                        ? 'Live tracking chal rahi hai'
                            '${tracking.updatedAt != null ? ' • update ${formatTrackingTime(tracking.updatedAt!)}' : ''}'
                            '${tracking.remainingKm != null ? ' • ${tracking.remainingKm!.toStringAsFixed(1)} km baaki' : ''}'
                        : 'Demo simulation chal raha hai, backend judne par live location aayegi',
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.textGrey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // ---- Delivery partner ----
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: <Widget>[
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.orange,
                    child: Icon(Icons.person, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          delivered
                              ? 'Delivery complete ho gayi'
                              : 'Delivery Partner: $partnerName',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 15.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          delivered
                              ? 'Order #${order.id} • ${order.address}'
                              : tracking.partnerPhone.isNotEmpty
                                  ? '${tracking.partnerPhone} • Order #${order.id}'
                                  : 'Truck No. DL-1L 4521 • Order #${order.id}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: AppColors.orange,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(tracking.partnerPhone.isNotEmpty
                                  ? 'Delivery partner ka number: ${tracking.partnerPhone}'
                                  : 'Demo mode: real call launch par delivery partner ke number se judegi')),
                        );
                      },
                      icon: const Icon(Icons.call, color: Colors.white),
                      tooltip: 'Delivery partner ko call karo',
                    ),
                  ),
                ],
              ),
            ),
            const SectionTitle(title: 'Delivery progress'),
            TrackingTimeline(tracking: tracking),
            const SectionTitle(title: 'Order items'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: <Widget>[
                  if (order.items.isEmpty)
                    Row(children: <Widget>[
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                            color: AppColors.mintSoft,
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.inventory_2_outlined,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(order.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark)),
                            Text('${order.itemTypes} product types',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textGrey)),
                          ],
                        ),
                      ),
                      Text(money(order.total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary)),
                    ])
                  else
                    ...order.items.map((CartItem item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(children: <Widget>[
                            SizedBox(
                              width: 52,
                              child: ProductVisual(
                                  product: item.product, height: 52),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(item.product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textDark)),
                                  if (item.variantLabel.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: SmallBadge(
                                          label: item.variantLabel,
                                          bg: const Color(0xFFFFEFE0),
                                          fg: AppColors.orange),
                                    ),
                                  Text(
                                      '${item.quantity} ${item.unitLabel} × ${money(item.unitPrice)}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textGrey)),
                                ],
                              ),
                            ),
                            Text(money(item.total),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primary)),
                          ]),
                        )),
                ],
              ),
            ),
            const SectionTitle(title: 'Price Details'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: <Widget>[
                  Row(children: <Widget>[
                    const Expanded(child: Text('Items total')),
                    Text(money(order.total),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 10),
                  const Row(children: <Widget>[
                    Expanded(child: Text('Delivery')),
                    SmallBadge(
                        label: 'Instant Delivery',
                        bg: Color(0xFFFFEFE0),
                        fg: AppColors.orange,
                        icon: Icons.bolt),
                  ]),
                  const Divider(height: 28),
                  Row(children: <Widget>[
                    const Expanded(
                        child: Text('Total',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900))),
                    Text(money(order.total),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: <Widget>[
                    const Icon(Icons.location_on,
                        color: AppColors.orange, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Delivery site: ${order.address}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark)),
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => HelpScreen(state: widget.state)),
              ),
              icon: const Icon(Icons.support_agent_outlined),
              label: const Text('Contact Support'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapLegend(IconData icon, String label, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 5),
      Text(label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textGrey)),
    ]);
  }
}

/// "Arriving in X mins" pill, ETA countdown aur progress line ke saath.
class _ArrivingPill extends StatelessWidget {
  final bool delivered;
  final bool cancelled;
  final int etaMins;
  final double progress;
  final String address;
  final double? remainingKm;
  const _ArrivingPill({
    required this.delivered,
    required this.cancelled,
    required this.etaMins,
    required this.progress,
    required this.address,
    this.remainingKm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
                color: AppColors.orange, shape: BoxShape.circle),
            child: Icon(delivered ? Icons.check : Icons.local_shipping,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  cancelled
                      ? 'Order cancelled'
                      : delivered
                          ? 'Order delivered ho gaya'
                          : 'Arriving in $etaMins mins',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15.5),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: cancelled ? 0 : progress,
                    minHeight: 5,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.orange),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                    remainingKm != null && !delivered && !cancelled
                        ? '$address • ${remainingKm!.toStringAsFixed(1)} km baaki'
                        : address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.home, color: AppColors.primary, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Map jaisa drawn route view: sadkein, blocks, park, route line,
/// store pin, ghar pin aur animation ke saath badhta truck.
class _LiveRouteMap extends StatelessWidget {
  final double progress;
  final bool delivered;
  const _LiveRouteMap({required this.progress, required this.delivered});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 5))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final Offset truck = _pointOnRoute(progress);
          final double tx = truck.dx * c.maxWidth;
          final double ty = truck.dy * c.maxHeight;
          final Offset home = _routePoints.last;
          final Offset store = _routePoints.first;
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: _RouteMapPainter(progress: progress),
                ),
              ),
              // Store pin
              Positioned(
                left: store.dx * c.maxWidth - 17,
                top: store.dy * c.maxHeight - 34,
                child: const _MapPin(
                    icon: Icons.storefront, color: AppColors.primary),
              ),
              // Ghar / site pin
              Positioned(
                left: home.dx * c.maxWidth - 17,
                top: home.dy * c.maxHeight - 34,
                child: const _MapPin(icon: Icons.home, color: AppColors.green),
              ),
              // Truck (animation ke saath route par badhta hai)
              Positioned(
                left: tx - 24,
                top: ty - 24,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                          color: Colors.black38,
                          blurRadius: 8,
                          offset: Offset(0, 3))
                    ],
                  ),
                  child: Icon(delivered ? Icons.check : Icons.local_shipping,
                      color: Colors.white, size: 24),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _MapPin({required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                  color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        Container(width: 3, height: 10, color: color),
      ],
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  final double progress;
  const _RouteMapPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Offset o) => Offset(o.dx * size.width, o.dy * size.height);
    // Map background
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFEAF3E4));
    // Blocks (buildings)
    final Paint block = Paint()..color = const Color(0xFFDCE8D2);
    final List<Rect> blocks = <Rect>[
      Rect.fromLTWH(size.width * 0.03, size.height * 0.05, size.width * 0.20,
          size.height * 0.16),
      Rect.fromLTWH(size.width * 0.40, size.height * 0.06, size.width * 0.26,
          size.height * 0.14),
      Rect.fromLTWH(size.width * 0.16, size.height * 0.64, size.width * 0.20,
          size.height * 0.22),
      Rect.fromLTWH(size.width * 0.66, size.height * 0.64, size.width * 0.28,
          size.height * 0.24),
      Rect.fromLTWH(size.width * 0.86, size.height * 0.08, size.width * 0.11,
          size.height * 0.20),
    ];
    for (final Rect r in blocks) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(10)), block);
    }
    // Park
    canvas.drawCircle(Offset(size.width * 0.90, size.height * 0.88),
        size.width * 0.09, Paint()..color = const Color(0xFFBFE3B4));
    canvas.drawCircle(Offset(size.width * 0.06, size.height * 0.30),
        size.width * 0.07, Paint()..color = const Color(0xFFBFE3B4));
    // Sadkein (roads grid)
    final Paint road = Paint()
      ..color = Colors.white
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    final Paint roadEdge = Paint()
      ..color = const Color(0xFFD5DECF)
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;
    final List<List<Offset>> roads = <List<Offset>>[
      <Offset>[const Offset(0, 0.55), const Offset(1, 0.55)],
      <Offset>[const Offset(0, 0.34), const Offset(1, 0.34)],
      <Offset>[const Offset(0, 0.82), const Offset(1, 0.82)],
      <Offset>[const Offset(0.10, 0), const Offset(0.10, 1)],
      <Offset>[const Offset(0.32, 0), const Offset(0.32, 1)],
      <Offset>[const Offset(0.58, 0), const Offset(0.58, 1)],
      <Offset>[const Offset(0.80, 0), const Offset(0.80, 1)],
      <Offset>[const Offset(0, 0.12), const Offset(1, 0.12)],
    ];
    for (final List<Offset> r in roads) {
      canvas.drawLine(at(r[0]), at(r[1]), roadEdge);
    }
    for (final List<Offset> r in roads) {
      canvas.drawLine(at(r[0]), at(r[1]), road);
    }
    // Poora route (halka)
    final Path route = Path()
      ..moveTo(at(_routePoints.first).dx, at(_routePoints.first).dy);
    for (final Offset o in _routePoints.skip(1)) {
      route.lineTo(at(o).dx, at(o).dy);
    }
    canvas.drawPath(
        route,
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
    // Tay kiya hua route (orange, truck tak)
    final Path done = Path()
      ..moveTo(at(_routePoints.first).dx, at(_routePoints.first).dy);
    final double total = _routeLength();
    double remaining = total * progress.clamp(0.0, 1.0);
    for (int i = 0; i < _routePoints.length - 1 && remaining > 0; i++) {
      final Offset a = _routePoints[i];
      final Offset b = _routePoints[i + 1];
      final double seg = (b - a).distance;
      if (remaining >= seg) {
        done.lineTo(at(b).dx, at(b).dy);
        remaining -= seg;
      } else {
        final Offset end = _pointOnRoute(progress);
        done.lineTo(at(end).dx, at(end).dy);
        remaining = 0;
      }
    }
    canvas.drawPath(
        done,
        Paint()
          ..color = AppColors.orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
    // Route dots
    for (final Offset o in _routePoints) {
      canvas.drawCircle(at(o), 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(at(o), 3, Paint()..color = AppColors.primary);
    }
  }

  @override
  bool shouldRepaint(_RouteMapPainter old) => old.progress != progress;
}

// ---------------- Profile ----------------

class ProfileScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenOrders;
  final VoidCallback onLogout;
  const ProfileScreen({
    super.key,
    required this.state,
    required this.onOpenOrders,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        final String initial = state.userName.trim().isEmpty
            ? 'S'
            : state.userName.trim()[0].toUpperCase();
        return Scaffold(
          appBar: AppBar(title: const Text('My Profile')),
          body: ResponsiveBody(
            maxWidth: 760,
            child: ListView(
              padding: const EdgeInsets.only(top: 16, bottom: 32),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              state.userName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              state.phone.isNotEmpty
                                  ? '+91 ${state.phone} • ${state.site}'
                                  : state.userEmail.isNotEmpty
                                      ? '${state.userEmail} • ${state.site}'
                                      : 'Manage account and preferences',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: AppColors.textGrey, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionTitle(title: 'Quick access'),
                Row(
                  children: <Widget>[
                    _quickCard(context, Icons.receipt_long_outlined,
                        'My Orders', onOpenOrders),
                    const SizedBox(width: 12),
                    _quickCard(context, Icons.shopping_cart_outlined, 'My Cart',
                        () => openCart(context, state)),
                    const SizedBox(width: 12),
                    _quickCard(context, Icons.favorite_border, 'Saved', () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Saved items jald aa rahe hain')),
                      );
                    }),
                    const SizedBox(width: 12),
                    _quickCard(context, Icons.location_on_outlined, 'Sites',
                        () => _editProfile(context)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    _quickCard(context, Icons.calculate_outlined, 'Calculator',
                        () {
                      Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) =>
                              QuantityCalculatorScreen(state: state)));
                    }),
                    const SizedBox(width: 12),
                    _quickCard(
                        context, Icons.handyman_outlined, 'Expert Services',
                        () {
                      Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => ExpertServicesScreen(state: state)));
                    }),
                  ],
                ),
                const SizedBox(height: 22),
                const Text('ACCOUNT',
                    style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        color: AppColors.textGrey,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                _menuRow(
                  context,
                  Icons.person_outline,
                  'Personal information',
                  'Name, phone and email',
                  () => _editProfile(context),
                ),
                _menuRow(
                  context,
                  Icons.location_on_outlined,
                  'Delivery addresses',
                  'Manage your delivery sites',
                  () => _editProfile(context),
                ),
                _menuRow(
                  context,
                  Icons.payment_outlined,
                  'Payment methods',
                  'Manage payment options',
                  () => _infoDialog(context, 'Payment methods',
                      'UPI, Card aur Cash on Delivery checkout par available hain.'),
                ),
                _menuRow(
                  context,
                  Icons.notifications_none,
                  'Notifications',
                  'Order updates and alerts',
                  () => _infoDialog(context, 'Notifications',
                      'Order status badalne par aapko update milega.'),
                ),
                _menuRow(
                  context,
                  Icons.request_quote_outlined,
                  'Request Bulk Quote',
                  'Bade order ke liye custom price',
                  () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BulkQuoteScreen(state: state),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                const Text('SUPPORT',
                    style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        color: AppColors.textGrey,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                _menuRow(
                  context,
                  Icons.help_outline,
                  'Help & support',
                  'Call, WhatsApp, email aur FAQs',
                  () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => HelpScreen(state: state))),
                ),
                _menuRow(
                  context,
                  Icons.settings_outlined,
                  'Settings',
                  'Preferences and security',
                  () => _infoDialog(
                      context,
                      'Settings',
                      state.usingDemoData
                          ? 'App abhi demo data par chal rahi hai. Backend connect hone par live data aayega.'
                          : 'App live backend se connected hai.'),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label:
                      const Text('Logout', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _quickCard(
      BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: <Widget>[
              Icon(icon, color: AppColors.orange, size: 26),
              const SizedBox(height: 8),
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuRow(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textGrey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final TextEditingController name =
        TextEditingController(text: state.userName);
    final TextEditingController site = TextEditingController(text: state.site);
    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Profile edit karo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Naam'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: site,
              decoration: const InputDecoration(labelText: 'Delivery site'),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true) {
      state.updateProfile(name: name.text, siteName: site.text);
    }
  }

  Future<void> _infoDialog(BuildContext context, String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            child: const Text('Theek hai'),
          ),
        ],
      ),
    );
  }
}

// ---------------- Bulk Quote ----------------

class BulkQuoteScreen extends StatefulWidget {
  final AppState state;

  /// Meri quote requests kitni der mein backend se refresh hon.
  final Duration pollInterval;
  const BulkQuoteScreen({
    super.key,
    required this.state,
    this.pollInterval = const Duration(seconds: 10),
  });

  @override
  State<BulkQuoteScreen> createState() => _BulkQuoteScreenState();
}

class _BulkQuoteScreenState extends State<BulkQuoteScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _quantity = TextEditingController();
  late final TextEditingController _site;
  final TextEditingController _notes = TextEditingController();
  final ScrollController _scroll = ScrollController();
  Timer? _pollTimer;
  String _category = 'Cement';
  DateTime? _date;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _site = TextEditingController(text: widget.state.site);
    if (widget.state.categories.isNotEmpty) {
      _category = widget.state.categories.first.name;
    }
    // Real-time: screen khulte hi quote requests refresh, phir har
    // 10 second polling jab tak screen khuli hai. Backend band ho
    // to local requests waise hi dikhti hain.
    widget.state.refreshQuotes();
    _pollTimer = Timer.periodic(widget.pollInterval, (_) {
      widget.state.refreshQuotes();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _quantity.dispose();
    _site.dispose();
    _notes.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    await widget.state.submitQuote(<String, dynamic>{
      'category': _category,
      'quantity': _quantity.text.trim(),
      'deliverySite': _site.text.trim(),
      'preferredDate': _date?.toIso8601String(),
      'notes': _notes.text.trim(),
      'contactPhone': widget.state.phone,
    });
    if (!mounted) return;
    setState(() => _submitting = false);
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.green, size: 48),
        title: const Text('Quote request bhej di gayi'),
        content: const Text(
          'Splyzo team aapki requirement dekh kar price aur availability ke saath reply karegi. '
          'Status aur price reply upar "Meri quote requests" mein live update hoga.',
        ),
        actions: <Widget>[
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            child: const Text('Theek hai'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    // Screen par hi raho: nayi request upar "Meri quote requests"
    // mein dikhe, wahi status/price live update hoga.
    if (_scroll.hasClients) {
      await _scroll.animateTo(0,
          duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Bulk Quote')),
      body: ResponsiveBody(
        maxWidth: 760,
        child: Form(
          key: _formKey,
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.only(top: 16, bottom: 24),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Building something big?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Get a customized materials quote',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.receipt_long_outlined,
                        color: Colors.white, size: 36),
                  ],
                ),
              ),
              const SectionTitle(title: 'Meri quote requests'),
              AnimatedBuilder(
                animation: widget.state,
                builder: (BuildContext context, Widget? _) {
                  final List<QuoteRequest> mine = widget.state.quotes;
                  if (mine.isEmpty) {
                    return const Text(
                      'Abhi koi quote request nahi hai. Neeche form bhar kar bhejo, '
                      'status aur price reply yahin live update hoga.',
                      style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Status aur price reply yahin live update hota hai.',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textGrey),
                        ),
                      ),
                      ...mine.map((QuoteRequest q) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Icon(Icons.request_quote_outlined,
                                        color: AppColors.orange),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                              '${q.material} • ${q.quantityLabel}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textDark)),
                                          if (q.deliveryAddress
                                              .isNotEmpty) ...<Widget>[
                                            const SizedBox(height: 2),
                                            Text(q.deliveryAddress,
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: AppColors.textGrey)),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusChip(
                                      label: q.statusLabel,
                                      color: statusColor(q.status),
                                    ),
                                  ],
                                ),
                                if (q.supplierPrice != null) ...<Widget>[
                                  const SizedBox(height: 10),
                                  Text(
                                    'Price: ${money(q.supplierPrice!)}',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.green),
                                  ),
                                  if (q.supplierMessage.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(q.supplierMessage,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textGrey)),
                                    ),
                                ],
                              ],
                            ),
                          )),
                    ],
                  );
                },
              ),
              const SectionTitle(title: 'Project requirements'),
              const Text('Material category *',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.textDark)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.state.categories.map((Category c) {
                  return ChoiceChip(
                    label: Text(c.name),
                    selected: _category == c.name,
                    onSelected: (_) => setState(() => _category = c.name),
                    labelStyle: TextStyle(
                      color: _category == c.name
                          ? Colors.white
                          : AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _quantity,
                decoration: const InputDecoration(
                  labelText: 'Required quantity *',
                  hintText: '200 bags',
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty)
                    ? 'Quantity zaroori hai'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _site,
                decoration: const InputDecoration(
                  labelText: 'Delivery site *',
                  hintText: 'Lal Bazar',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty)
                    ? 'Delivery site zaroori hai'
                    : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.mintSoft.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.calendar_month_outlined,
                          color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _date == null
                              ? 'Preferred delivery date select karo'
                              : '${_date!.day}/${_date!.month}/${_date!.year}',
                          style: const TextStyle(color: AppColors.textDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Additional requirements',
                  hintText: 'Specify grade, brand, or other details...',
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('How it works',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark)),
                    SizedBox(height: 6),
                    Text(
                      'Splyzo team can review your requirements and respond with availability and pricing.',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Submit Quote Request →',
                loading: _submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

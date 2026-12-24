import 'package:flutter/material.dart';

import 'app_state.dart';
import 'models.dart';
import 'screens_features.dart';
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
                          color: AppColors.lightBlue,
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
                        actionLabel: '${items.length} items',
                      ),
                      ...items.map((CartItem item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: <Widget>[
                              SizedBox(
                                width: 64,
                                child: ProductVisual(
                                    product: item.product, height: 64),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.product.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textDark),
                                    ),
                                    Text(
                                      '${item.quantity} ${item.product.unit} × ${money(item.product.price)}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textGrey),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      money(item.total),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.navy),
                                    ),
                                  ],
                                ),
                              ),
                              QuantityStepper(
                                quantity: item.quantity,
                                onChanged: (int v) =>
                                    state.setQuantity(item.product, v),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SectionTitle(title: 'Price breakdown'),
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
                                'Item subtotal', money(state.cartSubtotal)),
                            const SizedBox(height: 10),
                            _priceRow('Delivery charge', 'Calculated later'),
                            const Divider(height: 28),
                            _priceRow(
                                'Estimated total', money(state.cartSubtotal),
                                bold: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.lightBlue.withValues(alpha: 0.6),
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
                                  Text('Buy from local suppliers',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textDark)),
                                  SizedBox(height: 4),
                                  Text(
                                    'Final availability aur fulfillment checkout par confirm hote hain.',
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
  String _payment = 'UPI / Online Payment';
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
                              color: AppColors.navy)),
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
              const SectionTitle(title: 'Payment method'),
              ...<String>[
                'UPI / Online Payment',
                'Cash on Delivery',
                'Card',
              ].map((String method) {
                final bool selected = _payment == method;
                return InkWell(
                  onTap: () => setState(() => _payment = method),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.orange : AppColors.border,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color:
                              selected ? AppColors.orange : AppColors.textGrey,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          method,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const Text(
                'Available payment methods checkout setup par depend karte hain.',
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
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
            label: 'Review & Place Order →',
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
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your items are being prepared for supplier confirmation.',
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
                        color: _filter == f ? Colors.white : AppColors.navy,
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
                                    color: AppColors.lightBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.inventory_2_outlined,
                                      color: AppColors.navy),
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
                                            color: AppColors.navy),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    order.dateLabel,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey),
                                  ),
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

// ---------------- Track Order ----------------

class TrackOrderScreen extends StatelessWidget {
  final AppState state;
  final OrderModel order;
  const TrackOrderScreen({
    super.key,
    required this.state,
    required this.order,
  });

  int get _currentStep {
    switch (order.status) {
      case 'PLACED':
        return 0;
      case 'CONFIRMED':
      case 'PACKED':
        return 1;
      case 'OUT_FOR_DELIVERY':
        return 2;
      case 'DELIVERED':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    const List<List<String>> steps = <List<String>>[
      <String>['Order placed', 'Request sent successfully'],
      <String>['Supplier confirmed', 'Materials assigned for packing'],
      <String>['Out for delivery', 'Awaiting dispatch update'],
      <String>['Delivered', 'Delivery confirmation pending'],
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Track Order')),
      body: ResponsiveBody(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.only(top: 16, bottom: 32),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'ORDER #${order.id}',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    order.status == 'DELIVERED'
                        ? 'Delivered'
                        : order.status == 'CANCELLED'
                            ? 'Order cancelled'
                            : 'On its way to you',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Estimated delivery pending',
                      style: TextStyle(color: AppColors.textGrey)),
                ],
              ),
            ),
            const SectionTitle(title: 'Delivery progress'),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: List<Widget>.generate(steps.length, (int i) {
                  final bool done =
                      i <= _currentStep && order.status != 'CANCELLED';
                  return Padding(
                    padding:
                        EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done
                                ? const Color(0xFFE2F5E9)
                                : AppColors.background,
                            border: Border.all(
                              color: done ? AppColors.green : AppColors.border,
                            ),
                          ),
                          child: done
                              ? const Icon(Icons.check,
                                  size: 18, color: AppColors.green)
                              : Center(
                                  child: Text('${i + 1}',
                                      style: const TextStyle(
                                          color: AppColors.textGrey,
                                          fontWeight: FontWeight.w700)),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                steps[i][0],
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: done
                                      ? AppColors.textDark
                                      : AppColors.textGrey,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                steps[i][1],
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textGrey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SectionTitle(title: 'Delivery site'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.location_on, color: AppColors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(order.address,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark)),
                        const Text('Selected construction site',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textGrey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Support jald hi aapse sampark karega')),
                );
              },
              child: const Text('Contact Support'),
            ),
          ],
        ),
      ),
    );
  }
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
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.navy,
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
                              state.phone.isEmpty
                                  ? 'Manage account and preferences'
                                  : '+91 ${state.phone} • ${state.site}',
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
                  'FAQs and contact options',
                  () => _infoDialog(context, 'Help & support',
                      'Koi dikkat ho to supplier ya Splyzo support se sampark karein.'),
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
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.navy, size: 22),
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
  const BulkQuoteScreen({super.key, required this.state});

  @override
  State<BulkQuoteScreen> createState() => _BulkQuoteScreenState();
}

class _BulkQuoteScreenState extends State<BulkQuoteScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _quantity = TextEditingController();
  late final TextEditingController _site;
  final TextEditingController _notes = TextEditingController();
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
  }

  @override
  void dispose() {
    _quantity.dispose();
    _site.dispose();
    _notes.dispose();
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
          'Local suppliers aapki requirement dekh kar price aur availability ke saath reply karenge.',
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
    Navigator.of(context).pop();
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
            padding: const EdgeInsets.only(top: 16, bottom: 24),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.navy,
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
                      color:
                          _category == c.name ? Colors.white : AppColors.navy,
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
                    color: AppColors.lightBlue.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.calendar_month_outlined,
                          color: AppColors.navy),
                      const SizedBox(width: 12),
                      Text(
                        _date == null
                            ? 'Preferred delivery date select karo'
                            : '${_date!.day}/${_date!.month}/${_date!.year}',
                        style: const TextStyle(color: AppColors.textDark),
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
                  color: AppColors.lightBlue,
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
                      'Local suppliers can review your requirements and respond with availability and pricing.',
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

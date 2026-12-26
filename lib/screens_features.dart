import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'demo_data.dart';
import 'models.dart';
import 'screens_order.dart';
import 'theme.dart';
import 'widgets.dart';

// ---------------- Limited Sale countdown ----------------

class LimitedSaleBanner extends StatefulWidget {
  const LimitedSaleBanner({super.key});
  @override
  State<LimitedSaleBanner> createState() => _LimitedSaleBannerState();
}

class _LimitedSaleBannerState extends State<LimitedSaleBanner> {
  late Duration _left;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _left = _untilMidnight();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _left = _untilMidnight());
    });
  }

  Duration _untilMidnight() {
    final DateTime now = DateTime.now();
    final DateTime end = DateTime(now.year, now.month, now.day + 1);
    return end.difference(now);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final String label =
        '${_two(_left.inHours)}:${_two(_left.inMinutes % 60)}:${_two(_left.inSeconds % 60)}';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFFF7A00), Color(0xFFE85D00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.flash_on, color: Colors.white, size: 36),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Limited Sale',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900)),
                Text('Aaj ke best discount, jaldi karo!',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                Text(label,
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w900)),
                const Text('bacha hai',
                    style: TextStyle(fontSize: 10, color: AppColors.textGrey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Quantity Calculator ----------------

class QuantityCalculatorScreen extends StatefulWidget {
  final AppState state;
  const QuantityCalculatorScreen({super.key, required this.state});
  @override
  State<QuantityCalculatorScreen> createState() =>
      _QuantityCalculatorScreenState();
}

class _QuantityCalculatorScreenState extends State<QuantityCalculatorScreen> {
  String _type = 'Cement';
  final TextEditingController _area = TextEditingController(text: '1000');
  String _cementWork = 'Full construction';
  String _brickWall = '9 inch wall';
  String _tileSize = '2x2 ft';
  String? _result;
  int _cartQty = 0;
  String _cartLabel = '';
  String _cartVariantId = '';

  @override
  void dispose() {
    _area.dispose();
    super.dispose();
  }

  Product? _productFor(String categoryId) {
    for (final Product p in widget.state.products) {
      if (p.categoryId == categoryId && p.inStock) return p;
    }
    return null;
  }

  ProductVariant? _calcVariant(Product product) {
    for (final ProductVariant v in product.variants) {
      if (v.id == _cartVariantId) return v;
    }
    return widget.state.displayVariant(product);
  }

  void _calculate() {
    final double area = double.tryParse(_area.text.trim()) ?? 0;
    if (area <= 0) {
      setState(() => _result = 'Sahi area daalo (sq ft mein).');
      return;
    }
    switch (_type) {
      case 'Cement':
        final double perSqFt = _cementWork == 'Full construction'
            ? 0.4
            : _cementWork == 'Plaster'
                ? 0.08
                : 0.12;
        final int bags = (area * perSqFt).ceil();
        _cartQty = bags;
        _cartVariantId = '50kg';
        _cartLabel = '$bags x 50 kg Bag Premium Cement cart mein daalo';
        _result =
            'Lagbhag $bags cement bags lagenge.\n($_cementWork ke hisaab se $perSqFt bag per sq ft)';
        break;
      case 'Bricks':
        final int perSqFt = _brickWall == '9 inch wall' ? 10 : 5;
        final int pieces = (area * perSqFt * 1.05).ceil();
        _cartQty = (pieces / 100).ceil();
        _cartVariantId = '100pcs';
        _cartLabel =
            '$_cartQty pack bricks (100 pieces each, kul $pieces) cart mein daalo';
        _result =
            'Lagbhag $pieces bricks lagenge (5% extra wastage ke saath).\n($_brickWall mein $perSqFt bricks per sq ft)';
        break;
      case 'Paint':
        final int litres = (area * 2 / 100).ceil();
        final int buckets = math.max(1, (litres / 20).ceil());
        _cartQty = buckets;
        _cartVariantId = '20l';
        _cartLabel = '$buckets x 20 Litre bucket paint cart mein daalo';
        _result =
            'Lagbhag $litres litre paint lagega (2 coat, 100 sq ft per litre).\nMatlab $buckets x 20L bucket.';
        break;
      case 'Tiles':
        final double tileArea = _tileSize == '2x2 ft'
            ? 4
            : _tileSize == '2x4 ft'
                ? 8
                : 1;
        final int pieces = (area * 1.1 / tileArea).ceil();
        final int boxes = (pieces / 4).ceil();
        _cartQty = boxes;
        _cartVariantId = 'box4';
        _cartLabel = '$boxes box tiles (4 tiles each) cart mein daalo';
        _result =
            'Lagbhag $pieces tiles lagenge ($_tileSize, 10% wastage ke saath).\nMatlab lagbhag $boxes boxes (4 tiles per box).';
        break;
    }
    setState(() {});
  }

  String get _categoryId {
    switch (_type) {
      case 'Bricks':
        return 'bricks';
      case 'Paint':
        return 'paint';
      case 'Tiles':
        return 'tiles';
      default:
        return 'cement';
    }
  }

  @override
  Widget build(BuildContext context) {
    final Product? product = _productFor(_categoryId);
    return Scaffold(
      appBar: AppBar(title: const Text('Quantity Calculator')),
      body: ResponsiveBody(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.only(top: 16, bottom: 32),
          children: <Widget>[
            const Text(
              'Kitna material lagega? Area daalo, hum hisaab laga dete hain.',
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <String>['Cement', 'Bricks', 'Paint', 'Tiles']
                  .map((String t) => ChoiceChip(
                        label: Text(t),
                        selected: _type == t,
                        onSelected: (_) => setState(() {
                          _type = t;
                          _result = null;
                        }),
                        labelStyle: TextStyle(
                          color: _type == t ? Colors.white : AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _area,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _type == 'Bricks'
                    ? 'Wall area (sq ft) *'
                    : 'Area (sq ft) *',
                hintText: 'Example: 1000',
                prefixIcon: const Icon(Icons.square_foot_outlined),
              ),
            ),
            const SizedBox(height: 16),
            if (_type == 'Cement')
              _dropdown(
                  'Kaam kya hai?',
                  _cementWork,
                  <String>['Full construction', 'Plaster', 'Flooring'],
                  (String v) => setState(() => _cementWork = v)),
            if (_type == 'Bricks')
              _dropdown(
                  'Wall ki motai',
                  _brickWall,
                  <String>['9 inch wall', '4.5 inch wall'],
                  (String v) => setState(() => _brickWall = v)),
            if (_type == 'Tiles')
              _dropdown(
                  'Tile size',
                  _tileSize,
                  <String>['2x2 ft', '2x4 ft', '1x1 ft'],
                  (String v) => setState(() => _tileSize = v)),
            if (_type == 'Paint')
              const Text('Hisaab 2 coat paint ke hisaab se lagega.',
                  style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Calculate karo', onPressed: _calculate),
            if (_result != null) ...<Widget>[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        Icon(Icons.calculate_outlined, color: AppColors.orange),
                        SizedBox(width: 8),
                        Text('Result',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(_result!,
                        style: const TextStyle(
                            fontSize: 15, color: AppColors.textDark)),
                    if (product != null && _cartQty > 0) ...<Widget>[
                      const SizedBox(height: 14),
                      Text(
                        '${product.name} - ${money(_calcVariant(product)?.price ?? product.price)} / ${_calcVariant(product)?.label ?? product.unit}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: _cartLabel,
                        onPressed: () {
                          widget.state.addToCart(
                              product, _cartQty, _calcVariant(product));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    '${product.name} x $_cartQty cart mein add ho gaya')),
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CartScreen(
                                  state: widget.state,
                                  onContinueShopping: () =>
                                      Navigator.of(context).pop()),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Note: Ye andaza hai. Asli quantity site aur design par depend karti hai. Bulk order ke liye Bulk Quote bhi bhej sakte ho.',
              style: TextStyle(color: AppColors.textGrey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> options,
      ValueChanged<String> onChanged) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: options
          .map((String o) => DropdownMenuItem<String>(
              value: o,
              child: Text(o, maxLines: 1, overflow: TextOverflow.ellipsis)))
          .toList(),
      onChanged: (String? v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

// ---------------- Expert Services ----------------

IconData serviceIcon(String id) {
  if (id.contains('plumber')) return Icons.plumbing_outlined;
  if (id.contains('electrician')) return Icons.electrical_services_outlined;
  if (id.contains('painter')) return Icons.format_paint_outlined;
  if (id.contains('mason')) return Icons.foundation_outlined;
  if (id.contains('carpenter')) return Icons.carpenter_outlined;
  if (id.contains('tile')) return Icons.grid_view_outlined;
  return Icons.handyman_outlined;
}

class ExpertServicesScreen extends StatefulWidget {
  final AppState state;

  /// Meri bookings kitni der mein backend se refresh hon.
  final Duration pollInterval;
  const ExpertServicesScreen({
    super.key,
    required this.state,
    this.pollInterval = const Duration(seconds: 10),
  });

  @override
  State<ExpertServicesScreen> createState() => _ExpertServicesScreenState();
}

class _ExpertServicesScreenState extends State<ExpertServicesScreen> {
  Timer? _pollTimer;

  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    // Real-time: screen khulte hi bookings refresh, phir har
    // 10 second polling jab tak screen khuli hai. Backend band
    // ho to demo/local bookings waise hi dikhti hain.
    state.refreshBookings();
    _pollTimer = Timer.periodic(widget.pollInterval, (_) {
      state.refreshBookings();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Expert Services')),
          body: ResponsiveBody(
            maxWidth: 860,
            child: ListView(
              padding: const EdgeInsets.only(top: 16, bottom: 32),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[
                        AppColors.primaryDark,
                        AppColors.primaryLight
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Verified mistri, ghar baithe book karo',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900)),
                      SizedBox(height: 6),
                      Text(
                          'Plumber, electrician, painter aur sab expert ek jagah.',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const SectionTitle(title: 'Service choose karo'),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final int cols = c.maxWidth >= 900
                        ? 3
                        : c.maxWidth >= 600
                            ? 2
                            : 1;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        // Content ke hisaab se height: font bada ho
                        // tab bhi card ke andar kuch kate nahi.
                        mainAxisExtent: (cols == 1 ? 205 : 225) *
                            appTextScale(context).clamp(1.0, 1.3),
                      ),
                      itemCount: demoServices.length,
                      itemBuilder: (BuildContext context, int i) {
                        final ExpertService s = demoServices[i];
                        return InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ServiceBookingScreen(
                                    state: state, service: s),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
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
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: AppColors.mintSoft,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(serviceIcon(s.id),
                                          color: AppColors.primary, size: 26),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(s.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.textDark)),
                                          Text(s.hindiName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textGrey)),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.star,
                                        size: 16, color: AppColors.orange),
                                    Text(' ${s.rating}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(s.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textGrey)),
                                const Spacer(),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        'Visit ${money(s.visitCharge)} • Din ka ${money(s.dayRate)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                            fontSize: 13),
                                      ),
                                    ),
                                    const Text('Book →',
                                        style: TextStyle(
                                            color: AppColors.orange,
                                            fontWeight: FontWeight.w800)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                if (state.bookings.isNotEmpty) ...<Widget>[
                  const SectionTitle(title: 'Meri bookings'),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Booking ka status yahin live update hota hai.',
                      style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                  ),
                  ...state.bookings.map((ServiceBooking b) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(serviceIcon(b.service.id),
                                color: AppColors.orange),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text('${b.service.name} • ${b.id}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textDark)),
                                  const SizedBox(height: 2),
                                  Text(
                                      <String>[
                                        b.dateLabel,
                                        b.timeSlot,
                                        b.address,
                                      ]
                                          .where((String s) => s.isNotEmpty)
                                          .join(' • '),
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textGrey)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusChip(
                              label: b.statusLabel,
                              color: statusColor(b.status),
                            ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class ServiceBookingScreen extends StatefulWidget {
  final AppState state;
  final ExpertService service;
  const ServiceBookingScreen(
      {super.key, required this.state, required this.service});
  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _address;
  final TextEditingController _note = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String _slot = '10 AM - 12 PM';
  bool _booking = false;

  @override
  void initState() {
    super.initState();
    _address = TextEditingController(text: '${widget.state.site}, India');
  }

  @override
  void dispose() {
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  String get _dateLabel => '${_date.day}/${_date.month}/${_date.year}';

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _confirm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _booking = true);
    final ServiceBooking booking = await widget.state.bookService(
      service: widget.service,
      dateLabel: _dateLabel,
      timeSlot: _slot,
      address: _address.text.trim(),
      note: _note.text.trim(),
    );
    if (!mounted) return;
    setState(() => _booking = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            BookingConfirmedScreen(state: widget.state, booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ExpertService s = widget.service;
    return Scaffold(
      appBar: AppBar(title: Text('${s.name} book karo')),
      body: ResponsiveBody(
        maxWidth: 720,
        child: Form(
          key: _formKey,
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
                    Icon(serviceIcon(s.id), color: AppColors.orange, size: 34),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(s.name,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primary)),
                          Text(s.description,
                              style: const TextStyle(
                                  color: AppColors.textGrey, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text(
                              'Visit charge ${money(s.visitCharge)} • Ek din ${money(s.dayRate)} • Rating ${s.rating}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle(title: 'Date aur time choose karo'),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.calendar_month_outlined,
                          color: AppColors.orange),
                      const SizedBox(width: 12),
                      Text('Date: $_dateLabel',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark)),
                      const Spacer(),
                      const Text('Badlo',
                          style: TextStyle(
                              color: AppColors.orange,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <String>[
                  '8 AM - 10 AM',
                  '10 AM - 12 PM',
                  '12 PM - 2 PM',
                  '2 PM - 4 PM',
                  '4 PM - 6 PM',
                ]
                    .map((String slot) => ChoiceChip(
                          label: Text(slot),
                          selected: _slot == slot,
                          onSelected: (_) => setState(() => _slot = slot),
                          labelStyle: TextStyle(
                            color: _slot == slot
                                ? Colors.white
                                : AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ))
                    .toList(),
              ),
              const SectionTitle(title: 'Address aur note'),
              TextFormField(
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Kaam ka address *',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty)
                    ? 'Address zaroori hai'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _note,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Kaam ke baare mein note',
                  hintText: 'Example: Bathroom mein leakage hai',
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Booking confirm karo',
                loading: _booking,
                onPressed: _confirm,
              ),
              const SizedBox(height: 10),
              const Text(
                'Visit charge kaam shuru hone par dena hoga. Bada kaam ho to mistri pehle estimate dega.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookingConfirmedScreen extends StatefulWidget {
  final AppState state;
  final ServiceBooking booking;
  final Duration pollInterval;
  const BookingConfirmedScreen({
    super.key,
    required this.state,
    required this.booking,
    this.pollInterval = const Duration(seconds: 10),
  });

  @override
  State<BookingConfirmedScreen> createState() => _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends State<BookingConfirmedScreen> {
  Timer? _pollTimer;

  /// Hamesha state wali taza booking dikhao (polling se status
  /// badle to yahan bhi badle); na mile to jo booking mili thi wahi.
  ServiceBooking get booking {
    for (final ServiceBooking b in widget.state.bookings) {
      if (b.id == widget.booking.id) return b;
    }
    return widget.booking;
  }

  @override
  void initState() {
    super.initState();
    widget.state.refreshBookings();
    _pollTimer = Timer.periodic(widget.pollInterval, (_) {
      widget.state.refreshBookings();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (BuildContext context, Widget? _) {
        final ServiceBooking booking = this.booking;
        return Scaffold(
          appBar: AppBar(title: const Text('Booking confirmed')),
          body: ResponsiveBody(
            maxWidth: 640,
            child: ListView(
              padding: const EdgeInsets.only(top: 32, bottom: 32),
              children: <Widget>[
                const Center(
                  child: CircleAvatar(
                    radius: 55,
                    backgroundColor: Color(0xFFE2F5E9),
                    child: Icon(Icons.check, size: 54, color: AppColors.green),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Booking ho gayi!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary)),
                const SizedBox(height: 8),
                Text(
                  '${booking.service.name} ${booking.dateLabel} ko ${booking.timeSlot} par aayega.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textGrey),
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
                      _row('Booking ID', booking.id),
                      const SizedBox(height: 12),
                      _row('Service', booking.service.name),
                      const SizedBox(height: 12),
                      _row('Date / Time',
                          '${booking.dateLabel} • ${booking.timeSlot}'),
                      const SizedBox(height: 12),
                      _row('Address', booking.address),
                      const SizedBox(height: 12),
                      _row('Visit charge', money(booking.service.visitCharge)),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          const Expanded(
                            child: Text('Status',
                                style: TextStyle(color: AppColors.textGrey)),
                          ),
                          StatusChip(
                            label: booking.statusLabel,
                            color: statusColor(booking.status),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Note: Booking ka status yahin live update hoga. '
                  'Pending se Confirmed ya Completed hote hi yahan aur '
                  '"Meri bookings" mein naya status dikh jayega.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Meri bookings dekho',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: <Widget>[
        Expanded(
            child:
                Text(label, style: const TextStyle(color: AppColors.textGrey))),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.textDark)),
        ),
      ],
    );
  }
}

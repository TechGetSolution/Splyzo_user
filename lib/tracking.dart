import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'theme.dart';
import 'widgets.dart' show SmallBadge;

/// Google Maps API key build time par --dart-define se aati hai:
///   flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY
/// Key code mein hardcode nahi hai. Android par wahi dart-define
/// gradle manifestPlaceholders se AndroidManifest meta-data mein bhi
/// jaati hai (android/app/build.gradle.kts dekho). iOS par wahi key
/// ios/Flutter/Debug.xcconfig + Release.xcconfig mein bhi lagani hai
/// (README mein exact steps hain).
const String googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

/// Key hai ya nahi. Key khali ho to GoogleMap widget bilkul nahi
/// banta (crash/blank map nahi hoga), purana drawn map fallback
/// dikhta hai.
bool get hasGoogleMapsApiKey => googleMapsApiKey.trim().isNotEmpty;

/// Fallback map ke neeche dikhne wala note.
const String googleMapKeyNote = 'Google Map key lagane par real map dikhega';

/// Tracking lane wala function (backend API ya test ka fake).
typedef OrderTrackingFetcher = Future<OrderTracking> Function(String orderId);

double _toDouble(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

int? _toIntOrNull(dynamic v) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

DateTime? _toDateTime(dynamic v) {
  if (v is String && v.isNotEmpty) return DateTime.tryParse(v)?.toLocal();
  if (v is num) {
    // Epoch seconds ya milliseconds, dono sambhal lo.
    final int n = v.toInt();
    return DateTime.fromMillisecondsSinceEpoch(n < 100000000000 ? n * 1000 : n)
        .toLocal();
  }
  return null;
}

/// Ek lat/lng point (store, ghar ya delivery partner).
class GeoPoint {
  final double lat;
  final double lng;
  const GeoPoint(this.lat, this.lng);

  bool get isValid =>
      lat >= -90 &&
      lat <= 90 &&
      lng >= -180 &&
      lng <= 180 &&
      !(lat == 0 && lng == 0);

  LatLng get latLng => LatLng(lat, lng);

  static GeoPoint? fromJson(dynamic v) {
    if (v is! Map) return null;
    final Map<dynamic, dynamic> j = v;
    final dynamic lat = j['lat'] ?? j['latitude'];
    final dynamic lng = j['lng'] ?? j['longitude'] ?? j['lon'];
    if (lat == null || lng == null) return null;
    final GeoPoint p = GeoPoint(_toDouble(lat), _toDouble(lng));
    return p.isValid ? p : null;
  }

  GeoPoint lerpTo(GeoPoint other, double t) =>
      GeoPoint(lat + (other.lat - lat) * t, lng + (other.lng - lng) * t);
}

/// Timeline ka ek step: Order placed -> ... -> Delivered.
class TrackingStep {
  final String status; // PLACED, CONFIRMED, PACKED, OUT_FOR_DELIVERY, DELIVERED
  final String label;
  final String subtitle;
  final DateTime? at;
  final bool done;

  const TrackingStep({
    required this.status,
    required this.label,
    this.subtitle = '',
    this.at,
    this.done = false,
  });

  TrackingStep copyWith({DateTime? at, bool? done, String? label}) {
    return TrackingStep(
      status: status,
      label: label ?? this.label,
      subtitle: subtitle,
      at: at ?? this.at,
      done: done ?? this.done,
    );
  }
}

/// Backend contract ke 5 pakke steps (order hamesha yahi rahega).
const List<TrackingStep> canonicalTrackingSteps = <TrackingStep>[
  TrackingStep(
    status: 'PLACED',
    label: 'Order placed',
    subtitle: 'Request sent successfully',
  ),
  TrackingStep(
    status: 'CONFIRMED',
    label: 'Confirmed',
    subtitle: 'Splyzo Store ne order confirm kiya',
  ),
  TrackingStep(
    status: 'PACKED',
    label: 'Packed',
    subtitle: 'Material pack ho gaya, truck ready hai',
  ),
  TrackingStep(
    status: 'OUT_FOR_DELIVERY',
    label: 'Out for delivery',
    subtitle: 'Truck aapki site ki taraf nikal gaya',
  ),
  TrackingStep(
    status: 'DELIVERED',
    label: 'Delivered',
    subtitle: 'Material site par pahuncha',
  ),
];

int trackingStatusIndex(String status) {
  final String s = status.toUpperCase();
  for (int i = 0; i < canonicalTrackingSteps.length; i++) {
    if (canonicalTrackingSteps[i].status == s) return i;
  }
  return -1;
}

/// Backend ke steps ko 5 canonical steps mein badlo: jo step backend
/// ne bheja uska label/time/done use karo, jo nahi bheja wo status
/// ke hisaab se bhar do. Isse timeline hamesha poori dikhti hai.
List<TrackingStep> normalizeTrackingSteps(
  List<TrackingStep> raw,
  String status,
) {
  final int current = trackingStatusIndex(status);
  final bool delivered = status.toUpperCase() == 'DELIVERED';
  final bool cancelled = status.toUpperCase() == 'CANCELLED';
  return List<TrackingStep>.generate(canonicalTrackingSteps.length, (int i) {
    final TrackingStep base = canonicalTrackingSteps[i];
    TrackingStep? fromBackend;
    for (final TrackingStep s in raw) {
      if (s.status.toUpperCase() == base.status) {
        fromBackend = s;
        break;
      }
    }
    final bool done = !cancelled &&
        (delivered ||
            (fromBackend?.done ?? false) ||
            (current >= 0 && i < current) ||
            (current >= 0 && i == current && fromBackend?.at != null));
    return base.copyWith(
      label: (fromBackend != null && fromBackend.label.isNotEmpty)
          ? fromBackend.label
          : base.label,
      at: fromBackend?.at,
      done: done,
    );
  });
}

/// GET /api/v1/orders/:id/tracking ka jawab.
class OrderTracking {
  final String orderId;
  final String status;
  final List<TrackingStep> steps;
  final String partnerName;
  final String partnerPhone;
  final GeoPoint? currentLocation; // delivery partner (truck)
  final GeoPoint? storeLocation;
  final String storeName;
  final GeoPoint? customerLocation;
  final int? etaMinutes;
  final double? remainingKm;
  final List<GeoPoint> routePoints;
  final DateTime? updatedAt;

  /// Backend se aaya hai (true) ya demo simulation hai (false).
  final bool isLive;

  const OrderTracking({
    required this.orderId,
    required this.status,
    required this.steps,
    this.partnerName = '',
    this.partnerPhone = '',
    this.currentLocation,
    this.storeLocation,
    this.storeName = 'Splyzo Store',
    this.customerLocation,
    this.etaMinutes,
    this.remainingKm,
    this.routePoints = const <GeoPoint>[],
    this.updatedAt,
    this.isLive = true,
  });

  bool get isDelivered => status.toUpperCase() == 'DELIVERED';
  bool get isCancelled => status.toUpperCase() == 'CANCELLED';

  /// Abhi wala step (0..4). Status na mile to pehla adhoora step.
  int get currentStepIndex {
    final int i = trackingStatusIndex(status);
    if (i >= 0) return i;
    for (int j = 0; j < steps.length; j++) {
      if (!steps[j].done) return j;
    }
    return steps.isEmpty ? 0 : steps.length - 1;
  }

  factory OrderTracking.fromJson(Map<String, dynamic> j) {
    final String status = (j['status'] ?? 'PLACED').toString().toUpperCase();
    final List<TrackingStep> rawSteps = <TrackingStep>[];
    if (j['steps'] is List) {
      for (final dynamic e in j['steps'] as List) {
        if (e is! Map) continue;
        final Map<dynamic, dynamic> s = e;
        rawSteps.add(TrackingStep(
          status: (s['status'] ?? '').toString().toUpperCase(),
          label: (s['label'] ?? '').toString(),
          at: _toDateTime(s['at'] ?? s['time'] ?? s['timestamp']),
          done: s['done'] == true || s['completed'] == true,
        ));
      }
    }
    String partnerName = '';
    String partnerPhone = '';
    if (j['partner'] is Map) {
      final Map<dynamic, dynamic> p = j['partner'] as Map;
      partnerName = (p['name'] ?? '').toString();
      partnerPhone = (p['phone'] ?? '').toString();
    }
    String storeName = 'Splyzo Store';
    if (j['storeLocation'] is Map) {
      final dynamic n = (j['storeLocation'] as Map)['name'];
      if (n != null && n.toString().isNotEmpty) storeName = n.toString();
    }
    final List<GeoPoint> route = <GeoPoint>[];
    if (j['routePoints'] is List) {
      for (final dynamic e in j['routePoints'] as List) {
        final GeoPoint? p = GeoPoint.fromJson(e);
        if (p != null) route.add(p);
      }
    }
    return OrderTracking(
      orderId: (j['orderId'] ?? j['id'] ?? '').toString(),
      status: status,
      steps: normalizeTrackingSteps(rawSteps, status),
      partnerName: partnerName,
      partnerPhone: partnerPhone,
      currentLocation: GeoPoint.fromJson(j['currentLocation']),
      storeLocation: GeoPoint.fromJson(j['storeLocation']),
      storeName: storeName,
      customerLocation: GeoPoint.fromJson(j['customerLocation']),
      etaMinutes: _toIntOrNull(j['etaMinutes'] ?? j['etaMins']),
      remainingKm:
          j['remainingKm'] == null ? null : _toDouble(j['remainingKm']),
      routePoints: route,
      updatedAt: _toDateTime(j['updatedAt']),
      isLive: true,
    );
  }
}

/// Demo simulation ki tracking: backend na ho tab bhi timeline, ETA
/// aur truck aage badhta rahe. [progress] 0..1 route par truck ki
/// jagah hai; [now] test ke liye diya ja sakta hai.
OrderTracking demoTracking({
  required String orderId,
  required String status,
  required double progress,
  DateTime? now,
  GeoPoint? customerLocation,
}) {
  final DateTime t = now ?? DateTime.now();
  final String s = status.toUpperCase();
  final int current = math.max(0, trackingStatusIndex(s));
  final bool delivered = s == 'DELIVERED';
  final bool cancelled = s == 'CANCELLED';
  // Ho chuke steps ke demo time: order ~40 minute pehle placed.
  const List<int> minutesAgo = <int>[40, 32, 22, 12, 0];
  final List<TrackingStep> steps =
      List<TrackingStep>.generate(canonicalTrackingSteps.length, (int i) {
    final bool done = !cancelled && (delivered || i <= current);
    return canonicalTrackingSteps[i].copyWith(
      done: done,
      at: done ? t.subtract(Duration(minutes: minutesAgo[i])) : null,
    );
  });
  // Demo jagah: Splyzo Store se customer site tak chhota sa route.
  final GeoPoint customer =
      customerLocation ?? const GeoPoint(25.4484, 81.8333);
  final GeoPoint store = GeoPoint(customer.lat - 0.018, customer.lng - 0.022);
  final List<GeoPoint> route = <GeoPoint>[
    store,
    GeoPoint(store.lat + 0.006, store.lng),
    GeoPoint(store.lat + 0.006, store.lng + 0.010),
    GeoPoint(customer.lat - 0.004, store.lng + 0.010),
    GeoPoint(customer.lat - 0.004, customer.lng),
    customer,
  ];
  final double p = delivered ? 1.0 : progress.clamp(0.0, 1.0);
  return OrderTracking(
    orderId: orderId,
    status: s,
    steps: steps,
    partnerName: 'Ramesh Kumar',
    partnerPhone: '',
    currentLocation: _pointOnGeoRoute(route, p),
    storeLocation: store,
    storeName: 'Splyzo Store',
    customerLocation: customer,
    etaMinutes: delivered ? 0 : math.max(2, ((1 - p) * 30).ceil()),
    remainingKm: double.parse(((1 - p) * 4.2).toStringAsFixed(1)),
    routePoints: route,
    updatedAt: t,
    isLive: false,
  );
}

GeoPoint _pointOnGeoRoute(List<GeoPoint> route, double progress) {
  if (route.isEmpty) return const GeoPoint(25.4484, 81.8333);
  if (route.length == 1) return route.first;
  double total = 0;
  for (int i = 0; i < route.length - 1; i++) {
    total += _geoDistance(route[i], route[i + 1]);
  }
  double target = total * progress.clamp(0.0, 1.0);
  for (int i = 0; i < route.length - 1; i++) {
    final double seg = _geoDistance(route[i], route[i + 1]);
    if (target <= seg) {
      return route[i].lerpTo(route[i + 1], seg == 0 ? 0 : target / seg);
    }
    target -= seg;
  }
  return route.last;
}

double _geoDistance(GeoPoint a, GeoPoint b) {
  final double dLat = a.lat - b.lat;
  final double dLng = a.lng - b.lng;
  return math.sqrt(dLat * dLat + dLng * dLng);
}

/// "27 Dec, 12:05 AM" jaisa chhota time label.
String formatTrackingTime(DateTime t) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final DateTime local = t.toLocal();
  final int hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final String ampm = local.hour < 12 ? 'AM' : 'PM';
  final String minute = local.minute.toString().padLeft(2, '0');
  return '${local.day} ${months[local.month - 1]}, $hour12:$minute $ampm';
}

// ---------------- Status timeline ----------------

/// Map ke neeche wali poori timeline: 5 steps, time ke saath.
/// Ho gaya = hara tick, abhi wala = orange pulse + LIVE, baki grey.
class TrackingTimeline extends StatefulWidget {
  final OrderTracking tracking;
  const TrackingTimeline({super.key, required this.tracking});

  @override
  State<TrackingTimeline> createState() => _TrackingTimelineState();
}

class _TrackingTimelineState extends State<TrackingTimeline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final OrderTracking t = widget.tracking;
    final List<TrackingStep> steps = t.steps.length == 5
        ? t.steps
        : normalizeTrackingSteps(t.steps, t.status);
    final int current = t.currentStepIndex.clamp(0, steps.length - 1);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List<Widget>.generate(steps.length, (int i) {
          final TrackingStep step = steps[i];
          final bool isCurrent =
              i == current && !t.isDelivered && !t.isCancelled;
          final bool done = !t.isCancelled &&
              (t.isDelivered || i < current || (step.done && !isCurrent));
          final bool last = i == steps.length - 1;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    _stepDot(
                      index: i,
                      done: done,
                      isCurrent: isCurrent,
                      cancelled: t.isCancelled,
                    ),
                    if (!last)
                      Expanded(
                        child: Container(
                          width: 3,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: (done || isCurrent)
                                ? AppColors.green
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: last ? 0 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              flex: 3,
                              child: Text(
                                step.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: (done || isCurrent)
                                      ? AppColors.textDark
                                      : AppColors.textGrey,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Chhoti screen/bade font par time wrap ho
                            // jaye, overflow (kata UI) na ho.
                            Flexible(
                              flex: 2,
                              child: Text(
                                step.at != null
                                    ? formatTrackingTime(step.at!)
                                    : 'Baaki hai',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: (done || isCurrent)
                                      ? AppColors.primary
                                      : AppColors.textGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                step.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ),
                            if (isCurrent) ...<Widget>[
                              const SizedBox(width: 8),
                              const SmallBadge(
                                label: 'LIVE',
                                bg: Color(0xFFFFEFE0),
                                fg: AppColors.orange,
                                icon: Icons.bolt,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _stepDot({
    required int index,
    required bool done,
    required bool isCurrent,
    required bool cancelled,
  }) {
    final Widget dot = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? AppColors.green
            : isCurrent
                ? AppColors.orange
                : AppColors.background,
        border: Border.all(
          color: done
              ? AppColors.green
              : isCurrent
                  ? AppColors.orange
                  : AppColors.border,
          width: isCurrent ? 2.2 : 1,
        ),
      ),
      child: done
          ? const Icon(Icons.check, size: 18, color: Colors.white)
          : isCurrent
              ? const Icon(Icons.local_shipping, size: 17, color: Colors.white)
              : Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
    );
    if (!isCurrent) return dot;
    // Abhi wale step par pulse ring: live feel.
    return AnimatedBuilder(
      animation: _pulse,
      builder: (BuildContext context, Widget? child) {
        final double v = _pulse.value;
        return Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.orange.withValues(alpha: 0.10 + 0.16 * v),
          ),
          child: Transform.scale(scale: 0.92 + 0.08 * v, child: child),
        );
      },
      child: dot,
    );
  }
}

// ---------------- Real Google Map ----------------

/// Map ke markers: Splyzo Store pin, ghar pin, truck (partner).
/// Alag function hai taaki bina map khole test ho sake.
Set<Marker> buildTrackingMarkers(
  OrderTracking t, {
  BitmapDescriptor? storeIcon,
  BitmapDescriptor? homeIcon,
  BitmapDescriptor? truckIcon,
}) {
  final Set<Marker> markers = <Marker>{};
  if (t.storeLocation != null) {
    markers.add(Marker(
      markerId: const MarkerId('store'),
      position: t.storeLocation!.latLng,
      icon: storeIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: InfoWindow(title: t.storeName),
      anchor: const Offset(0.5, 0.5),
    ));
  }
  if (t.customerLocation != null) {
    markers.add(Marker(
      markerId: const MarkerId('home'),
      position: t.customerLocation!.latLng,
      icon: homeIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      infoWindow: const InfoWindow(title: 'Aapki site'),
      anchor: const Offset(0.5, 0.5),
    ));
  }
  if (t.currentLocation != null) {
    markers.add(Marker(
      markerId: const MarkerId('partner'),
      position: t.currentLocation!.latLng,
      icon: truckIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      infoWindow: InfoWindow(
        title: t.partnerName.isEmpty
            ? 'Delivery partner'
            : 'Delivery Partner: ${t.partnerName}',
        snippet:
            t.etaMinutes == null ? null : 'Arriving in ${t.etaMinutes} mins',
      ),
      anchor: const Offset(0.5, 0.5),
      zIndexInt: 2,
    ));
  }
  return markers;
}

/// Route polyline: backend ke routePoints, warna store -> truck -> ghar.
Set<Polyline> buildTrackingPolylines(OrderTracking t) {
  List<GeoPoint> points = t.routePoints;
  if (points.length < 2) {
    points = <GeoPoint>[
      if (t.storeLocation != null) t.storeLocation!,
      if (t.currentLocation != null) t.currentLocation!,
      if (t.customerLocation != null) t.customerLocation!,
    ];
  }
  if (points.length < 2) return const <Polyline>{};
  return <Polyline>{
    Polyline(
      polylineId: const PolylineId('route'),
      points: points.map((GeoPoint p) => p.latLng).toList(),
      color: AppColors.orange,
      width: 5,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    ),
  };
}

/// Rang-biranga gola pin bitmap (store/ghar/truck icon ke saath).
Future<BitmapDescriptor> makeTrackingPinIcon(
  IconData icon,
  Color color, {
  double size = 96,
}) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  final Offset center = Offset(size / 2, size / 2);
  canvas.drawCircle(
    center,
    size / 2 - 4,
    Paint()..color = Colors.white,
  );
  canvas.drawCircle(
    center,
    size / 2 - 9,
    Paint()..color = color,
  );
  final TextPainter painter = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: size * 0.48,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        color: Colors.white,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
  );
  final ui.Image image =
      await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final ByteData? bytes =
      await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) {
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
  }
  return BitmapDescriptor.bytes(
    bytes.buffer.asUint8List(),
    width: size / 2,
    height: size / 2,
  );
}

/// Asli Google Map. Sirf tab banta hai jab API key mili ho
/// (caller check karta hai), isliye key bina crash/blank nahi hota.
class TrackingGoogleMap extends StatefulWidget {
  final OrderTracking tracking;

  /// Location permission mili ho tabhi current location ka neela
  /// dot (myLocationEnabled) chalu karo; permission bina Maps SDK
  /// error de sakta hai.
  final bool myLocationEnabled;

  const TrackingGoogleMap({
    super.key,
    required this.tracking,
    this.myLocationEnabled = false,
  });

  @override
  State<TrackingGoogleMap> createState() => _TrackingGoogleMapState();
}

class _TrackingGoogleMapState extends State<TrackingGoogleMap> {
  GoogleMapController? _controller;
  BitmapDescriptor? _storeIcon;
  BitmapDescriptor? _homeIcon;
  BitmapDescriptor? _truckIcon;
  bool _fitted = false;

  @override
  void initState() {
    super.initState();
    _loadIcons();
  }

  Future<void> _loadIcons() async {
    try {
      final List<BitmapDescriptor> icons =
          await Future.wait(<Future<BitmapDescriptor>>[
        makeTrackingPinIcon(Icons.storefront, AppColors.primary),
        makeTrackingPinIcon(Icons.home, AppColors.green),
        makeTrackingPinIcon(Icons.local_shipping, AppColors.orange, size: 120),
      ]);
      if (!mounted) return;
      setState(() {
        _storeIcon = icons[0];
        _homeIcon = icons[1];
        _truckIcon = icons[2];
      });
    } catch (_) {
      // Icon na bane to default rang wale pin chalenge.
    }
  }

  List<LatLng> get _allPoints {
    final OrderTracking t = widget.tracking;
    return <LatLng>[
      if (t.storeLocation != null) t.storeLocation!.latLng,
      if (t.currentLocation != null) t.currentLocation!.latLng,
      if (t.customerLocation != null) t.customerLocation!.latLng,
      ...t.routePoints.map((GeoPoint p) => p.latLng),
    ];
  }

  LatLng get _initialTarget {
    final OrderTracking t = widget.tracking;
    final GeoPoint? p =
        t.currentLocation ?? t.customerLocation ?? t.storeLocation;
    return p?.latLng ?? const LatLng(25.4484, 81.8333);
  }

  Future<void> _fitCamera() async {
    final GoogleMapController? c = _controller;
    if (c == null || _fitted) return;
    final List<LatLng> points = _allPoints;
    if (points.isEmpty) return;
    _fitted = true;
    try {
      if (points.length == 1) {
        await c.animateCamera(
          CameraUpdate.newLatLngZoom(points.first, 15),
        );
        return;
      }
      double minLat = points.first.latitude;
      double maxLat = points.first.latitude;
      double minLng = points.first.longitude;
      double maxLng = points.first.longitude;
      for (final LatLng p in points) {
        minLat = math.min(minLat, p.latitude);
        maxLat = math.max(maxLat, p.latitude);
        minLng = math.min(minLng, p.longitude);
        maxLng = math.max(maxLng, p.longitude);
      }
      // Ek hi jagah ke points hon to bounds khali na ho.
      if (maxLat - minLat < 0.002) {
        minLat -= 0.001;
        maxLat += 0.001;
      }
      if (maxLng - minLng < 0.002) {
        minLng -= 0.001;
        maxLng += 0.001;
      }
      await c.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          56,
        ),
      );
    } catch (_) {
      // Camera fit fail ho to map jaisa hai waisa rahe.
    }
  }

  @override
  void didUpdateWidget(TrackingGoogleMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Marker/ETA har polling par khud update hota hai (rebuild se);
    // camera sirf pehli baar fit karo taaki user ka pan na tute.
    if (!_fitted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitCamera());
    }
  }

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
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _initialTarget,
          zoom: 13,
        ),
        markers: buildTrackingMarkers(
          widget.tracking,
          storeIcon: _storeIcon,
          homeIcon: _homeIcon,
          truckIcon: _truckIcon,
        ),
        polylines: buildTrackingPolylines(widget.tracking),
        myLocationEnabled: widget.myLocationEnabled,
        myLocationButtonEnabled: widget.myLocationEnabled,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: true,
        onMapCreated: (GoogleMapController c) {
          _controller = c;
          _fitCamera();
        },
      ),
    );
  }
}

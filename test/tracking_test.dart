import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:splyzo_customer/app_state.dart';
import 'package:splyzo_customer/models.dart';
import 'package:splyzo_customer/screens_order.dart';
import 'package:splyzo_customer/tracking.dart';

OrderModel _order(String status) => OrderModel(
      id: 'SPZ-7777',
      title: 'Cement',
      total: 720,
      status: status,
      address: 'Lal Bazar',
      dateLabel: 'Today',
      itemTypes: 1,
    );

Map<String, dynamic> _trackingJson({
  required String status,
  required int eta,
  String partner = 'Ramesh Kumar',
}) =>
    <String, dynamic>{
      'orderId': 'SPZ-7777',
      'status': status,
      'steps': <Map<String, dynamic>>[
        <String, dynamic>{
          'status': 'PLACED',
          'label': 'Order placed',
          'at': '2026-12-27T00:05:00',
          'done': true,
        },
        <String, dynamic>{
          'status': 'CONFIRMED',
          'label': 'Confirmed',
          'at': '2026-12-27T00:12:00',
          'done': true,
        },
        if (status == 'OUT_FOR_DELIVERY' || status == 'DELIVERED')
          <String, dynamic>{
            'status': 'OUT_FOR_DELIVERY',
            'label': 'Out for delivery',
            'at': '2026-12-27T00:20:00',
            'done': true,
          },
      ],
      'partner': <String, dynamic>{'name': partner, 'phone': '9876543210'},
      'currentLocation': <String, dynamic>{'lat': 25.44, 'lng': 81.84},
      'storeLocation': <String, dynamic>{
        'lat': 25.43,
        'lng': 81.82,
        'name': 'Splyzo Store',
      },
      'customerLocation': <String, dynamic>{'lat': 25.4484, 'lng': 81.8333},
      'etaMinutes': eta,
      'remainingKm': 2.4,
      'routePoints': <Map<String, dynamic>>[
        <String, dynamic>{'lat': 25.43, 'lng': 81.82},
        <String, dynamic>{'lat': 25.44, 'lng': 81.84},
        <String, dynamic>{'lat': 25.4484, 'lng': 81.8333},
      ],
      'updatedAt': '2026-12-27T00:21:00',
    };

void main() {
  test('tracking JSON contract parse: steps, partner, locations, ETA', () {
    final OrderTracking t = OrderTracking.fromJson(
        _trackingJson(status: 'OUT_FOR_DELIVERY', eta: 9));
    expect(t.orderId, 'SPZ-7777');
    expect(t.status, 'OUT_FOR_DELIVERY');
    expect(t.partnerName, 'Ramesh Kumar');
    expect(t.partnerPhone, '9876543210');
    expect(t.storeName, 'Splyzo Store');
    expect(t.currentLocation!.lat, 25.44);
    expect(t.customerLocation!.lng, 81.8333);
    expect(t.etaMinutes, 9);
    expect(t.remainingKm, 2.4);
    expect(t.routePoints.length, 3);
    expect(t.isLive, isTrue);
    // Timeline hamesha 5 steps, backend ne PACKED nahi bheja phir bhi.
    expect(t.steps.length, 5);
    expect(
      t.steps.map((TrackingStep s) => s.label).toList(),
      <String>[
        'Order placed',
        'Confirmed',
        'Packed',
        'Out for delivery',
        'Delivered',
      ],
    );
    expect(t.steps[0].done, isTrue);
    expect(t.steps[0].at, DateTime(2026, 12, 27, 0, 5));
    expect(t.steps[4].done, isFalse);
    expect(t.currentStepIndex, 3);
    expect(
        formatTrackingTime(DateTime(2026, 12, 27, 0, 5)), '27 Dec, 12:05 AM');
    expect(
        formatTrackingTime(DateTime(2026, 12, 27, 13, 30)), '27 Dec, 1:30 PM');
  });

  test('map markers aur route polyline sahi bante hain', () {
    final OrderTracking t = OrderTracking.fromJson(
        _trackingJson(status: 'OUT_FOR_DELIVERY', eta: 9));
    final Set<Marker> markers = buildTrackingMarkers(t);
    expect(
      markers.map((Marker m) => m.markerId.value).toSet(),
      <String>{'store', 'home', 'partner'},
    );
    final Marker partner =
        markers.firstWhere((Marker m) => m.markerId.value == 'partner');
    expect(partner.position, const LatLng(25.44, 81.84));
    final Set<Polyline> lines = buildTrackingPolylines(t);
    expect(lines.length, 1);
    expect(lines.first.points.length, 3);
    expect(lines.first.points.first, const LatLng(25.43, 81.82));
  });

  test('demo tracking: 5 steps time ke saath, truck route par', () {
    final OrderTracking t = demoTracking(
      orderId: 'SPZ-1',
      status: 'PACKED',
      progress: 0.5,
      now: DateTime(2026, 12, 27, 12, 0),
    );
    expect(t.isLive, isFalse);
    expect(t.steps.length, 5);
    expect(t.steps[2].done, isTrue);
    expect(t.steps[2].at, isNotNull);
    expect(t.steps[3].done, isFalse);
    expect(t.steps[3].at, isNull);
    expect(t.currentLocation, isNotNull);
    expect(t.storeLocation, isNotNull);
    expect(t.customerLocation, isNotNull);
    expect(t.etaMinutes, greaterThan(0));
  });

  testWidgets('timeline: saare 5 steps time ke saath dikhte hain',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final OrderTracking t = OrderTracking.fromJson(
        _trackingJson(status: 'OUT_FOR_DELIVERY', eta: 9));
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TrackingTimeline(tracking: t))),
    );
    await tester.pump();
    for (final String label in <String>[
      'Order placed',
      'Confirmed',
      'Packed',
      'Out for delivery',
      'Delivered',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('27 Dec, 12:05 AM'), findsOneWidget);
    expect(find.text('27 Dec, 12:20 AM'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('key bina: GoogleMap nahi, drawn fallback + note dikhta hai',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: TrackOrderScreen(
        state: AppState(),
        order: _order('OUT_FOR_DELIVERY'),
        googleMapsApiKeyOverride: '',
        trackingFetcher: (_) async => throw Exception('backend band'),
      ),
    ));
    await tester.pump();
    expect(find.byType(GoogleMap), findsNothing);
    expect(find.text(googleMapKeyNote), findsOneWidget);
    expect(find.text('Google Map key lagane par real map dikhega'),
        findsOneWidget);
    expect(find.textContaining('Arriving in'), findsOneWidget);
    expect(find.text('Order placed'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Screen band: polling timer bhi band (pending timer na rahe).
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('polling: status/ETA/partner badle to UI khud update',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    int calls = 0;
    Future<OrderTracking> fetcher(String orderId) async {
      calls++;
      if (calls == 1) {
        return OrderTracking.fromJson(_trackingJson(
            status: 'CONFIRMED', eta: 25, partner: 'Ramesh Kumar'));
      }
      return OrderTracking.fromJson(_trackingJson(
          status: 'OUT_FOR_DELIVERY', eta: 9, partner: 'Suresh Yadav'));
    }

    await tester.pumpWidget(MaterialApp(
      home: TrackOrderScreen(
        state: AppState(),
        order: _order('CONFIRMED'),
        googleMapsApiKeyOverride: '',
        trackingFetcher: fetcher,
      ),
    ));
    await tester.pump();
    expect(calls, 1);
    expect(find.text('Arriving in 25 mins'), findsOneWidget);
    expect(
        find.textContaining('Delivery Partner: Ramesh Kumar'), findsOneWidget);
    expect(find.textContaining('Live tracking'), findsOneWidget);

    // 5 second baad polling dobara: naya status/ETA/partner.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(calls, greaterThanOrEqualTo(2));
    expect(find.text('Arriving in 9 mins'), findsOneWidget);
    expect(
        find.textContaining('Delivery Partner: Suresh Yadav'), findsOneWidget);
    expect(find.text('27 Dec, 12:20 AM'), findsOneWidget);

    // Screen band karne par timer band: aur calls nahi.
    await tester.pumpWidget(const SizedBox());
    final int callsAfterClose = calls;
    await tester.pump(const Duration(seconds: 20));
    expect(calls, callsAfterClose);
  });

  testWidgets('demo mode: backend na ho to simulation aage badhti hai',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: TrackOrderScreen(
        state: AppState(),
        order: _order('OUT_FOR_DELIVERY'),
        googleMapsApiKeyOverride: '',
        trackingFetcher: (_) async => throw Exception('backend band'),
      ),
    ));
    await tester.pump();
    final String etaPehle =
        tester.widget<Text>(find.textContaining('Arriving in')).data!;
    expect(find.textContaining('Demo simulation'), findsOneWidget);
    await tester.pump(const Duration(seconds: 12));
    final String etaBaad =
        tester.widget<Text>(find.textContaining('Arriving in')).data!;
    expect(etaBaad, isNot(etaPehle));
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('responsive 320dp + 1.3x font: tracking overflow nahi',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: TrackOrderScreen(
          state: AppState(),
          order: _order('OUT_FOR_DELIVERY'),
          googleMapsApiKeyOverride: '',
          trackingFetcher: (_) async => OrderTracking.fromJson(
              _trackingJson(status: 'OUT_FOR_DELIVERY', eta: 9)),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(googleMapKeyNote), findsOneWidget);
    for (int i = 0; i < 6; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    // Neeche tak scroll ho gaya, kahin overflow nahi aaya.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}

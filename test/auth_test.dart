import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:splyzo_customer/api_service.dart';
import 'package:splyzo_customer/app_state.dart';
import 'package:splyzo_customer/screens_auth.dart';

/// Test ke liye nakli ApiService: asli network kabhi nahi lagta.
class FakeApi extends ApiService {
  OtpRequestResult requestResult =
      const OtpRequestResult(OtpRequestStatus.sent);
  OtpVerifyResult verifyResult =
      const OtpVerifyResult(OtpVerifyStatus.verified);
  GoogleLoginResult googleResult = const GoogleLoginResult(
      name: 'Mohd Test', email: 'mohd@example.com', phone: '9876543210');
  int requestCalls = 0;
  int verifyCalls = 0;
  String? lastOtpCode;
  String? lastGoogleIdToken;

  @override
  Future<OtpRequestResult> requestOtp(String phone) async {
    requestCalls++;
    return requestResult;
  }

  @override
  Future<OtpVerifyResult> verifyOtp(String phone, String otp,
      {String? name}) async {
    verifyCalls++;
    lastOtpCode = otp;
    return verifyResult;
  }

  @override
  Future<GoogleLoginResult> googleLogin(String idToken) async {
    lastGoogleIdToken = idToken;
    return googleResult;
  }
}

Finder otpBox(int i) => find.byKey(ValueKey<String>('otp-box-$i'));

void main() {
  testWidgets(
      'login 320dp: Google button dikhe, bina config tap par setup '
      'message, crash nahi', (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    final AppState state = AppState(api: FakeApi());
    await tester.pumpWidget(MaterialApp(home: LoginScreen(state: state)));
    await tester.pump();

    final Finder googleButton =
        find.byKey(const ValueKey<String>('google-login-button'));
    await tester.ensureVisible(googleButton);
    await tester.pump();
    expect(find.text('Google se login karo'), findsOneWidget);
    expect(find.text('ya'), findsOneWidget);
    // Guest button Google ke neeche hai.
    expect(tester.getTopLeft(find.text('Guest ke roop mein dekho')).dy,
        greaterThan(tester.getTopLeft(googleButton).dy));
    expect(tester.takeException(), isNull);

    await tester.tap(googleButton);
    await tester.pump();
    expect(
        find.text(
            'Google login setup baki hai — abhi mobile OTP se login karo'),
        findsOneWidget);
    expect(find.text('Welcome to Splyzo'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Google login success: profile update aur MainShell khule',
      (WidgetTester tester) async {
    final FakeApi api = FakeApi();
    final AppState state = AppState(api: api);
    await tester.pumpWidget(MaterialApp(
      home: LoginScreen(
        state: state,
        googleWebClientId: 'test-web-client-id',
        googleAuthenticator: (String clientId) async {
          expect(clientId, 'test-web-client-id');
          return const GoogleAccountInfo(
              name: 'Google Naam',
              email: 'google@example.com',
              idToken: 'fake-id-token');
        },
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('Google se login karo'));
    await tester.pumpAndSettle();

    expect(api.lastGoogleIdToken, 'fake-id-token');
    expect(state.userName, 'Mohd Test');
    expect(state.userEmail, 'mohd@example.com');
    expect(state.phone, '9876543210');
    expect(find.text('Category'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Google login cancel: saaf message, OTP login chalta rahe',
      (WidgetTester tester) async {
    final AppState state = AppState(api: FakeApi());
    await tester.pumpWidget(MaterialApp(
      home: LoginScreen(
        state: state,
        googleWebClientId: 'test-web-client-id',
        googleAuthenticator: (String clientId) async => null,
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('Google se login karo'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Google login cancel ho gaya'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('OTP: 6 boxes, digit par agla focus, 6 poore hote hi auto verify',
      (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    final FakeApi api = FakeApi();
    final AppState state = AppState(api: api);
    await tester.pumpWidget(
        MaterialApp(home: OtpScreen(state: state, phone: '9876543210')));
    await tester.pump();

    for (int i = 0; i < 6; i++) {
      expect(otpBox(i), findsOneWidget);
    }
    expect(find.text('Demo mode: OTP 123456'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(otpBox(0), '1');
    await tester.pump();
    final List<EditableText> fields =
        tester.widgetList<EditableText>(find.byType(EditableText)).toList();
    expect(fields[1].focusNode.hasFocus, isTrue,
        reason: 'ek digit ke baad focus agle box par jaye');

    for (int i = 1; i < 6; i++) {
      await tester.enterText(otpBox(i), '${i + 1}');
      await tester.pump();
    }
    await tester.pump();
    expect(api.verifyCalls, 1, reason: '6 digit poore hote hi auto verify');
    expect(api.lastOtpCode, '123456');
    expect(find.text('Apni details bharo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OTP backspace: khaali box se pichhle box par focus aur saaf',
      (WidgetTester tester) async {
    final AppState state = AppState(api: FakeApi());
    await tester.pumpWidget(
        MaterialApp(home: OtpScreen(state: state, phone: '9876543210')));
    await tester.pump();
    await tester.enterText(otpBox(0), '7');
    await tester.pump();
    // Focus ab box 1 (khaali) par hai; backspace dabao.
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    final List<EditableText> fields =
        tester.widgetList<EditableText>(find.byType(EditableText)).toList();
    expect(fields[0].controller.text, isEmpty);
    expect(fields[0].focusNode.hasFocus, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('galat OTP: error screen par, aage nahi badhe, boxes saaf',
      (WidgetTester tester) async {
    final FakeApi api = FakeApi()
      ..verifyResult = const OtpVerifyResult(OtpVerifyStatus.invalidOtp);
    final AppState state = AppState(api: api);
    await tester.pumpWidget(
        MaterialApp(home: OtpScreen(state: state, phone: '9876543210')));
    await tester.pump();
    // Paste jaisa: poora code pehle box mein.
    await tester.enterText(otpBox(0), '999999');
    await tester.pump();
    await tester.pump();

    expect(api.verifyCalls, 1);
    expect(api.lastOtpCode, '999999');
    expect(find.byKey(const ValueKey<String>('otp-error')), findsOneWidget);
    expect(find.textContaining('Galat OTP hai'), findsOneWidget);
    expect(find.text('OTP Verify'), findsOneWidget);
    expect(find.text('Apni details bharo'), findsNothing);
    final List<EditableText> fields =
        tester.widgetList<EditableText>(find.byType(EditableText)).toList();
    for (final EditableText f in fields) {
      expect(f.controller.text, isEmpty);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('OTP resend: 30 second timer, khatm par hi enable',
      (WidgetTester tester) async {
    final FakeApi api = FakeApi();
    final AppState state = AppState(api: api);
    await tester.pumpWidget(
        MaterialApp(home: OtpScreen(state: state, phone: '9876543210')));
    await tester.pump();

    TextButton resendButton() => tester.widget<TextButton>(
        find.byKey(const ValueKey<String>('otp-resend-button')));
    expect(find.text('OTP dobara bhejo (30s)'), findsOneWidget);
    expect(resendButton().onPressed, isNull);

    await tester.pump(const Duration(seconds: 29));
    expect(find.text('OTP dobara bhejo (1s)'), findsOneWidget);
    expect(resendButton().onPressed, isNull);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('OTP dobara bhejo'), findsOneWidget);
    expect(resendButton().onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey<String>('otp-resend-button')));
    await tester.pump();
    await tester.pump();
    expect(api.requestCalls, 1);
    expect(find.text('OTP dobara bhej diya gaya'), findsOneWidget);
    // Timer phir se 30 second se shuru.
    expect(find.text('OTP dobara bhejo (30s)'), findsOneWidget);
    expect(resendButton().onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  group('ApiService auth result saaf hai', () {
    ApiService apiWith(http.Response response) => ApiService(
          baseUrl: 'http://test.local/api/v1',
          client: MockClient((http.Request req) async => response),
        );
    ApiService apiNetworkDown() => ApiService(
          baseUrl: 'http://test.local/api/v1',
          client: MockClient(
              (http.Request req) async => throw http.ClientException('band')),
        );

    test('verifyOtp: 401 galat OTP, network fail demo, 200 verified+token',
        () async {
      final OtpVerifyResult wrong = await apiWith(http.Response(
              jsonEncode(<String, dynamic>{'message': 'Invalid OTP'}), 401))
          .verifyOtp('9876543210', '000000');
      expect(wrong.status, OtpVerifyStatus.invalidOtp);
      expect(wrong.isSuccess, isFalse);

      final OtpVerifyResult demo =
          await apiNetworkDown().verifyOtp('9876543210', '123456');
      expect(demo.status, OtpVerifyStatus.demoAccepted);
      expect(demo.isSuccess, isTrue);
      expect(demo.isDemo, isTrue);

      final ApiService ok = apiWith(http.Response(
          jsonEncode(<String, dynamic>{
            'data': <String, dynamic>{'token': 'jwt-123'}
          }),
          200));
      final OtpVerifyResult verified =
          await ok.verifyOtp('9876543210', '123456');
      expect(verified.status, OtpVerifyStatus.verified);
      expect(ok.token, 'jwt-123');
    });

    test('requestOtp: backend reject alag, network fail demo fallback',
        () async {
      final OtpRequestResult rejected = await apiWith(http.Response(
              jsonEncode(<String, dynamic>{'message': 'Too many'}), 429))
          .requestOtp('9876543210');
      expect(rejected.status, OtpRequestStatus.rejected);
      expect(rejected.canContinue, isFalse);

      final OtpRequestResult demo =
          await apiNetworkDown().requestOtp('9876543210');
      expect(demo.status, OtpRequestStatus.demoFallback);
      expect(demo.canContinue, isTrue);
    });

    test('googleLogin: idToken jaye, token+user aaye; 401 par ApiException',
        () async {
      Map<String, dynamic>? sentBody;
      String? sentPath;
      final ApiService api = ApiService(
        baseUrl: 'http://test.local/api/v1',
        client: MockClient((http.Request req) async {
          sentPath = req.url.path;
          sentBody = jsonDecode(req.body) as Map<String, dynamic>;
          return http.Response(
              jsonEncode(<String, dynamic>{
                'token': 'jwt-google',
                'user': <String, dynamic>{
                  'name': 'Mohd',
                  'email': 'mohd@example.com',
                  'phone': '9876543210',
                },
              }),
              200);
        }),
      );
      final GoogleLoginResult user = await api.googleLogin('id-token-xyz');
      expect(sentPath, '/api/v1/auth/google');
      expect(sentBody?['idToken'], 'id-token-xyz');
      expect(api.token, 'jwt-google');
      expect(user.name, 'Mohd');
      expect(user.email, 'mohd@example.com');

      expect(
        () => apiWith(http.Response('{}', 401)).googleLogin('bad'),
        throwsA(isA<ApiException>()),
      );
    });
  });
}

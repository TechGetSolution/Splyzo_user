import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'api_service.dart';
import 'app_state.dart';
import 'shell.dart';
import 'theme.dart';
import 'widgets.dart';

class SplyzoLogo extends StatelessWidget {
  final bool light;
  final double fontSize;
  const SplyzoLogo({super.key, this.light = false, this.fontSize = 34});

  @override
  Widget build(BuildContext context) {
    // Final logo (Logo 10): navy background, SPLYZO + orange pin.
    // Logo ke peeche hamesha AppColors.logoNavy rehta hai (splash/login
    // header), isliye dabba alag nahi dikhta, poora ek lagta hai.
    return Image.asset(
      'assets/logo_wide.png',
      width: fontSize * 6,
      fit: BoxFit.contain,
    );
  }
}

class SplashScreen extends StatefulWidget {
  final AppState state;
  const SplashScreen({super.key, required this.state});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.state.loadRemote();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OnboardingScreen(state: widget.state),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Logo ke navy se exact match, taaki logo ghul jaye.
        decoration: const BoxDecoration(color: AppColors.logoNavy),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const SplyzoLogo(light: true, fontSize: 44),
              const SizedBox(height: 14),
              const Text(
                'Building Materials\nFrom Splyzo Store',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 36),
              const CircularProgressIndicator(color: AppColors.orange),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String subtitle;
  const _OnboardingPage(this.icon, this.title, this.subtitle);
}

const List<_OnboardingPage> _pages = <_OnboardingPage>[
  _OnboardingPage(
    Icons.storefront_outlined,
    'Splyzo Store Se Delivery',
    'Cement, bricks, steel aur sab building material Splyzo Store se ek hi app mein.',
  ),
  _OnboardingPage(
    Icons.local_offer_outlined,
    'Best Price, Easy Order',
    'Sahi rate dekho, cart mein add karo aur bina dukaan gaye order place karo.',
  ),
  _OnboardingPage(
    Icons.local_shipping_outlined,
    'Site Tak Delivery + Tracking',
    'Material seedha aapki construction site par, order tracking ke saath.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  final AppState state;
  const OnboardingScreen({super.key, required this.state});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(state: widget.state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool last = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 640,
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _goLogin,
                  child: const Text('Skip',
                      style: TextStyle(color: AppColors.textGrey)),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (int i) => setState(() => _index = i),
                  itemBuilder: (BuildContext context, int i) {
                    final _OnboardingPage page = _pages[i];
                    final double iconBox =
                        (MediaQuery.sizeOf(context).height * 0.24)
                            .clamp(110.0, 170.0);
                    return SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const SizedBox(height: 12),
                          Container(
                            width: iconBox,
                            height: iconBox,
                            decoration: BoxDecoration(
                              color: AppColors.mintSoft,
                              borderRadius: BorderRadius.circular(48),
                            ),
                            child: Icon(page.icon,
                                size: iconBox * 0.5, color: AppColors.primary),
                          ),
                          const SizedBox(height: 36),
                          Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            page.subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textGrey,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(_pages.length, (int i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _index == i ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _index == i ? AppColors.orange : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: last ? 'Get Started' : 'Next',
                onPressed: () {
                  if (last) {
                    _goLogin();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

/// Google account se mili jaankari (naam/email + backend ko bhejne
/// wala idToken). Test mein fake authenticator yahi deta hai.
class GoogleAccountInfo {
  final String? name;
  final String? email;
  final String idToken;
  const GoogleAccountInfo({this.name, this.email, required this.idToken});
}

/// Google sign-in karne wala function. Asal app mein plugin wala
/// [_pluginGoogleSignIn] chalta hai; null matlab user ne cancel kiya.
typedef GoogleAuthenticator = Future<GoogleAccountInfo?> Function(
    String webClientId);

bool _googleSignInInitialized = false;

/// Asli Google sign-in (google_sign_in plugin). Web client ID
/// serverClientId ke roop mein jati hai taaki idToken backend
/// verify kar sake. Cancel/error par GoogleSignInException aata hai,
/// caller saaf message dikhata hai — crash kabhi nahi.
Future<GoogleAccountInfo?> _pluginGoogleSignIn(String webClientId) async {
  final GoogleSignIn signIn = GoogleSignIn.instance;
  if (!_googleSignInInitialized) {
    await signIn.initialize(serverClientId: webClientId);
    _googleSignInInitialized = true;
  }
  final GoogleSignInAccount account = await signIn.authenticate();
  final String? idToken = account.authentication.idToken;
  if (idToken == null || idToken.isEmpty) {
    throw const GoogleSignInException(
      code: GoogleSignInExceptionCode.unknownError,
      description: 'Google idToken nahi mila',
    );
  }
  return GoogleAccountInfo(
    name: account.displayName,
    email: account.email,
    idToken: idToken,
  );
}

/// Google 'G' jaisa rang-biranga nishaan (bina image asset ke).
class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double stroke = size.width * 0.16;
    final Rect rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const double deg = 3.141592653589793 / 180;
    // Upar laal, baayein peela, neeche hara, daayein neela.
    canvas.drawArc(
        rect, 200 * deg, 120 * deg, false, arc(const Color(0xFFEA4335)));
    canvas.drawArc(
        rect, 115 * deg, 85 * deg, false, arc(const Color(0xFFFBBC05)));
    canvas.drawArc(
        rect, 20 * deg, 95 * deg, false, arc(const Color(0xFF34A853)));
    canvas.drawArc(
        rect, 320 * deg, 60 * deg, false, arc(const Color(0xFF4285F4)));
    // Beech ki neeli patti (G ka khula hissa).
    final Paint bar = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke;
    canvas.drawLine(
      Offset(size.width * 0.52, size.height * 0.5),
      Offset(size.width - stroke / 2, size.height * 0.5),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LoginScreen extends StatefulWidget {
  final AppState state;

  /// Google web client ID (--dart-define=GOOGLE_WEB_CLIENT_ID=...).
  /// Khali ho to Google button setup-pending message dikhata hai,
  /// OTP login waise hi chalta rehta hai.
  final String googleWebClientId;
  final GoogleAuthenticator? googleAuthenticator;

  const LoginScreen({
    super.key,
    required this.state,
    this.googleWebClientId =
        const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
    this.googleAuthenticator,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phone = TextEditingController();
  bool _loading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _sendOtp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final String phone = _phone.text.trim();
    OtpRequestResult result =
        const OtpRequestResult(OtpRequestStatus.demoFallback);
    try {
      result = await widget.state.api.requestOtp(phone);
    } catch (_) {
      // Demo mode: backend band hai to bhi OTP screen khulegi.
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.canContinue) {
      _showMessage(result.message ??
          'OTP nahi bheja ja saka — number check karke dobara try karo');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OtpScreen(state: widget.state, phone: phone),
      ),
    );
  }

  Future<void> _googleLogin() async {
    final String clientId = widget.googleWebClientId.trim();
    if (clientId.isEmpty) {
      // Config abhi nahi hai: crash bilkul nahi, saaf message.
      _showMessage(
          'Google login setup baki hai — abhi mobile OTP se login karo');
      return;
    }
    setState(() => _googleLoading = true);
    try {
      final GoogleAuthenticator authenticate =
          widget.googleAuthenticator ?? _pluginGoogleSignIn;
      final GoogleAccountInfo? account = await authenticate(clientId);
      if (!mounted) return;
      if (account == null) {
        _showMessage('Google login cancel ho gaya — OTP se login kar sakte ho');
        return;
      }
      final GoogleLoginResult user =
          await widget.state.api.googleLogin(account.idToken);
      if (!mounted) return;
      widget.state.updateProfile(
        name: user.name ?? account.name,
        email: user.email ?? account.email,
        phoneNumber: user.phone,
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => MainShell(state: widget.state),
        ),
        (Route<dynamic> r) => false,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        _showMessage('Google login cancel ho gaya — OTP se login kar sakte ho');
      } else if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
          e.code == GoogleSignInExceptionCode.providerConfigurationError) {
        _showMessage(
            'Google login setup baki hai — abhi mobile OTP se login karo');
      } else {
        _showMessage('Google login nahi ho paya — OTP se login karo');
      }
    } catch (_) {
      // Backend reject / network fail: OTP ka raasta khula hai.
      _showMessage('Google login verify nahi ho paya — OTP se login karo');
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          // Upar navy band logo ke rang se exact match; logo isme ghul jata hai.
          Container(
            width: double.infinity,
            color: AppColors.logoNavy,
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 26),
                child: Center(child: SplyzoLogo(fontSize: 40)),
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: ResponsiveBody(
                maxWidth: 520,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const SizedBox(height: 28),
                      const Text(
                        'Welcome to Splyzo',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Apna mobile number daalo, hum OTP bhejenge.',
                        style:
                            TextStyle(color: AppColors.textGrey, fontSize: 15),
                      ),
                      const SizedBox(height: 32),
                      Form(
                        key: _formKey,
                        child: TextFormField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Mobile number',
                            hintText: '98765 43210',
                            prefixText: '+91 ',
                            prefixIcon: Icon(Icons.phone_android_outlined),
                            counterText: '',
                          ),
                          validator: (String? v) {
                            if (v == null || v.trim().length != 10) {
                              return 'Sahi 10-digit mobile number daalo';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: 'Send OTP',
                        loading: _loading,
                        onPressed: _googleLoading ? null : _sendOtp,
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        children: <Widget>[
                          Expanded(child: Divider(color: AppColors.border)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'ya',
                              style: TextStyle(
                                color: AppColors.textGrey,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: AppColors.border)),
                        ],
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton(
                        key: const ValueKey<String>('google-login-button'),
                        onPressed:
                            (_loading || _googleLoading) ? null : _googleLogin,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.textDark,
                          side: const BorderSide(color: Color(0xFFDADCE0)),
                          minimumSize: const Size.fromHeight(54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _googleLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  _GoogleGIcon(),
                                  SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      'Google se login karo',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: _googleLoading
                            ? null
                            : () {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        MainShell(state: widget.state),
                                  ),
                                  (Route<dynamic> r) => false,
                                );
                              },
                        child: const Text('Guest ke roop mein dekho'),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Demo mode: OTP 123456',
                        style:
                            TextStyle(color: AppColors.textGrey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  final AppState state;
  final String phone;
  const OtpScreen({super.key, required this.state, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _otpLength = 6;
  static const int _resendSeconds = 30;

  final List<TextEditingController> _controllers =
      List<TextEditingController>.generate(
          _otpLength, (_) => TextEditingController());
  late final List<FocusNode> _focusNodes;
  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _loading = false;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focusNodes = List<FocusNode>.generate(_otpLength, (int i) {
      return FocusNode(onKeyEvent: (FocusNode node, KeyEvent event) {
        // Khaali box par backspace: pichhle box par jao aur use saaf karo.
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.backspace &&
            _controllers[i].text.isEmpty &&
            i > 0) {
          _controllers[i - 1].clear();
          _focusBox(i - 1);
          if (_error != null) setState(() => _error = null);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      });
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final TextEditingController c in _controllers) {
      c.dispose();
    }
    for (final FocusNode n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String get _code =>
      _controllers.map((TextEditingController c) => c.text).join();

  void _focusBox(int i) {
    _focusNodes[i].requestFocus();
    final TextEditingController c = _controllers[i];
    c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
  }

  void _onChanged(int index, String value) {
    if (_error != null) setState(() => _error = null);
    final String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 1) {
      // Paste / SMS autofill: digits boxes mein baant do.
      int last = index;
      for (int i = 0; i < digits.length && index + i < _otpLength; i++) {
        _controllers[index + i].text = digits[i];
        last = index + i;
      }
      setState(() {});
      if (last + 1 < _otpLength) {
        _focusBox(last + 1);
      } else {
        _focusBox(last);
      }
    } else if (digits.length == 1) {
      if (_controllers[index].text != digits) {
        _controllers[index].text = digits;
      }
      setState(() {});
      if (index + 1 < _otpLength) _focusBox(index + 1);
    } else {
      setState(() {});
    }
    _maybeAutoVerify();
  }

  void _maybeAutoVerify() {
    if (!_loading && _code.length == _otpLength) {
      _verify();
    }
  }

  Future<void> _verify() async {
    if (_loading) return;
    final String code = _code;
    if (code.length != _otpLength) {
      setState(() => _error = '6-digit OTP daalo');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    OtpVerifyResult result =
        const OtpVerifyResult(OtpVerifyStatus.demoAccepted);
    try {
      result = await widget.state.api.verifyOtp(widget.phone, code);
    } catch (_) {
      // Demo fallback: backend band hai to 6-digit OTP accept hoga.
      // Backend ka reject result mein aata hai, exception mein nahi.
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (result.isSuccess) {
      widget.state.updateProfile(phoneNumber: widget.phone);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              SignupScreen(state: widget.state, phone: widget.phone),
        ),
      );
      return;
    }
    if (result.isInvalidOtp) {
      // Galat OTP: aage bilkul nahi, boxes saaf karke dobara mauka.
      for (final TextEditingController c in _controllers) {
        c.clear();
      }
      setState(() => _error = 'Galat OTP hai — sahi OTP daalo ya dobara bhejo');
      _focusBox(0);
    } else {
      setState(() => _error =
          result.message ?? 'OTP verify nahi ho paya — dobara try karo');
    }
  }

  Future<void> _resend() async {
    if (_secondsLeft > 0 || _resending) return;
    setState(() => _resending = true);
    OtpRequestResult result =
        const OtpRequestResult(OtpRequestStatus.demoFallback);
    try {
      result = await widget.state.api.requestOtp(widget.phone);
    } catch (_) {
      // Demo mode mein bhi resend timer phir se chalega.
    }
    if (!mounted) return;
    setState(() => _resending = false);
    if (!result.canContinue) {
      setState(() => _error =
          result.message ?? 'OTP dobara nahi bheja ja saka — phir try karo');
      return;
    }
    setState(() => _error = null);
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('OTP dobara bhej diya gaya')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OTP Verify')),
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 24),
                Text(
                  '+91 ${widget.phone} par bheja gaya OTP daalo',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < _otpLength; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          key: ValueKey<String>('otp-box-$i'),
                          controller: _controllers[i],
                          focusNode: _focusNodes[i],
                          autofocus: i == 0,
                          enabled: !_loading,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            counterText: '',
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: _error != null
                                    ? Colors.red
                                    : AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: _error != null
                                    ? Colors.red
                                    : AppColors.orange,
                                width: 1.6,
                              ),
                            ),
                          ),
                          onChanged: (String v) => _onChanged(i, v),
                        ),
                      ),
                    ],
                  ],
                ),
                if (_error != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    key: const ValueKey<String>('otp-error'),
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Verify OTP',
                  loading: _loading,
                  onPressed: _verify,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    key: const ValueKey<String>('otp-resend-button'),
                    onPressed: (_secondsLeft > 0 || _resending || _loading)
                        ? null
                        : _resend,
                    child: Text(
                      _secondsLeft > 0
                          ? 'OTP dobara bhejo (${_secondsLeft}s)'
                          : 'OTP dobara bhejo',
                    ),
                  ),
                ),
                const Text(
                  'Demo mode: OTP 123456',
                  style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SignupScreen extends StatefulWidget {
  final AppState state;
  final String phone;
  const SignupScreen({super.key, required this.state, required this.phone});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _site = TextEditingController(text: 'Lal Bazar');
  final TextEditingController _address = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _site.dispose();
    _address.dispose();
    super.dispose();
  }

  void _finish() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.state.updateProfile(
      name: _name.text,
      siteName: _site.text,
      phoneNumber: widget.phone,
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => MainShell(state: widget.state),
      ),
      (Route<dynamic> r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Setup')),
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 520,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: 16),
                  const Text(
                    'Apni details bharo',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Delivery site ki location sahi rakhne se Splyzo jaldi delivery karega.',
                    style: TextStyle(color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Poora naam *',
                      hintText: 'Example: Mohd',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (String? v) => (v == null || v.trim().isEmpty)
                        ? 'Naam zaroori hai'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _site,
                    decoration: const InputDecoration(
                      labelText: 'Delivery site / area *',
                      hintText: 'Lal Bazar',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (String? v) => (v == null || v.trim().isEmpty)
                        ? 'Delivery site zaroori hai'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _address,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Site ka poora address',
                      hintText: 'Plot / gali / landmark',
                      prefixIcon: Icon(Icons.home_work_outlined),
                    ),
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(label: 'Start Shopping', onPressed: _finish),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(
                            builder: (_) => MainShell(state: widget.state),
                          ),
                          (Route<dynamic> r) => false,
                        );
                      },
                      child: const Text('Baad mein bharunga'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

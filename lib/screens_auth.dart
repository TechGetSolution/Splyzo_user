import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

class LoginScreen extends StatefulWidget {
  final AppState state;
  const LoginScreen({super.key, required this.state});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phone = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final String phone = _phone.text.trim();
    try {
      await widget.state.api.requestOtp(phone);
    } catch (_) {
      // Demo mode: backend band hai to bhi OTP screen khulegi.
    }
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OtpScreen(state: widget.state, phone: phone),
      ),
    );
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
                        onPressed: _sendOtp,
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute<void>(
                              builder: (_) => MainShell(state: widget.state),
                            ),
                            (Route<dynamic> r) => false,
                          );
                        },
                        child: const Text('Guest ke roop mein dekho'),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Demo mode: OTP screen par koi bhi 6-digit OTP chalega (example 123456).',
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _otp = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      await widget.state.api.verifyOtp(widget.phone, _otp.text.trim());
    } catch (_) {
      // Demo fallback: 6-digit OTP accept ho jayega.
    }
    if (!mounted) return;
    setState(() => _loading = false);
    widget.state.updateProfile(phoneNumber: widget.phone);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SignupScreen(state: widget.state, phone: widget.phone),
      ),
    );
  }

  Future<void> _resend() async {
    try {
      await widget.state.api.requestOtp(widget.phone);
    } catch (_) {}
    if (!mounted) return;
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
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _otp,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 8,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      hintText: '------',
                      counterText: '',
                    ),
                    validator: (String? v) {
                      if (v == null || v.trim().length != 6) {
                        return '6-digit OTP daalo';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Verify OTP',
                  loading: _loading,
                  onPressed: _verify,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _resend,
                    child: const Text('OTP dobara bhejo'),
                  ),
                ),
                const Text(
                  'Demo OTP: 123456 (koi bhi 6 digit chalega)',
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

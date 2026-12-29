import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:app_settings/app_settings.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:shared_preferences/shared_preferences.dart';

const green = Color(0xFF24D995);
const darkGreen = Color(0xFF003E2F);
final ValueNotifier<String?> profileImagePath = ValueNotifier<String?>(null);

enum EmoveThemeVariant { light, dark, deepGreen }

final ValueNotifier<EmoveThemeVariant> emoveThemeVariant = ValueNotifier(
  EmoveThemeVariant.light,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(() {
    debugPaintBaselinesEnabled = false;
    debugPaintSizeEnabled = false;
    debugPaintPointersEnabled = false;
    return true;
  }());
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final prefs = await SharedPreferences.getInstance();
  final savedTheme = prefs.getString('emove_theme');
  if (savedTheme != null) {
    emoveThemeVariant.value = EmoveThemeVariant.values.firstWhere(
      (value) => value.name == savedTheme,
      orElse: () => EmoveThemeVariant.light,
    );
  }
  profileImagePath.value = prefs.getString('profile_image_path');
  runApp(const EmoveApp());
}

class EmoveApp extends StatelessWidget {
  const EmoveApp({super.key});
  @override
  Widget build(
    BuildContext context,
  ) => ValueListenableBuilder<EmoveThemeVariant>(
    valueListenable: emoveThemeVariant,
    builder: (context, variant, _) {
      final dark = variant != EmoveThemeVariant.light;
      final seed = variant == EmoveThemeVariant.deepGreen ? darkGreen : green;
      final theme = ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor: dark ? const Color(0xFF0B1512) : Colors.white,
        canvasColor: dark ? const Color(0xFF0B1512) : Colors.white,
        cardColor: dark ? const Color(0xFF14251F) : Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: dark ? const Color(0xFF0B1512) : Colors.white,
          foregroundColor: dark ? Colors.white : darkGreen,
          elevation: 0,
          centerTitle: false,
          toolbarHeight: 64,
          titleTextStyle: TextStyle(
            color: dark ? Colors.white : darkGreen,
            fontFamily: 'Roboto',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(
            color: dark ? Colors.white : darkGreen,
            size: 24,
          ),
        ),
        dividerColor: dark ? Colors.white24 : Colors.black12,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: dark ? const Color(0xFF14251F) : const Color(0xFFF1F3F2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: green, width: 1.4),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        useMaterial3: true,
      );
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'eMove',
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.noScaling),
          child: child!,
        ),
        theme: theme,
        home: const SplashScreen(),
      );
    },
  );
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoPosition;
  late final Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoPosition = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _logoScale = Tween<double>(begin: 1.35, end: 1).animate(_logoPosition);
    Future.delayed(const Duration(milliseconds: 500), () async {
      if (!mounted) return;
      await _controller.forward();
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, animation, __) => const CityWelcomeScreen(),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: _logoPosition,
          builder: (context, child) {
            const logoWidth = 212.0;
            const logoHeight = 58.0;
            final centeredTop = (constraints.maxHeight - logoHeight) / 2;
            final top = centeredTop + (18 - centeredTop) * _logoPosition.value;
            return Stack(
              children: [
                Positioned(
                  top: top,
                  left: (constraints.maxWidth - logoWidth) / 2,
                  width: logoWidth,
                  height: logoHeight,
                  child: Transform.scale(scale: _logoScale.value, child: child),
                ),
              ],
            );
          },
          child: const EmoveLogo(width: 212, height: 58),
        ),
      ),
    ),
  );
}

class CityWelcomeScreen extends StatelessWidget {
  const CityWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: darkGreen,
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/welcome_city_photo_4k.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, .42, .74, 1],
                  colors: [
                    darkGreen.withValues(alpha: .90),
                    darkGreen.withValues(alpha: .25),
                    darkGreen.withValues(alpha: .72),
                    darkGreen.withValues(alpha: .95),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 160,
                    height: 44,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: 2.4,
                            sigmaY: 2.4,
                          ),
                          child: ColorFiltered(
                            colorFilter: const ColorFilter.mode(
                              darkGreen,
                              BlendMode.srcIn,
                            ),
                            child: Image.asset(
                              'assets/logo_header_white_transparent.png',
                              width: 160,
                              height: 44,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        Image.asset(
                          'assets/logo_header_white_transparent.png',
                          width: 160,
                          height: 44,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => Align(
                      alignment: Alignment.bottomLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomLeft,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: BackdropFilter(
                                  filter: ui.ImageFilter.blur(
                                    sigmaX: 8,
                                    sigmaY: 8,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: .12,
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: .25,
                                        ),
                                      ),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 6,
                                          height: 6,
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: green,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'MOBILIDADE URBANA',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.7,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Tangará da Serra\nem movimento.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  height: 1.06,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -.3,
                                  shadows: [
                                    Shadow(
                                      color: darkGreen,
                                      blurRadius: 2.4,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Mobilidade inteligente na nossa cidade.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14.5,
                                  height: 1.45,
                                  shadows: [
                                    Shadow(
                                      color: darkGreen,
                                      blurRadius: 2,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 26),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RegistrationScreenBase44(),
                                    ),
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: green,
                                    foregroundColor: darkGreen,
                                    minimumSize: const Size.fromHeight(50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  child: const Text(
                                    'Criar conta',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: BackdropFilter(
                                  filter: ui.ImageFilter.blur(
                                    sigmaX: 8,
                                    sigmaY: 8,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const LoginScreen(),
                                        ),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: .12),
                                        minimumSize: const Size.fromHeight(50),
                                        side: BorderSide(
                                          color: Colors.white.withValues(
                                            alpha: .72,
                                          ),
                                          width: 1.1,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'Entrar',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Center(
                                child: GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const PassengerTerms(),
                                    ),
                                  ),
                                  child: const Text(
                                    'Termos de uso e privacidade',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white24,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _WelcomeHitTarget extends StatelessWidget {
  const _WelcomeHitTarget({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(40)),
        splashColor: green.withValues(alpha: .18),
        highlightColor: green.withValues(alpha: .08),
      ),
    ),
  );
}

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});
  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final route = Curves.easeOut.transform(
            Interval(.02, .28).transform(controller.value),
          );
          final person = Curves.easeOutCubic.transform(
            Interval(.24, .52).transform(controller.value),
          );
          final car = Curves.easeOutCubic.transform(
            Interval(.42, .72).transform(controller.value),
          );
          final actions = Curves.easeOutCubic.transform(
            Interval(.70, 1).transform(controller.value),
          );
          return Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    const SizedBox(height: 14),
                    const EmoveLogo(width: 240, height: 58),
                    const SizedBox(height: 6),
                    const Text(
                      'Mobilidade inteligente\npara o seu dia a dia',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: darkGreen,
                      ),
                    ),
                    Expanded(child: const SizedBox.shrink()),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: 112,
                bottom: 174,
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(28)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(
                        opacity: route,
                        child: Image.asset(
                          'assets/onboarding_route_4k.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        right: -72 + (car * 72),
                        bottom: 12,
                        width: 300,
                        height: 190,
                        child: Opacity(
                          opacity: car,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()..scale(-1.0, 1.0),
                            child: Image.asset(
                              'assets/onboarding_car.png',
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomRight,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: -54 + (person * 70),
                        bottom: -2,
                        width: 178,
                        height: 300,
                        child: Opacity(
                          opacity: person,
                          child: Image.asset(
                            'assets/onboarding_person_presenter.png',
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomLeft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 40,
                child: Opacity(
                  opacity: actions,
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegistrationScreenBase44(),
                            ),
                          ),
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('Criar sua conta'),
                          style: FilledButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(52),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(28),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.login, color: darkGreen),
                          label: const Text(
                            'Entrar na sua conta',
                            style: TextStyle(color: darkGreen),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            side: const BorderSide(color: darkGreen, width: 2),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(28),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class RegistrationScreenBase44 extends StatefulWidget {
  const RegistrationScreenBase44({super.key});

  @override
  State<RegistrationScreenBase44> createState() =>
      _RegistrationScreenBase44State();
}

class _RegistrationScreenBase44State extends State<RegistrationScreenBase44> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool attempted = false;
  bool obscurePassword = true;
  bool obscureConfirm = true;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  void submit() {
    setState(() => attempted = true);
    final valid =
        name.text.trim().isNotEmpty &&
        phone.text.trim().isNotEmpty &&
        RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text.trim()) &&
        password.text.length >= 6 &&
        confirm.text == password.text;
    if (valid || kDebugMode) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PhoneVerificationScreen(phone: phone.text.trim()),
        ),
      );
    }
  }

  void openHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const PassengerShell()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF3F7F5),
    appBar: AppBar(
      backgroundColor: const Color(0xFFF4F7F5),
      foregroundColor: darkGreen,
      elevation: 0,
      titleSpacing: 0,
      title: const Text(
        'Criar sua conta',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Menos espera para sair. Leva menos de um minuto.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            _RegistrationField(
              label: 'Nome completo',
              controller: name,
              hintText: 'Como no seu documento',
              errorText: attempted && name.text.trim().isEmpty
                  ? 'Campo obrigatório'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            _RegistrationField(
              label: 'Telefone',
              controller: phone,
              hintText: '(65) 99999-0000',
              keyboardType: TextInputType.phone,
              errorText: attempted && phone.text.trim().isEmpty
                  ? 'Campo obrigatório'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            _RegistrationField(
              label: 'E-mail',
              controller: email,
              hintText: 'voce@email.com',
              keyboardType: TextInputType.emailAddress,
              errorText:
                  attempted &&
                      email.text.trim().isNotEmpty &&
                      !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text.trim())
                  ? 'Informe um e-mail válido'
                  : attempted && email.text.trim().isEmpty
                  ? 'Campo obrigatório'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            _RegistrationField(
              label: 'Senha',
              controller: password,
              hintText: 'Mínimo de 6 caracteres',
              obscureText: obscurePassword,
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => obscurePassword = !obscurePassword),
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              errorText: attempted && password.text.length < 6
                  ? password.text.isEmpty
                        ? 'Campo obrigatório'
                        : 'Mínimo de 6 caracteres'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            _RegistrationField(
              label: 'Confirmação de senha',
              controller: confirm,
              hintText: 'Repita a senha',
              obscureText: obscureConfirm,
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => obscureConfirm = !obscureConfirm),
                icon: Icon(
                  obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              errorText: attempted && confirm.text != password.text
                  ? confirm.text.isEmpty
                        ? 'Campo obrigatório'
                        : 'As senhas não coincidem'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: submit,
                style: FilledButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: darkGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Continuar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: openHome,
                icon: const Text(
                  'G',
                  style: TextStyle(
                    color: Color(0xFF4285F4),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                label: const Text(
                  'Continuar com Google',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFDDE8E2)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text.rich(
                TextSpan(
                  text: 'Ao continuar você concorda com os ',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                    height: 1.35,
                  ),
                  children: [
                    TextSpan(
                      text: 'Termos de uso',
                      style: const TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: green,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PassengerTerms(),
                          ),
                        ),
                    ),
                    const TextSpan(text: ' e a '),
                    TextSpan(
                      text: 'Política de privacidade',
                      style: const TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: green,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PassengerPrivacyPolicy(),
                          ),
                        ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RegistrationField extends StatelessWidget {
  const _RegistrationField({
    required this.label,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? errorText;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: darkGreen,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hintText,
            errorText: errorText,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDDE8E2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDDE8E2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: green, width: 1.4),
            ),
          ),
        ),
      ],
    ),
  );
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  bool obscure = true, accepted = false, attempted = false;
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    final incomplete =
        name.text.trim().isEmpty ||
        phone.text.replaceAll(RegExp(r'\D'), '').length < 10 ||
        email.text.trim().isEmpty ||
        password.text.length < 6;
    setState(() => attempted = true);
    if (incomplete) {
      if (kDebugMode) {
        continueToVerification();
      }
      return;
    }
    if (!accepted) {
      setState(() => attempted = true);
      if (kDebugMode) {
        continueToVerification();
      }
      return;
    }
    continueToVerification();
  }

  void continueToVerification() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => PhoneVerificationScreen(phone: phone.text.trim()),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: darkGreen),
                  ),
                  const Spacer(),
                ],
              ),
              const Center(child: EmoveLogo(width: 190, height: 42)),
              const SizedBox(height: 4),
              const Text(
                'Criar sua conta',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Preencha seus dados para começar',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Text(
                  'G',
                  style: TextStyle(fontSize: 22, color: Color(0xFF4285F4)),
                ),
                label: const Text('Continuar com Google'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                ),
              ),
              const SizedBox(height: 6),
              const OrDivider(),
              const SizedBox(height: 8),
              TextField(
                controller: name,
                decoration: InputDecoration(
                  labelText: 'Nome completo',
                  errorText: attempted && name.text.trim().isEmpty
                      ? 'Nome completo é obrigatório'
                      : null,
                  prefixIcon: Icon(Icons.person_outline),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 12,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Telefone',
                  errorText:
                      attempted &&
                          phone.text.replaceAll(RegExp(r'\D'), '').length < 10
                      ? 'Telefone é obrigatório'
                      : null,
                  prefixIcon: Icon(Icons.phone_outlined),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 12,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'E-mail',
                  errorText: attempted && email.text.trim().isEmpty
                      ? 'E-mail é obrigatório'
                      : null,
                  prefixIcon: Icon(Icons.mail_outline),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 12,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: password,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  errorText: attempted && password.text.length < 6
                      ? 'Senha é obrigatória'
                      : null,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 12,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: accepted,
                onChanged: (value) => setState(() => accepted = value ?? false),
                title: Text.rich(
                  TextSpan(
                    text: 'Li e aceito os ',
                    children: [
                      TextSpan(
                        text: 'Termos de uso',
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                          color: darkGreen,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PassengerTerms(),
                            ),
                          ),
                      ),
                      const TextSpan(text: ' e a '),
                      TextSpan(
                        text: 'Política de privacidade',
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                          color: darkGreen,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PassengerPrivacyPolicy(),
                            ),
                          ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
              const SizedBox(height: 4),
              FilledButton(
                onPressed: submit,
                style: FilledButton.styleFrom(
                  backgroundColor: green,
                  minimumSize: const Size.fromHeight(44),
                ),
                child: const Text('Criar conta'),
              ),
              if (kDebugMode && attempted)
                TextButton(
                  onPressed: continueToVerification,
                  child: const Text('Continuar no protótipo'),
                ),
              const SizedBox(height: 8),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text(
                    'Já possui uma conta? Acesse sua conta',
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool obscure = true;
  final _scrollController = ScrollController();
  final _emailKey = GlobalKey();
  final _passwordKey = GlobalKey();

  void _reveal(GlobalKey key) {
    void animateToField() {
      final target = key.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.22,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => animateToField());
    Future.delayed(const Duration(milliseconds: 300), animateToField);
    Future.delayed(const Duration(milliseconds: 650), animateToField);
  }

  void _revealEmail() => _reveal(_emailKey);
  void _revealPassword() => _reveal(_passwordKey);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          controller: _scrollController,
          physics: MediaQuery.of(context).viewInsets.bottom > 0
              ? const ClampingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
                maxWidth: 390,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  const Center(child: EmoveLogo()),
                  const SizedBox(height: 14),
                  const Text(
                    'Acesse sua conta',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Entre para continuar',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Text(
                      'G',
                      style: TextStyle(
                        fontSize: 24,
                        color: Color(0xFF4285F4),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    label: const Text('Continuar com o Google'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black54, width: 1.2),
                      minimumSize: const Size.fromHeight(42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(36),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const OrDivider(),
                  const SizedBox(height: 12),
                  const FieldLabel('E-mail'),
                  const SizedBox(height: 6),
                  InputField(
                    key: _emailKey,
                    hint: 'seu@email.com',
                    icon: Icons.mail_outline,
                    onTap: _revealEmail,
                  ),
                  const SizedBox(height: 12),
                  const FieldLabel('Senha'),
                  const SizedBox(height: 6),
                  InputField(
                    key: _passwordKey,
                    hint: '••••••••',
                    icon: Icons.lock_outline,
                    obscureText: obscure,
                    onTap: _revealPassword,
                    suffix: IconButton(
                      onPressed: () => setState(() => obscure = !obscure),
                      icon: Icon(
                        obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 29,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        overlayColor: Colors.transparent,
                      ),
                      child: const Text(
                        'Esqueci minha senha',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 15,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PhoneVerificationScreen(),
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(36),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Entrar'),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Ainda não tem uma conta? ',
                          style: TextStyle(color: Colors.black54, fontSize: 15),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RegistrationScreenBase44(),
                            ),
                          ),
                          child: const Text(
                            'Criar conta',
                            style: TextStyle(
                              color: darkGreen,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class PhoneVerificationScreen extends StatefulWidget {
  final String phone;
  const PhoneVerificationScreen({super.key, this.phone = ''});
  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  int step = 0;
  final code = TextEditingController();
  final codeDigits = List.generate(6, (_) => TextEditingController());
  @override
  void dispose() {
    code.dispose();
    for (final controller in codeDigits) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (step == 0) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.phone_android_outlined,
                    color: green,
                    size: 54,
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Confirme seu telefone',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Para proteger sua conta, enviaremos um código para o número cadastrado.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    widget.phone.isEmpty ? '(**) *****-1234' : widget.phone,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: () => setState(() => step = 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Enviar código'),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 28,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    const Icon(Icons.verified_outlined, color: green, size: 52),
                    const SizedBox(height: 18),
                    const Text(
                      'Digite o código recebido',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Digite o código de 6 dígitos enviado para seu telefone.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < 6; i++) ...[
                            SizedBox(
                              width: 42,
                              child: TextField(
                                controller: codeDigits[i],
                                keyboardType: TextInputType.number,
                                maxLength: 1,
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  counterText: '',
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onChanged: (value) {
                                  code.text = codeDigits
                                      .map((item) => item.text)
                                      .join();
                                  if (value.isNotEmpty && i < 5) {
                                    FocusScope.of(context).nextFocus();
                                  }
                                },
                              ),
                            ),
                            if (i == 2)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  '-',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: darkGreen,
                                  ),
                                ),
                              ),
                            if (i != 2 && i != 5) const SizedBox(width: 5),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: () {
                        if (code.text.length == 6) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const PassengerShell(),
                            ),
                            (_) => false,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Digite os 6 dígitos.'),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      child: const Text('Confirmar número'),
                    ),
                    TextButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Novo código enviado na simulação.',
                              ),
                            ),
                          ),
                      child: const Text(
                        'Reenviar código',
                        style: TextStyle(color: green),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileNavIcon extends StatelessWidget {
  final String? path;
  final bool selected;
  const _ProfileNavIcon({this.path, this.selected = false});
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: const Color(0xFFD9F5E3),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 1),
      image: path == null
          ? null
          : DecorationImage(image: FileImage(File(path!)), fit: BoxFit.cover),
    ),
    child: path == null
        ? Icon(
            selected ? Icons.person : Icons.person_outline,
            size: 22,
            color: darkGreen,
          )
        : null,
  );
}

class PassengerShell extends StatefulWidget {
  final int initialIndex;
  const PassengerShell({super.key, this.initialIndex = 0});
  @override
  State<PassengerShell> createState() => _PassengerShellState();
}

class _PassengerShellState extends State<PassengerShell> {
  late int index = widget.initialIndex;

  static const pages = [
    PassengerHome(),
    PassengerTripsBase44(),
    PassengerWalletBase44(),
    PassengerInbox(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPermissionIntro());
  }

  Future<void> _showPermissionIntro() async {
    if (!mounted) return;
    final continueSetup = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Permissões do eMove'),
        content: const Text(
          'Para encontrar corridas próximas, avisar sobre suas viagens e proteger sua conta, o eMove precisa de algumas permissões do aparelho.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: darkGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (continueSetup != true || !mounted) return;
    await Permission.location.request();
    await Permission.camera.request();
    await Permission.notification.request();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: index, children: pages),
    bottomNavigationBar: _PassengerBottomNav(
      selectedIndex: index,
      onSelected: (value) => setState(() => index = value),
    ),
  );
}

class _PassengerBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  const _PassengerBottomNav({
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE3EAE6))),
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      child: Row(
        children: [
          _item(0, 'Início', Icons.home_outlined, Icons.home),
          _item(
            1,
            'Viagens',
            Icons.directions_car_outlined,
            Icons.directions_car,
          ),
          _item(
            2,
            'Carteira',
            Icons.account_balance_wallet_outlined,
            Icons.account_balance_wallet,
          ),
          _item(
            3,
            'Notificações',
            Icons.notifications_none,
            Icons.notifications,
            unread: true,
          ),
        ],
      ),
    ),
  );

  Widget _item(
    int index,
    String label,
    IconData icon,
    IconData selectedIcon, {
    bool unread = false,
  }) {
    final active = selectedIndex == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => onSelected(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? const Color(0xFFE7F8EC) : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    active ? selectedIcon : icon,
                    size: 19,
                    color: active ? darkGreen : Colors.black54,
                  ),
                  if (unread)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                height: 1,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? darkGreen : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PassengerHome extends StatefulWidget {
  const PassengerHome({super.key});
  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  bool _savedSheetExpanded = false;
  double _headerPointerStartY = 0;
  bool _headerPointerMoved = false;

  Widget _sheetHandle() => Center(
    child: Container(
      width: 42,
      height: 5,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white54,
        borderRadius: BorderRadius.circular(5),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const PassengerHeader(),
      Expanded(
        child: Stack(
          children: [
            Container(
              color: const Color(0xFFE2E5E4),
              child: const Center(
                child: Text(
                  'Mapa',
                  style: TextStyle(color: Colors.black38, fontSize: 18),
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 76,
              right: 18,
              child: _SlantedSearchBar(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PassengerDestinationSearchScreen(),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 18,
              left: 18,
              child: ValueListenableBuilder<String?>(
                valueListenable: profileImagePath,
                builder: (context, path, _) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: Colors.transparent,
                      elevation: 0,
                      shape: const CircleBorder(),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 44,
                          height: 44,
                        ),
                        onPressed: () => _openProfilePanel(context),
                        icon: _ProfileNavIcon(path: path, selected: true),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const _SavedLocationsPanel(),
            if (false)
              DraggableScrollableSheet(
                initialChildSize: .16,
                minChildSize: .16,
                maxChildSize: .94,
                snap: true,
                snapSizes: const [.16, .94],
                builder: (context, controller) => Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, -3),
                      ),
                    ],
                  ),
                  child: NotificationListener<DraggableScrollableNotification>(
                    onNotification: (notification) {
                      final expanded = notification.extent > .22;
                      if (expanded != _savedSheetExpanded) {
                        setState(() => _savedSheetExpanded = expanded);
                      }
                      return false;
                    },
                    child: Column(
                      children: [
                        Listener(
                          onPointerDown: (event) {
                            _headerPointerStartY = event.position.dy;
                            _headerPointerMoved = false;
                          },
                          onPointerMove: (event) {
                            if (!_sheetController.isAttached) return;
                            if ((event.position.dy - _headerPointerStartY)
                                    .abs() >
                                6) {
                              _headerPointerMoved = true;
                            }
                            final height = MediaQuery.sizeOf(context).height;
                            final next =
                                (_sheetController.size -
                                        event.delta.dy / height)
                                    .clamp(.16, .94);
                            _sheetController.jumpTo(next);
                          },
                          onPointerUp: (_) {
                            if (!_sheetController.isAttached) return;
                            if (!_headerPointerMoved) {
                              final target = _sheetController.size < .55
                                  ? .94
                                  : .16;
                              _sheetController.animateTo(
                                target,
                                duration: const Duration(milliseconds: 480),
                                curve: Curves.easeInOutCubic,
                              );
                              return;
                            }
                            final target = _sheetController.size > .55
                                ? .94
                                : .16;
                            _sheetController.animateTo(
                              target,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                            );
                          },
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onVerticalDragUpdate: (details) {
                              if (!_sheetController.isAttached) return;
                              final height = MediaQuery.sizeOf(context).height;
                              final next =
                                  (_sheetController.size -
                                          (details.primaryDelta ?? 0) / height)
                                      .clamp(.16, .94);
                              _sheetController.jumpTo(next);
                            },
                            onVerticalDragEnd: (_) {
                              if (!_sheetController.isAttached) return;
                              final target = _sheetController.size > .55
                                  ? .94
                                  : .16;
                              _sheetController.animateTo(
                                target,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                              );
                            },
                            child: Container(
                              height: 78,
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                              decoration: const BoxDecoration(
                                color: darkGreen,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(18),
                                ),
                              ),
                              child: Column(
                                children: [
                                  _sheetHandle(),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const EmoveLogo(
                                          width: 72,
                                          height: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Expanded(
                                        child: Text(
                                          'Locais salvos',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          setState(
                                            () => _savedSheetExpanded = true,
                                          );
                                          _sheetController.animateTo(
                                            .94,
                                            duration: const Duration(
                                              milliseconds: 480,
                                            ),
                                            curve: Curves.easeInOutCubic,
                                          );
                                        },
                                        icon: const Icon(Icons.add),
                                        color: darkGreen,
                                        style: IconButton.styleFrom(
                                          backgroundColor: green,
                                          shape: const CircleBorder(),
                                          minimumSize: const Size(38, 38),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            controller: controller,
                            physics: const ClampingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
                            children: [
                              ...[
                                const PassengerListTile(
                                  icon: Icons.home_outlined,
                                  title: 'Casa',
                                  subtitle: 'Rua das Flores, 123',
                                  bordered: false,
                                ),
                                const PassengerListTile(
                                  icon: Icons.work_outline,
                                  title: 'Trabalho',
                                  subtitle: 'Av. Paulista, 1000',
                                  bordered: false,
                                ),
                                const PassengerListTile(
                                  icon: Icons.family_restroom_outlined,
                                  title: 'Casa da família',
                                  subtitle: 'Rua das Palmeiras, 45',
                                  bordered: false,
                                ),
                                const PassengerListTile(
                                  icon: Icons.school_outlined,
                                  title: 'Faculdade',
                                  subtitle: 'Av. Universitária, 800',
                                  bordered: false,
                                ),
                                const PassengerListTile(
                                  icon: Icons.local_grocery_store_outlined,
                                  title: 'Supermercado',
                                  subtitle: 'Rua do Comércio, 210',
                                  bordered: false,
                                ),
                                const PassengerListTile(
                                  icon: Icons.fitness_center_outlined,
                                  title: 'Academia',
                                  subtitle: 'Av. Central, 1500',
                                  bordered: false,
                                ),
                                PassengerListTile(
                                  icon: Icons.add_circle_outline,
                                  title: 'Adicionar local',
                                  subtitle: 'Salve um novo destino favorito',
                                  iconColor: darkGreen,
                                  bordered: false,
                                  onTap: () => showDialog<void>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Adicionar local'),
                                      content: const Text(
                                        'A busca e o salvamento de novos locais serão conectados ao mapa na próxima etapa.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Fechar'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  void _openProfilePanel(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierLabel: 'Perfil',
      barrierDismissible: true,
      barrierColor: Colors.black38,
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => const _ProfilePanel(),
      transitionBuilder: (_, animation, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero)
            .animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
        child: child,
      ),
    );
  }
}

class _SlantedSearchBar extends StatelessWidget {
  final VoidCallback onTap;

  const _SlantedSearchBar({required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE1E9E5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: darkGreen, size: 24),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Para onde vamos?',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: darkGreen, size: 20),
          ],
        ),
      ),
    ),
  );
}

class _ElectricVehicleToggle extends StatelessWidget {
  const _ElectricVehicleToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 2,
    shadowColor: Colors.black12,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      height: 56,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E9E5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.electric_car_outlined, color: darkGreen, size: 28),
          const SizedBox(width: 12),
          Container(width: 1, height: 28, color: const Color(0xFFD8E2DD)),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Carro elétrico',
              style: TextStyle(
                color: darkGreen,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: green,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFB9C8C2),
          ),
        ],
      ),
    ),
  );
}

class _SavedLocationsPanel extends StatefulWidget {
  const _SavedLocationsPanel();

  @override
  State<_SavedLocationsPanel> createState() => _SavedLocationsPanelState();
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: .86,
      child: Material(
        color: Colors.white,
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: true,
          bottom: true,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                color: darkGreen,
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 20),
                child: ValueListenableBuilder<String?>(
                  valueListenable: profileImagePath,
                  builder: (context, path, _) => Row(
                    children: [
                      _ProfileNavIcon(path: path, selected: true),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rafael',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'rafael@email.com',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              '(65) 99999-0000',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fechar menu',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  children: [
                    _menuItem(
                      context,
                      Icons.directions_car_outlined,
                      'Minhas viagens',
                      const PassengerTripsBase44(),
                    ),
                    _menuItem(
                      context,
                      Icons.person_outline,
                      'Dados pessoais',
                      const PassengerPersonalData(),
                    ),
                    _menuItem(
                      context,
                      Icons.verified_user_outlined,
                      'Segurança',
                      const PassengerSecurity(),
                    ),
                    _menuItem(
                      context,
                      Icons.shield_outlined,
                      'Privacidade',
                      const PassengerPrivacy(),
                    ),
                    _menuItem(
                      context,
                      Icons.palette_outlined,
                      'Personalização da interface',
                      const PassengerAppPreferences(),
                    ),
                    _menuItem(
                      context,
                      Icons.help_outline,
                      'Ajuda',
                      const PassengerSupport(),
                    ),
                    _menuItem(
                      context,
                      Icons.info_outline,
                      'Sobre o eMove',
                      const PassengerAbout(),
                    ),
                    _menuItem(
                      context,
                      Icons.settings_outlined,
                      'Configurações',
                      const PassengerSettings(),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sessão encerrada.')),
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            Icon(
                              Icons.logout,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Sair',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 8, bottom: 16),
                      child: Text(
                        'eMove · versão 1.0.0 · Tangará da Serra — MT',
                        style: TextStyle(fontSize: 10.5, color: Colors.black45),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _menuItem(
    BuildContext context,
    IconData icon,
    String label,
    Widget page,
  ) => InkWell(
    onTap: () {
      Navigator.of(context).pop();
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3EAE6))),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: darkGreen,
              ),
            ),
          ),
          const Icon(Icons.chevron_right, size: 17, color: Colors.black38),
        ],
      ),
    ),
  );
}

class _SavedLocationsPanelState extends State<_SavedLocationsPanel> {
  double extent = .16;
  bool moved = false;
  double startY = 0;
  double totalDragDelta = 0;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      height: extent <= .16 ? 78 : MediaQuery.sizeOf(context).height * extent,
      child: Material(
        color: Colors.white,
        elevation: 12,
        clipBehavior: Clip.hardEdge,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        child: Column(
          children: [
            Listener(
              onPointerDown: (event) {
                startY = event.position.dy;
                totalDragDelta = 0;
                moved = false;
              },
              onPointerMove: (event) {
                final dy = event.position.dy - startY;
                totalDragDelta += dy;
                if (dy.abs() > 6) moved = true;
                setState(() {
                  extent = (extent - dy / MediaQuery.sizeOf(context).height)
                      .clamp(.16, .94);
                });
                startY = event.position.dy;
              },
              onPointerUp: (_) {
                if (!moved) {
                  setState(() => extent = extent < .55 ? .94 : .16);
                } else {
                  setState(() => extent = totalDragDelta < 0 ? .94 : .16);
                }
              },
              child: Container(
                height: 78,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                color: darkGreen,
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white54,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    Row(
                      children: [
                        Image.asset(
                          'assets/logo_header_white_transparent.png',
                          width: 94,
                          height: 30,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Locais salvos',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Material(
                          color: green,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            splashColor: darkGreen.withValues(alpha: .18),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SavedLocationAddScreen(),
                              ),
                            ),
                            child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(Icons.add, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is OverscrollNotification &&
                      notification.dragDetails != null &&
                      notification.overscroll < -12 &&
                      notification.metrics.pixels <=
                          notification.metrics.minScrollExtent &&
                      extent > .16) {
                    setState(() => extent = .16);
                  }
                  return false;
                },
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    const PassengerListTile(
                      icon: Icons.home_outlined,
                      title: 'Casa',
                      subtitle: 'Rua das Flores, 123',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.work_outline,
                      title: 'Trabalho',
                      subtitle: 'Av. Paulista, 1000',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.family_restroom_outlined,
                      title: 'Casa da família',
                      subtitle: 'Rua das Palmeiras, 45',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.school_outlined,
                      title: 'Faculdade',
                      subtitle: 'Av. Universitária, 800',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.local_grocery_store_outlined,
                      title: 'Supermercado',
                      subtitle: 'Rua do Comércio, 210',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.family_restroom_outlined,
                      title: 'Casa da mãe',
                      subtitle: 'Rua das Acácias, 80',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.park_outlined,
                      title: 'Parque central',
                      subtitle: 'Av. das Palmeiras, 500',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.flight_outlined,
                      title: 'Aeroporto',
                      subtitle: 'Rodovia de Acesso, km 12',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.restaurant_outlined,
                      title: 'Restaurante favorito',
                      subtitle: 'Rua dos Sabores, 42',
                      bordered: false,
                    ),
                    const PassengerListTile(
                      icon: Icons.local_hospital_outlined,
                      title: 'Hospital',
                      subtitle: 'Av. da Saúde, 900',
                      bordered: false,
                    ),
                    PassengerListTile(
                      icon: Icons.add_circle_outline,
                      title: 'Adicionar local',
                      subtitle: 'Salve um novo destino favorito',
                      iconColor: darkGreen,
                      bordered: false,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SavedLocationAddScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  Offset marker = const Offset(.5, .5);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      title: const Text('Escolher localização'),
    ),
    body: Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Arraste o marcador até o ponto correto no mapa.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              onPanUpdate: (details) => setState(() {
                marker = Offset(
                  ((marker.dx * constraints.maxWidth + details.delta.dx) /
                          constraints.maxWidth)
                      .clamp(.08, .92),
                  ((marker.dy * constraints.maxHeight + details.delta.dy) /
                          constraints.maxHeight)
                      .clamp(.08, .92),
                );
              }),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: const Color(0xFFE2E5E4),
                      child: CustomPaint(painter: _MapGridPainter()),
                    ),
                  ),
                  Align(
                    alignment: Alignment(marker.dx * 2 - 1, marker.dy * 2 - 1),
                    child: const Icon(
                      Icons.location_pin,
                      color: green,
                      size: 54,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.pop(context, 'Local marcado no mapa'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Usar este local'),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .55);
    for (var x = 0.0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SavedLocationAddScreen extends StatefulWidget {
  const SavedLocationAddScreen({super.key});

  @override
  State<SavedLocationAddScreen> createState() => _SavedLocationAddScreenState();
}

class _SavedLocationAddScreenState extends State<SavedLocationAddScreen> {
  final searchController = TextEditingController();
  String selectedAddress = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void selectAddress(String address, {bool fillSearch = true}) {
    setState(() => selectedAddress = address);
    if (fillSearch) searchController.text = address;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      title: const Text('Adicionar local favorito'),
      elevation: 0,
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Digite o endereço ou nome do local',
              prefixIcon: const Icon(Icons.search, color: darkGreen),
              filled: true,
              fillColor: const Color(0xFFF1F3F2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: green.withValues(alpha: .12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            leading: const Icon(Icons.my_location, color: darkGreen),
            title: const Text(
              'Usar localização atual',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.chevron_right, color: darkGreen),
            onTap: () async {
              final address = await Navigator.of(context).push<String>(
                MaterialPageRoute(builder: (_) => const LocationPickerScreen()),
              );
              if (address != null && mounted) selectAddress(address);
            },
          ),
          const SizedBox(height: 26),
          const Text(
            'Locais recentes',
            style: TextStyle(
              color: darkGreen,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _recentLocation(
            icon: Icons.home_outlined,
            title: 'Casa',
            address: 'Rua das Palmeiras, 210 – Jardim Europa',
          ),
          _recentLocation(
            icon: Icons.work_outline,
            title: 'Trabalho',
            address: 'Av. Paulista, 1000 – Bela Vista',
          ),
          _recentLocation(
            icon: Icons.fitness_center_outlined,
            title: 'Academia',
            address: 'Rua Augusta, 567 – Consolação',
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: selectedAddress.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFE0E6E2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: const Text(
                'Salvar local',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _recentLocation({
    required IconData icon,
    required String title,
    required String address,
  }) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      backgroundColor: green.withValues(alpha: .12),
      foregroundColor: darkGreen,
      child: Icon(icon),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(address),
    trailing: const Icon(Icons.chevron_right, color: darkGreen),
    onTap: () => selectAddress(address),
  );
}

class SavedLocationEditScreen extends StatelessWidget {
  final String title;
  final String address;
  const SavedLocationEditScreen({
    super.key,
    required this.title,
    required this.address,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      title: const Text('Editar local salvo'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: TextEditingController(text: title),
          decoration: const InputDecoration(labelText: 'Nome do local'),
        ),
        const SizedBox(height: 12),
        Container(
          height: 72,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F8F6),
            border: Border.all(color: const Color(0xFFDDE8E2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Espaço reservado para publicidade',
            style: TextStyle(color: Colors.black45, fontSize: 12),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: TextEditingController(text: address),
          decoration: const InputDecoration(labelText: 'Endereço'),
        ),
        const SizedBox(height: 20),
        SwitchListTile(
          value: false,
          onChanged: (_) {},
          title: const Text('Definir como local principal'),
          activeColor: green,
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Salvar alterações'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Excluir local salvo',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
}

class PassengerDestinationSearchScreen extends StatefulWidget {
  final bool selectOnly;
  final bool pickup;
  const PassengerDestinationSearchScreen({
    super.key,
    this.selectOnly = false,
    this.pickup = false,
  });

  @override
  State<PassengerDestinationSearchScreen> createState() =>
      _PassengerDestinationSearchScreenState();
}

class _PassengerDestinationSearchScreenState
    extends State<PassengerDestinationSearchScreen> {
  final controller = TextEditingController();
  String? selectedDestination;
  bool roundTrip = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      title: Text(widget.pickup ? 'Ponto de embarque' : 'Para onde você vai?'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: controller,
            autofocus: true,
            onChanged: (_) => setState(() => selectedDestination = null),
            decoration: InputDecoration(
              hintText: widget.pickup
                  ? 'Digite o local de partida'
                  : 'Digite o destino',
              prefixIcon: const Icon(Icons.search, color: darkGreen),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        controller.clear();
                        setState(() => selectedDestination = null);
                      },
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: const Color(0xFFF1F3F2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (widget.pickup)
            ListTile(
              leading: const Icon(Icons.my_location, color: darkGreen),
              title: const Text('Usar localização atual'),
              onTap: () => Navigator.pop(context, 'Sua localização atual'),
            ),
          if (controller.text.trim().isNotEmpty)
            ListTile(
              leading: const Icon(Icons.location_on_outlined, color: green),
              title: Text(controller.text.trim()),
              subtitle: const Text('Destino selecionado'),
              onTap: () {
                final location = controller.text.trim();
                if (widget.selectOnly) {
                  Navigator.pop(context, location);
                } else {
                  setState(() => selectedDestination = location);
                }
              },
            )
          else if (!widget.pickup)
            const Text(
              'Digite um destino para continuar.',
              style: TextStyle(color: Colors.black54),
            ),
          if (!widget.selectOnly && selectedDestination != null) ...[
            const SizedBox(height: 12),
            _RoundTripButton(
              active: roundTrip,
              onTap: () => setState(() => roundTrip = !roundTrip),
            ),
            const SizedBox(height: 8),
            const Text(
              'O retorno será calculado a partir do destino escolhido.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RideConfirmationScreen(
                      title: selectedDestination!,
                      address: 'Endereço do destino',
                      roundTrip: roundTrip,
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Continuar'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _RoundTripButton extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;

  const _RoundTripButton({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(32),
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: active
              ? const [green, darkGreen]
              : const [Color(0xFF24D995), Color(0xFF0D6B55)],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26003E2F),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.sync_alt_rounded, color: Colors.white, size: 24),
          const SizedBox(width: 14),
          Container(width: 1, height: 28, color: Colors.white54),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              active ? 'Bate Volta ativado' : 'Bate Volta',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          Icon(
            active ? Icons.check_circle : Icons.arrow_forward,
            size: 21,
            color: Colors.white,
          ),
        ],
      ),
    ),
  );
}

class RideConfirmationScreen extends StatefulWidget {
  final String title;
  final String address;
  final bool roundTrip;
  const RideConfirmationScreen({
    super.key,
    required this.title,
    required this.address,
    this.roundTrip = false,
  });

  @override
  State<RideConfirmationScreen> createState() => _RideConfirmationScreenState();
}

class _RideConfirmationScreenState extends State<RideConfirmationScreen> {
  String selectedPayment = 'Cartão de crédito';
  String pickupLocation = 'Sua localização atual';
  late String destination;
  late String destinationAddress;
  bool roundTrip = false;
  bool confirmingRide = false;
  bool electricVehicleOnly = false;

  Future<void> _confirmRide() async {
    if (confirmingRide) return;
    setState(() => confirmingRide = true);
    // No protótipo, esta pausa demonstra o estado de processamento.
    // A integração real substituirá esta etapa pela autorização do pagamento.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => confirmingRide = false);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WaitingDriverScreen(roundTrip: roundTrip),
      ),
    );
  }

  Future<void> _changePickupLocation() async {
    final selected = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const PassengerDestinationSearchScreen(
          selectOnly: true,
          pickup: true,
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => pickupLocation = selected);
    }
  }

  Future<void> _changeDestination() async {
    final selected = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) =>
            const PassengerDestinationSearchScreen(selectOnly: true),
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        destination = selected;
        destinationAddress = 'Endereço do destino';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    roundTrip = widget.roundTrip;
    destination = widget.title;
    destinationAddress = widget.address;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      title: const Text('Confirmar corrida'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ListTile(
          tileColor: green.withValues(alpha: .12),
          leading: const Icon(Icons.home_outlined, color: darkGreen),
          title: Text(
            destination,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(destinationAddress),
          trailing: TextButton(
            onPressed: _changeDestination,
            child: const Text('Alterar'),
          ),
        ),
        const SizedBox(height: 18),
        ListTile(
          leading: const Icon(Icons.my_location, color: darkGreen),
          title: const Text('Ponto de embarque'),
          subtitle: Text(pickupLocation),
          trailing: TextButton(
            onPressed: _changePickupLocation,
            child: const Text('Alterar'),
          ),
        ),
        const ListTile(
          leading: Icon(Icons.schedule, color: darkGreen),
          title: Text('Tempo estimado'),
          trailing: Text('12 min'),
        ),
        const Text(
          'Forma de pagamento',
          style: TextStyle(
            color: darkGreen,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in const [
              'Pix',
              'Cartão de débito',
              'Cartão de crédito',
              'Carteira eMove',
            ])
              ChoiceChip(
                label: Text(option),
                selected: selectedPayment == option,
                selectedColor: green,
                labelStyle: TextStyle(
                  color: selectedPayment == option ? Colors.white : darkGreen,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: confirmingRide
                    ? null
                    : (_) => setState(() => selectedPayment = option),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _ElectricVehicleToggle(
          value: electricVehicleOnly,
          onChanged: confirmingRide
              ? (_) {}
              : (value) => setState(() => electricVehicleOnly = value),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: confirmingRide ? null : _confirmRide,
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              disabledBackgroundColor: green,
              foregroundColor: Colors.white,
            ),
            child: confirmingRide
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    roundTrip ? 'Confirmar bate-volta' : 'Confirmar corrida',
                  ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}

class WaitingDriverScreen extends StatelessWidget {
  final bool roundTrip;
  const WaitingDriverScreen({super.key, this.roundTrip = false});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      elevation: 0,
      title: const Text('Aguardando motorista'),
    ),
    floatingActionButton: FloatingActionButton.small(
      backgroundColor: green,
      foregroundColor: Colors.white,
      tooltip: 'Ver motorista encontrado',
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const DriverFoundScreen())),
      child: const Icon(Icons.arrow_forward),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 96,
                      height: 96,
                      child: CircularProgressIndicator(
                        strokeWidth: 6,
                        valueColor: AlwaysStoppedAnimation<Color>(green),
                        backgroundColor: Color(0xFFD9F5E3),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: green,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Procurando um motorista',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                roundTrip
                    ? 'Aguarde, estamos procurando o melhor motorista para o seu bate-volta.'
                    : 'Aguarde, estamos procurando o melhor motorista para você.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE1E8E4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 8,
                            height: 8,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: darkGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          SizedBox(height: 7),
                          SizedBox(
                            width: 1,
                            height: 25,
                            child: ColoredBox(color: Color(0xFFDDE7E1)),
                          ),
                          SizedBox(height: 7),
                          SizedBox(
                            width: 8,
                            height: 8,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: green,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Origem',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color: Colors.black54,
                            ),
                          ),
                          const Text(
                            'Sua localização atual',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: darkGreen,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Destino',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color: Colors.black54,
                            ),
                          ),
                          const Text(
                            'Shopping Ibirapuera',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: darkGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F8EC),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Text(
                  'Selecionando o melhor motorista para você',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: darkGreen, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class DriverFoundTransitionScreen extends StatefulWidget {
  const DriverFoundTransitionScreen({super.key});

  @override
  State<DriverFoundTransitionScreen> createState() =>
      _DriverFoundTransitionScreenState();
}

class _DriverFoundTransitionScreenState
    extends State<DriverFoundTransitionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1100),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const DriverFoundScreen()),
              );
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
        elevation: 0,
        title: const Text('Aguardando motorista'),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final move = Curves.easeInOutCubic.transform(_controller.value);
            final check = Curves.easeOutBack
                .transform(_controller.value)
                .clamp(0.0, 1.0)
                .toDouble();
            return Align(
              alignment: Alignment(0, -0.82 * move),
              child: SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: 1 - check,
                      child: const SizedBox(
                        width: 96,
                        height: 96,
                        child: CircularProgressIndicator(
                          strokeWidth: 6,
                          valueColor: AlwaysStoppedAnimation<Color>(green),
                          backgroundColor: Color(0xFFD9F5E3),
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: 1 - check,
                      child: const Icon(Icons.directions_car, color: darkGreen),
                    ),
                    Transform.scale(
                      scale: check,
                      child: Opacity(
                        opacity: check,
                        child: Container(
                          width: 78,
                          height: 78,
                          decoration: const BoxDecoration(
                            color: green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class DriverFoundScreen extends StatefulWidget {
  const DriverFoundScreen({super.key});

  @override
  State<DriverFoundScreen> createState() => _DriverFoundScreenState();
}

class _DriverFoundScreenState extends State<DriverFoundScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DriverOnWayScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      elevation: 0,
      title: const SizedBox.shrink(),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Center(
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xFFD9F5E3),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF24D995), width: 3),
              ),
              child: const Center(
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: green,
                  child: Icon(Icons.check, color: Colors.white, size: 28),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Motorista encontrado!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkGreen,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFDDE8E2)),
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: green, width: 2),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/onboarding_person.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    const Positioned(
                      right: -2,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: green,
                        child: Icon(Icons.check, color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Container(width: 1, height: 82, color: const Color(0xFFDDE8E2)),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Carlos M.',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 7),
                      Row(
                        children: [
                          Text(
                            '★★★★',
                            style: TextStyle(
                              color: Color(0xFFFFC107),
                              fontSize: 17,
                            ),
                          ),
                          Text(
                            '★',
                            style: TextStyle(
                              color: Color(0xFFDDE2DF),
                              fontSize: 17,
                            ),
                          ),
                          SizedBox(width: 7),
                          Text(
                            '4,5',
                            style: TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        '1.245 corridas',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 28),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDDE8E2)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  height: 65,
                  child: Image.asset(
                    'assets/onboarding_car.png',
                    fit: BoxFit.contain,
                  ),
                ),
                Container(width: 1, height: 60, color: const Color(0xFFDDE8E2)),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fiat Argo',
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text('Branco', style: TextStyle(color: Colors.black54)),
                    SizedBox(height: 5),
                    Text(
                      'ABC1D23',
                      style: TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDDE8E2)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sua localização atual',
                        style: TextStyle(color: darkGreen, fontSize: 13),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Shopping Ibirapuera',
                        style: TextStyle(color: darkGreen, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'R\$ 18,90\nPix',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class DriverOnWayScreen extends StatelessWidget {
  const DriverOnWayScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      title: const Text('Motorista a caminho'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        children: [
          const Icon(Icons.directions_car_outlined, color: green, size: 52),
          const SizedBox(height: 12),
          const Text(
            'Carlos está indo até você',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkGreen,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chegada estimada em 4 min',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDDE8E2)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: const AssetImage(
                    'assets/onboarding_person.png',
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Carlos M.',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Fiat Argo branco  •  ABC1D23',
                        style: TextStyle(color: Colors.black54),
                      ),
                      SizedBox(height: 5),
                      Text('★ 4,5', style: TextStyle(color: darkGreen)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _driverAction(
                  Icons.chat_bubble_outline,
                  'Mensagem',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DriverChatScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _driverAction(
                  Icons.phone_outlined,
                  'Ligar',
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Ligação disponível após a integração de chamadas.',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const ListTile(
            leading: Icon(Icons.my_location, color: green),
            title: Text('Ponto de embarque'),
            subtitle: Text('Sua localização atual'),
          ),
          const ListTile(
            leading: Icon(Icons.location_on_outlined, color: green),
            title: Text('Destino'),
            subtitle: Text('Shopping Ibirapuera'),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Próxima etapa',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ActiveRideScreen()),
              ),
              icon: const Icon(Icons.arrow_forward, color: green),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _driverAction(
  IconData icon,
  String label, {
  required VoidCallback onTap,
}) => InkWell(
  onTap: onTap,
  borderRadius: BorderRadius.circular(14),
  child: Container(
    height: 58,
    decoration: BoxDecoration(
      color: const Color(0xFFE7F8EC),
      border: Border.all(color: green, width: 1.5),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: darkGreen, size: 22),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: darkGreen,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  ),
);

class ActiveRideScreen extends StatefulWidget {
  const ActiveRideScreen({super.key});

  @override
  State<ActiveRideScreen> createState() => _ActiveRideScreenState();
}

class _ActiveRideScreenState extends State<ActiveRideScreen> {
  bool roundTrip = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      elevation: 0,
      title: const Text('Corrida em andamento'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Container(
            height: 245,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F5F4),
              borderRadius: BorderRadius.circular(22),
            ),
            child: CustomPaint(painter: _RideRoutePainter()),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFDDE8E2)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundImage: AssetImage(
                        'assets/onboarding_person.png',
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Carlos M.',
                            style: TextStyle(
                              color: darkGreen,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Fiat Argo • Branco',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'ABC1D23',
                            style: TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Color(0xFFFFB31A),
                          size: 24,
                        ),
                        const Text(
                          '4,5',
                          style: TextStyle(
                            color: darkGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Image.asset(
                          'assets/onboarding_car.png',
                          width: 82,
                          height: 42,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F8EC),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on, color: darkGreen, size: 28),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'A caminho de Shopping Ibirapuera',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        '◷  12 min restantes',
                        style: TextStyle(
                          color: Color(0xFF9A6500),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      'R\$ 18,90  •  Pix',
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EditRouteScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.alt_route),
                    label: const Text('Editar trajeto'),
                    style: _rideOutlineStyle(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: _RoundTripButton(
                    active: roundTrip,
                    onTap: () => setState(() => roundTrip = !roundTrip),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Próxima etapa',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CompletedRideScreen()),
              ),
              icon: const Icon(Icons.arrow_forward, color: green),
            ),
          ),
        ],
      ),
    ),
  );

  static ButtonStyle _rideActionStyle(Color color) => ElevatedButton.styleFrom(
    backgroundColor: color,
    foregroundColor: Colors.white,
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );

  static ButtonStyle _rideOutlineStyle() => OutlinedButton.styleFrom(
    foregroundColor: darkGreen,
    side: const BorderSide(color: darkGreen, width: 1.4),
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}

class _RideRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final route = Paint()
      ..color = green
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * .16, size.height * .28)
      ..lineTo(size.width * .24, size.height * .52)
      ..lineTo(size.width * .52, size.height * .68)
      ..lineTo(size.width * .72, size.height * .62)
      ..lineTo(size.width * .84, size.height * .78);
    canvas.drawPath(path, route);
    final marker = Paint()..color = darkGreen;
    canvas.drawCircle(Offset(size.width * .16, size.height * .28), 16, marker);
    canvas.drawCircle(Offset(size.width * .84, size.height * .78), 16, marker);
    final center = Offset(size.width * .52, size.height * .68);
    canvas.drawCircle(center, 20, Paint()..color = Colors.white);
    canvas.drawCircle(center, 14, Paint()..color = darkGreen);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DriverChatScreen extends StatelessWidget {
  const DriverChatScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      elevation: 0,
      title: const Text('Carlos M.'),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.phone_outlined)),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: const Color(0xFFE7F8EC),
            child: const Text(
              'Corrida em andamento\nA caminho de Shopping Ibirapuera • Fiat Argo • ABC1D23',
              style: TextStyle(color: darkGreen, height: 1.35),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Conversa protegida pela eMove',
              style: TextStyle(color: Colors.black54),
            ),
          ),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _ChatBubble(
                      text: 'Olá! Já estou a caminho.',
                      incoming: true,
                    ),
                  ),
                  SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _ChatBubble(
                      text: 'Perfeito, estou aguardando.',
                      incoming: false,
                    ),
                  ),
                  SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _ChatBubble(
                      text: 'Chego em 4 minutos.',
                      incoming: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['Estou aqui', 'Pode parar aqui', 'Obrigado']
                  .map(
                    (text) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(text),
                        onPressed: () {},
                        side: const BorderSide(color: green),
                        labelStyle: const TextStyle(color: darkGreen),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.attach_file),
                ),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Digite uma mensagem...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  color: green,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool incoming;
  const _ChatBubble({required this.text, required this.incoming});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: incoming ? const Color(0xFFF0F2F2) : darkGreen,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      text,
      style: TextStyle(color: incoming ? darkGreen : Colors.white),
    ),
  );
}

class EditRouteScreen extends StatefulWidget {
  const EditRouteScreen({super.key});

  @override
  State<EditRouteScreen> createState() => _EditRouteScreenState();
}

class _EditRouteScreenState extends State<EditRouteScreen> {
  String destination = 'Shopping Ibirapuera';
  final stops = <String>['Farmácia Ibirapuera', 'Mercado Pão de Açúcar'];
  int? selectedStopIndex;

  Future<void> editDestination() async {
    final value = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) =>
            const PassengerDestinationSearchScreen(selectOnly: true),
      ),
    );
    if (value != null && value.isNotEmpty && mounted) {
      setState(() => destination = value);
    }
  }

  Future<void> addStop() async {
    final value = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) =>
            const PassengerDestinationSearchScreen(selectOnly: true),
      ),
    );
    if (value != null && value.isNotEmpty && mounted) {
      setState(() {
        stops.add(value);
        selectedStopIndex = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      elevation: 0,
      title: const Text('Editar trajeto'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          routeItem(
            'Partida',
            'Sua localização atual',
            Icons.radio_button_checked,
            true,
          ),
          const SizedBox(height: 10),
          routeItem(
            'Destino',
            destination,
            Icons.location_on,
            false,
            editDestination,
            const Icon(Icons.edit),
          ),
          const SizedBox(height: 10),
          DragBoundary(
            child: ReorderableListView.builder(
              dragBoundaryProvider: DragBoundary.forRectOf,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                elevation: 4,
                child: child,
              ),
              itemCount: stops.length,
              onReorder: (oldIndex, newIndex) => setState(() {
                if (newIndex > oldIndex) newIndex -= 1;
                final item = stops.removeAt(oldIndex);
                stops.insert(newIndex, item);
                selectedStopIndex = null;
              }),
              itemBuilder: (context, index) => GestureDetector(
                key: ValueKey(index),
                onLongPress: () => setState(() => selectedStopIndex = index),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: routeItem(
                    'Parada ${index + 1}',
                    stops[index],
                    Icons.add_circle,
                    false,
                    null,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selectedStopIndex == index)
                          TextButton.icon(
                            onPressed: () => setState(() {
                              stops.removeAt(index);
                              selectedStopIndex = null;
                            }),
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Excluir'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                            ),
                          ),
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.drag_handle, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: addStop,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar parada'),
            style: OutlinedButton.styleFrom(
              foregroundColor: darkGreen,
              side: const BorderSide(color: darkGreen),
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F8EC),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'O destino pode ser editado. Arraste somente as paradas para reorganizar.\n\nA corrida continuará normalmente. O valor e o tempo serão recalculados.',
              style: TextStyle(color: darkGreen, height: 1.35),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(backgroundColor: green),
              child: const Text('Confirmar alterações'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    ),
  );

  Widget routeItem(
    String label,
    String value,
    IconData icon,
    bool muted, [
    VoidCallback? onTap,
    Widget? trailing,
  ]) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: muted ? const Color(0xFFF1F3F2) : Colors.white,
        border: Border.all(color: const Color(0xFFDDE8E2)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: muted ? Colors.grey : green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: darkGreen,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    ),
  );
}

class CompletedRideScreen extends StatefulWidget {
  const CompletedRideScreen({super.key});

  @override
  State<CompletedRideScreen> createState() => _CompletedRideScreenState();
}

class _CompletedRideScreenState extends State<CompletedRideScreen> {
  int rating = 0;
  bool showComment = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      title: const Text('Corrida concluída'),
    ),
    body: SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: CircleAvatar(
              radius: 34,
              backgroundColor: green,
              child: Icon(Icons.check, color: Colors.white, size: 42),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Você chegou ao destino',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkGreen,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Obrigado por viajar com a eMove',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 15),
          ),
          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 16),
          const Text(
            'Casa → Shopping Ibirapuera',
            style: TextStyle(
              color: darkGreen,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const _CompletedRideLine(
            Icons.calendar_today_outlined,
            '14 dez 2026 • 15:42',
          ),
          const Divider(height: 20),
          const _CompletedRideLine(
            Icons.directions_car_outlined,
            'Motorista Carlos M. • Fiat Argo • ABC1D23',
          ),
          const Divider(height: 20),
          const _CompletedRideLine(
            Icons.credit_card_outlined,
            'Pagamento: Cartão de crédito •••• 1234',
          ),
          const Divider(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total pago',
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'R\$ 18,90',
                style: TextStyle(
                  color: green,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 24),
          const Text(
            'Como foi sua viagem?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkGreen,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var index = 1; index <= 5; index++)
                IconButton(
                  tooltip: '$index ${index == 1 ? 'estrela' : 'estrelas'}',
                  onPressed: () => setState(() => rating = index),
                  icon: Icon(
                    index <= rating ? Icons.star : Icons.star_border,
                    color: green,
                    size: 32,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.chat_bubble_outline, color: darkGreen),
            title: const Text('Deixar comentário (opcional)'),
            trailing: Icon(
              showComment ? Icons.expand_less : Icons.chevron_right,
              color: darkGreen,
            ),
            onTap: () => setState(() => showComment = !showComment),
          ),
          if (showComment)
            const TextField(
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Conte como foi sua viagem',
                border: OutlineInputBorder(),
              ),
            ),
          const Divider(height: 1),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(18, 8, 18, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Concluir'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const TransactionDetailsScreen(
                  title: 'Viagem',
                  subtitle: 'Casa → Shopping Ibirapuera',
                  icon: Icons.directions_car_outlined,
                ),
              ),
            ),
            child: const Text('Ver recibo', style: TextStyle(color: darkGreen)),
          ),
        ],
      ),
    ),
  );
}

class _CompletedRideLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const _CompletedRideLine(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: darkGreen, size: 19),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(color: Colors.black87, fontSize: 13),
        ),
      ),
    ],
  );
}

class CancelledRideScreen extends StatelessWidget {
  const CancelledRideScreen({super.key});
  @override
  Widget build(BuildContext context) => _RideFlowPage(
    title: 'Corrida cancelada',
    icon: Icons.cancel_outlined,
    heading: 'Corrida cancelada',
    message: 'Esta viagem não foi concluída.\nNenhuma cobrança foi realizada.',
    primaryLabel: 'Voltar ao início',
    onPrimary: () => Navigator.of(context).popUntil((route) => route.isFirst),
    secondaryLabel: 'Falar com suporte',
    onSecondary: () {},
  );
}

class _RideFlowPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String heading;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  const _RideFlowPage({
    required this.title,
    required this.icon,
    required this.heading,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });
  @override
  Widget build(BuildContext context) {
    final completed = title == 'Corrida concluída';
    final cancelled = title == 'Corrida cancelada';
    final active = title == 'Corrida em andamento';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
        title: Text(title),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            if (!completed && !cancelled)
              Container(
                height: 238,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E5E4),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.route, color: green, size: 76),
                    Positioned(
                      top: 18,
                      left: 18,
                      child: Chip(
                        avatar: Icon(icon, color: green, size: 18),
                        label: Text(active ? 'Chegando ao destino' : heading),
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(vertical: 26),
                decoration: BoxDecoration(
                  color: cancelled
                      ? const Color(0xFFFFF3F2)
                      : const Color(0xFFE7F8EC),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  icon,
                  color: cancelled ? const Color(0xFFE45757) : green,
                  size: 76,
                ),
              ),
            const SizedBox(height: 18),
            if (!completed && !cancelled)
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(color: Color(0xFFDDE8E2)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: const Color(0xFFD9F5E3),
                            child: Icon(
                              active ? Icons.person : Icons.directions_car,
                              color: darkGreen,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              active
                                  ? 'Rafael Oliveira\nToyota Corolla • ABC1D23'
                                  : heading,
                              style: const TextStyle(
                                color: darkGreen,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Text(
                heading,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            if (completed || cancelled) ...[
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onPrimary,
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(primaryLabel),
            ),
            if (secondaryLabel != null)
              OutlinedButton(
                onPressed: onSecondary,
                style: OutlinedButton.styleFrom(
                  foregroundColor: darkGreen,
                  side: const BorderSide(color: green),
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(secondaryLabel!),
              ),
          ],
        ),
      ),
    );
  }
}

class PassengerInbox extends StatefulWidget {
  const PassengerInbox({super.key});
  @override
  State<PassengerInbox> createState() => _PassengerInboxState();
}

class _PassengerInboxState extends State<PassengerInbox> {
  int tab = 0;
  final messages = const [
    (
      'texto',
      'Seu reembolso foi processado',
      'Olá, Ana. O reembolso de R\$ 8,90 da corrida foi confirmado.',
      'Suporte eMove',
      '26/12/2026 · 10:24',
      Icons.mail_outline,
      true,
    ),
    (
      'texto',
      'Novo acesso à sua conta',
      'Identificamos um novo acesso à sua conta pelo aparelho atual.',
      'Segurança eMove',
      '25/12/2026 · 21:05',
      Icons.mail_outline,
      true,
    ),
    (
      'texto',
      'Mensagem do motorista',
      'Estou chegando na portaria do prédio. Pode me aguardar?',
      'Carlos M.',
      '24/12/2026 · 19:31',
      Icons.mail_outline,
      true,
    ),
    (
      'notificacao',
      'Corrida concluída',
      'Você chegou ao Shopping Ibirapuera. Total da corrida: R\$ 18,90.',
      'Corrida',
      '24/12/2026 · 19:42',
      Icons.directions_car_outlined,
      false,
    ),
    (
      'notificacao',
      'Motorista a caminho',
      'Carlos M. está a 4 minutos do ponto de embarque.',
      'Corrida',
      '24/12/2026 · 19:16',
      Icons.directions_car_outlined,
      false,
    ),
    (
      'notificacao',
      'Saldo adicionado',
      'Recarga de R\$ 100,00 confirmada via Pix.',
      'Carteira',
      '23/12/2026 · 14:08',
      Icons.account_balance_wallet_outlined,
      false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = messages.where((message) {
      if (tab == 1) return message.$1 == 'texto';
      if (tab == 2) return message.$1 != 'texto';
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F7F5),
        foregroundColor: darkGreen,
        elevation: 0,
        titleSpacing: 0,
        title: const Text(
          'Caixa de entrada',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F7EE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '3 não lidas',
              style: TextStyle(
                color: darkGreen,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          const _InboxAdBanner(),
          const SizedBox(height: 10),
          _InboxTabs(
            tab: tab,
            onChanged: (value) => setState(() => tab = value),
          ),
          const SizedBox(height: 8),
          for (final message in visible) ...[
            _InboxMessageRow(
              icon: message.$6,
              title: message.$2,
              preview: message.$3,
              sender: message.$4,
              timestamp: message.$5,
              unread: message.$7,
              onTap: () => _openMessage(message.$2, message.$3),
              onMenu: () => _showActions(),
            ),
            const Divider(height: 1, indent: 42, endIndent: 2),
          ],
        ],
      ),
    );
  }

  void _showActions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.mark_email_read_outlined),
              title: const Text('Marcar como lida'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('Salvar'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.archive_outlined),
              title: const Text('Arquivar'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
              title: const Text('Excluir'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _openMessage(String title, String text) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PassengerMessageDetail(title: title, text: text),
      ),
    );
  }
}

class _InboxAdBanner extends StatelessWidget {
  const _InboxAdBanner();

  @override
  Widget build(BuildContext context) => Container(
    height: 54,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF5F0),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFD5E9DF)),
    ),
    child: const Row(
      children: [
        Icon(Icons.campaign_outlined, size: 20, color: darkGreen),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Espaço publicitário',
            style: TextStyle(
              color: darkGreen,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          'Banner reservado para parceiros eMove',
          style: TextStyle(color: Color(0xFF60756C), fontSize: 9.5),
        ),
      ],
    ),
  );
}

class _InboxTabs extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onChanged;
  const _InboxTabs({required this.tab, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    height: 42,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        _tab(0, 'Todas'),
        _tab(1, 'Cx de entrada'),
        _tab(2, 'Notificações'),
      ],
    ),
  );

  Widget _tab(int value, String label) => Expanded(
    child: GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tab == value ? const Color(0xFFF7FAF8) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            color: tab == value ? darkGreen : const Color(0xFF53635D),
            fontWeight: tab == value ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

class _InboxMessageRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String preview;
  final String sender;
  final String timestamp;
  final bool unread;
  final VoidCallback onTap;
  final VoidCallback onMenu;
  const _InboxMessageRow({
    required this.icon,
    required this.title,
    required this.preview,
    required this.sender,
    required this.timestamp,
    required this.unread,
    required this.onTap,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 72,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 34,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3F8EF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: darkGreen),
                ),
                if (unread)
                  Positioned(
                    right: 1,
                    top: -1,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF18C98B),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: darkGreen,
                    fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF65736D),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$sender · $timestamp',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: Color(0xFF89938F),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            iconSize: 18,
            onSelected: (_) => onMenu(),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'read', child: Text('Marcar como lida')),
              PopupMenuItem(value: 'save', child: Text('Salvar')),
              PopupMenuItem(value: 'archive', child: Text('Arquivar')),
              PopupMenuItem(value: 'delete', child: Text('Excluir')),
            ],
            child: const Icon(Icons.more_horiz, size: 18, color: darkGreen),
          ),
        ],
      ),
    ),
  );
}

class PassengerMessageDetail extends StatelessWidget {
  final String title;
  final String text;
  const PassengerMessageDetail({
    super.key,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Mensagem'),
      backgroundColor: Colors.white,
      foregroundColor: darkGreen,
      actions: [
        IconButton(
          tooltip: 'Arquivar',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Mensagem arquivada.')),
            );
          },
          icon: const Icon(Icons.archive_outlined),
        ),
        IconButton(
          tooltip: 'Excluir',
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Mensagem excluída.')));
          },
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
        ),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.mail_outline, color: green, size: 32),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(fontSize: 16, height: 1.45)),
        ],
      ),
    ),
  );
}

class PassengerTripsBase44 extends StatelessWidget {
  const PassengerTripsBase44({super.key});

  @override
  Widget build(BuildContext context) => PassengerPageFrame(
    title: 'Minhas viagens',
    showBackButton: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Viagens recentes',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 6),
        _Base44TripRow(
          origin: 'Casa',
          destination: 'Shopping Ibirapuera',
          date: '24/12/2026 · 19:42',
          status: 'Concluída',
          statusColor: green,
          statusIcon: Icons.check_circle,
        ),
        _Base44TripRow(
          origin: 'Trabalho',
          destination: 'Aeroporto de Congonhas',
          date: '23/12/2026 · 08:15',
          status: 'Cancelada',
          statusColor: Colors.redAccent,
          statusIcon: Icons.cancel,
        ),
        _Base44TripRow(
          origin: 'Av. Faria Lima, 2231',
          destination: 'Casa',
          date: '22/12/2026 · 18:07',
          status: 'Em andamento',
          statusColor: Colors.orange,
          statusIcon: Icons.schedule,
        ),
        _Base44TripRow(
          origin: 'Casa',
          destination: 'Parque Ibirapuera',
          date: '20/12/2026 · 10:26',
          status: 'Concluída',
          statusColor: green,
          statusIcon: Icons.check_circle,
        ),
        _Base44TripRow(
          origin: 'Shopping Morumbi',
          destination: 'Trabalho',
          date: '18/12/2026 · 07:51',
          status: 'Concluída',
          statusColor: green,
          statusIcon: Icons.check_circle,
        ),
      ],
    ),
  );
}

class _Base44TripRow extends StatelessWidget {
  final String origin;
  final String destination;
  final String date;
  final String status;
  final Color statusColor;
  final IconData statusIcon;
  const _Base44TripRow({
    required this.origin,
    required this.destination,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () {},
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3EAE6))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.directions_car_outlined,
              size: 19,
              color: darkGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$origin  →  $destination',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(statusIcon, size: 15, color: statusColor),
                    const SizedBox(width: 5),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class PassengerWalletBase44 extends StatelessWidget {
  const PassengerWalletBase44({super.key});

  @override
  Widget build(BuildContext context) => PassengerPageFrame(
    title: 'Carteira',
    showBackButton: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: darkGreen,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SALDO EMOVE',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  color: Colors.white60,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'R\$ 100,00',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PassengerAddBalanceBase44(),
                  ),
                ),
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Adicionar saldo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: darkGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Formas de pagamento',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: darkGreen,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PassengerPaymentMethods(),
                ),
              ),
              child: const Text('Gerenciar'),
            ),
          ],
        ),
        _walletRow(
          context,
          Icons.credit_card_outlined,
          'Visa •••• 4417',
          'Cartão de débito',
        ),
        _walletRow(
          context,
          Icons.credit_card_outlined,
          'Mastercard •••• 8820',
          'Cartão de crédito',
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Últimas transações',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: darkGreen,
              ),
            ),
            TextButton(onPressed: () {}, child: const Text('Ver todas')),
          ],
        ),
        _walletTransaction(
          Icons.directions_car_outlined,
          'Viagem',
          '24/12/2026 · R\$ 18,90',
          green,
        ),
        _walletTransaction(
          Icons.add_circle_outline,
          'Recarga de saldo',
          '23/12/2026 · + R\$ 100,00',
          const Color(0xFF1789D5),
        ),
        _walletTransaction(
          Icons.directions_car_outlined,
          'Viagem',
          '22/12/2026 · R\$ 24,50',
          Colors.orange,
        ),
      ],
    ),
  );

  Widget _walletRow(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PassengerPaymentMethods()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE3EAE6))),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE7F8EC),
              child: Icon(
                Icons.credit_card_outlined,
                size: 17,
                color: darkGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: darkGreen,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 17, color: Colors.black38),
          ],
        ),
      ),
    );
  }

  Widget _walletTransaction(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3EAE6))),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 13, color: darkGreen),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class PassengerTrips extends StatelessWidget {
  const PassengerTrips({super.key});
  @override
  Widget build(BuildContext context) => PassengerPageFrame(
    title: 'Minhas viagens',
    showBackButton: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Viagens recentes',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: darkGreen,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.none,
          ),
        ),
        SizedBox(height: 14),
        TripCard(
          date: 'Ter, 21 de jan de 2025',
          from: 'Casa',
          to: 'Shopping Ibirapuera',
          status: TripStatus.completed,
        ),
        TripCard(
          date: 'Seg, 20 de jan de 2025',
          from: 'Trabalho',
          to: 'Aeroporto de Congonhas',
          status: TripStatus.cancelled,
        ),
        TripCard(
          date: 'Sex, 17 de jan de 2025',
          from: 'Av. Faria Lima, 2231',
          to: 'Casa',
          status: TripStatus.inProgress,
        ),
        TripCard(
          date: 'Qui, 16 de jan de 2025',
          from: 'Casa',
          to: 'Parque Ibirapuera',
        ),
        TripCard(
          date: 'Qua, 15 de jan de 2025',
          from: 'Shopping Morumbi',
          to: 'Trabalho',
        ),
        TripCard(date: 'Ter, 14 de jan de 2025', from: 'Faculdade', to: 'Casa'),
        TripCard(
          date: 'Seg, 13 de jan de 2025',
          from: 'Aeroporto de Congonhas',
          to: 'Hotel Central',
        ),
        TripCard(
          date: 'Dom, 12 de jan de 2025',
          from: 'Casa',
          to: 'Restaurante Paulista',
        ),
      ],
    ),
  );
}

class PassengerWallet extends StatelessWidget {
  const PassengerWallet({super.key});
  @override
  Widget build(BuildContext context) => PassengerPageFrame(
    title: 'Carteira',
    showBackButton: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFE7F8EC),
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: darkGreen,
                size: 38,
              ),
              const SizedBox(height: 6),
              const Text(
                'Saldo disponível',
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
              const Text(
                'R\$ 100,00',
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PassengerAddBalanceBase44(),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Adicionar saldo'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PassengerListTile(
          icon: Icons.credit_card,
          title: 'Forma de pagamento',
          subtitle: 'Cartão •••• 4567',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PassengerPaymentMethods()),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Últimas transações',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 10),
        PassengerListTile(
          icon: Icons.directions_car_outlined,
          iconColor: Color(0xFF24D995),
          title: 'Viagem',
          subtitle: '20 de jan de 2025   - R\$ 18,90',
          bordered: false,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const TransactionDetailsScreen(
                title: 'Viagem',
                subtitle: '20 de jan de 2025   - R\$ 18,90',
                icon: Icons.directions_car_outlined,
              ),
            ),
          ),
        ),
        PassengerListTile(
          icon: Icons.add_circle_outline,
          iconColor: Color(0xFF1789D5),
          title: 'Recarga de saldo',
          subtitle: '20 de jan de 2025   + R\$ 100,00',
          bordered: false,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const TransactionDetailsScreen(
                title: 'Recarga de saldo',
                subtitle: '20 de jan de 2025   + R\$ 100,00',
                icon: Icons.add_circle_outline,
              ),
            ),
          ),
        ),
        PassengerListTile(
          icon: Icons.directions_car_outlined,
          iconColor: Color(0xFFF08A24),
          title: 'Viagem',
          subtitle: '19 de jan de 2025   - R\$ 24,50',
          bordered: false,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const TransactionDetailsScreen(
                title: 'Viagem',
                subtitle: '19 de jan de 2025   - R\$ 24,50',
                icon: Icons.directions_car_outlined,
              ),
            ),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AllTransactionsScreen()),
            ),
            child: const Text(
              'Ver todas as transações',
              style: TextStyle(
                color: darkGreen,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class PassengerAddBalanceBase44 extends StatefulWidget {
  const PassengerAddBalanceBase44({super.key});

  @override
  State<PassengerAddBalanceBase44> createState() =>
      _PassengerAddBalanceBase44State();
}

class _PassengerAddBalanceBase44State extends State<PassengerAddBalanceBase44> {
  final amountController = TextEditingController(text: '50');
  String paymentMethod = 'pix';

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void chooseAmount(int amount) {
    setState(() => amountController.text = amount.toString());
  }

  @override
  Widget build(BuildContext context) {
    final value =
        double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: true,
        child: PassengerPageFrame(
          title: 'Adicionar saldo',
          showBackButton: true,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8F7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE4EBE7)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'VALOR DA RECARGA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(bottom: 4),
                            child: Text(
                              'R\$',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 132,
                            child: TextField(
                              controller: amountController,
                              textAlign: TextAlign.center,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: '0,00',
                              ),
                              style: const TextStyle(
                                fontSize: 34,
                                height: 1,
                                fontWeight: FontWeight.w600,
                                color: darkGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Saldo disponível: R\$ 86,40',
                        style: TextStyle(fontSize: 11.5, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [20, 50, 100, 200].map((amount) {
                    final active = amountController.text == amount.toString();
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: amount == 200 ? 0 : 8),
                        child: OutlinedButton(
                          onPressed: () => chooseAmount(amount),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            foregroundColor: darkGreen,
                            backgroundColor: active
                                ? const Color(0xFFE2F7EE)
                                : Colors.white,
                            side: BorderSide(
                              color: active ? green : const Color(0xFFD9E2DD),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('R\$ $amount'),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Text(
                  'FORMA DE PAGAMENTO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                _base44PaymentOption(
                  id: 'pix',
                  label: 'Pix',
                  detail: 'Aprovação imediata',
                  icon: Icons.pix_outlined,
                ),
                _base44PaymentOption(
                  id: 'debito',
                  label: 'Cartão de débito',
                  detail: 'Visa •••• 4417',
                  icon: Icons.credit_card_outlined,
                ),
                _base44PaymentOption(
                  id: 'credito',
                  label: 'Cartão de crédito',
                  detail: 'Mastercard •••• 8820',
                  icon: Icons.credit_card_outlined,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF8F1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline, size: 17, color: darkGreen),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pagamento seguro. Seus dados são criptografados e o saldo entra na carteira assim que o pagamento for confirmado.',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.35,
                            color: darkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: value <= 0
                        ? null
                        : () {
                            if (paymentMethod == 'pix') {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PassengerPixQr(
                                    amount: amountController.text,
                                  ),
                                ),
                              );
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const PassengerPaymentMethods(),
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: darkGreen,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Continuar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _base44PaymentOption({
    required String id,
    required String label,
    required String detail,
    required IconData icon,
  }) {
    final active = paymentMethod == id;
    return InkWell(
      onTap: () => setState(() => paymentMethod = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE4EBE7))),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF8F1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: darkGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 13, color: darkGreen),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? green : Colors.transparent,
                border: Border.all(
                  color: active ? green : const Color(0xFFD9E2DD),
                ),
              ),
              child: active
                  ? const Icon(Icons.check, size: 12, color: darkGreen)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class PassengerAddBalance extends StatefulWidget {
  const PassengerAddBalance({super.key});

  @override
  State<PassengerAddBalance> createState() => _PassengerAddBalanceState();
}

class _PassengerAddBalanceState extends State<PassengerAddBalance> {
  final amountController = TextEditingController();
  int selectedAmount = 0;
  String paymentMethod = 'Pix';

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void chooseAmount(int amount) {
    setState(() {
      selectedAmount = amount;
      amountController.text = amount.toStringAsFixed(2).replaceAll('.', ',');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      top: false,
      bottom: true,
      child: PassengerPageFrame(
        title: 'Adicionar saldo',
        showBackButton: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: darkGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: green,
                    size: 42,
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saldo atual',
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'R\$ 100,00',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Quanto você quer adicionar?',
              style: TextStyle(
                color: darkGreen,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => selectedAmount = 0),
              decoration: InputDecoration(
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 16, right: 8),
                  child: Align(
                    widthFactor: 1,
                    alignment: Alignment.center,
                    child: Text(
                      'R\$',
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 58),
                hintText: '0,00',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: green, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [20, 50, 100]
                  .map(
                    (amount) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: amount == 100 ? 0 : 8),
                        child: OutlinedButton(
                          onPressed: () => chooseAmount(amount),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: selectedAmount == amount
                                ? const Color(0xFFE7F8EC)
                                : null,
                            foregroundColor: darkGreen,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            side: BorderSide(
                              color: selectedAmount == amount
                                  ? green
                                  : Colors.black26,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'R\$ $amount',
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 22),
            const Text(
              'Forma de pagamento',
              style: TextStyle(
                color: darkGreen,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            _paymentOption('Pix', 'Confirmação imediata', Icons.pix, 'Pix'),
            const SizedBox(height: 8),
            _paymentOption(
              'Cartão de crédito',
              'Até 12x, conforme seu cartão',
              Icons.credit_card,
              'Cartão',
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (amountController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Informe um valor para continuar.'),
                      ),
                    );
                    return;
                  }
                  if (paymentMethod == 'Pix') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PassengerPixQr(amount: amountController.text),
                      ),
                    );
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PassengerPaymentMethods(),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'Continuar',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.verified_user_outlined, color: green),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pagamento seguro e com proteção de dados.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _paymentOption(
    String title,
    String subtitle,
    IconData icon,
    String value,
  ) {
    final selected = paymentMethod == value;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF3FDEB) : Colors.white,
          border: Border.all(
            color: selected ? green : Colors.black12,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: darkGreen),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(subtitle, style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? green : Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}

class PassengerPixQr extends StatefulWidget {
  final String amount;
  const PassengerPixQr({super.key, required this.amount});

  @override
  State<PassengerPixQr> createState() => _PassengerPixQrState();
}

class _PassengerPixQrState extends State<PassengerPixQr> {
  bool copied = false;

  @override
  Widget build(BuildContext context) => PassengerSubpage(
    selectedIndex: 2,
    allowScroll: false,
    title: 'Pagamento via Pix',
    subtitle: 'Escaneie o QR Code usando o app do seu banco',
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        decoration: BoxDecoration(
          color: darkGreen,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.pix, color: green, size: 24),
                SizedBox(width: 8),
                Text(
                  'Pix eMove',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Valor da recarga',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            Text(
              'R\$ ${widget.amount.isEmpty ? '0,00' : widget.amount}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Container(
                width: 168,
                height: 168,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.qr_code_2,
                  size: 145,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Aguardando pagamento',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Como pagar',
        style: TextStyle(
          color: darkGreen,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 4),
      const Text(
        'Abra o app do seu banco, escaneie o QR Code e confirme o pagamento.',
        style: TextStyle(color: Colors.black54, fontSize: 13),
      ),
      Center(
        child: TextButton.icon(
          onPressed: () => setState(() => copied = true),
          icon: Icon(copied ? Icons.check : Icons.copy, color: darkGreen),
          label: Text(
            copied ? 'Código copiado' : 'Copiar código Pix',
            style: TextStyle(color: darkGreen),
          ),
        ),
      ),
    ],
  );
}

class PassengerPaymentMethods extends StatefulWidget {
  const PassengerPaymentMethods({super.key});
  @override
  State<PassengerPaymentMethods> createState() =>
      _PassengerPaymentMethodsState();
}

class _PassengerPaymentMethodsState extends State<PassengerPaymentMethods> {
  final cardNumber = TextEditingController();
  final cardName = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  bool pixEnabled = false;
  String cardBrand = '';
  bool hasSavedCard = true;
  @override
  void dispose() {
    cardNumber.dispose();
    cardName.dispose();
    expiry.dispose();
    cvv.dispose();
    super.dispose();
  }

  void addCard() {
    if (cardNumber.text.replaceAll(RegExp(r'\D'), '').length < 13 ||
        cardName.text.trim().isEmpty ||
        expiry.text.trim().isEmpty ||
        cvv.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha os dados do cartão corretamente.'),
        ),
      );
      return;
    }
    setState(() => hasSavedCard = true);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cartão adicionado como forma de pagamento.'),
      ),
    );
  }

  Widget field(
    String label,
    TextEditingController controller, {
    TextInputType? type,
    ValueChanged<String>? onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      keyboardType: type,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        suffixText: label == 'Número do cartão' && cardBrand.isNotEmpty
            ? cardBrand
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
  Widget cardForm() => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 22,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Adicionar cartão',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 16),
          field(
            'Número do cartão',
            cardNumber,
            type: TextInputType.number,
            onChanged: (value) {
              final digits = value.replaceAll(RegExp(r'\D'), '');
              setState(
                () => cardBrand = digits.startsWith('4')
                    ? 'Visa'
                    : (digits.startsWith(RegExp(r'[2345]'))
                          ? 'Mastercard'
                          : ''),
              );
            },
          ),
          field('Nome no cartão', cardName),
          Row(
            children: [
              Expanded(
                child: field('Validade', expiry, type: TextInputType.datetime),
              ),
              const SizedBox(width: 10),
              Expanded(child: field('CVV', cvv, type: TextInputType.number)),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: addCard,
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Salvar cartão'),
            ),
          ),
        ],
      ),
    ),
  );
  void openCardForm() => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => cardForm(),
  );
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    selectedIndex: 2,
    title: 'Forma de pagamento',
    subtitle: 'Gerencie como suas viagens serão pagas',
    children: [
      SecurityTile(
        icon: Icons.credit_card,
        title: 'Cartão principal',
        subtitle: hasSavedCard
            ? '•••• 4567  •  Válido até 12/28'
            : 'Nenhum cartão cadastrado',
        onTap: openCardForm,
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: openCardForm,
        icon: const Icon(Icons.add, color: darkGreen),
        label: const Text(
          'Adicionar cartão',
          style: TextStyle(color: darkGreen),
        ),
      ),
      if (hasSavedCard)
        TextButton.icon(
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Excluir cartão?'),
                content: const Text(
                  'O cartão salvo será removido deste dispositivo.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Excluir'),
                  ),
                ],
              ),
            );
            if (confirm == true) setState(() => hasSavedCard = false);
          },
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          label: const Text(
            'Excluir cartão',
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      const SizedBox(height: 20),
      const Text(
        'Outras formas de pagamento',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: darkGreen,
        ),
      ),
      SwitchListTile.adaptive(
        title: const Text('Pix'),
        subtitle: const Text('Usar Pix quando disponível'),
        value: pixEnabled,
        activeColor: green,
        onChanged: (value) => setState(() => pixEnabled = value),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 14),
        child: Text(
          'Seus dados de pagamento são protegidos e não ficam armazenados diretamente no aplicativo.',
          style: TextStyle(color: Colors.black54),
        ),
      ),
    ],
  );
}

class PassengerProfile extends StatefulWidget {
  const PassengerProfile({super.key});
  @override
  State<PassengerProfile> createState() => _PassengerProfileState();
}

class _PassengerProfileState extends State<PassengerProfile> {
  XFile? profileImage;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final savedPath = profileImagePath.value;
    if (savedPath != null && savedPath.isNotEmpty) {
      profileImage = XFile(savedPath);
    }
  }

  Future<void> _persistProfileImage(String path) async {
    profileImagePath.value = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', path);
  }

  Future<void> _chooseImage() async {
    final choice = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: green),
              title: const Text('Escolher da galeria'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: green),
              title: const Text('Tirar uma foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    final image = await picker.pickImage(
      source: choice,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (image == null || !mounted) return;
    // A galeria devolve um arquivo seguro diretamente. Evitamos abrir a
    // atividade nativa de recorte nesse caminho, que encerra o processo em
    // alguns aparelhos Samsung antes de retornar ao Flutter.
    if (choice == ImageSource.gallery || choice == ImageSource.camera) {
      setState(() => profileImage = image);
      _persistProfileImage(image.path);
      return;
    }
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: image.path,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Ajustar foto',
            toolbarColor: darkGreen,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: green,
            lockAspectRatio: true,
            aspectRatioPresets: [CropAspectRatioPreset.square],
          ),
          IOSUiSettings(
            title: 'Ajustar foto',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPresets: [CropAspectRatioPreset.square],
          ),
        ],
      );
      if (cropped != null && mounted) {
        final result = XFile(cropped.path);
        setState(() => profileImage = result);
        _persistProfileImage(result.path);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => profileImage = image);
      _persistProfileImage(image.path);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível recortar. Foto original usada.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PassengerPageFrame(
    title: 'Meu perfil',
    showBackButton: false,
    child: Column(
      children: [
        GestureDetector(
          onTap: _chooseImage,
          child: CircleAvatar(
            radius: 42,
            backgroundColor: const Color(0xFFD9F5E3),
            backgroundImage: profileImage == null
                ? null
                : FileImage(File(profileImage!.path)),
            child: profileImage == null
                ? const Icon(Icons.person, size: 42, color: darkGreen)
                : null,
          ),
        ),
        TextButton.icon(
          onPressed: _chooseImage,
          icon: const Icon(Icons.edit, color: green),
          label: const Text('Alterar foto', style: TextStyle(color: green)),
        ),
        const SizedBox(height: 10),
        const Text(
          'Passageiro eMove',
          style: TextStyle(fontSize: 18, color: Colors.black54),
        ),
        const SizedBox(height: 22),
        PassengerListTile(
          icon: Icons.route_outlined,
          title: 'Minhas viagens',
          subtitle: 'Histórico de corridas e detalhes',
          bordered: false,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PassengerTrips())),
        ),
        PassengerListTile(
          icon: Icons.person_outline,
          title: 'Dados pessoais',
          subtitle: 'Nome, telefone e e-mail',
          bordered: false,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PassengerPersonalData()),
          ),
        ),
        PassengerListTile(
          icon: Icons.shield_outlined,
          title: 'Segurança',
          subtitle: 'Senha e privacidade',
          bordered: false,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PassengerSecurity())),
        ),
        PassengerListTile(
          icon: Icons.help_outline,
          title: 'Ajuda',
          subtitle: 'Fale com o suporte',
          bordered: false,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PassengerHelp())),
        ),
        PassengerListTile(
          icon: Icons.settings_outlined,
          title: 'Configurações',
          subtitle: 'Preferências do app',
          bordered: false,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PassengerSettings())),
        ),
      ],
    ),
  );
}

class PassengerHelp extends StatelessWidget {
  const PassengerHelp({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Ajuda',
    subtitle: 'Como podemos ajudar?',
    children: [
      const TextField(
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search, color: green),
          hintText: 'Busque uma dúvida',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      const SizedBox(height: 14),
      SecurityTile(
        icon: Icons.help_outline,
        title: 'Central de ajuda',
        subtitle: 'Encontre respostas para suas dúvidas',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerHelpCenter())),
      ),
      SecurityTile(
        icon: Icons.headset_mic_outlined,
        title: 'Falar com o suporte',
        subtitle: 'Converse com nossa equipe',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerSupport())),
      ),
      SecurityTile(
        icon: Icons.directions_car_outlined,
        title: 'Viagens e corridas',
        subtitle: 'Ajuda com solicitações e viagens',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerTripsHelp())),
      ),
      SecurityTile(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Pagamentos',
        subtitle: 'Valores, carteira e cobranças',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerPaymentHelp())),
      ),
      SecurityTile(
        icon: Icons.shield_outlined,
        title: 'Segurança da conta',
        subtitle: 'Acesse orientações de segurança',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PassengerAccountSecurity()),
        ),
      ),
      const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Atendimento eMove\nEstamos aqui para ajudar.',
            textAlign: TextAlign.center,
            style: TextStyle(color: darkGreen, fontSize: 16),
          ),
        ),
      ),
    ],
  );
}

class PassengerSupport extends StatefulWidget {
  const PassengerSupport({super.key});
  @override
  State<PassengerSupport> createState() => _PassengerSupportState();
}

class _PassengerSupportState extends State<PassengerSupport> {
  String? subject;
  final message = TextEditingController();
  XFile? attachment;
  final picker = ImagePicker();
  final subjects = const [
    'Problema em uma viagem',
    'Cancelamento de viagem',
    'Motorista ou passageiro',
    'Pagamento ou cobrança',
    'Conta e perfil',
    'Segurança',
    'Aplicativo',
    'Outros',
  ];
  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  void send() {
    if (subject == null || message.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione um assunto e escreva uma mensagem'),
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Solicitação enviada'),
        content: const Text(
          'Recebemos sua mensagem. Nossa equipe responderá assim que possível.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> pickAttachment() async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file != null && mounted) setState(() => attachment = file);
  }

  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Falar com o suporte',
    subtitle: 'Conte o que aconteceu e nossa equipe ajudará você.',
    children: [
      DropdownButtonFormField<String>(
        value: subject,
        decoration: const InputDecoration(
          labelText: 'Assunto',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
        items: [
          for (final item in subjects)
            DropdownMenuItem(value: item, child: Text(item)),
        ],
        onChanged: (value) => setState(() => subject = value),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: message,
        maxLines: 7,
        decoration: const InputDecoration(
          labelText: 'Mensagem',
          hintText: 'Escreva sua mensagem',
          alignLabelWithHint: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      const SizedBox(height: 14),
      OutlinedButton(
        onPressed: pickAttachment,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: darkGreen,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            attachment == null
                ? 'Anexar arquivo'
                : 'Anexo: ${attachment!.name}',
          ),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(left: 4, top: 6),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Formatos aceitos: JPG, PNG ou PDF',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ),
      ),
      if (attachment != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(attachment!.path),
                  width: 62,
                  height: 62,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(attachment!.name, overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                onPressed: () => setState(() => attachment = null),
                icon: const Icon(Icons.close, color: Colors.redAccent),
              ),
            ],
          ),
        ),
      const SizedBox(height: 16),
      SecurityButton(label: 'Enviar mensagem', onPressed: send),
    ],
  );
}

class PassengerTripsHelp extends StatelessWidget {
  const PassengerTripsHelp({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Viagens e corridas',
    subtitle: 'Encontre respostas sobre suas viagens',
    children: [
      _HelpFlowTile(
        icon: Icons.alt_route_outlined,
        title: 'Solicitar uma viagem',
        subtitle: 'Como pedir e acompanhar uma viagem',
        onTap: () => _openHelpFlow(
          context,
          'Solicitar uma viagem',
          'Como solicitar uma viagem',
          const [
            [
              'Como informar o destino?',
              'Digite o endereço de destino na tela inicial e escolha uma das sugestões apresentadas.',
            ],
            [
              'Como confirmar o local de embarque?',
              'Confira o ponto de embarque no mapa e ajuste o endereço antes de confirmar a solicitação.',
            ],
            [
              'Como acompanhar a busca por motorista?',
              'Depois de solicitar, acompanhe o status da busca na tela da viagem.',
            ],
            [
              'Como cancelar uma solicitação?',
              'Abra os detalhes da viagem e toque em Cancelar viagem.',
            ],
            [
              'O que fazer se não encontrar motorista?',
              'Aguarde alguns instantes, confira o local de embarque ou tente solicitar novamente.',
            ],
          ],
        ),
      ),
      _HelpFlowTile(
        icon: Icons.directions_car_outlined,
        title: 'Durante a viagem',
        subtitle: 'Informações sobre o trajeto e a corrida',
        onTap: () => _openHelpFlow(
          context,
          'Durante a viagem',
          'Acompanhe sua viagem com segurança',
          const [
            [
              'Como acompanhar o trajeto?',
              'Acompanhe o deslocamento e o destino pelos detalhes da viagem.',
            ],
            [
              'Como confirmar se estou no veículo certo?',
              'Confira o nome do motorista, modelo, cor e placa antes de embarcar.',
            ],
            [
              'Como compartilhar minha viagem?',
              'Use a opção de compartilhar viagem para enviar os dados do trajeto a uma pessoa de confiança.',
            ],
            [
              'O que fazer em caso de emergência?',
              'Em uma emergência, procure um local seguro e acione os serviços de emergência. Depois, fale com o suporte.',
            ],
            [
              'Como entrar em contato com o motorista?',
              'Use o botão de contato disponível nos detalhes da viagem ativa.',
            ],
          ],
        ),
      ),
      _HelpFlowTile(
        icon: Icons.cancel_outlined,
        title: 'Cancelar uma viagem',
        subtitle: 'Veja quando e como cancelar',
        onTap: () => _openHelpFlow(
          context,
          'Cancelar uma viagem',
          'Saiba como cancelar sua viagem',
          const [
            [
              'Como cancelar antes do motorista chegar?',
              'Abra a viagem ativa, toque em Cancelar viagem e confirme a ação.',
            ],
            [
              'Existe taxa de cancelamento?',
              'Quando aplicável, a informação da taxa será mostrada antes da confirmação.',
            ],
            [
              'Como informar o motivo do cancelamento?',
              'Selecione o motivo apresentado após tocar em Cancelar viagem.',
            ],
            [
              'O que fazer se a viagem foi cancelada pelo motorista?',
              'Você poderá solicitar outra viagem ou falar com o suporte.',
            ],
            [
              'Como contestar uma cobrança de cancelamento?',
              'Abra o suporte e envie os detalhes da cobrança para análise.',
            ],
          ],
        ),
      ),
      _HelpFlowTile(
        icon: Icons.warning_amber_outlined,
        title: 'Problemas na viagem',
        subtitle: 'Relate um problema ou ocorrência',
        onTap: () => _openHelpFlow(
          context,
          'Problemas na viagem',
          'Encontre ajuda para resolver sua viagem',
          const [
            [
              'O motorista não apareceu',
              'Confira o ponto de embarque e tente entrar em contato. Se não resolver, relate o problema ao suporte.',
            ],
            [
              'O motorista tomou um caminho diferente',
              'Registre a ocorrência nos detalhes da viagem e informe o suporte.',
            ],
            [
              'Esqueci um objeto no veículo',
              'Abra o suporte, escolha a viagem e descreva o objeto esquecido.',
            ],
            [
              'Tive um problema durante a viagem',
              'Procure um local seguro e relate o ocorrido pelo suporte.',
            ],
            [
              'Quero denunciar uma situação',
              'Use o suporte para enviar os detalhes da situação e, se possível, anexar arquivos.',
            ],
            [
              'Preciso de ajuda com outra situação',
              'Escolha esta opção para falar com a equipe e explicar o que aconteceu.',
            ],
          ],
        ),
      ),
      _HelpFlowTile(
        icon: Icons.history_outlined,
        title: 'Histórico de viagens',
        subtitle: 'Tire dúvidas sobre suas viagens anteriores',
        onTap: () => _openHelpFlow(
          context,
          'Histórico de viagens',
          'Tire suas dúvidas sobre suas viagens anteriores',
          const [
            [
              'Onde encontro minhas viagens anteriores?',
              'As viagens concluídas ficam disponíveis na aba Viagens, no histórico.',
            ],
            [
              'Como vejo os detalhes de uma viagem?',
              'Toque na viagem desejada para consultar seus detalhes.',
            ],
            [
              'Como consultar o valor cobrado?',
              'O valor aparece nos detalhes da viagem e também no histórico da Carteira.',
            ],
            [
              'Por quanto tempo o histórico fica disponível?',
              'O histórico permanece disponível enquanto a conta estiver ativa, conforme a política do aplicativo.',
            ],
            [
              'O que fazer se uma viagem não aparecer?',
              'Confira a conexão e tente novamente. Se continuar, entre em contato com o suporte.',
            ],
            [
              'Como contestar uma cobrança?',
              'Abra a viagem ou a transação e envie uma solicitação pelo suporte.',
            ],
          ],
        ),
      ),
    ],
  );

  static void _openHelpFlow(
    BuildContext context,
    String title,
    String subtitle,
    List<List<String>> questions,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PassengerHelpFlowPage(
          title: title,
          subtitle: subtitle,
          questions: questions,
        ),
      ),
    );
  }
}

class PassengerHelpFlowPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<List<String>> questions;
  const PassengerHelpFlowPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.questions,
  });
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: title,
    subtitle: subtitle,
    children: [
      for (final item in questions)
        _HelpQuestionCard(question: item[0], answer: item[1]),
    ],
  );
}

class _HelpQuestionCard extends StatelessWidget {
  final String question;
  final String answer;
  const _HelpQuestionCard({required this.question, required this.answer});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    elevation: 0,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Colors.black12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            answer,
            style: const TextStyle(color: Colors.black54, fontSize: 15),
          ),
        ),
      ],
    ),
  );
}

class PassengerAccountSecurity extends StatelessWidget {
  const PassengerAccountSecurity({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Segurança da conta',
    subtitle: 'Proteja sua conta e seus dados',
    children: [
      _HelpFlowTile(
        icon: Icons.lock_outline,
        title: 'Senha',
        subtitle: 'Altere ou recupere sua senha',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerPassword())),
      ),
      _HelpFlowTile(
        icon: Icons.devices_outlined,
        title: 'Dispositivos conectados',
        subtitle: 'Veja onde sua conta está conectada',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const PassengerSubpage(
              title: 'Dispositivos conectados',
              subtitle: 'Veja onde sua conta está conectada',
              children: [],
            ),
          ),
        ),
      ),
      _HelpFlowTile(
        icon: Icons.warning_amber_outlined,
        title: 'Atividade suspeita',
        subtitle: 'Saiba o que fazer em caso de acesso não reconhecido',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const PassengerSubpage(
              title: 'Atividade suspeita',
              subtitle:
                  'Se você não reconhece um acesso, altere sua senha e fale com o suporte.',
              children: [],
            ),
          ),
        ),
      ),
    ],
  );
}

class _HelpFlowTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _HelpFlowTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: green, size: 25),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.black54, fontSize: 15),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        ),
      ),
    ),
  );
}

class PassengerHelpCenter extends StatelessWidget {
  const PassengerHelpCenter({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Central de ajuda',
    subtitle: 'Encontre respostas para suas dúvidas',
    children: [
      const TextField(
        decoration: InputDecoration(
          hintText: 'Busque uma dúvida',
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'Perguntas frequentes',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: darkGreen,
        ),
      ),
      HelpQuestion(
        question: 'Como solicitar uma viagem?',
        answer:
            'Informe o destino na tela inicial, confira a estimativa e toque em Solicitar viagem.',
      ),
      HelpQuestion(
        question: 'Como cancelar uma viagem?',
        answer:
            'Abra os detalhes da viagem ativa e toque em Cancelar viagem. As condições podem variar conforme o andamento da corrida.',
      ),
      HelpQuestion(
        question: 'Como acompanhar o motorista?',
        answer:
            'Depois da confirmação, acompanhe a localização e o status do motorista pelo mapa da viagem.',
      ),
      HelpQuestion(
        question: 'Como funciona o pagamento?',
        answer:
            'O pagamento é processado pela forma escolhida na Carteira e o histórico fica disponível após a viagem.',
      ),
      const SizedBox(height: 16),
      const Text(
        'Categorias',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: darkGreen,
        ),
      ),
      HelpCategory(
        title: 'Viagens e corridas',
        questions: const [
          'Como solicitar uma viagem?',
          'Como cancelar uma viagem?',
          'Como acompanhar o motorista?',
          'O que fazer se o motorista não aparecer?',
        ],
      ),
      HelpCategory(
        title: 'Pagamentos',
        questions: const [
          'Quais formas de pagamento são aceitas?',
          'Como adicionar um cartão?',
          'Como consultar uma cobrança?',
          'Como solicitar reembolso?',
        ],
      ),
      HelpCategory(
        title: 'Conta e perfil',
        questions: const [
          'Como editar meus dados?',
          'Como trocar a senha?',
          'Como alterar telefone ou e-mail?',
          'Como excluir a conta?',
        ],
      ),
      HelpCategory(
        title: 'Segurança',
        questions: const [
          'Como proteger minha conta?',
          'Como funciona a verificação em duas etapas?',
          'O que fazer se eu perder o celular?',
          'Como denunciar uma situação?',
        ],
      ),
    ],
  );
}

class PassengerPaymentHelp extends StatelessWidget {
  const PassengerPaymentHelp({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Pagamentos',
    subtitle: 'Encontre respostas sobre pagamentos e cobranças',
    children: [
      const _HelpQuestionCard(
        question: 'Como adicionar uma forma de pagamento?',
        answer:
            'Acesse a Carteira, escolha Forma de pagamento e siga as instruções para adicionar um cartão ou outra opção disponível.',
      ),
      const _HelpQuestionCard(
        question: 'Por que meu pagamento foi recusado?',
        answer:
            'Confira os dados da forma de pagamento, o limite disponível e se o cartão está válido. Se o problema continuar, tente outra forma de pagamento.',
      ),
      const _HelpQuestionCard(
        question: 'Como consultar uma cobrança?',
        answer:
            'Abra o histórico da viagem ou a Carteira para consultar os detalhes e o valor cobrado.',
      ),
      const _HelpQuestionCard(
        question: 'Como solicitar um reembolso?',
        answer:
            'Abra os detalhes da viagem, entre em contato com o suporte e informe o motivo da solicitação.',
      ),
      const _HelpQuestionCard(
        question: 'O que fazer se fui cobrado duas vezes?',
        answer:
            'Confira se uma das cobranças está apenas pendente. Se as duas forem confirmadas, envie os dados ao suporte para análise.',
      ),
      const _HelpQuestionCard(
        question: 'Como obter o comprovante da viagem?',
        answer:
            'Abra os detalhes da viagem concluída e procure a opção de comprovante.',
      ),
      const _HelpQuestionCard(
        question: 'Outra dúvida sobre pagamento?',
        answer:
            'Fale com o suporte pelo formulário de atendimento e descreva o que aconteceu.',
      ),
    ],
  );
}

class HelpQuestion extends StatelessWidget {
  final String question;
  final String answer;
  const HelpQuestion({super.key, required this.question, required this.answer});
  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(question, style: const TextStyle(fontSize: 16)),
    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    children: [
      Text(answer, style: const TextStyle(color: Colors.black54, fontSize: 15)),
    ],
  );
}

class HelpCategory extends StatelessWidget {
  final String title;
  final List<String> questions;
  const HelpCategory({super.key, required this.title, required this.questions});
  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
    children: [
      for (final question in questions)
        ListTile(
          dense: true,
          title: Text(question),
          trailing: const Icon(Icons.chevron_right, color: Colors.black45),
          onTap: () {},
        ),
    ],
  );
}

class PassengerSettings extends StatelessWidget {
  const PassengerSettings({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Configurações',
    subtitle: 'Personalize sua experiência no eMove',
    children: [
      SecurityTile(
        icon: Icons.tune,
        title: 'Preferências do app',
        subtitle: 'Escolha como o aplicativo funciona',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PassengerAppPreferences()),
        ),
      ),
      SecurityTile(
        icon: Icons.translate,
        title: 'Idioma',
        subtitle: 'Português (Brasil)',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const PassengerChoicePage(
              title: 'Idioma',
              subtitle: 'Escolha o idioma do aplicativo',
              options: ['Português (Brasil)', 'English', 'Español'],
            ),
          ),
        ),
      ),
      SecurityTile(
        icon: Icons.palette_outlined,
        title: 'Personalização da interface',
        subtitle: 'Escolha o tema visual do eMove',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const PassengerDataPersonalization(),
          ),
        ),
      ),
      SecurityTile(
        icon: Icons.volume_up_outlined,
        title: 'Sons e vibração',
        subtitle: 'Sons e alertas do aplicativo',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PassengerSoundSettings()),
        ),
      ),
      SecurityTile(
        icon: Icons.info_outline,
        title: 'Sobre o eMove',
        subtitle: 'Versão, termos e informações do app',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerAbout())),
      ),
      TextButton.icon(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Restaurar preferências'),
            content: const Text(
              'Idioma, aparência, sons e preferências do app voltarão aos valores originais.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  for (final key in [
                    'confirm_trip',
                    'show_fare',
                    'suggestions',
                    'data_saver',
                    'selected_language',
                    'selected_theme',
                    'app_sounds',
                    'app_vibration',
                    'trip_sound',
                    'trip_alerts',
                  ]) {
                    await prefs.remove(key);
                  }
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Preferências restauradas.'),
                      ),
                    );
                  }
                },
                child: const Text('Restaurar'),
              ),
            ],
          ),
        ),
        icon: const Icon(Icons.refresh, color: green),
        label: const Text(
          'Restaurar preferências',
          style: TextStyle(color: green, fontSize: 16),
        ),
      ),
      const SizedBox(height: 12),
      TextButton.icon(
        onPressed: () => Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) {
              profileImagePath.value = null;
              SharedPreferences.getInstance().then(
                (prefs) => prefs.remove('profile_image_path'),
              );
              return const SplashScreen();
            },
          ),
          (_) => false,
        ),
        icon: const Icon(Icons.logout, color: Colors.redAccent),
        label: const Text(
          'Sair',
          style: TextStyle(color: Colors.redAccent, fontSize: 16),
        ),
      ),
    ],
  );
}

class PassengerChoicePage extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<String> options;
  const PassengerChoicePage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.options,
  });
  @override
  State<PassengerChoicePage> createState() => _PassengerChoicePageState();
}

class _PassengerChoicePageState extends State<PassengerChoicePage> {
  late String selected = widget.options.first;
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: widget.title,
    subtitle: widget.subtitle,
    children: [
      for (final option in widget.options)
        Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.black12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: selected,
            activeColor: green,
            onChanged: (value) => setState(() => selected = value!),
          ),
        ),
    ],
  );
}

class PassengerSoundSettings extends StatefulWidget {
  const PassengerSoundSettings({super.key});
  @override
  State<PassengerSoundSettings> createState() => _PassengerSoundSettingsState();
}

class _PassengerSoundSettingsState extends State<PassengerSoundSettings> {
  bool sounds = true, vibration = true;
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Sons e vibração',
    subtitle: 'Configure os alertas do aplicativo',
    children: [
      SwitchListTile.adaptive(
        title: const Text('Sons do aplicativo'),
        subtitle: const Text('Reproduzir sons de confirmação e alertas'),
        value: sounds,
        activeColor: green,
        onChanged: (v) => setState(() => sounds = v),
      ),
      SwitchListTile.adaptive(
        title: const Text('Vibração'),
        subtitle: const Text('Vibrar ao receber alertas importantes'),
        value: vibration,
        activeColor: green,
        onChanged: (v) => setState(() => vibration = v),
      ),
    ],
  );
}

class PassengerAbout extends StatelessWidget {
  const PassengerAbout({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Sobre o eMove',
    subtitle: 'Informações do aplicativo',
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE3EAE6)),
        ),
        child: Column(
          children: [
            Image.asset(
              'assets/logo_oficial_transparente.png',
              width: 112,
              height: 42,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 12),
            const Text(
              'VERSÃO 1.0.0',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.6,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Mobilidade inteligente na nossa cidade. O eMove conecta passageiros e motoristas parceiros em Tangará da Serra.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SecurityTile(
        icon: Icons.description_outlined,
        title: 'Termos de uso',
        subtitle: 'Regras do uso do aplicativo',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerTerms())),
      ),
      SecurityTile(
        icon: Icons.privacy_tip_outlined,
        title: 'Política de privacidade',
        subtitle: 'Atualizada em 01/01/2027',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PassengerPrivacyPolicy()),
        ),
      ),
      SecurityTile(
        icon: Icons.headphones_outlined,
        title: 'Suporte',
        subtitle: 'WhatsApp e e-mail',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerSupport())),
      ),
    ],
  );
}

class PassengerTerms extends StatelessWidget {
  const PassengerTerms({super.key});
  static const heading = TextStyle(
    color: green,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );
  static const body = TextStyle(
    color: Colors.black87,
    height: 1.45,
    fontSize: 15,
  );

  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Termos de uso',
    subtitle: 'Condições para utilizar o eMove',
    children: [
      Text('1. Aceitação', style: heading),
      Text(
        'Ao criar uma conta ou utilizar o eMove, você concorda com estes Termos de uso. Caso não concorde, não utilize os serviços do aplicativo.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('2. Uso do aplicativo', style: heading),
      Text(
        'O eMove permite solicitar viagens, acompanhar deslocamentos, consultar informações de pagamento e utilizar recursos relacionados à mobilidade. As funções disponíveis podem variar conforme a região e a etapa do serviço.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('3. Cadastro e segurança', style: heading),
      Text(
        'Você deve fornecer informações verdadeiras, manter seus dados atualizados e proteger o acesso à sua conta. Não compartilhe sua senha ou códigos de segurança.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('4. Pagamentos', style: heading),
      Text(
        'Valores, formas de pagamento e condições serão apresentados antes da confirmação, quando aplicável. Recursos demonstrativos do protótipo não representam cobranças reais.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('5. Conduta', style: heading),
      Text(
        'É proibido utilizar o aplicativo para fraude, ameaças, assédio, atividades ilegais ou qualquer finalidade que prejudique outros usuários, motoristas ou a eMove.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('6. Disponibilidade', style: heading),
      Text(
        'A eMove busca manter o aplicativo disponível e seguro, mas podem ocorrer interrupções para manutenção, atualizações ou por fatores fora do nosso controle.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('7. Alterações', style: heading),
      Text(
        'Estes termos podem ser atualizados para refletir mudanças no aplicativo, nos serviços ou na legislação. Alterações relevantes poderão ser comunicadas no próprio app.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('8. Suporte', style: heading),
      Text(
        'Em caso de dúvida ou problema, utilize o canal de suporte disponível no aplicativo.',
        style: body,
      ),
      SizedBox(height: 16),
      Text(
        'Última atualização: 01/01/2027',
        style: TextStyle(color: Colors.black54, fontSize: 13),
      ),
    ],
  );
}

class PassengerAppPreferences extends StatefulWidget {
  const PassengerAppPreferences({super.key});
  @override
  State<PassengerAppPreferences> createState() =>
      _PassengerAppPreferencesState();
}

class _PassengerAppPreferencesState extends State<PassengerAppPreferences> {
  final values = <String, bool>{
    'confirm_trip': true,
    'show_fare': true,
    'suggestions': true,
    'data_saver': false,
  };
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      for (final key in values.keys) {
        values[key] = prefs.getBool(key) ?? values[key]!;
      }
    });
  }

  Future<void> _set(String key, bool value) async {
    setState(() => values[key] = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _reset() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in values.keys) {
      await prefs.remove(key);
    }
    setState(() {
      values['confirm_trip'] = true;
      values['show_fare'] = true;
      values['suggestions'] = true;
      values['data_saver'] = false;
    });
  }

  Widget _toggle({
    required IconData icon,
    required String title,
    required String subtitle,
    required String key,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    elevation: 0,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Colors.black12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: SwitchListTile.adaptive(
      secondary: Icon(icon, color: green, size: 27),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitle),
      value: values[key]!,
      activeColor: green,
      onChanged: (value) => _set(key, value),
    ),
  );
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Preferências do app',
    subtitle: 'Personalize sua experiência',
    children: [
      _toggle(
        icon: Icons.fact_check_outlined,
        title: 'Confirmação antes de solicitar viagem',
        subtitle: 'Revise os dados antes de confirmar',
        key: 'confirm_trip',
      ),
      _toggle(
        icon: Icons.payments_outlined,
        title: 'Mostrar estimativa de valor',
        subtitle: 'Veja o valor antes de solicitar',
        key: 'show_fare',
      ),
      _toggle(
        icon: Icons.auto_awesome_outlined,
        title: 'Sugestões de destinos',
        subtitle: 'Receba recomendações úteis',
        key: 'suggestions',
      ),
      SecurityTile(
        icon: Icons.location_on_outlined,
        title: 'Locais favoritos',
        subtitle: 'Casa, trabalho e outros endereços',
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Locais favoritos estará disponível nesta etapa.'),
          ),
        ),
      ),
      _toggle(
        icon: Icons.signal_cellular_alt_outlined,
        title: 'Modo economia de dados',
        subtitle: 'Reduza o consumo de internet',
        key: 'data_saver',
      ),
      Center(
        child: TextButton(
          onPressed: _reset,
          child: const Text(
            'Restaurar preferências',
            style: TextStyle(color: green, fontSize: 16),
          ),
        ),
      ),
    ],
  );
}

class PassengerSecurity extends StatelessWidget {
  const PassengerSecurity({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Segurança',
    subtitle: 'Proteja sua conta e controle sua privacidade',
    children: [
      SecurityTile(
        icon: Icons.lock_outline,
        title: 'Senha',
        subtitle: 'Altere sua senha de acesso',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerPassword())),
      ),
      SecurityTile(
        icon: Icons.privacy_tip_outlined,
        title: 'Privacidade',
        subtitle: 'Controle seus dados e permissões',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerPrivacy())),
      ),
      SecurityTile(
        icon: Icons.devices_outlined,
        title: 'Dispositivos conectados',
        subtitle: 'Gerencie os aparelhos com acesso à conta',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerDevices())),
      ),
    ],
  );
}

class PassengerPassword extends StatefulWidget {
  const PassengerPassword({super.key});
  @override
  State<PassengerPassword> createState() => _PassengerPasswordState();
}

class _PassengerPasswordState extends State<PassengerPassword> {
  final current = TextEditingController();
  final next = TextEditingController();
  final confirmation = TextEditingController();
  String? currentError;
  String? nextError;
  String? confirmationError;

  @override
  void dispose() {
    current.dispose();
    next.dispose();
    confirmation.dispose();
    super.dispose();
  }

  void updatePassword() {
    setState(() {
      currentError = current.text.trim().isEmpty || current.text != '12345678'
          ? 'Senha atual incorreta'
          : null;
      nextError = next.text.length < 8
          ? 'A nova senha deve ter pelo menos 8 caracteres'
          : null;
      confirmationError =
          confirmation.text != next.text || confirmation.text.isEmpty
          ? 'As senhas não coincidem'
          : null;
    });
    if (currentError != null || nextError != null || confirmationError != null)
      return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Senha atualizada com sucesso')),
    );
  }

  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Senha',
    subtitle: 'Atualize sua senha de acesso',
    children: [
      SecurityInput(
        controller: current,
        label: 'Senha atual',
        errorText: currentError,
        onChanged: (_) {
          if (currentError != null) setState(() => currentError = null);
        },
      ),
      SecurityInput(
        controller: next,
        label: 'Nova senha',
        errorText: nextError,
        onChanged: (_) {
          if (nextError != null) setState(() => nextError = null);
        },
      ),
      SecurityInput(
        controller: confirmation,
        label: 'Confirmar nova senha',
        errorText: confirmationError,
        onChanged: (_) {
          if (confirmationError != null)
            setState(() => confirmationError = null);
        },
      ),
      const Text(
        'Use pelo menos 8 caracteres, com letras e números.',
        style: TextStyle(color: Colors.black54),
      ),
      const SizedBox(height: 16),
      SecurityButton(label: 'Atualizar senha', onPressed: updatePassword),
    ],
  );
}

class PassengerPrivacy extends StatelessWidget {
  const PassengerPrivacy({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Privacidade',
    subtitle: 'Gerencie como seus dados são usados no app',
    children: [
      SecurityTile(
        icon: Icons.tune,
        title: 'Permissões do aplicativo',
        subtitle: 'Localização, câmera e notificações',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerPermissions())),
      ),
    ],
  );
}

class PassengerDataPersonalization extends StatefulWidget {
  const PassengerDataPersonalization({super.key});
  @override
  State<PassengerDataPersonalization> createState() =>
      _PassengerDataPersonalizationState();
}

class _PassengerDataPersonalizationState
    extends State<PassengerDataPersonalization> {
  bool history = true;
  bool suggestions = true;
  bool diagnostics = true;
  bool improvements = false;

  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Personalização da interface',
    subtitle: 'Escolha como o eMove será exibido',
    children: [
      const Text(
        'Altere o tema visual do aplicativo. A mudança será aplicada em todas as telas.',
        style: TextStyle(color: Colors.black54, height: 1.4),
      ),
      const SizedBox(height: 12),
      _themeOption(
        EmoveThemeVariant.light,
        'Claro',
        'Branco predominante',
        Icons.light_mode_outlined,
      ),
      _themeOption(
        EmoveThemeVariant.dark,
        'Escuro',
        'Fundo escuro e contraste suave',
        Icons.dark_mode_outlined,
      ),
      _themeOption(
        EmoveThemeVariant.deepGreen,
        'Verde profundo',
        'Tema escuro com identidade eMove',
        Icons.eco_outlined,
      ),
    ],
  );

  Widget _themeOption(
    EmoveThemeVariant variant,
    String title,
    String subtitle,
    IconData icon,
  ) => ValueListenableBuilder<EmoveThemeVariant>(
    valueListenable: emoveThemeVariant,
    builder: (_, selected, __) => RadioListTile<EmoveThemeVariant>(
      value: variant,
      groupValue: selected,
      activeColor: green,
      secondary: Icon(icon, color: green),
      title: Text(title),
      subtitle: Text(subtitle),
      onChanged: (value) {
        if (value != null) {
          emoveThemeVariant.value = value;
          SharedPreferences.getInstance().then(
            (prefs) => prefs.setString('emove_theme', value.name),
          );
        }
      },
    ),
  );

  Widget _dataSwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: green,
      secondary: Icon(icon, color: green),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
    ),
  );
}

class PassengerTripHistory extends StatelessWidget {
  const PassengerTripHistory({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Histórico de viagens',
    subtitle: 'Consulte suas viagens anteriores',
    children: [
      const PassengerListTile(
        icon: Icons.directions_car_outlined,
        title: 'Casa → Shopping Ibirapuera',
        subtitle: '20 de jan. de 2025 • R\$ 18,90',
      ),
      const PassengerListTile(
        icon: Icons.directions_car_outlined,
        title: 'Trabalho → Aeroporto',
        subtitle: '19 de jan. de 2025 • R\$ 24,50',
      ),
      const PassengerListTile(
        icon: Icons.directions_car_outlined,
        title: 'Faculdade → Casa',
        subtitle: '18 de jan. de 2025 • R\$ 15,00',
      ),
      const SizedBox(height: 8),
      const Text(
        'O histórico ajuda você a consultar viagens e comprovantes. Alguns registros podem ser mantidos pelo período necessário para segurança, suporte e obrigações legais.',
        style: TextStyle(color: Colors.black54, height: 1.4),
      ),
      const SizedBox(height: 16),
      OutlinedButton(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('O histórico local foi limpo.')),
        ),
        child: const Text('Limpar histórico local'),
      ),
    ],
  );
}

class PassengerPreferenceDetail extends StatefulWidget {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final bool initialValue;
  const PassengerPreferenceDetail.suggestions({super.key})
    : title = 'Sugestões personalizadas',
      subtitle = 'Controle as recomendações do eMove',
      description =
          'Quando ativado, o eMove poderá usar informações de uso para apresentar sugestões de destinos e horários mais relevantes.',
      icon = Icons.auto_awesome_outlined,
      initialValue = true;
  const PassengerPreferenceDetail.diagnostics({super.key})
    : title = 'Dados de diagnóstico',
      subtitle = 'Ajude a melhorar o aplicativo',
      description =
          'Esses dados ajudam a identificar erros e melhorar a estabilidade do eMove. Não incluem mensagens nem dados completos de pagamento.',
      icon = Icons.bug_report_outlined,
      initialValue = true;
  const PassengerPreferenceDetail.improvements({super.key})
    : title = 'Compartilhamento para melhorias',
      subtitle = 'Aperfeiçoe a experiência eMove',
      description =
          'Informações agregadas ou anonimizadas podem ser analisadas para melhorar produtos, telas e serviços.',
      icon = Icons.insights_outlined,
      initialValue = false;
  @override
  State<PassengerPreferenceDetail> createState() =>
      _PassengerPreferenceDetailState();
}

class _PassengerPreferenceDetailState extends State<PassengerPreferenceDetail> {
  late bool value = widget.initialValue;
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: widget.title,
    subtitle: widget.subtitle,
    children: [
      Icon(widget.icon, color: green, size: 54),
      const SizedBox(height: 14),
      Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Colors.black12),
        ),
        child: SwitchListTile.adaptive(
          title: Text(widget.title),
          subtitle: Text(value ? 'Ativado' : 'Desativado'),
          value: value,
          activeColor: green,
          onChanged: (v) => setState(() => value = v),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        widget.description,
        style: const TextStyle(color: Colors.black54, height: 1.45),
      ),
      const SizedBox(height: 20),
      ElevatedButton(
        onPressed: () => ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Preferência salva.'))),
        style: ElevatedButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
        ),
        child: const Text('Salvar preferência'),
      ),
      TextButton(
        onPressed: () => setState(() => value = widget.initialValue),
        child: const Text(
          'Restaurar configuração padrão',
          style: TextStyle(color: green),
        ),
      ),
    ],
  );
}

class PassengerPrivacyPolicy extends StatelessWidget {
  const PassengerPrivacyPolicy({super.key});
  static const heading = TextStyle(
    color: green,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );
  static const body = TextStyle(
    color: Colors.black87,
    height: 1.45,
    fontSize: 15,
  );
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Política de privacidade',
    subtitle: 'Como cuidamos dos seus dados',
    children: [
      Text('Resumo', style: heading),
      Text(
        'A eMove coleta apenas os dados necessários para oferecer viagens, proteger sua conta, processar pagamentos e melhorar o aplicativo.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('Quais dados coletamos', style: heading),
      Text(
        'Podemos coletar nome, telefone, e-mail, localização autorizada, informações de viagens, dados de pagamento processados por empresas especializadas e informações técnicas do aparelho.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('Como usamos seus dados', style: heading),
      Text(
        'Usamos os dados para criar sua conta, permitir viagens, calcular rotas e tarifas, processar pagamentos, enviar alertas, prevenir fraudes e oferecer suporte.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('Localização e notificações', style: heading),
      Text(
        'A localização e as notificações dependem da autorização do sistema do celular. Você pode permitir, negar ou alterar essas permissões nas configurações do aparelho.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('Compartilhamento e segurança', style: heading),
      Text(
        'Não vendemos seus dados. O compartilhamento ocorre somente quando necessário para pagamentos, tecnologia, segurança ou cumprimento de obrigações legais. Adotamos medidas para proteger as informações contra acesso indevido.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('Seus direitos', style: heading),
      Text(
        'Você pode solicitar acesso, correção, exclusão, informações sobre o uso dos dados e revogar permissões concedidas ao aplicativo, respeitadas as limitações legais.',
        style: body,
      ),
      SizedBox(height: 16),
      Text('Alterações e contato', style: heading),
      Text(
        'Esta política poderá ser atualizada. Em caso de dúvidas, fale com o suporte disponível no aplicativo.',
        style: body,
      ),
      SizedBox(height: 22),
      SizedBox(width: double.infinity, child: _PrivacySupportButton()),
    ],
  );
}

class _PrivacySupportButton extends StatelessWidget {
  const _PrivacySupportButton();
  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
    onPressed: () => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const PassengerSupportOptions())),
    icon: const Icon(Icons.support_agent_outlined),
    label: const Text('Falar com o suporte'),
    style: ElevatedButton.styleFrom(
      backgroundColor: green,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
  );
}

class PassengerSupportOptions extends StatelessWidget {
  const PassengerSupportOptions({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Falar com o suporte',
    subtitle: 'Escolha como deseja entrar em contato',
    children: [
      SecurityTile(
        icon: Icons.chat_outlined,
        title: 'WhatsApp',
        subtitle: 'Atendimento rápido pelo WhatsApp',
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('O número do WhatsApp será configurado em breve.'),
          ),
        ),
      ),
      SecurityTile(
        icon: Icons.email_outlined,
        title: 'E-mail',
        subtitle: 'Envie uma mensagem com anexo',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PassengerSupport())),
      ),
    ],
  );
}

class PassengerTwoStep extends StatefulWidget {
  const PassengerTwoStep({super.key});
  @override
  State<PassengerTwoStep> createState() => _PassengerTwoStepState();
}

class _PassengerTwoStepState extends State<PassengerTwoStep> {
  int step = 0;
  String method = 'SMS';
  final code = TextEditingController();
  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  Widget action(String label, VoidCallback onPressed) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: green,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
      ),
      child: Text(label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (step == 0)
      return PassengerSubpage(
        title: 'Verificação em duas etapas',
        subtitle: 'Adicione uma camada extra de proteção',
        children: [
          const Icon(Icons.security_outlined, color: green, size: 72),
          const SizedBox(height: 18),
          const Text(
            'A verificação em duas etapas ajuda a proteger sua conta mesmo que sua senha seja descoberta.',
            style: TextStyle(fontSize: 16, height: 1.45),
          ),
          const SizedBox(height: 24),
          action(
            'Ativar verificação em duas etapas',
            () => setState(() => step = 1),
          ),
        ],
      );
    if (step == 1)
      return PassengerSubpage(
        title: 'Escolher método',
        subtitle: 'Como deseja receber o código?',
        children: [
          RadioListTile(
            value: 'SMS',
            groupValue: method,
            activeColor: green,
            title: const Text('Código por SMS'),
            subtitle: const Text('Enviar para (**) *****-1234'),
            onChanged: (v) => setState(() => method = v!),
          ),
          RadioListTile(
            value: 'E-mail',
            groupValue: method,
            activeColor: green,
            title: const Text('Código por e-mail'),
            subtitle: const Text('Enviar para r****@email.com'),
            onChanged: (v) => setState(() => method = v!),
          ),
          const SizedBox(height: 18),
          action('Continuar', () => setState(() => step = 2)),
        ],
      );
    if (step == 2)
      return PassengerSubpage(
        title: 'Confirmar contato',
        subtitle: 'Confira o destino do código',
        children: [
          Icon(
            method == 'SMS' ? Icons.sms_outlined : Icons.email_outlined,
            color: green,
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            method == 'SMS'
                ? 'Enviaremos um código para (**) *****-1234.'
                : 'Enviaremos um código para r****@email.com.',
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 24),
          action('Enviar código', () => setState(() => step = 3)),
        ],
      );
    if (step == 3)
      return PassengerSubpage(
        title: 'Digitar código',
        subtitle: 'Informe o código de 6 dígitos',
        children: [
          TextField(
            controller: code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              labelText: 'Código de verificação',
              border: OutlineInputBorder(),
            ),
          ),
          const Text(
            'Digite o código de 6 dígitos enviado para seu telefone.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 16),
          action(
            'Verificar código',
            () => code.text.length == 6
                ? setState(() => step = 4)
                : ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Digite os 6 dígitos.')),
                  ),
          ),
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Novo código enviado na simulação.'),
              ),
            ),
            child: const Text(
              'Reenviar código',
              style: TextStyle(color: green),
            ),
          ),
        ],
      );
    if (step == 4)
      return PassengerSubpage(
        title: 'Verificação concluída',
        subtitle: 'Sua conta está mais protegida',
        children: [
          const Icon(Icons.verified_user_outlined, color: green, size: 76),
          const SizedBox(height: 16),
          const Text(
            'A verificação em duas etapas foi ativada com sucesso.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, height: 1.4),
          ),
          const SizedBox(height: 24),
          action('Continuar', () => setState(() => step = 5)),
        ],
      );
    if (step == 5)
      return PassengerSubpage(
        title: 'Códigos de recuperação',
        subtitle: 'Guarde estes códigos em local seguro',
        children: [
          const Text(
            'Use um código reserva caso não consiga acessar seu SMS ou e-mail.',
            style: TextStyle(height: 1.4),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F8EC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'EMV-4821\nKQZ-7390\nRTP-1056\nNLC-8642',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                letterSpacing: 2,
                height: 1.8,
                color: darkGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          action(
            'Copiar códigos',
            () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Códigos copiados na simulação.')),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => step = 6),
            child: const Text(
              'Gerenciar proteção',
              style: TextStyle(color: green),
            ),
          ),
        ],
      );
    return PassengerSubpage(
      title: 'Gerenciar proteção',
      subtitle: 'Controle sua verificação em duas etapas',
      children: [
        SecurityTile(
          icon: Icons.swap_horiz,
          title: 'Alterar método',
          subtitle: 'Trocar SMS por e-mail ou vice-versa',
          onTap: () => setState(() => step = 1),
        ),
        SecurityTile(
          icon: Icons.refresh,
          title: 'Gerar novos códigos',
          subtitle: 'Substituir os códigos de recuperação',
          onTap: () => setState(() => step = 5),
        ),
        SecurityTile(
          icon: Icons.lock_open_outlined,
          title: 'Desativar verificação',
          subtitle: 'Remover a proteção adicional da conta',
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Desativação disponível após confirmação.'),
            ),
          ),
        ),
      ],
    );
  }
}

class PassengerDevices extends StatelessWidget {
  const PassengerDevices({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Dispositivos conectados',
    subtitle: 'Revise onde sua conta está conectada',
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE7F8EC),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: green,
              child: Icon(Icons.check, color: Colors.white),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Sua conta está segura',
                style: TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'DISPOSITIVO ATIVO',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Colors.black54,
        ),
      ),
      const SizedBox(height: 6),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE3EAE6)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: Color(0xFFE7F8EC),
                  child: Icon(
                    Icons.phone_android_outlined,
                    color: darkGreen,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Samsung Galaxy',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: darkGreen,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'este dispositivo · Android 14',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Atual',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: darkGreen,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 26),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tangará da Serra — MT',
                  style: TextStyle(fontSize: 11.5, color: Colors.black54),
                ),
                Text(
                  'Último acesso hoje, 14:18',
                  style: TextStyle(fontSize: 11.5, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE3EAE6)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          children: [
            Text(
              'Nenhum outro dispositivo conectado',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: darkGreen,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Quando você entrar em outro aparelho, ele aparecerá aqui para você acompanhar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class PassengerPermissionDetail extends StatefulWidget {
  final Permission permission;
  final bool location;
  const PassengerPermissionDetail.location({super.key})
    : permission = Permission.location,
      location = true;
  const PassengerPermissionDetail.notifications({super.key})
    : permission = Permission.notification,
      location = false;
  @override
  State<PassengerPermissionDetail> createState() =>
      _PassengerPermissionDetailState();
}

class _PassengerPermissionDetailState extends State<PassengerPermissionDetail> {
  PermissionStatus? status;
  bool tripAlerts = true;
  bool securityAlerts = true;
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final value = await widget.permission.status;
    if (mounted) setState(() => status = value);
  }

  String get label => status == null || status!.isDenied
      ? 'Não permitida'
      : status!.isPermanentlyDenied
      ? 'Bloqueada'
      : 'Permitida';
  Future<void> _request() async {
    final value = await widget.permission.request();
    if (value.isPermanentlyDenied) await AppSettings.openAppSettings();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: widget.location ? 'Localização' : 'Notificações',
    subtitle: widget.location
        ? 'Controle o acesso à sua localização'
        : 'Controle os alertas do eMove',
    children: [
      SecurityTile(
        icon: widget.location
            ? Icons.location_on_outlined
            : Icons.notifications_none,
        title: widget.location
            ? 'Permissão de localização'
            : 'Permitir notificações',
        subtitle: label,
        onTap: _request,
      ),
      if (widget.location)
        SecurityTile(
          icon: Icons.gps_fixed,
          title: 'Localização precisa',
          subtitle: 'Ajuste essa opção nas configurações do Android',
          onTap: () async {
            await AppSettings.openAppSettings();
          },
        ),
      if (!widget.location) ...[
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Colors.black12),
          ),
          child: SwitchListTile.adaptive(
            secondary: const Icon(Icons.route_outlined, color: green),
            title: const Text('Alertas de viagens'),
            subtitle: const Text('Atualizações sobre suas viagens'),
            value: tripAlerts,
            activeColor: green,
            onChanged: (value) => setState(() => tripAlerts = value),
          ),
        ),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Colors.black12),
          ),
          child: SwitchListTile.adaptive(
            secondary: const Icon(Icons.shield_outlined, color: green),
            title: const Text('Alertas de segurança'),
            subtitle: const Text('Avisos importantes da sua conta'),
            value: securityAlerts,
            activeColor: green,
            onChanged: (value) => setState(() => securityAlerts = value),
          ),
        ),
        SecurityTile(
          icon: Icons.local_offer_outlined,
          title: 'Ofertas e novidades',
          subtitle: 'Novidades do eMove',
          onTap: () {},
        ),
      ],
    ],
  );
}

class PassengerPermissions extends StatefulWidget {
  const PassengerPermissions({super.key});
  @override
  State<PassengerPermissions> createState() => _PassengerPermissionsState();
}

class _PassengerPermissionsState extends State<PassengerPermissions> {
  Map<Permission, PermissionStatus> statuses = {};
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final values = await Future.wait([
      Permission.location.status,
      Permission.camera.status,
      Permission.notification.status,
    ]);
    if (mounted)
      setState(
        () => statuses = {
          Permission.location: values[0],
          Permission.camera: values[1],
          Permission.notification: values[2],
        },
      );
  }

  String _label(Permission permission) {
    final status = statuses[permission];
    if (status == null || status!.isDenied) return 'Não permitida';
    if (status.isPermanentlyDenied) return 'Bloqueada';
    return 'Permitida';
  }

  Future<void> _request(Permission permission) async {
    final status = await permission.request();
    if (status.isPermanentlyDenied) {
      await AppSettings.openAppSettings();
    }
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: 'Permissões do aplicativo',
    subtitle: 'Gerencie o acesso do eMove aos recursos do aparelho',
    children: [
      SecurityTile(
        icon: Icons.location_on_outlined,
        title: 'Localização',
        subtitle: _label(Permission.location),
        onTap: () => _request(Permission.location),
      ),
      SecurityTile(
        icon: Icons.camera_alt_outlined,
        title: 'Câmera',
        subtitle: _label(Permission.camera),
        onTap: () => _request(Permission.camera),
      ),
      SecurityTile(
        icon: Icons.notifications_none,
        title: 'Notificações',
        subtitle: _label(Permission.notification),
        onTap: () => _request(Permission.notification),
      ),
      const Text(
        'Se uma permissão estiver bloqueada, o Android abrirá as configurações do eMove.',
        style: TextStyle(color: Colors.black54),
      ),
    ],
  );
}

class PassengerSettingPage extends StatelessWidget {
  final String title;
  final List<String> items;
  const PassengerSettingPage({
    super.key,
    required this.title,
    required this.items,
  });
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    title: title,
    subtitle: 'Gerencie suas preferências no eMove',
    children: [
      for (final item in items)
        SecurityTile(
          icon: Icons.settings_outlined,
          title: item,
          subtitle: 'Toque para alterar ou consultar',
          onTap: () {},
        ),
    ],
  );
}

class PassengerSubpage extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;
  final int selectedIndex;
  final bool allowScroll;
  const PassengerSubpage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.selectedIndex = 3,
    this.allowScroll = true,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Column(
        children: [
          const PassengerHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: allowScroll
                  ? null
                  : const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back, color: darkGreen),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w700,
                            color: darkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 18),
                  ...children,
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class SecurityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const SecurityTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: green, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(subtitle, style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        ),
      ),
    ),
  );
}

class SecurityInput extends StatefulWidget {
  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  const SecurityInput({
    super.key,
    required this.label,
    this.controller,
    this.errorText,
    this.onChanged,
  });
  @override
  State<SecurityInput> createState() => _SecurityInputState();
}

class _SecurityInputState extends State<SecurityInput> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      obscureText: hidden,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline, color: green),
        suffixIcon: IconButton(
          tooltip: hidden ? 'Mostrar senha' : 'Ocultar senha',
          onPressed: () => setState(() => hidden = !hidden),
          icon: Icon(
            hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
        errorText: widget.errorText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

class SecurityButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const SecurityButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}

class PassengerPersonalData extends StatefulWidget {
  const PassengerPersonalData({super.key});

  @override
  State<PassengerPersonalData> createState() => _PassengerPersonalDataState();
}

class _PassengerPersonalDataState extends State<PassengerPersonalData> {
  final Map<String, String> _data = {
    'Nome completo': '',
    'Telefone': '',
    'E-mail': '',
    'CPF': '',
    'Data de nascimento': '',
    'Endereço': '',
  };

  Future<void> _editField(String title) async {
    final controller = TextEditingController(text: _data[title]);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: title,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => Navigator.of(context).pop(controller.text.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.isNotEmpty)
      setState(() => _data[title] = result);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Material(
        color: Colors.white,
        child: Column(
          children: [
            const PassengerHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Voltar',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: darkGreen,
                            size: 28,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Dados pessoais',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: darkGreen,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    PersonalDataTile(
                      icon: Icons.person_outline,
                      title: 'Nome completo',
                      value: _data['Nome completo']!,
                      onSaved: (value) =>
                          setState(() => _data['Nome completo'] = value),
                    ),
                    PersonalDataTile(
                      icon: Icons.phone_outlined,
                      title: 'Telefone',
                      value: _data['Telefone']!,
                      onSaved: (value) =>
                          setState(() => _data['Telefone'] = value),
                    ),
                    PersonalDataTile(
                      icon: Icons.mail_outline,
                      title: 'E-mail',
                      value: _data['E-mail']!,
                      onSaved: (value) =>
                          setState(() => _data['E-mail'] = value),
                    ),
                    PersonalDataTile(
                      icon: Icons.badge_outlined,
                      title: 'CPF',
                      value: _data['CPF']!,
                      onSaved: (value) => setState(() => _data['CPF'] = value),
                    ),
                    PersonalDataTile(
                      icon: Icons.calendar_month_outlined,
                      title: 'Data de nascimento',
                      value: _data['Data de nascimento']!,
                      onSaved: (value) =>
                          setState(() => _data['Data de nascimento'] = value),
                    ),
                    PersonalDataTile(
                      icon: Icons.location_on_outlined,
                      title: 'Endereço',
                      value: _data['Endereço']!,
                      onSaved: (value) =>
                          setState(() => _data['Endereço'] = value),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: ElevatedButton(
                        onPressed: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Dados pessoais salvos.'),
                              ),
                            ),
                        child: const Text('Salvar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(150, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class PassengerPageFrame extends StatelessWidget {
  final String title;
  final Widget child;
  final bool showBackButton;
  const PassengerPageFrame({
    super.key,
    required this.title,
    required this.child,
    this.showBackButton = true,
  });
  @override
  Widget build(BuildContext context) => ColoredBox(
    // A lista de viagens usa o fundo principal do tema, sem o antigo
    // preenchimento verde-claro aplicado aos cards.
    color: Theme.of(context).scaffoldBackgroundColor,
    child: SafeArea(
      bottom: true,
      child: Column(
        children: [
          const PassengerHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                22,
                18,
                22,
                54 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showBackButton)
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Voltar',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back, color: darkGreen),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: darkGreen,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.none,
                                ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: darkGreen,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none,
                          ),
                    ),
                  const SizedBox(height: 18),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class PassengerHeader extends StatelessWidget {
  const PassengerHeader({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Container(
      height: 72,
      color: Colors.white,
      alignment: Alignment.center,
      child: SizedBox(
        width: 180,
        height: 42,
        child: Image.asset(
          'assets/logo_oficial_transparente.png',
          fit: BoxFit.contain,
        ),
      ),
    ),
  );
}

class PassengerCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const PassengerCard({super.key, required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFF2F5F3),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(icon, color: darkGreen),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(fontSize: 17, color: Colors.black54)),
      ],
    ),
  );
}

class PassengerListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;
  final bool bordered;
  final IconData? statusIcon;
  final Color? statusColor;
  const PassengerListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.iconColor,
    this.bordered = true,
    this.statusIcon,
    this.statusColor,
  });
  @override
  Widget build(BuildContext context) {
    const savedTitles = {
      'Casa',
      'Trabalho',
      'Casa da família',
      'Faculdade',
      'Supermercado',
      'Academia',
      'Casa da mãe',
      'Parque central',
      'Aeroporto',
      'Restaurante favorito',
      'Hospital',
    };
    final effectiveOnTap =
        onTap ??
        (savedTitles.contains(title)
            ? () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      RideConfirmationScreen(title: title, address: subtitle),
                ),
              )
            : null);
    return GestureDetector(
      onTap: effectiveOnTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: bordered
            ? BoxDecoration(
                border: Border.all(color: Colors.black12),
                borderRadius: BorderRadius.circular(16),
              )
            : const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.black12)),
              ),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? green),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            ),
            if (statusIcon != null)
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: statusColor ?? green,
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: Colors.white, size: 13),
              ),
            Builder(
              builder: (context) {
                const savedTitles = {
                  'Casa',
                  'Trabalho',
                  'Casa da família',
                  'Faculdade',
                  'Supermercado',
                  'Academia',
                  'Casa da mãe',
                  'Parque central',
                  'Aeroporto',
                  'Restaurante favorito',
                  'Hospital',
                };
                if (!savedTitles.contains(title)) {
                  return const Icon(Icons.chevron_right, color: Colors.black45);
                }
                return GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SavedLocationEditScreen(
                        title: title,
                        address: subtitle,
                      ),
                    ),
                  ),
                  child: const Icon(Icons.edit_outlined, color: darkGreen),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class PersonalDataTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String value;
  final ValueChanged<String> onSaved;
  const PersonalDataTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onSaved,
  });
  @override
  State<PersonalDataTile> createState() => _PersonalDataTileState();
}

class _PersonalDataTileState extends State<PersonalDataTile> {
  late final TextEditingController controller = TextEditingController(
    text: widget.value,
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.black12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(widget.icon, color: green, size: 25),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: _keyboardType,
            inputFormatters: _formatters,
            onChanged: widget.onSaved,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              labelText: widget.title,
              labelStyle: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w400,
              ),
              floatingLabelStyle: const TextStyle(
                fontSize: 15,
                color: darkGreen,
                fontWeight: FontWeight.w400,
              ),
              hintText: _hint,
              errorText: _error,
              suffixIcon: _isValid
                  ? const Icon(Icons.check_circle, color: green)
                  : null,
              isDense: true,
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    ),
  );

  TextInputType get _keyboardType {
    if (widget.title == 'E-mail') return TextInputType.emailAddress;
    if (widget.title == 'Telefone' ||
        widget.title == 'CPF' ||
        widget.title == 'Data de nascimento')
      return TextInputType.number;
    return TextInputType.text;
  }

  List<TextInputFormatter> get _formatters {
    if (widget.title == 'Telefone')
      return [DigitsMaskFormatter(mask: '(##) #####-####')];
    if (widget.title == 'CPF')
      return [DigitsMaskFormatter(mask: '###.###.###-##')];
    if (widget.title == 'Data de nascimento')
      return [DigitsMaskFormatter(mask: '##/##/####')];
    return const [];
  }

  String? get _hint {
    if (widget.title == 'Telefone') return '(00) 00000-0000';
    if (widget.title == 'CPF') return '000.000.000-00';
    if (widget.title == 'Data de nascimento') return 'DD/MM/AAAA';
    return null;
  }

  bool get _isValid {
    final value = controller.text.trim();
    if (value.isEmpty) return false;
    if (widget.title == 'Telefone' || widget.title == 'CPF')
      return value.replaceAll(RegExp(r'\D'), '').length == 11;
    if (widget.title == 'E-mail')
      return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    if (widget.title == 'Data de nascimento') {
      final parts = value.split('/');
      if (parts.length != 3) return false;
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day == null || month == null || year == null) return false;
      final date = DateTime(year, month, day);
      return date.year == year && date.month == month && date.day == day;
    }
    return value.length >= 2;
  }

  String? get _error {
    if (controller.text.isEmpty || _isValid) return null;
    if (widget.title == 'Telefone') return 'Digite um telefone válido';
    if (widget.title == 'CPF') return 'Digite um CPF válido';
    if (widget.title == 'E-mail') return 'Digite um e-mail válido';
    if (widget.title == 'Data de nascimento') return 'Digite uma data válida';
    return 'Preencha este campo';
  }
}

class DigitsMaskFormatter extends TextInputFormatter {
  final String mask;
  DigitsMaskFormatter({required this.mask});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    var index = 0;
    for (final char in mask.split('')) {
      if (char == '#') {
        if (index >= digits.length) break;
        buffer.write(digits[index++]);
      } else {
        if (index < digits.length) buffer.write(char);
      }
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class TripDetailsScreen extends StatelessWidget {
  final String date;
  final String from;
  final String to;
  final TripStatus status;
  const TripDetailsScreen({
    super.key,
    required this.date,
    required this.from,
    required this.to,
    this.status = TripStatus.completed,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      title: const Text('Detalhes da viagem'),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            border: Border.all(color: const Color(0xFFDDE8E2)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.directions_car_outlined, color: green, size: 42),
              const SizedBox(height: 8),
              Text(
                '$from → $to',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: darkGreen,
                ),
              ),
              const Divider(height: 24),
              _receiptLine('Data', date),
              const Divider(height: 1, color: Color(0xFFDDE8E2)),
              _statusLine(
                'Status',
                _tripStatusLabel(status),
                _tripStatusColor(status),
                _tripStatusIcon(status),
              ),
              const Divider(height: 1, color: Color(0xFFDDE8E2)),
              _receiptLine('Pagamento', 'Cartão de crédito •••• 4567'),
              const Divider(height: 1, color: Color(0xFFDDE8E2)),
              _receiptLine('Valor', 'R\$ 18,90'),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _receiptLine(String label, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Flexible(
        flex: 3,
        child: Text(
          label,
          softWrap: true,
          style: const TextStyle(color: Colors.black54, fontSize: 13),
        ),
      ),
      const SizedBox(width: 12),
      Flexible(
        flex: 5,
        child: Text(
          value,
          softWrap: true,
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: darkGreen,
            fontSize: 13,
          ),
        ),
      ),
    ],
  ),
);

Widget _statusLine(String label, String value, Color color, IconData icon) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ),
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 12),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );

class TransactionDetailsScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const TransactionDetailsScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      title: const Text('Detalhes da transação'),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: green, size: 58),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAF9),
                  border: Border.all(color: const Color(0xFFDDE8E2)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/logo_oficial_transparente.png',
                      height: 30,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'COMPROVANTE DE TRANSAÇÃO',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        color: Colors.black54,
                      ),
                    ),
                    const Divider(height: 18),
                    _receiptLine('Descrição', title),
                    const Divider(height: 1, color: Color(0xFFDDE8E2)),
                    _receiptLine('Detalhes', subtitle),
                    const Divider(height: 1, color: Color(0xFFDDE8E2)),
                    _receiptLine('Status', 'Processada com sucesso'),
                    const Divider(height: 1, color: Color(0xFFDDE8E2)),
                    _receiptLine('Segurança', 'Transação protegida pelo eMove'),
                    const Divider(height: 18),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Obrigado por usar o eMove.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _transactionListItem(
  BuildContext context,
  IconData icon,
  String title,
  String subtitle,
) => Column(
  children: [
    PassengerListTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      bordered: false,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TransactionDetailsScreen(
            title: title,
            subtitle: subtitle,
            icon: icon,
          ),
        ),
      ),
    ),
  ],
);

class AllTransactionsScreen extends StatelessWidget {
  const AllTransactionsScreen({super.key});
  @override
  Widget build(BuildContext context) => PassengerSubpage(
    selectedIndex: 2,
    title: 'Todas as transações',
    subtitle: 'Histórico completo das suas movimentações.',
    children: [
      _transactionListItem(
        context,
        Icons.directions_car_outlined,
        'Viagem',
        '05/12/2026  •  R\$ 18,90',
      ),
      _transactionListItem(
        context,
        Icons.add_card_outlined,
        'Recarga de saldo',
        '03/12/2026  •  R\$ 50,00',
      ),
      _transactionListItem(
        context,
        Icons.account_balance_wallet_outlined,
        'Saldo utilizado',
        '01/12/2026  •  R\$ 12,40',
      ),
      _transactionListItem(
        context,
        Icons.directions_car_outlined,
        'Viagem',
        '28/11/2026  •  R\$ 22,70',
      ),
    ],
  );
}

enum TripStatus { completed, cancelled, inProgress }

String _tripStatusLabel(TripStatus status) => switch (status) {
  TripStatus.completed => 'Concluída',
  TripStatus.cancelled => 'Cancelada',
  TripStatus.inProgress => 'Em andamento',
};

IconData _tripStatusIcon(TripStatus status) => switch (status) {
  TripStatus.completed => Icons.check,
  TripStatus.cancelled => Icons.close,
  TripStatus.inProgress => Icons.schedule,
};

Color _tripStatusColor(TripStatus status) => switch (status) {
  TripStatus.completed => Colors.green,
  TripStatus.cancelled => Colors.red,
  TripStatus.inProgress => Colors.orange,
};

class TripCard extends StatelessWidget {
  final String date;
  final String from;
  final String to;
  final TripStatus status;
  const TripCard({
    super.key,
    required this.date,
    required this.from,
    required this.to,
    this.status = TripStatus.completed,
  });
  @override
  Widget build(BuildContext context) {
    final statusColor = _tripStatusColor(status);
    return Material(
      // Os itens de viagens ficam limpos, sem fundo verde-claro.
      color: Theme.of(context).scaffoldBackgroundColor,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TripDetailsScreen(
              date: date,
              from: from,
              to: to,
              status: status,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.directions_car_outlined,
                    color: green,
                    size: 24,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$from → $to',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          date,
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontSize: 12,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _tripStatusIcon(status),
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE2E7E4)),
            ],
          ),
        ),
      ),
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: darkGreen,
      borderRadius: BorderRadius.circular(18),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saldo eMove',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        SizedBox(height: 7),
        Text(
          'R\$ 50,00',
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class EmoveLogo extends StatelessWidget {
  final double width;
  final double height;
  const EmoveLogo({super.key, this.width = 270, this.height = 60});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: Image.asset(
      'assets/logo_oficial_transparente.png',
      fit: BoxFit.contain,
    ),
  );
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
  );
}

class InputField extends StatelessWidget {
  final String hint;
  final IconData icon;
  final bool obscureText;
  final Widget? suffix;
  final VoidCallback? onTap;
  const InputField({
    super.key,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.suffix,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => TextField(
    onTap: onTap,
    obscureText: obscureText,
    style: const TextStyle(fontSize: 16),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 16),
      prefixIcon: Icon(icon, size: 24, color: Colors.black87),
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: const BorderSide(color: Colors.black45, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: const BorderSide(color: green, width: 2),
      ),
    ),
  );
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: Divider(thickness: 1.2)),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Text(
          'OU',
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      ),
      Expanded(child: Divider(thickness: 1.2)),
    ],
  );
}

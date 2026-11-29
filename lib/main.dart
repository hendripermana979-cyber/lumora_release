import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => CustomizationProvider(),
      child: const LumoraApp(),
    ),
  );
}

// ============================================================================
// 1. STATE MANAGEMENT (BACKGROUND & PROFIL LOKAL)
// ============================================================================
enum HomeBgType { defaultBlack, image, video }
enum CardBgType { liquidGlass, solidDark, image }

class CustomizationProvider extends ChangeNotifier {
  String _userName = 'Creator';
  HomeBgType _homeBgType = HomeBgType.defaultBlack;
  String? _homeBgPath;

  CardBgType _cardBgType = CardBgType.liquidGlass;
  int _cardSolidColorValue = 0xEB1C1C1E;
  String? _cardImagePath;

  String get userName => _userName;
  HomeBgType get homeBgType => _homeBgType;
  String? get homeBgPath => _homeBgPath;
  CardBgType get cardBgType => _cardBgType;
  Color get cardSolidColor => Color(_cardSolidColorValue);
  String? get cardImagePath => _cardImagePath;

  CustomizationProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString('user_name') ?? 'Creator';
    final homeIdx = prefs.getInt('home_bg_type') ?? 0;
    _homeBgType =
        HomeBgType.values[homeIdx.clamp(0, HomeBgType.values.length - 1)];
    _homeBgPath = prefs.getString('home_bg_path');

    final cardIdx = prefs.getInt('card_bg_type') ?? 0;
    _cardBgType =
        CardBgType.values[cardIdx.clamp(0, CardBgType.values.length - 1)];
    _cardSolidColorValue = prefs.getInt('card_solid_color') ?? 0xEB1C1C1E;
    _cardImagePath = prefs.getString('card_image_path');
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name.trim().isEmpty ? 'Creator' : name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _userName);
    notifyListeners();
  }

  Future<void> setHomeBackground(HomeBgType type, String? path) async {
    _homeBgType = type;
    _homeBgPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('home_bg_type', type.index);
    if (path != null) {
      await prefs.setString('home_bg_path', path);
    } else {
      await prefs.remove('home_bg_path');
    }
    notifyListeners();
  }

  Future<void> setCardBackground({
    required CardBgType type,
    int? solidColorValue,
    String? imagePath,
  }) async {
    _cardBgType = type;
    if (solidColorValue != null) _cardSolidColorValue = solidColorValue;
    if (imagePath != null) _cardImagePath = imagePath;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('card_bg_type', type.index);
    await prefs.setInt('card_solid_color', _cardSolidColorValue);
    if (_cardImagePath != null) {
      await prefs.setString('card_image_path', _cardImagePath!);
    }
    notifyListeners();
  }
}

// ============================================================================
// 2. THEME & FUTURISTIC TYPOGRAPHY
// ============================================================================
class LumoraText {
  static TextStyle brand({double size = 22, double spacing = 3.5}) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        letterSpacing: spacing,
        color: Colors.white,
      );

  static TextStyle heading({
    double size = 13,
    Color color = Colors.white,
    double spacing = 1.4,
  }) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: spacing,
        color: color,
      );

  static TextStyle body({
    double size = 12,
    Color color = Colors.white,
  }) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: color,
      );
}

class LumoraApp extends StatelessWidget {
  const LumoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LUMORA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: LumoraText.heading(size: 15),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ============================================================================
// 3. CUSTOM SVG LOGO, TIKTOK ICON & LIQUID GLASS WIDGETS
// ============================================================================
class LumoraLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const LumoraLogo({super.key, this.size = 72, this.showGlow = true});

  static const String _svgData = '''
<svg width="120" height="120" viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="glassGrad" x1="15" y1="10" x2="105" y2="110" gradientUnits="userSpaceOnUse">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.95"/>
      <stop offset="50%" stop-color="#FFFFFF" stop-opacity="0.35"/>
      <stop offset="100%" stop-color="#8E8E93" stop-opacity="0.85"/>
    </linearGradient>
    <linearGradient id="innerPane" x1="30" y1="20" x2="90" y2="100" gradientUnits="userSpaceOnUse">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.28"/>
      <stop offset="100%" stop-color="#1C1C1E" stop-opacity="0.6"/>
    </linearGradient>
  </defs>
  <rect x="10" y="10" width="100" height="100" rx="28" fill="url(#innerPane)" stroke="url(#glassGrad)" stroke-width="2"/>
  <path d="M40 30H54V76H84V90H40V30Z" fill="#FFFFFF"/>
  <path d="M54 30L64 38V76H54V30Z" fill="#FFFFFF" fill-opacity="0.35"/>
  <path d="M84 76L90 82V90H84V76Z" fill="#FFFFFF" fill-opacity="0.45"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: showGlow
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2EFFFFFF),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            )
          : null,
      child: SvgPicture.string(_svgData, width: size, height: size),
    );
  }
}

class TikTokSvgIcon extends StatelessWidget {
  final double size;

  const TikTokSvgIcon({super.key, this.size = 20});

  static const String _tiktokSvg = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M16.6 5.82C15.9165 5.03962 15.5397 4.03743 15.54 3H12.45V15.4C12.4262 16.071 12.1429 16.7066 11.6598 17.1729C11.1767 17.6392 10.5316 17.8998 9.86 17.9C8.44 17.9 7.26 16.74 7.26 15.3C7.26 13.58 8.92 12.29 10.63 12.82V9.66C7.18 9.2 4.16 11.88 4.16 15.3C4.16 18.63 6.92 21 9.85 21C12.99 21 15.54 18.45 15.54 15.3V9.01C16.793 9.90985 18.2974 10.3926 19.84 10.39V7.3C19.84 7.3 17.96 7.39 16.6 5.82Z" fill="#000000"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(_tiktokSvg, width: size, height: size);
  }
}

class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final DecorationImage? backgroundImage;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blurSigma = 18,
    this.tintColor,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x73000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              image: backgroundImage,
              color: tintColor ?? const Color(0x6B000000),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: const Color(0x38FFFFFF),
                width: 1.0,
              ),
              gradient: backgroundImage == null && tintColor == null
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0x24FFFFFF),
                        Color(0x08FFFFFF),
                        Color(0x73000000),
                      ],
                    )
                  : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class LiquidGlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const LiquidGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: CupertinoIcons.house_fill, label: 'Beranda'),
      (icon: CupertinoIcons.square_stack_3d_up_fill, label: 'Project'),
      (icon: CupertinoIcons.person_crop_circle_fill, label: 'Profil'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: const [
            BoxShadow(
              color: Color(0x8C000000),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0x73000000),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: const Color(0x33FFFFFF),
                  width: 1,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 340),
                        curve: Curves.easeOutBack,
                        left: currentIndex * itemWidth,
                        top: 0,
                        bottom: 0,
                        width: itemWidth,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            color: const Color(0x29FFFFFF),
                            border: Border.all(
                              color: const Color(0x52FFFFFF),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(items.length, (index) {
                          final isSelected = currentIndex == index;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(index),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      items[index].icon,
                                      size: 20,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF8E8E93),
                                    ),
                                    if (isSelected) ...[
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          items[index].label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: LumoraText.heading(
                                            size: 10,
                                            spacing: 0.6,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 4. SPLASH SCREEN
// ============================================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );

    _scaleAnim = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward().then((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const AuthScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LumoraLogo(size: 92),
                const SizedBox(height: 24),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFF8E8E93),
                      Colors.white,
                      Color(0xFF8E8E93),
                    ],
                  ).createShader(bounds),
                  child: Text('LUMORA',
                      style: LumoraText.brand(size: 30, spacing: 5)),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 160,
                  height: 2.5,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) => LinearProgressIndicator(
                      value: _controller.value,
                      backgroundColor: const Color(0xFF1C1C1E),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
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
}

// ============================================================================
// 5. LOGIN / REGISTER SCREEN
// ============================================================================
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _usernameCtrl.text.trim();
      if (name.isNotEmpty) {
        context.read<CustomizationProvider>().setUserName(name);
      }
      Navigator.of(context).pushReplacement(
        CupertinoPageRoute(builder: (_) => const MainWrapper()),
      );
    }
  }

  void _quickSocialLogin(String providerName) {
    context.read<CustomizationProvider>().setUserName(providerName);
    Navigator.of(context).pushReplacement(
      CupertinoPageRoute(builder: (_) => const MainWrapper()),
    );
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const LumoraLogo(size: 64),
                const SizedBox(height: 14),
                Text('LUMORA', style: LumoraText.brand(size: 24)),
                const SizedBox(height: 26),
                LiquidGlassContainer(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _isLogin ? 'MASUK AKUN' : 'DAFTAR AKUN',
                          textAlign: TextAlign.center,
                          style: LumoraText.heading(size: 14),
                        ),
                        const SizedBox(height: 20),
                        _buildGlassField(
                          controller: _usernameCtrl,
                          label: 'Nama Pengguna',
                          icon: CupertinoIcons.person,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama pengguna wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _buildGlassField(
                          controller: _emailCtrl,
                          label: 'Email',
                          icon: CupertinoIcons.mail,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Masukkan email valid'
                              : null,
                          ),
                        const SizedBox(height: 14),
                        _buildGlassField(
                          controller: _passwordCtrl,
                          label: 'Kata Sandi (8 Digit)',
                          icon: CupertinoIcons.lock,
                          obscureText: _obscurePassword,
                          suffix: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? CupertinoIcons.eye_slash
                                  : CupertinoIcons.eye,
                              color: const Color(0xFF8E8E93),
                              size: 18,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: (v) => (v == null || v.length != 8)
                              ? 'Kata sandi wajib tepat 8 digit'
                              : null,
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            _isLogin ? 'MASUK' : 'DAFTAR',
                            style: LumoraText.heading(
                              size: 13,
                              color: Colors.black,
                              ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Row(
                          children: [
                            Expanded(child: Divider(color: Color(0xFF2C2C2E))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                'ATAU LANJUTKAN DENGAN',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF8E8E93),
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: Color(0xFF2C2C2E))),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _socialButton(
                                label: 'Google',
                                icon: CupertinoIcons.globe,
                                onTap: () => _quickSocialLogin('Google User'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _socialButton(
                                label: 'Gmail',
                                icon: CupertinoIcons.envelope_fill,
                                onTap: () => _quickSocialLogin('Gmail User'),
                                ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: () => setState(() => _isLogin = !_isLogin),
                  child: RichText(
                    text: TextSpan(
                      style: LumoraText.body(
                        size: 12,
                        color: const Color(0xFF8E8E93),
                      ),
                      children: [
                        TextSpan(
                          text: _isLogin
                              ? 'Belum punya akun? '
                              : 'Sudah punya akun? ',
                        ),
                        TextSpan(
                          text: _isLogin ? 'Daftar' : 'Masuk',
                          style: const TextStyle(
                            color: Colors.white,
                            decoration: TextDecoration.underline,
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
      ),
    );
  }

  Widget _buildGlassField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    Widget? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 13, color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF8E8E93)),
        prefixIcon: Icon(icon, size: 18, color: Colors.white70),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xB31C1C1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x26FFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x26FFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white, width: 1.2),
        ),
      ),
    );
  }

  Widget _socialButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: Colors.white),
      label: Text(label, style: LumoraText.heading(size: 11)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 13),
        side: const BorderSide(color: Color(0x40FFFFFF)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

// ============================================================================
// 6. MAIN WRAPPER (FLOATING LIQUID GLASS NAVBAR)
// ============================================================================
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      _buildInfoTab(
        icon: CupertinoIcons.square_stack_3d_up,
        title: 'PROJECT TERSIMPAN',
        subtitle: 'Semua hasil render 4K & Ultra HDR akan tersimpan di sini.',
      ),
      _buildInfoTab(
        icon: CupertinoIcons.person_crop_circle,
        title: 'PROFIL LUMORA',
        subtitle: 'AI Neural Upscaler • Mode Monokrom iOS 18+',
      ),
    ];
    
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.black,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: LiquidGlassNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _buildInfoTab({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LiquidGlassContainer(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 16),
              Text(title,
                  textAlign: TextAlign.center,
                  style: LumoraText.heading(size: 14)),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0xFF8E8E93)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. HOME SCREEN (DYNAMIC BACKGROUND + WELCOME CARD + DEMO + FAB)
// ============================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  VideoPlayerController? _videoController;
  String? _loadedVideoPath;
  double _demoSlider = 0.5;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _syncVideoController(CustomizationProvider provider) {
    if (provider.homeBgType == HomeBgType.video &&
        provider.homeBgPath != null &&
        File(provider.homeBgPath!).existsSync()) {
      if (_loadedVideoPath != provider.homeBgPath) {
        _videoController?.dispose();
        _loadedVideoPath = provider.homeBgPath;
        _videoController =
            VideoPlayerController.file(File(provider.homeBgPath!))
              ..initialize().then((_) {
                if (!mounted) return;
                _videoController!
                  ..setLooping(true)
                  ..setVolume(0)
                  ..play();
                setState(() {});
              });
      }
    } else if (_videoController != null) {
      _videoController?.dispose();
      _videoController = null;
      _loadedVideoPath = null;
    }
  }

  Future<void> _pickMediaAndOpenEditor(String aspectRatioLabel) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (!mounted || file == null) return;

    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => EditorScreen(
          mediaPath: file.path,
          aspectRatioLabel: aspectRatioLabel,
        ),
      ),
    );
  }

  void _showProjectSizeSheet() {
    final presets = [
      (
        title: 'YouTube',
        ratio: '16:9 • 3840x2160',
        icon: CupertinoIcons.play_rectangle
      ),
      (
        title: 'TikTok',
        ratio: '9:16 • 1080x1920',
        icon: CupertinoIcons.device_phone_portrait
      ),
      (
        title: 'Instagram',
        ratio: '4:5 • 1080x1350',
        icon: CupertinoIcons.camera
        ),
      (
        title: 'Custom Size',
        ratio: 'Bebas / Original',
        icon: CupertinoIcons.slider_horizontal_3
      ),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: LiquidGlassContainer(
          borderRadius: 28,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white30,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              Text('PILIH UKURAN PROJECT', style: LumoraText.heading(size: 13)),
              const SizedBox(height: 16),
              ...presets.map(
                (item) => ListTile(
                  leading: Icon(item.icon, color: Colors.white),
                  title: Text(item.title, style: LumoraText.heading(size: 12)),
                  subtitle: Text(
                    item.ratio,
                    style:
                        const TextStyle(fontSize: 11, color: Color(0xFF8E8E93)),
                  ),
                  trailing: const Icon(
                    CupertinoIcons.chevron_right,
                    size: 16,
                    color: Colors.white70,
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickMediaAndOpenEditor(item.title);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  } 
        
  void _showHamburgerMenu() {
    final menuItems = [
      (title: 'Pengaturan', icon: CupertinoIcons.settings, action: 'settings'),
      (
        title: 'Tentang Aplikasi',
        icon: CupertinoIcons.info_circle,
        action: 'about'
      ),
      (title: 'Cara Menggunakan', icon: CupertinoIcons.book, action: 'guide'),
      (
        title: 'Bantuan',
        icon: CupertinoIcons.question_circle,
        action: 'help'
      ),
      (title: 'Privasi', icon: CupertinoIcons.shield, action: 'privacy'),
      (title: 'Rate App', icon: CupertinoIcons.star, action: 'rate'),
      (title: 'Logout', icon: CupertinoIcons.square_arrow_right, action: 'logout'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 40, 16, 20),
        child: LiquidGlassContainer(
          borderRadius: 28,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: menuItems.map((m) {
              final isLogout = m.action == 'logout';
              return ListTile(
                leading: Icon(
                  m.icon,
                  color: isLogout ? Colors.redAccent : Colors.white,
                ),
                title: Text(
                  m.title,
                  style: LumoraText.heading(
                    size: 12,
                    color: isLogout ? Colors.redAccent : Colors.white,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  if (m.action == 'settings') {
                    Navigator.of(context).push(
                      CupertinoPageRoute(
                          builder: (_) => const SettingsScreen()),
                    );
                  } else if (m.action == 'about') {
                    Navigator.of(context).push(
                      CupertinoPageRoute(
                          builder: (_) => const AboutAppScreen()),
                    );
                  } else if (m.action == 'logout') {
                    Navigator.of(context).pushReplacement(
                      CupertinoPageRoute(builder: (_) => const AuthScreen()),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF1C1C1E),
                        content: Text('Menu ${m.title} dibuka'),
                        ),
                    );
                  }
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customProvider = context.watch<CustomizationProvider>();
    _syncVideoController(customProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: _buildDynamicBackground(customProvider)),
          Positioned.fill(
            child: Container(color: const Color(0x4D000000)),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const LumoraLogo(size: 36, showGlow: false),
                          const SizedBox(width: 10),
                          Text('LUMORA',
                              style: LumoraText.brand(size: 19, spacing: 2.5)),
                        ],
                      ),
                      GestureDetector(
                        onTap: _showHamburgerMenu,
                        child: const LiquidGlassContainer(
                          borderRadius: 16,
                          padding: EdgeInsets.all(10),
                          child: Icon(
                            CupertinoIcons.line_horizontal_3,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _buildWelcomeCard(customProvider),
                  const SizedBox(height: 24),
                  Text(
                    'AI ENGINE PREVIEW',
                    style: LumoraText.heading(size: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  _buildDemoBeforeAfterCard(),
                ],
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: 106,
            child: GestureDetector(
              onTap: _showProjectSizeSheet,
              child: const LiquidGlassContainer(
                borderRadius: 28,
                width: 62,
                height: 62,
                child: Center(
                  child: Icon(CupertinoIcons.add, color: Colors.white, size: 28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicBackground(CustomizationProvider provider) {
    if (provider.homeBgType == HomeBgType.image &&
        provider.homeBgPath != null &&
        File(provider.homeBgPath!).existsSync()) {
      return Image.file(File(provider.homeBgPath!), fit: BoxFit.cover);
    }

    if (provider.homeBgType == HomeBgType.video &&
        _videoController != null &&
        _videoController!.value.isInitialized) {
      return FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _videoController!.value.size.width,
          height: _videoController!.value.size.height,
          child: VideoPlayer(_videoController!),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.4,
          colors: [Color(0xFF1C1C1E), Color(0xFF000000)],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(CustomizationProvider provider) {
    Color? solidTint;
    DecorationImage? bgImage;

    if (provider.cardBgType == CardBgType.solidDark) {
      solidTint = provider.cardSolidColor;
    } else if (provider.cardBgType == CardBgType.image &&
        provider.cardImagePath != null &&
        File(provider.cardImagePath!).existsSync()) {
      bgImage = DecorationImage(
        image: FileImage(File(provider.cardImagePath!)),
        fit: BoxFit.cover,
        colorFilter: const ColorFilter.mode(
          Color(0x73000000),
          BlendMode.darken,
        ),
      );
    }

    return LiquidGlassContainer(
      borderRadius: 26,
      tintColor: solidTint,
      backgroundImage: bgImage,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x24FFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'NEURAL UPSCALER 4.0',
              style: TextStyle(fontSize: 10, letterSpacing: 1.2),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Selamat Datang, ${provider.userName} di LUMORA!',
            style: LumoraText.heading(size: 16, spacing: 0.8),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tingkatkan ketajaman foto & video hingga resolusi Ultra HDR 4K dalam satu sentuhan.',
            style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoBeforeAfterCard() {
    return LiquidGlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          SizedBox(
            height: 210,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final splitX = width * _demoSlider;

                  return GestureDetector(
                    onHorizontalDragUpdate: (details) {
                      setState(() {
                        _demoSlider = (_demoSlider + details.delta.dx / width)
                            .clamp(0.05, 0.95);
                      });
                    },
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF2C2C2E), Colors.white],
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                CupertinoIcons.sparkles,
                                size: 72,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: ClipRect(
                            clipper: _WidthClipper(splitX),
                            child: Container(
                              color: const Color(0xFF141416),
                              child: const Center(
                                child: Icon(
                                  CupertinoIcons.sparkles,
                                  size: 72,
                                  color: Colors.white24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: splitX - 1,
                          top: 0,
                          bottom: 0,
                          child: Container(width: 2, color: Colors.white),
                        ),
                        Positioned(
                          left: splitX - 14,
                          top: 91,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              CupertinoIcons.arrow_left_right,
                              size: 14,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Positioned(top: 10, left: 10, child: _badge('BEFORE')),
                        Positioned(
                            top: 10, right: 10, child: _badge('AFTER • 4K')),
                        ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Geser garis untuk membandingkan detail AI HD',
            style: TextStyle(fontSize: 11, color: Color(0xFF8E8E93)),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xA6000000),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(text, style: LumoraText.heading(size: 9, spacing: 0.6)),
    );
  }
}

class _WidthClipper extends CustomClipper<Rect> {
  final double width;
  _WidthClipper(this.width);

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(_WidthClipper oldClipper) => oldClipper.width != width;
}

// ============================================================================
// 8. SETTINGS SCREEN (KUSTOMISASI BACKGROUND HOME & KARTU)
// ============================================================================
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickHomeImage(BuildContext context) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null && context.mounted) {
      await context
          .read<CustomizationProvider>()
          .setHomeBackground(HomeBgType.image, file.path);
    }
  }

  Future<void> _pickHomeVideo(BuildContext context) async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file != null && context.mounted) {
      await context
          .read<CustomizationProvider>()
          .setHomeBackground(HomeBgType.video, file.path);
    }
  }

  Future<void> _pickHomeVideo(BuildContext context) async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file != null && context.mounted) {
      await context
          .read<CustomizationProvider>()
          .setHomeBackground(HomeBgType.video, file.path);
    }
  }

  Future<void> _pickCardImage(BuildContext context) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null && context.mounted) {
      await context.read<CustomizationProvider>().setCardBackground(
            type: CardBgType.image,
            imagePath: file.path,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomizationProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('PENGATURAN'),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'GANTI BACKGROUND HOME',
            style: LumoraText.heading(size: 11, color: const Color(0xFF8E8E93)),
          ),
          const SizedBox(height: 12),
          LiquidGlassContainer(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(CupertinoIcons.photo, color: Colors.white),
                  title: const Text('Gunakan Gambar (Galeri)',
                      style: TextStyle(fontSize: 13)),
                  trailing: provider.homeBgType == HomeBgType.image
                      ? const Icon(CupertinoIcons.checkmark_alt,
                          color: Colors.white)
                      : null,
                  onTap: () => _pickHomeImage(context),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading:
                      const Icon(CupertinoIcons.videocam, color: Colors.white),
                  title: const Text('Gunakan Video (MP4 Loop)',
                      style: TextStyle(fontSize: 13)),
                  trailing: provider.homeBgType == HomeBgType.video
                      ? const Icon(CupertinoIcons.checkmark_alt,
                          color: Colors.white)
                      : null,
                  onTap: () => _pickHomeVideo(context),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(CupertinoIcons.refresh,
                      color: Color(0xFF8E8E93)),
                  title: const Text('Reset ke Default Hitam',
                      style: TextStyle(fontSize: 13)),
                  onTap: () =>
                      provider.setHomeBackground(HomeBgType.defaultBlack, null),
                          ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'GANTI BACKGROUND KARTU SELAMAT DATANG',
            style: LumoraText.heading(size: 11, color: const Color(0xFF8E8E93)),
          ),
          const SizedBox(height: 12),
          LiquidGlassContainer(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ListTile(
                  leading:
                      const Icon(CupertinoIcons.sparkles, color: Colors.white),
                  title: const Text('Efek Liquid Glass Transparan',
                      style: TextStyle(fontSize: 13)),
                  trailing: provider.cardBgType == CardBgType.liquidGlass
                      ? const Icon(CupertinoIcons.checkmark_alt,
                          color: Colors.white)
                      : null,
                  onTap: () =>
                      provider.setCardBackground(type: CardBgType.liquidGlass),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(CupertinoIcons.square_fill,
                      color: Color(0xFF1C1C1E)),
                  title: const Text('Warna Solid Monokrom (#1C1C1E)',
                      style: TextStyle(fontSize: 13)),
                  trailing: provider.cardBgType == CardBgType.solidDark
                      ? const Icon(CupertinoIcons.checkmark_alt,
                          color: Colors.white)
                      : null,
                  onTap: () => provider.setCardBackground(
                    type: CardBgType.solidDark,
                    solidColorValue: 0xEB1C1C1E,
                  ),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(CupertinoIcons.photo_on_rectangle,
                      color: Colors.white),
                  title: const Text('Gunakan Gambar Kustom',
                      style: TextStyle(fontSize: 13)),
                  trailing: provider.cardBgType == CardBgType.image
                      ? const Icon(CupertinoIcons.checkmark_alt,
                          color: Colors.white)
                      : null,
                  onTap: () => _pickCardImage(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8B. ABOUT APP SCREEN (CREATED BY; DRIK + TIKTOK LINK + VERSI)
// ============================================================================
class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  static final Uri _tiktokUri = Uri.parse(
    'https://www.tiktok.com/@panggil.drikz.aja?_r=1&_t=ZS-9Bm73sQXVxg',
  );

  Future<void> _openTikTok(BuildContext context) async {
    final launched = await launchUrl(
      _tiktokUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF1C1C1E),
          content: Text('Tidak dapat membuka tautan TikTok.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('TENTANG APLIKASI'),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          LiquidGlassContainer(
            borderRadius: 28,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const LumoraLogo(size: 76),
                const SizedBox(height: 16),
                Text('LUMORA',
                    style: LumoraText.brand(size: 24, spacing: 3.5)),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0x1FFFFFFF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    'VERSI 1.0.0 (BUILD 1)',
                    style: LumoraText.heading(size: 10, color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AI Photo & Video HD Enhancer dengan antarmuka iOS 18+ Liquid Glass monokrom hitam-putih.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8E8E93),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LiquidGlassContainer(
            borderRadius: 28,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C1C1E),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Image.asset(
                          'assets/tiktok_avatar.png',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            CupertinoIcons.sparkles,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CREATED BY; DRIK',
                            style: LumoraText.heading(size: 14, spacing: 1),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '@panggil.drikz.aja',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF8E8E93),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => _openTikTok(context),
                  icon: const TikTokSvgIcon(size: 20),
                  label: Text(
                    'FOLLOW AKU TIKTOK AING',
                    style: LumoraText.heading(
                      size: 11,
                      color: Colors.black,
                      spacing: 0.8,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ============================================================================
// 9. EDITOR SCREEN (DRAGGABLE BEFORE-AFTER + 10 MODES + MANUAL SLIDERS)
// ============================================================================
class EditorScreen extends StatefulWidget {
  final String mediaPath;
  final String aspectRatioLabel;

  const EditorScreen({
    super.key,
    required this.mediaPath,
    required this.aspectRatioLabel,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const List<String> _modes = [
    'HD',
    'UHD',
    'AI HD',
    'HDR',
    'HDR+',
    'ULTRA HDR',
    'EXTREME',
    '4K',
    'FILM',
    'GAME',
  ];

  double _sliderPosition = 0.5;
  String _selectedMode = 'AI HD';
  bool _isProcessing = false;

  double _gamma = 1.0;
  double _brightness = 0.0;
  double _darkness = 0.0;

  Future<void> _applyAiMode(String mode) async {
    setState(() {
      _selectedMode = mode;
      _isProcessing = true;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) setState(() => _isProcessing = false);
  }

  void _exportMedia() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1C1C1E),
        content: Text(
            'Hasil $_selectedMode (${widget.aspectRatioLabel}) siap disimpan!'),
      ),
    );
  }

  List<double> _buildEnhancementColorMatrix() {
    final double modeContrast = switch (_selectedMode) {
      'HD' => 1.12,
      'UHD' => 1.18,
      'AI HD' => 1.24,
      'HDR' => 1.28,
      'HDR+' => 1.34,
      'ULTRA HDR' => 1.42,
      'EXTREME' => 1.50,
      '4K' => 1.30,
      'FILM' => 1.20,
      'GAME' => 1.38,
      _ => 1.15,
    };

    final double contrast = modeContrast * _gamma;
    final double offset =
        (_brightness - _darkness) * 120 + (1 - contrast) * 128;

    return <double>[
      contrast, 0, 0, 0, offset,
      0, contrast, 0, 0, offset,
      0, 0, contrast, 0, offset,
      0, 0, 0, 1, 0,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.aspectRatioLabel.toUpperCase()),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.xmark, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: ElevatedButton.icon(
                onPressed: _exportMedia,
                icon: const Icon(CupertinoIcons.arrow_down_to_line, size: 15),
                label: Text(
                  'EKSPOR',
                  style: LumoraText.heading(size: 10, color: Colors.black),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;
                    final splitX = width * _sliderPosition;

                    return GestureDetector(
                      onHorizontalDragUpdate: (details) {
                        setState(() {
                          _sliderPosition =
                              (_sliderPosition + details.delta.dx / width)
                                  .clamp(0.03, 0.97);
                        });
                      },
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ColorFiltered(
                              colorFilter: ColorFilter.matrix(
                                _buildEnhancementColorMatrix(),
                              ),
                              child: Image.file(
                                File(widget.mediaPath),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: ClipRect(
                              clipper: _WidthClipper(splitX),
                              child: Opacity(
                                opacity: 0.85,
                                child: Image.file(
                                  File(widget.mediaPath),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: splitX - 1,
                            top: 0,
                            bottom: 0,
                            child: Container(width: 2, color: Colors.white),
                          ),
                          Positioned(
                            left: splitX - 18,
                            top: (height / 2) - 18,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.black, width: 2),
                              ),
                              child: const Icon(
                                CupertinoIcons.arrow_left_right,
                                size: 16,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Positioned(
                              top: 14, left: 14, child: _labelChip('Before')),
                          Positioned(
                            top: 14,
                            right: 14,
                            child: _labelChip('After • $_selectedMode'),
                          ),
                          if (_isProcessing)
                            Positioned.fill(
                              child: Container(
                                color: Colors.black54,
                                child: const Center(
                                  child: CupertinoActivityIndicator(
                                    radius: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          LiquidGlassContainer(
            borderRadius: 28,
            margin: const EdgeInsets.fromLTRB(14, 4, 14, 18),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _modes.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final mode = _modes[index];
                      final active = mode == _selectedMode;
                      return GestureDetector(
                        onTap: () => _applyAiMode(mode),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                                active ? Colors.white : const Color(0xFF1C1C1E),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active ? Colors.white : Colors.white24,
                            ),
                          ),
                          child: Text(
                            mode,
                            style: LumoraText.heading(
                              size: 10,
                              color: active ? Colors.black : Colors.white,
                              ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                _buildManualSlider(
                  label: 'Gamma',
                  value: _gamma,
                  min: 0.6,
                  max: 1.6,
                  onChanged: (v) => setState(() => _gamma = v),
                ),
                _buildManualSlider(
                  label: 'Pencahayaan',
                  value: _brightness,
                  min: -0.5,
                  max: 0.5,
                  onChanged: (v) => setState(() => _brightness = v),
                ),
                _buildManualSlider(
                  label: 'Kegelapan',
                  value: _darkness,
                  min: 0.0,
                  max: 0.6,
                  onChanged: (v) => setState(() => _darkness = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _labelChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xA6000000),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child:
          Text(text, style: const TextStyle(fontSize: 11, color: Colors.white)),
    );
  }

  Widget _buildManualSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.white,
              inactiveTrackColor: const Color(0xFF2C2C2E),
              thumbColor: Colors.white,
              trackHeight: 2.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(value: value, min: min, max: max, onChanged: onChanged),
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            value.toStringAsFixed(2),
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 10, color: Color(0xFF8E8E93)),
          ),
        ),
      ],
    );
  }
}

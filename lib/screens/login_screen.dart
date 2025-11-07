import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'package:flutter/services.dart' show rootBundle;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool loading = false;
  bool _useWebp = false;
  bool _obscurePassword = true;
  bool _buttonPressed = false;
  bool _hoverEmail = false;
  bool _hoverPassword = false;

  @override
  void initState() {
    super.initState();
    // Try to precache the WebP asset for instant display. If the file doesn't
    // exist, fallback to SVG (SvgPicture loads quickly).
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await rootBundle.load('assets/images/background.webp');
        if (!mounted) return;
        await precacheImage(
          const AssetImage('assets/images/background.webp'),
          context,
        );
        if (!mounted) return;
        setState(() => _useWebp = true);
      } catch (_) {
        // ignore: no-op fallback
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 600;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _useWebp
                ? Image.asset(
                    'assets/images/background.webp',
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                  )
                : SvgPicture.asset(
                    'assets/images/illustration.svg',
                    fit: BoxFit.cover,
                  ),
          ),
          Positioned.fill(
            child: Container(color: const Color.fromRGBO(0, 0, 0, 0.35)),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 700 : 420),
                child: Card(
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            if (isWide)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: const [
                                      Text(
                                        'Recettes Africaines',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "Découvrez et partagez des recettes traditionnelles",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (!isWide)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8.0,
                                        ),
                                        child: SizedBox(
                                          height: 120,
                                          child: Center(
                                            child: AspectRatio(
                                              aspectRatio: 4 / 3,
                                              child: SvgPicture.asset(
                                                'assets/images/illustration.svg',
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    Center(
                                      child: Text(
                                        'Connexion',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 18),

                                    // Email
                                    MouseRegion(
                                      onEnter: (_) {
                                        Future.microtask(() {
                                          if (!mounted) return;
                                          setState(() => _hoverEmail = true);
                                        });
                                      },
                                      onExit: (_) {
                                        Future.microtask(() {
                                          if (!mounted) return;
                                          setState(() => _hoverEmail = false);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color.fromRGBO(
                                            255,
                                            255,
                                            255,
                                            0.92,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withAlpha(8),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: TextFormField(
                                          controller: emailController,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          decoration: InputDecoration(
                                            labelText: 'Adresse e-mail',
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.auto,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  vertical: 16.0,
                                                  horizontal: 12.0,
                                                ),
                                            prefixIcon: Icon(
                                              Icons.email_outlined,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                            suffixIcon: IconButton(
                                              tooltip: 'Effacer',
                                              icon: const Icon(
                                                Icons.clear,
                                                size: 18,
                                              ),
                                              onPressed: () =>
                                                  emailController.clear(),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: _hoverEmail
                                                    ? Theme.of(
                                                        context,
                                                      ).colorScheme.primary
                                                    : Colors.transparent,
                                                width: 1.4,
                                              ),
                                              gapPadding: 6.0,
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                                width: 1.8,
                                              ),
                                              gapPadding: 6.0,
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.error,
                                                width: 1.4,
                                              ),
                                              gapPadding: 6.0,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Veuillez entrer votre email';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),

                                    // Password
                                    MouseRegion(
                                      onEnter: (_) {
                                        Future.microtask(() {
                                          if (!mounted) return;
                                          setState(() => _hoverPassword = true);
                                        });
                                      },
                                      onExit: (_) {
                                        Future.microtask(() {
                                          if (!mounted) return;
                                          setState(
                                            () => _hoverPassword = false,
                                          );
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color.fromRGBO(
                                            255,
                                            255,
                                            255,
                                            0.92,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: TextFormField(
                                          controller: passwordController,
                                          obscureText: _obscurePassword,
                                          decoration: InputDecoration(
                                            labelText: 'Mot de passe',
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.auto,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  vertical: 16.0,
                                                  horizontal: 12.0,
                                                ),
                                            prefixIcon: Icon(
                                              Icons.lock_outline,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                            suffixIcon: IconButton(
                                              tooltip: _obscurePassword
                                                  ? 'Afficher'
                                                  : 'Masquer',
                                              icon: Icon(
                                                _obscurePassword
                                                    ? Icons.visibility
                                                    : Icons.visibility_off,
                                                size: 20,
                                              ),
                                              onPressed: () => setState(
                                                () => _obscurePassword =
                                                    !_obscurePassword,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: _hoverPassword
                                                    ? Theme.of(
                                                        context,
                                                      ).colorScheme.primary
                                                    : Colors.transparent,
                                                width: 1.4,
                                              ),
                                              gapPadding: 6.0,
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                                width: 1.8,
                                              ),
                                              gapPadding: 6.0,
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.error,
                                                width: 1.4,
                                              ),
                                              gapPadding: 6.0,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Veuillez entrer votre mot de passe';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () {
                                          final reduceMotion =
                                              MediaQuery.of(
                                                context,
                                              ).disableAnimations ||
                                              MediaQuery.of(
                                                context,
                                              ).accessibleNavigation;
                                          if (reduceMotion) {
                                            Navigator.of(context).push(
                                              PageRouteBuilder(
                                                pageBuilder:
                                                    (
                                                      context,
                                                      animation,
                                                      secondaryAnimation,
                                                    ) =>
                                                        const ForgotPasswordScreen(),
                                                transitionDuration:
                                                    Duration.zero,
                                                reverseTransitionDuration:
                                                    Duration.zero,
                                              ),
                                            );
                                          } else {
                                            Navigator.of(context).push(
                                              PageRouteBuilder(
                                                pageBuilder:
                                                    (
                                                      context,
                                                      animation,
                                                      secondaryAnimation,
                                                    ) =>
                                                        const ForgotPasswordScreen(),
                                                transitionDuration:
                                                    const Duration(
                                                      milliseconds: 120,
                                                    ),
                                                reverseTransitionDuration:
                                                    const Duration(
                                                      milliseconds: 100,
                                                    ),
                                                transitionsBuilder:
                                                    (
                                                      context,
                                                      animation,
                                                      secondaryAnimation,
                                                      child,
                                                    ) {
                                                      final fade =
                                                          CurvedAnimation(
                                                            parent: animation,
                                                            curve:
                                                                Curves.easeOut,
                                                          );
                                                      return FadeTransition(
                                                        opacity: fade,
                                                        child: child,
                                                      );
                                                    },
                                              ),
                                            );
                                          }
                                        },
                                        child: const Text(
                                          'Mot de passe oublié ?',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    SizedBox(
                                      height: 50,
                                      child: GestureDetector(
                                        onTapDown: (_) => setState(
                                          () => _buttonPressed = true,
                                        ),
                                        onTapUp: (_) => setState(
                                          () => _buttonPressed = false,
                                        ),
                                        onTapCancel: () => setState(
                                          () => _buttonPressed = false,
                                        ),
                                        child: AnimatedScale(
                                          scale: _buttonPressed ? 0.985 : 1.0,
                                          duration: const Duration(
                                            milliseconds: 120,
                                          ),
                                          child: ElevatedButton(
                                            onPressed: loading
                                                ? null
                                                : () async {
                                                    if (_formKey.currentState!
                                                        .validate()) {
                                                      setState(
                                                        () => loading = true,
                                                      );
                                                      final navigator =
                                                          Navigator.of(context);
                                                      final messenger =
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          );
                                                      final success =
                                                          await authProvider
                                                              .login(
                                                                emailController
                                                                    .text,
                                                                passwordController
                                                                    .text,
                                                              );
                                                      if (!mounted) return;
                                                      setState(
                                                        () => loading = false,
                                                      );
                                                      if (success) {
                                                        navigator.pushReplacement(
                                                          MaterialPageRoute(
                                                            builder: (_) =>
                                                                const HomeScreen(),
                                                          ),
                                                        );
                                                      } else {
                                                        messenger.showSnackBar(
                                                          const SnackBar(
                                                            content: Text(
                                                              'Identifiants incorrects, réessayez',
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    }
                                                  },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                              foregroundColor: Theme.of(
                                                context,
                                              ).colorScheme.onPrimary,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              elevation: 6,
                                            ),
                                            child: loading
                                                ? const CircularProgressIndicator()
                                                : Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      const Text(
                                                        'Se connecter',
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Icon(
                                                        Icons.arrow_forward,
                                                        size: 18,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onPrimary
                                                            .withAlpha(
                                                              (0.9 * 255)
                                                                  .round(),
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 12),
                                    Center(
                                      child: Tooltip(
                                        message: "S'inscrire",
                                        child: TextButton(
                                          onPressed: () {
                                            final reduceMotion =
                                                MediaQuery.of(
                                                  context,
                                                ).disableAnimations ||
                                                MediaQuery.of(
                                                  context,
                                                ).accessibleNavigation;
                                            if (reduceMotion) {
                                              // Respect user preference: instant navigation with no animation
                                              Navigator.of(context).push(
                                                PageRouteBuilder(
                                                  pageBuilder:
                                                      (
                                                        context,
                                                        animation,
                                                        secondaryAnimation,
                                                      ) =>
                                                          const RegisterScreen(),
                                                  transitionDuration:
                                                      Duration.zero,
                                                  reverseTransitionDuration:
                                                      Duration.zero,
                                                ),
                                              );
                                            } else {
                                              // Subtle, short fade only — no movement to avoid disturbing vision
                                              Navigator.of(context).push(
                                                PageRouteBuilder(
                                                  pageBuilder:
                                                      (
                                                        context,
                                                        animation,
                                                        secondaryAnimation,
                                                      ) =>
                                                          const RegisterScreen(),
                                                  transitionDuration:
                                                      const Duration(
                                                        milliseconds: 120,
                                                      ),
                                                  reverseTransitionDuration:
                                                      const Duration(
                                                        milliseconds: 100,
                                                      ),
                                                  transitionsBuilder:
                                                      (
                                                        context,
                                                        animation,
                                                        secondaryAnimation,
                                                        child,
                                                      ) {
                                                        final fade =
                                                            CurvedAnimation(
                                                              parent: animation,
                                                              curve: Curves
                                                                  .easeOut,
                                                            );
                                                        return FadeTransition(
                                                          opacity: fade,
                                                          child: child,
                                                        );
                                                      },
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text(
                                            "Pas encore de compte ? S'inscrire",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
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
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'package:flutter/services.dart' show rootBundle;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  bool loading = false;
  bool _useWebp = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _hoverName = false;
  bool _hoverEmail = false;
  bool _hoverPassword = false;

  @override
  void initState() {
    super.initState();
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
      } catch (_) {}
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
                                        'Créer un compte',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "Rejoignez la communauté et partagez vos recettes préférées",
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
                                    const SizedBox(height: 6),

                                    // Name
                                    MouseRegion(
                                      onEnter: (_) {
                                        Future.microtask(() {
                                          if (!mounted) return;
                                          setState(() => _hoverName = true);
                                        });
                                      },
                                      onExit: (_) {
                                        Future.microtask(() {
                                          if (!mounted) return;
                                          setState(() => _hoverName = false);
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
                                          controller: nameController,
                                          decoration: InputDecoration(
                                            labelText: 'Nom complet',
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  vertical: 16.0,
                                                  horizontal: 12.0,
                                                ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: _hoverName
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
                                          ),
                                          validator: (v) =>
                                              (v == null || v.isEmpty)
                                              ? 'Veuillez entrer votre nom'
                                              : null,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),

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
                                          validator: (v) =>
                                              (v == null || v.isEmpty)
                                              ? 'Veuillez entrer votre email'
                                              : null,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),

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
                                          validator: (v) =>
                                              (v == null || v.length < 6)
                                              ? 'Le mot de passe doit contenir au moins 6 caractères'
                                              : null,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    // Confirm password
                                    Container(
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
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: TextFormField(
                                        controller: confirmController,
                                        obscureText: _obscureConfirm,
                                        decoration: InputDecoration(
                                          labelText:
                                              'Confirmer le mot de passe',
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
                                            tooltip: _obscureConfirm
                                                ? 'Afficher'
                                                : 'Masquer',
                                            icon: Icon(
                                              _obscureConfirm
                                                  ? Icons.visibility
                                                  : Icons.visibility_off,
                                              size: 20,
                                            ),
                                            onPressed: () => setState(
                                              () => _obscureConfirm =
                                                  !_obscureConfirm,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color: Colors.transparent,
                                              width: 1.4,
                                            ),
                                            gapPadding: 6.0,
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                              width: 1.8,
                                            ),
                                            gapPadding: 6.0,
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.error,
                                              width: 1.4,
                                            ),
                                            gapPadding: 6.0,
                                          ),
                                        ),
                                        validator: (v) =>
                                            (v == null ||
                                                v != passwordController.text)
                                            ? 'Les mots de passe ne correspondent pas'
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 14),

                                    SizedBox(
                                      height: 50,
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
                                                  final mq = MediaQuery.of(
                                                    context,
                                                  );
                                                  final localTheme = Theme.of(
                                                    context,
                                                  );
                                                  final success =
                                                      await authProvider
                                                          .register(
                                                            nameController.text,
                                                            emailController
                                                                .text,
                                                            passwordController
                                                                .text,
                                                            confirmController
                                                                .text,
                                                          );
                                                  if (!mounted) return;
                                                  setState(
                                                    () => loading = false,
                                                  );
                                                  if (success) {
                                                    final reduceMotion =
                                                        mq.disableAnimations ||
                                                        mq.accessibleNavigation;
                                                    final modalDuration =
                                                        reduceMotion
                                                        ? const Duration(
                                                            milliseconds: 600,
                                                          )
                                                        : const Duration(
                                                            seconds: 4,
                                                          );

                                                    showModalBottomSheet(
                                                      context:
                                                          navigator.context,
                                                      isDismissible: false,
                                                      enableDrag: false,
                                                      backgroundColor: localTheme
                                                          .scaffoldBackgroundColor,
                                                      shape: const RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    16,
                                                                  ),
                                                            ),
                                                      ),
                                                      builder: (ctx) {
                                                        final localReduce =
                                                            MediaQuery.of(
                                                              ctx,
                                                            ).disableAnimations ||
                                                            MediaQuery.of(
                                                              ctx,
                                                            ).accessibleNavigation;
                                                        final animDuration =
                                                            localReduce
                                                            ? const Duration(
                                                                milliseconds:
                                                                    600,
                                                              )
                                                            : const Duration(
                                                                seconds: 4,
                                                              );

                                                        return SizedBox(
                                                          height: 220,
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      24,
                                                                  vertical: 16,
                                                                ),
                                                            child: Column(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              children: [
                                                                TweenAnimationBuilder<
                                                                  double
                                                                >(
                                                                  tween: Tween(
                                                                    begin: 0.7,
                                                                    end: 1.0,
                                                                  ),
                                                                  duration:
                                                                      const Duration(
                                                                        milliseconds:
                                                                            600,
                                                                      ),
                                                                  builder:
                                                                      (
                                                                        c,
                                                                        scale,
                                                                        child,
                                                                      ) => Transform.scale(
                                                                        scale:
                                                                            scale,
                                                                        child:
                                                                            child,
                                                                      ),
                                                                  child: Icon(
                                                                    Icons
                                                                        .check_circle,
                                                                    size: 72,
                                                                    color: Theme.of(ctx)
                                                                        .colorScheme
                                                                        .primary,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                  height: 12,
                                                                ),
                                                                Text(
                                                                  'Félicitations !',
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        20,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Theme.of(ctx)
                                                                        .colorScheme
                                                                        .onSurface,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                  height: 8,
                                                                ),
                                                                Text(
                                                                  'Votre compte a été créé avec succès.',
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  style: TextStyle(
                                                                    color: Theme.of(ctx)
                                                                        .colorScheme
                                                                        .onSurface
                                                                        .withAlpha(179),
                                                                  ),
                                                                ),
                                                                const Spacer(),
                                                                TweenAnimationBuilder<
                                                                  double
                                                                >(
                                                                  tween: Tween(
                                                                    begin: 0.0,
                                                                    end: 1.0,
                                                                  ),
                                                                  duration:
                                                                      animDuration,
                                                                  builder: (c, value, child) => SizedBox(
                                                                    height: 6,
                                                                    child: LinearProgressIndicator(
                                                                      value:
                                                                          value,
                                                                      backgroundColor:
                                                                          Theme.of(
                                                                            ctx,
                                                                          ).colorScheme.primary.withAlpha(
                                                                            46,
                                                                          ),
                                                                      color: Theme.of(
                                                                        ctx,
                                                                      ).colorScheme.primary,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    );

                                                    await Future.delayed(
                                                      modalDuration,
                                                    );
                                                    if (!mounted) return;
                                                    navigator.pop();
                                                    if (!mounted) return;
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
                                                          'Impossible de créer le compte',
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
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          elevation: 6,
                                        ),
                                        child: loading
                                            ? const CircularProgressIndicator()
                                            : const Text('S\'inscrire'),
                                      ),
                                    ),

                                    const SizedBox(height: 12),
                                    Center(
                                      child: TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        child: const Text(
                                          'Déjà un compte ? Se connecter',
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

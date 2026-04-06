import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/core/widgets/circular_reveal_overlay.dart';
import 'package:zpendr/features/onboarding/presentation/widgets/onboarding_background.dart';
import 'package:zpendr/features/onboarding/presentation/widgets/shimmer_button.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen>
    with TickerProviderStateMixin {
  final _nameCtrl = TextEditingController();
  final _btnKey = GlobalKey();

  late final AnimationController _enterCtrl;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _inputFade;
  late final Animation<Offset> _inputSlide;
  late final Animation<double> _btnFade;
  late final Animation<Offset> _btnSlide;

  bool _revealing = false;
  Offset _revealCenter = Offset.zero;

  @override
  void initState() {
    super.initState();

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    final titleCurve = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );
    _titleFade = titleCurve;
    _titleSlide = Tween(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(titleCurve);

    final inputCurve = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.25, 0.65, curve: Curves.easeOutCubic),
    );
    _inputFade = inputCurve;
    _inputSlide = Tween(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(inputCurve);

    final btnCurve = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
    );
    _btnFade = btnCurve;
    _btnSlide = Tween(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(btnCurve);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _enterCtrl.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _shakeInput();
      return;
    }

    final box = Hive.box('settings');
    await box.put('hasCompletedOnboarding', true);
    await box.put('userName', name);

    if (!mounted) return;

    final rb = _btnKey.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null) return;
    final center = rb.localToGlobal(
      Offset(rb.size.width / 2, rb.size.height / 2),
    );

    setState(() {
      _revealing = true;
      _revealCenter = center;
    });
  }

  void _shakeInput() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Please enter your name'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ofSurfaceElevated(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          OnboardingBackground(
            glowPosition: const Alignment(0.0, -0.6),
            glowOpacity: 0.08,
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(colors),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          _buildTitle(theme),
                          const SizedBox(height: 12),
                          _buildSubtitle(theme),
                          const SizedBox(height: 44),
                          _buildInput(theme, colors),
                          const Spacer(),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: MediaQuery.of(context).viewInsets.bottom > 0
                                ? const SizedBox.shrink()
                                : _buildButton(colors),
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_revealing)
            CircularRevealOverlay(
              center: _revealCenter,
              color: AppColors.primary,
              duration: const Duration(milliseconds: 800),
              onComplete: () {
                if (mounted) context.go('/home');
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAppBar(ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: colors.onSurface),
            onPressed: () => context.pop(),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.ofSurfaceElevated(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(ThemeData theme) {
    return SlideTransition(
      position: _titleSlide,
      child: FadeTransition(
        opacity: _titleFade,
        child: Text(
          "What should we\ncall you?",
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle(ThemeData theme) {
    return SlideTransition(
      position: _titleSlide,
      child: FadeTransition(
        opacity: _titleFade,
        child: Text(
          "Let's personalize your experience.",
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.ofTextSecondary(context),
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildInput(ThemeData theme, ColorScheme colors) {
    return SlideTransition(
      position: _inputSlide,
      child: FadeTransition(
        opacity: _inputFade,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.ofSurfaceElevated(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.ofBorder(context).withOpacity(0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
          child: TextField(
            controller: _nameCtrl,
            autofocus: true,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Your awesome name',
              hintStyle: TextStyle(
                color: AppColors.ofTextSecondary(context).withOpacity(0.5),
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              prefixIcon: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.primary.withOpacity(0.6),
                  size: 22,
                ),
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
            ),
            onSubmitted: (_) => _completeOnboarding(),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(ColorScheme colors) {
    return SlideTransition(
      position: _btnSlide,
      child: FadeTransition(
        opacity: _btnFade,
        child: ShimmerButton(
          key: _btnKey,
          label: 'Continue',
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: _completeOnboarding,
        ),
      ),
    );
  }
}

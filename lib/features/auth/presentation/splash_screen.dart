import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_controller.dart';
import '../../../ds/tokens.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authControllerProvider.notifier).init());
  }

  @override
  Widget build(BuildContext context) {
    // Matches the native launch screen exactly: same forest field and the same
    // splash image at the same logical size (flutter_native_splash draws the
    // 1152px asset at 288dp), centred, so the hand-off has no jump. The
    // spinner sits below without moving the mark.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: QColors.light.forest,
      ),
      child: Scaffold(
        backgroundColor: QColors.light.forest,
        body: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset('assets/images/splash_mark.png', width: 288, height: 288),
            Align(
              alignment: Alignment(0, 0.55),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: QColors.light.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

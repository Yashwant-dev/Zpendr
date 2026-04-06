import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'navigation_bar.dart';
import '../../providers/navigation_provider.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isVisible = context.watch<NavigationProvider>().isNavBarVisible;
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            child,
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              left: 0,
              right: 0,
              bottom: (isVisible && !isKeyboardOpen) ? 0 : -150, 
              child: const AppBottomNavBar(),
            ),
          ],
        ),
      ),
    );
  }
}
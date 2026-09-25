import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';

class AuroraScaffold extends StatelessWidget {
  final Widget child;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool isSecondary;
  final bool showAppBar;
  final bool showLeading;
  final Widget? titleWidget;
  final Widget? backButton;
  final String? title;
  final List<Widget> actions;
  final double? titleSpacing;
  const AuroraScaffold({
    super.key,
    required this.child,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.isSecondary = false,
    this.showAppBar = true,
    this.showLeading = true,
    this.title = "",
    this.titleWidget,
    this.actions = const <Widget>[],
    this.backButton,
    this.titleSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: Colors.transparent,
              automaticallyImplyLeading: false,
              leading: showLeading ? backButton ?? const BackButton() : null,
              titleSpacing: titleSpacing,
              title:
                  titleWidget ??
                  Text(
                    title ?? "",
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              actionsPadding: const EdgeInsets.only(right: 10),
              actions: actions,
            )
          : null,
      body: Stack(
        children: [
          if (isSecondary) ...[
            const _AuroraOrb(
              alignment: Alignment(-2.4, -1),
              size: 240,
              color: AuroraColors.cyan,
              opacity: 0.10,
              shadowOpacity: 0.05,
              blurRadius: 120,
              spreadRadius: 60,
            ),
            const _AuroraOrb(
              alignment: Alignment(8, -0.5),
              size: 360,
              color: AuroraColors.purple,
              opacity: 0.1,
              // shadowOpacity: 0,
            ),
            const _AuroraOrb(
              alignment: Alignment(-1, 1),
              size: 360,
              color: AuroraColors.cyanBright,
              opacity: 0.05,
              // shadowOpacity: 0,
            ),
          ] else ...[
            const _AuroraOrb(
              alignment: Alignment(-1.2, -1.2),
              size: 420,
              color: AppColors.cyan,
            ),
            const _AuroraOrb(
              alignment: Alignment(1.25, .95),
              size: 460,
              color: AppColors.violet,
            ),
            const _AuroraOrb(
              alignment: Alignment(1.35, -.25),
              size: 300,
              color: AppColors.pink,
            ),
          ],
          SafeArea(bottom: false, child: child),
        ],
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}

class _AuroraOrb extends StatelessWidget {
  final Alignment alignment;
  final double size;
  final Color color;
  final double opacity;
  final double shadowOpacity;
  final double blurRadius;
  final double spreadRadius;

  const _AuroraOrb({
    required this.alignment,
    required this.size,
    required this.color,
    this.opacity = 0.06,
    this.shadowOpacity = 0.10,
    this.blurRadius = 120,
    this.spreadRadius = 60,
  });
  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: opacity),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: shadowOpacity),
              blurRadius: blurRadius,
              spreadRadius: spreadRadius,
            ),
          ],
        ),
      ),
    ),
  );
}

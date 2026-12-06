import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'buttons.dart';
import 'poster_art.dart';

/// Full-screen page used by Welcome, Sign in, Sign up and Onboarding: an
/// illustrated header (a [PosterArt] scene) with a white sheet (radius 32)
/// sliding up over it, and an optional round back button on the art.
///
/// [artHeight] is the height of the illustration and [sheetTop] where the white
/// sheet starts (the sheet overlaps the art by `artHeight - sheetTop`).
/// The sheet scrolls, so it still works with the keyboard open.
class PosterSheetPage extends StatelessWidget {
  const PosterSheetPage({
    super.key,
    required this.art,
    required this.children,
    this.artHeight = 190,
    this.sheetTop = 150,
    this.onBack,
    this.overlay,
    this.scrim = false,
    this.backgroundColor = AppColors.white,
    this.sheetPadding = const EdgeInsetsDirectional.fromSTEB(24, 26, 24, 24),
  });

  final PosterArtStyle art;
  final double artHeight;
  final double sheetTop;

  /// Content of the white sheet, top to bottom.
  final List<Widget> children;

  /// Shows a round back button on the art when set.
  final VoidCallback? onBack;

  /// Pinned top-start on the art (the Welcome logo).
  final Widget? overlay;

  /// Soft navy fade under the status bar, for white text on bright art.
  final bool scrim;
  final Color backgroundColor;
  final EdgeInsetsGeometry sheetPadding;

  // The wireframes round the sheet at 32.
  static const double _sheetRadius = 32;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: backgroundColor == AppColors.white ? AppColors.nileNavy : backgroundColor,
      body: Stack(
        children: [
          Positioned(top: 0, left: 0, right: 0, height: artHeight, child: PosterArt(style: art)),
          if (scrim)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 110 + top,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x8C0B2A5B), Color(0x000B2A5B)],
                  ),
                ),
              ),
            ),
          if (onBack != null)
            PositionedDirectional(top: top + 18, start: 16, child: BackCircleButton(onPressed: onBack)),
          if (overlay != null) PositionedDirectional(top: top + 22, start: 20, child: overlay!),
          Positioned(
            top: sheetTop,
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: sheetPadding,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

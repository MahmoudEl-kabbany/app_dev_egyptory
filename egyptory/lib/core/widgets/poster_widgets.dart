import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';
import 'arabic_text.dart';
import 'l10n_x.dart';
import 'poster_art.dart';

/// Big uppercase poster title, e.g. "WHERE IN EGYPT NEXT?" (Fig. 1).
/// Bebas Neue in English, Reem Kufi in Arabic.
class PosterTitle extends StatelessWidget {
  const PosterTitle(
    this.text, {
    super.key,
    this.size = 34,
    this.color,
    this.maxLines,
    this.textAlign,
  });

  final String text;
  final double size;
  final Color? color;
  final int? maxLines;
  final TextAlign? textAlign;

  /// With [maxLines] set, a long title (or a large system font) shrinks in
  /// 5% steps, down to 60% of [size], to fit; anything still too long ends
  /// with "…". Without [maxLines] it wraps freely, as before.
  @override
  Widget build(BuildContext context) {
    final upper = AppTextStyles.upper(Localizations.localeOf(context).languageCode, text);
    Text build(TextStyle style) => Text(
          upper,
          maxLines: maxLines,
          textAlign: textAlign,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: style,
        );
    if (maxLines == null) return build(AppTextStyles.poster(context, size: size, color: color));
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      var style = AppTextStyles.poster(context, size: size, color: color);
      if (constraints.hasBoundedWidth) {
        for (var s = size; s >= size * 0.6; s -= size * 0.05) {
          style = AppTextStyles.poster(context, size: s, color: color);
          final painter = TextPainter(
            text: TextSpan(text: upper, style: style),
            maxLines: maxLines,
            textDirection: direction,
            textScaler: scaler,
          )..layout(maxWidth: constraints.maxWidth);
          final fits = !painter.didExceedMaxLines;
          painter.dispose();
          if (fits) break;
        }
      }
      return build(style);
    });
  }
}

/// Poster image, or the illustrated fallback when [image] is null or fails to
/// load. Fills its parent.
class PosterBackdrop extends StatelessWidget {
  const PosterBackdrop({super.key, this.image, required this.art});

  final ImageProvider? image;
  final PosterArtStyle art;

  @override
  Widget build(BuildContext context) {
    if (image == null) return PosterArt(style: art);
    return Image(
      image: image!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => PosterArt(style: art),
    );
  }
}

/// Illustrated poster header used on city / place / plan screens (Fig. 2, 4,
/// 10): full-bleed art, a big white Bebas title bottom-left, a back button
/// top-left and optional [trailing] top-right.
///
/// Pass [image] when the illustration exists; until then it draws the fallback
/// art chosen by [art].
class PosterHeader extends StatelessWidget {
  const PosterHeader({
    super.key,
    required this.title,
    this.titleAr,
    this.subtitle,
    this.image,
    this.height = 220,
    this.trailing,
    this.leading,
    this.bottom,
    this.art = PosterArtStyle.temple,
    this.titleSize = 52,
  });

  final String title;

  /// Arabic title (`nameAr`), drawn under [title] in Reem Kufi.
  final String? titleAr;
  final String? subtitle;
  final ImageProvider? image;
  final double height;

  /// Top-end corner (language toggle, "City logo" pill).
  final Widget? trailing;

  /// Top-start corner, normally a `BackCircleButton`.
  final Widget? leading;

  /// Row under the title (the rating stars on a place page).
  final Widget? bottom;
  final PosterArtStyle art;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PosterBackdrop(image: image, art: art),
          PositionedDirectional(
            start: 20,
            end: 20,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PosterTitle(title, size: titleSize, color: AppColors.white, maxLines: 2),
                if (titleAr != null) ArabicText(titleAr!, display: true, size: titleSize * 0.55, color: AppColors.white),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      subtitle!,
                      style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w800, color: AppColors.white),
                    ),
                  ),
                if (bottom != null) Padding(padding: const EdgeInsets.only(top: 6), child: bottom),
              ],
            ),
          ),
          if (leading != null) PositionedDirectional(top: 16, start: 16, child: leading!),
          if (trailing != null) PositionedDirectional(top: 16, end: 16, child: trailing!),
        ],
      ),
    );
  }
}

/// Image-backed postcard (Fig. 3, 7, 12): rounded art with pills in the
/// corners and an optional dark [footer] bar. Falls back to illustrated art.
class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    this.image,
    this.art = PosterArtStyle.temple,
    this.height = 168,
    this.radius = AppRadius.poster,
    this.topStart,
    this.topEnd,
    this.bottomEnd,
    this.footer,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
  });

  final ImageProvider? image;
  final PosterArtStyle art;
  final double height;
  final double radius;

  /// Corner slots, usually `Pill`s or an `AvatarStack`.
  final Widget? topStart;
  final Widget? topEnd;
  final Widget? bottomEnd;

  /// Bottom bar, usually a [PosterCardFooter].
  final Widget? footer;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  /// The corner slots and the footer sit above the ripple layer, so they would
  /// swallow taps meant for the card. Wrapping them hands those taps to [onTap]
  /// (buttons inside still win their own taps).
  Widget _tappable(Widget child) =>
      onTap == null && onLongPress == null ? child : GestureDetector(onTap: onTap, onLongPress: onLongPress, child: child);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PosterBackdrop(image: image, art: art),
              if (onTap != null || onLongPress != null) Positioned.fill(child: Material(type: MaterialType.transparency, child: InkWell(onTap: onTap, onLongPress: onLongPress))),
              if (topStart != null) PositionedDirectional(top: 12, start: 12, child: _tappable(topStart!)),
              if (topEnd != null) PositionedDirectional(top: 12, end: 12, child: _tappable(topEnd!)),
              if (bottomEnd != null) PositionedDirectional(bottom: 10, end: 12, child: _tappable(bottomEnd!)),
              if (footer != null) PositionedDirectional(start: 0, end: 0, bottom: 0, child: _tappable(footer!)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Translucent navy bar at the bottom of a [PosterCard]: a title and subtitle
/// on one side, [trailing] (buttons or a name) on the other.
class PosterCardFooter extends StatelessWidget {
  const PosterCardFooter({super.key, required this.title, this.subtitle, this.trailing, this.opacity = 0.88});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// 0.88 on postcards (Fig. 3), 0.85 on photo tiles (Fig. 12).
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: AppColors.nileNavy.withValues(alpha: opacity),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.body(lang, size: 15, weight: FontWeight.w800, color: AppColors.white)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.body(lang, size: 12, color: AppColors.borderStrong)),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Tall city poster tile for the "Featured posters" strip (Fig. 1): Arabic
/// name top, big Bebas name bottom. 132 x 196, radius 18.
class CityPosterCard extends StatelessWidget {
  const CityPosterCard({
    super.key,
    required this.name,
    this.secondaryName,
    this.image,
    this.art = PosterArtStyle.pyramids,
    this.width = 132,
    this.height = 196,
    this.darkText = false,
    this.secondaryColor = AppColors.white,
    this.onTap,
  });

  /// Main name, drawn in the headline font (Bebas Neue / Reem Kufi).
  final String name;

  /// The other language's name, small in the top corner.
  final String? secondaryName;
  final ImageProvider? image;
  final PosterArtStyle art;
  final double width;
  final double height;

  /// Navy text instead of white, for light art (Cairo).
  final bool darkText;

  /// Colour of the [secondaryName] (Arabic) at the top. Navy on light art
  /// (Alexandria, Aswan), white on dark art.
  final Color secondaryColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = darkText ? AppColors.nileNavy : AppColors.white;
    return Semantics(
      button: onTap != null,
      label: name,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PosterBackdrop(image: image, art: art),
              if (onTap != null) Positioned.fill(child: Material(type: MaterialType.transparency, child: InkWell(onTap: onTap))),
              if (secondaryName != null)
                PositionedDirectional(
                  top: 10,
                  start: 12,
                  child: ArabicText(secondaryName!, display: true, size: 17 / 0.8, color: secondaryColor),
                ),
              PositionedDirectional(
                bottom: 10,
                start: 12,
                end: 8,
                // Long names (ALEXANDRIA) shrink to fit instead of being cut off.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: PosterTitle(name, size: 34, color: textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section heading ("Days and group", "Places you visited"): 15px w800 navy,
/// with an optional trailing widget.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
            ?action,
          ],
        ),
      );
}

/// Rounded-square thumbnail (Timeline stops 136, photo rows 56, Post-trip rows
/// 46): the photo, or the illustrated art when there is none.
class PosterThumb extends StatelessWidget {
  const PosterThumb({super.key, this.size = 56, this.image, this.art = PosterArtStyle.temple, this.radius});

  final double size;
  final ImageProvider? image;
  final PosterArtStyle art;

  /// Defaults to 12 up to 46px and 14 above, as in the wireframes.
  final double? radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? (size <= 46 ? 12 : 14)),
        child: SizedBox(width: size, height: size, child: PosterBackdrop(image: image, art: art)),
      );
}

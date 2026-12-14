import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'l10n_x.dart';

/// The three avatar colourways in the wireframes.
enum AvatarTone {
  /// Navy circle, gold letter.
  navy(AppColors.nileNavy, AppColors.sunGold),

  /// Lapis circle, white letter.
  lapis(AppColors.lapisBlue, AppColors.white),

  /// Gold circle, navy letter.
  gold(AppColors.sunGold, AppColors.nileNavy);

  const AvatarTone(this.background, this.foreground);
  final Color background;
  final Color foreground;

  /// Cycles navy, lapis, gold so a list of members gets distinct colours.
  static AvatarTone forIndex(int i) => values[i % values.length];
}

/// Circle with the person's initial and a 2px white ring (R, S, O in the
/// wireframes). Sizes seen: 28, 30, 34, 40, 56.
class InitialsAvatar extends StatelessWidget {
  InitialsAvatar(
    String name, {
    super.key,
    this.size = 28,
    this.tone = AvatarTone.navy,
    this.ring = true,
    this.photoUrl,
    this.image,
    this.onTap,
  }) : text = _initial(name),
       _semantic = name;

  /// Shows [text] as is ("+1", "88%").
  const InitialsAvatar.raw(
    this.text, {
    super.key,
    this.size = 28,
    this.tone = AvatarTone.gold,
    this.ring = true,
  }) : photoUrl = null,
       image = null,
       onTap = null,
       _semantic = null;

  final String text;
  final double size;
  final AvatarTone tone;
  final String? photoUrl;
  final ImageProvider? image;
  final VoidCallback? onTap;

  /// 2px white ring that separates overlapping avatars.
  final bool ring;
  final String? _semantic;

  static String _initial(String name) {
    final t = name.trim();
    return t.isEmpty ? '?' : t.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final url = photoUrl?.trim();
    final photo =
        image ?? (url == null || url.isEmpty ? null : NetworkImage(url));
    final initials = Text(
      text,
      maxLines: 1,
      style: AppTextStyles.body(
        context.lang,
        size: (size * 0.39).roundToDouble(),
        weight: FontWeight.w800,
        color: tone.foreground,
      ),
    );
    final avatar = Semantics(
      label: _semantic,
      excludeSemantics: _semantic != null,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tone.background,
          shape: BoxShape.circle,
          border: ring ? Border.all(color: AppColors.white, width: 2) : null,
        ),
        child: photo == null
            ? initials
            : ClipOval(
                child: Image(
                  image: photo,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  frameBuilder: (_, image, frame, _) =>
                      frame == null ? Center(child: initials) : image,
                  errorBuilder: (_, _, _) => Center(child: initials),
                ),
              ),
      ),
    );
    if (onTap == null) return avatar;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: avatar,
    );
  }
}

/// Overlapping member avatars (header "R S O", card corner "M Y +1").
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.names,
    this.photoUrls = const [],
    this.onAvatarTap,
    this.size = 28,
    this.max = 4,
  });

  final List<String> names;
  final List<String?> photoUrls;
  final VoidCallback? Function(int index)? onAvatarTap;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = names.take(max).toList();
    final extra = names.length - shown.length;
    final step = size * 0.71; // 28px avatars overlap by 8px
    final count = shown.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      height: size,
      width: count == 0 ? 0 : size + (count - 1) * step,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            PositionedDirectional(
              start: i * step,
              child: InitialsAvatar(
                shown[i],
                size: size,
                tone: AvatarTone.forIndex(i),
                photoUrl: i < photoUrls.length ? photoUrls[i] : null,
                onTap: onAvatarTap?.call(i),
              ),
            ),
          if (extra > 0)
            PositionedDirectional(
              start: shown.length * step,
              child: InitialsAvatar.raw('+$extra', size: size),
            ),
        ],
      ),
    );
  }
}

/// Corner radii (`docs/DESIGN_SPEC.md` "Shape").
abstract final class AppRadius {
  /// Pills, chips, buttons: fully rounded.
  static const double chip = 999;
  static const double button = 999;

  /// Small tags and stamps (3 to 8).
  static const double tag = 8;

  /// Text fields.
  static const double input = 16;

  /// Standard cards.
  static const double card = 18;

  /// Poster / postcard cards.
  static const double poster = 22;

  /// Hero art blocks and bottom sheets (30).
  static const double hero = 30;
  static const double sheet = 30;
}

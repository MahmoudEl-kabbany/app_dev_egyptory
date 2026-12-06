# Welcome, Sign in, Sign up + logo
Flow: welcome -> sign-in / sign-up (email + password only) -> onboarding (name + role) -> Explore map.
Screens: wireframes/Welcome.png, SignIn.png, SignUp.png, Onboarding.png (HTML in wireframe_sources/). Same tokens as DESIGN_SPEC.md.
Routes: add /welcome (new, first screen for signed-out users, buttons -> /sign-up and /sign-in). /sign-in and /sign-up already exist (Magdy): RESTYLE ONLY, keep their controllers, validation and Firebase logic untouched.
Logo: logo/egyptory_mark_navy.svg (on light), egyptory_mark_white.svg (on dark/navy), wordmark = "EGYPTORY" in Bebas Neue, letter-spacing 2, next to the mark. App icon: launcher_icon.png (full) and launcher_foreground.png (adaptive icon foreground, background color #E8F0FF).
Put SVGs in assets/images/logo/ and render with flutter_svg ONLY if it is already in pubspec; otherwise draw the mark with a CustomPainter / PNG (do not add packages without asking).
Language toggle (EN | عربي) on these screens calls SettingsState.
Missing states to style in the same language: field error text (red-orange text under the field, border changes), loading button (gold with spinner), disabled button.
Onboarding already collects name + role (Traveler | Restaurant owner) in the backbone: restyle it to Onboarding.png. Sign-up has no name or role field.

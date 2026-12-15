# Android: guide for Claude

Kotlin, Jetpack Compose, minSdk 26, compileSdk 37. Two modules:

- `:designsystem`: the Lumen Viae look for Compose, ported from lumenviae-android's `ui/theme` (`Color.kt`, `Type.kt`, `Theme.kt`, `Motion.kt`) with the fonts in `res/font`. Package `org.catholiclibrary.designsystem`.
- `:app`: the app, package `org.catholiclibrary.android`. It depends on `:designsystem` and never writes a colour or font of its own.

Versions in `gradle/libs.versions.toml` match lumenviae-android's; move them together. Compose Unstyled is this app's own.

## Rules

1. Colours only from `LvColors` (theme and fixed: `RubricRed`, `RubricText`); type only from `LvType` / `LvTypography`. No `Color(0x...)` or `FontFamily` outside `:designsystem`.
2. Wrap every screen in `LumenTheme { }`; draw the page on `LvColors.AppGradient`.
3. One filled gold act per screen (on `LvColors.GoldCta`). Ruled rows with `LvColors.GoldBorder` hairlines, not Material cards.
4. Touch targets 48dp. Font scale is capped at `MAX_FONT_SCALE` (1.3, iOS's xLarge); readers may follow to `PLAYER_MAX_FONT_SCALE`.
5. Motion from `Motion`; honour `LocalReduceMotion`.
6. **New controls start from Compose Unstyled** (2.11.0, MIT), which `:designsystem` passes on to `:app`. Use our own component first, Compose Foundation and Material's `Text` second, the kit for behaviour neither has (`UnstyledTextField`, `UnstyledSwitch`, `UnstyledDropdownMenu`, `UnstyledSlider`). Wrap it in `:designsystem` and style it with `LvColors`, `LvType` and `Motion`; copy `SwitchRow.kt`. The kit draws nothing by itself, so an unstyled part is invisible, not merely plain.
   - Sheets: the kit's Drawer. Its `UnstyledModalBottomSheet` is deprecated and goes in 3.0.
   - `Text` exists in both the kit and Material; import Material's.
   - No other Material 3 component in new work. Everything visible should match `docs/screens.md` and the iOS build.
7. Dark only: the window background is the Candlelit ground (`themes.xml`).

## Check

`./gradlew :app:assembleDebug` and `./gradlew test`. Set `JAVA_HOME` to Android Studio's JDK (`/Applications/Android Studio.app/Contents/jbr/Contents/Home`) and `ANDROID_HOME` to `~/Library/Android/sdk`, or put `sdk.dir` in `local.properties`.

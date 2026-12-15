package org.catholiclibrary.designsystem

import android.content.Context
import android.provider.Settings
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.remember
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.dp

/** Material's colours from the chosen theme, for the few Material parts the app draws (sliders, sheets). */
private fun lvColorScheme() = darkColorScheme(
    primary = LvColors.Gold,
    onPrimary = LvColors.Background,
    primaryContainer = LvColors.CardElevated,
    onPrimaryContainer = LvColors.GoldLight,
    secondary = LvColors.GoldLight,
    onSecondary = LvColors.Background,
    tertiary = LvColors.AccentSoft,
    background = LvColors.Background,
    onBackground = LvColors.Cream,
    surface = LvColors.Card,
    onSurface = LvColors.Cream,
    surfaceVariant = LvColors.CardElevated,
    onSurfaceVariant = LvColors.TextSecondary,
    surfaceContainer = LvColors.Card,
    surfaceContainerLow = LvColors.Background,
    surfaceContainerHigh = LvColors.CardElevated,
    outline = LvColors.GoldBorder,
    outlineVariant = LvColors.GoldBorder,
)

val CardShape = RoundedCornerShape(16.dp)

/**
 * The largest font scale honoured. The iOS app caps Dynamic Type at xLarge,
 * about 1.3 times the default; past it the strand's names and the cards'
 * titles no longer fit their frames.
 */
const val MAX_FONT_SCALE = 1.3f

/**
 * How far the Rosary's player follows the phone's font size past [MAX_FONT_SCALE] (iOS `playerMaximum`,
 * accessibility1; Abraham's yes to the larger-text proposal, 10 Nov 2026).
 */
const val PLAYER_MAX_FONT_SCALE = 1.6f

/** The phone's own font scale, before the app's cap, for a page that follows it further ([FollowsPhoneFontScale]). */
val LocalPhoneFontScale = staticCompositionLocalOf { 1f }

/** True where a page follows the phone's text past the app's cap: it makes room as the iOS player does at AX1. */
val LocalLargeText = staticCompositionLocalOf { false }

/** Lets [content] follow the phone's font size past the app's cap, up to [upTo] (iOS `followsPhoneTypeSize`). */
@Composable
fun FollowsPhoneFontScale(upTo: Float, content: @Composable () -> Unit) {
    val phone = LocalPhoneFontScale.current
    val density = LocalDensity.current
    val followed = remember(density, phone, upTo) { Density(density.density, phone.coerceAtMost(upTo)) }
    CompositionLocalProvider(LocalDensity provides followed, LocalLargeText provides (phone > MAX_FONT_SCALE), content = content)
}

/**
 * True when the person has turned animations off (Settings, Accessibility,
 * Remove animations, which sets the animator duration scale to 0): the
 * bead stops breathing and entrances lose their drift, as Reduce Motion
 * does on iOS.
 */
val LocalReduceMotion = staticCompositionLocalOf { false }

fun reduceMotion(context: Context): Boolean =
    Settings.Global.getFloat(context.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) == 0f

@Composable
fun LumenTheme(reduceMotion: Boolean? = null, content: @Composable () -> Unit) {
    val context = LocalContext.current
    val density = LocalDensity.current
    val still = reduceMotion ?: remember(context) { reduceMotion(context) }
    val capped = remember(density) {
        Density(density.density, density.fontScale.coerceAtMost(MAX_FONT_SCALE))
    }
    CompositionLocalProvider(LocalDensity provides capped, LocalReduceMotion provides still, LocalPhoneFontScale provides density.fontScale) {
        MaterialTheme(
            // Read here so the scheme is made again when the theme changes
            colorScheme = lvColorScheme(),
            typography = LvTypography,
            shapes = Shapes(medium = CardShape, large = CardShape),
            content = content,
        )
    }
}

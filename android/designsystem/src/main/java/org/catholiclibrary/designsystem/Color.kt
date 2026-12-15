package org.catholiclibrary.designsystem

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color

/** One theme's colours (ThemePalette). */
data class LvPalette(
    val background: Color,
    val backgroundDeep: Color,
    val card: Color,
    val cardElevated: Color,
    val quote: Color,
    val gold: Color,
    val goldLight: Color,
    val cream: Color,
    val textSecondary: Color,
    val accentSoft: Color,
)

/**
 * The themes chosen under Settings, Appearance (AppTheme in Theme.swift):
 * three dark sanctuaries, Candlelit until another is chosen. [id] is the
 * iOS raw value, which is what the settings keep.
 */
enum class AppTheme(val id: String, val displayName: String, val detail: String, val palette: LvPalette) {
    MARIAN_BLUE(
        "marianBlue",
        "Marian Blue",
        "Deep blue, the color of Mary",
        LvPalette(
            background = Color(0xFF0D1730),
            backgroundDeep = Color(0xFF070E1F),
            card = Color(0xFF17284E),
            cardElevated = Color(0xFF1E3260),
            quote = Color(0xFF14213F),
            gold = Color(0xFFD9B84A),
            goldLight = Color(0xFFE9CC6E),
            cream = Color(0xFFF4EFE2),
            textSecondary = Color(0xFF93A5C8),
            accentSoft = Color(0xFF8FA9D8),
        ),
    ),
    MIDNIGHT(
        "midnight",
        "Midnight",
        "Dark navy, quiet and plain",
        LvPalette(
            background = Color(0xFF131324),
            backgroundDeep = Color(0xFF0B0B16),
            card = Color(0xFF1F1F38),
            cardElevated = Color(0xFF29294A),
            quote = Color(0xFF232340),
            gold = Color(0xFFD4AF37),
            goldLight = Color(0xFFE8C547),
            cream = Color(0xFFF5F0E1),
            textSecondary = Color(0xFF9C9CB5),
            accentSoft = Color(0xFFABABD6),
        ),
    ),
    CANDLELIT(
        "candlelit",
        "Candlelit",
        "A dark chapel lit by warm gold",
        LvPalette(
            background = Color(0xFF0A0A15),
            backgroundDeep = Color(0xFF050509),
            card = Color(0xFF151521),
            cardElevated = Color(0xFF1E1E2E),
            quote = Color(0xFF17172A),
            gold = Color(0xFFE3BC5B),
            goldLight = Color(0xFFF3D89A),
            cream = Color(0xFFF6F1E4),
            textSecondary = Color(0xFF8B8BA5),
            accentSoft = Color(0xFFC9B98F),
        ),
    ),
    ;

    companion object {
        val DEFAULT = CANDLELIT

        /** The theme kept under [id], Candlelit when none is or the id is unknown. */
        fun fromId(id: String?): AppTheme = entries.firstOrNull { it.id == id } ?: DEFAULT
    }
}

/**
 * The page's colours (AppColors), read from the chosen theme. [theme] is
 * snapshot state, so every screen that reads a colour draws again when it
 * changes; the call sites keep the familiar `LvColors.Gold` spelling.
 * Rubrics and the mysteries' cards are the same in every theme, as
 * FixedColors.swift has them.
 */
object LvColors {
    /** The chosen theme. The app keeps it in step with the saved setting; new installs open on Candlelit. */
    var theme by mutableStateOf(AppTheme.DEFAULT)

    private val palette: LvPalette get() = theme.palette

    val Background: Color get() = palette.background
    val BackgroundDeep: Color get() = palette.backgroundDeep
    val Card: Color get() = palette.card
    val CardElevated: Color get() = palette.cardElevated
    val Quote: Color get() = palette.quote
    val Gold: Color get() = palette.gold
    val GoldLight: Color get() = palette.goldLight
    val Cream: Color get() = palette.cream
    val TextSecondary: Color get() = palette.textSecondary
    val AccentSoft: Color get() = palette.accentSoft
    val GoldBorder: Color get() = Gold.copy(alpha = 0.3f)

    /** Rubrics, as ReadingText.swift and FixedColors.swift have them: the red of a missal's directions. */
    val RubricRed = Color(0xFFA0473F)
    val RubricText = Color(0xFFD07A6E)

    val AppGradient: Brush get() = Brush.verticalGradient(listOf(BackgroundDeep, Background, BackgroundDeep))
    val GoldCta: Brush get() = Brush.horizontalGradient(listOf(Gold, GoldLight))
    val GoldSheen: Brush get() = Brush.verticalGradient(listOf(GoldLight, Gold))

    /** Border alphas per component, as the iOS components draw them. */
    object Border {
        const val CARD = 0.3f
        const val MYSTERY_CARD = 0.35f
        const val PINNED = 0.55f
        const val PLATE = 0.4f
        const val CTA_RIM = 0.6f
        const val SHEET_RULE = 0.1f
        const val RULE = 0.15f
        const val TRACK = 0.22f
    }

    /** The mysteries' card gradients, top to bottom, as FixedColors.swift has them. */
    fun categoryGradient(slug: String): List<Color> = when (slug) {
        "joyful" -> listOf(Color(0xFF3D3522), Color(0xFF2A2518))
        "sorrowful" -> listOf(Color(0xFF3A2530), Color(0xFF2A1520))
        "glorious" -> listOf(Color(0xFF2A3A4A), Color(0xFF1A2A3A))
        "luminous" -> listOf(Color(0xFF4A3A2A), Color(0xFF3A2A1A))
        "seven_sorrows" -> listOf(Color(0xFF2A2A4A), Color(0xFF1A1A3A))
        else -> listOf(Card, Background)
    }
}

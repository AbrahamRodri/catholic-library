package org.catholiclibrary.designsystem

import androidx.compose.material3.Typography
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.unit.sp
import org.catholiclibrary.designsystem.R
import kotlin.math.roundToInt

/** Cinzel: Roman capitals for titles and engraved labels. */
val Cinzel = FontFamily(
    Font(R.font.cinzel_regular, FontWeight.Normal),
    Font(R.font.cinzel_semibold, FontWeight.SemiBold),
)

/** EB Garamond: old-style serif for body and meditation text. */
val Garamond = FontFamily(
    Font(R.font.eb_garamond_regular, FontWeight.Normal),
    Font(R.font.eb_garamond_medium, FontWeight.Medium),
    Font(R.font.eb_garamond_semibold, FontWeight.SemiBold),
    Font(R.font.eb_garamond_italic, FontWeight.Normal, FontStyle.Italic),
    Font(R.font.eb_garamond_medium_italic, FontWeight.Medium, FontStyle.Italic),
)

/**
 * The reading rhythm of ReadingText.swift. iOS adds its line spacing over
 * the font's own line height, so the Compose line height is EB Garamond's
 * natural height (ascent plus descent, 1.305 em) plus 0.55 of the size; the
 * gap between paragraphs is 0.95 of the size.
 */
object ReadingRhythm {
    const val GARAMOND_LINE = 1.305f

    fun lineSpacing(size: Int): Int = (size * 0.55f).roundToInt()
    fun lineHeight(size: Int): Float = size * GARAMOND_LINE + lineSpacing(size)
    fun paragraphGap(size: Int): Int = (size * 0.95f).roundToInt()
    fun verseGap(size: Int): Int = (size * 0.55f).roundToInt()
    fun stanzaGap(size: Int): Int = (size * 1.2f).roundToInt()

    /** The reader's size for the text-size setting, 0 (16) to 1 (24) (UserSettings.meditationFontSize). */
    fun readerSize(textScale: Float): Int = 16 + (textScale * 8).toInt()

    fun quoteLineHeight(size: Int): Float = size * GARAMOND_LINE + (size * 0.28f).roundToInt()
}

/** Spread the extra leading above and below each line, as iOS does, rather than all above. */
private val Centred = LineHeightStyle(LineHeightStyle.Alignment.Center, LineHeightStyle.Trim.None)

/**
 * The type scale of Typography.swift. Tracking is given in points on iOS,
 * so it is given in sp here, not em.
 */
object LvType {
    /** Cinzel Regular: the wordmark and display titles. */
    fun title(size: Int, tracking: Float = 0f) = TextStyle(
        fontFamily = Cinzel, fontWeight = FontWeight.Normal, fontSize = size.sp, letterSpacing = tracking.sp,
    )

    /** Cinzel SemiBold: card, tile and sheet headings. */
    fun headline(size: Int, tracking: Float = 0f) = TextStyle(
        fontFamily = Cinzel, fontWeight = FontWeight.SemiBold, fontSize = size.sp, letterSpacing = tracking.sp,
    )

    /** Cinzel small capitals with tracking. */
    fun label(size: Int, tracking: Float = 2f) = TextStyle(
        fontFamily = Cinzel, fontWeight = FontWeight.Normal, fontSize = size.sp, letterSpacing = tracking.sp,
    )

    /** The kicker over a heading: Cinzel 10, tracking 2.5 (D6: 10, not iOS's 9 on sheets). */
    val kicker: TextStyle get() = label(10, 2.5f)

    /** A call to action's words: 13 tracking 2.5 on a page, 11 tracking 2 inline. */
    fun button(inline: Boolean = false) = if (inline) label(11, 2f) else label(13, 2.5f)

    /** EB Garamond Medium: body copy. */
    fun body(size: Int = 16) = TextStyle(fontFamily = Garamond, fontWeight = FontWeight.Medium, fontSize = size.sp)

    /** EB Garamond Regular with the reading leading. */
    fun reading(size: Int) = TextStyle(
        fontFamily = Garamond,
        fontWeight = FontWeight.Normal,
        fontSize = size.sp,
        lineHeight = ReadingRhythm.lineHeight(size).sp,
        lineHeightStyle = Centred,
    )

    /** EB Garamond Regular with a verse's tighter leading. */
    fun verse(size: Int) = TextStyle(
        fontFamily = Garamond,
        fontWeight = FontWeight.Normal,
        fontSize = size.sp,
        lineHeight = ReadingRhythm.quoteLineHeight(size).sp,
        lineHeightStyle = Centred,
    )

    /** EB Garamond MediumItalic: details, leads and card subtitles. */
    fun italic(size: Int) = TextStyle(
        fontFamily = Garamond, fontWeight = FontWeight.Medium, fontStyle = FontStyle.Italic, fontSize = size.sp,
    )

    /** EB Garamond Italic at reading weight. */
    fun readingItalic(size: Int) = TextStyle(
        fontFamily = Garamond,
        fontWeight = FontWeight.Normal,
        fontStyle = FontStyle.Italic,
        fontSize = size.sp,
        lineHeight = ReadingRhythm.quoteLineHeight(size).sp,
        lineHeightStyle = Centred,
    )
}

val LvTypography = Typography(
    displayLarge = LvType.title(40),
    displayMedium = LvType.title(34),
    displaySmall = LvType.title(28),
    headlineLarge = LvType.headline(28),
    headlineMedium = LvType.headline(24),
    headlineSmall = LvType.headline(20),
    titleLarge = LvType.headline(20),
    titleMedium = LvType.headline(16),
    titleSmall = LvType.headline(14),
    bodyLarge = LvType.body(18),
    bodyMedium = LvType.body(16),
    bodySmall = LvType.body(14),
    labelLarge = LvType.button(),
    labelMedium = LvType.label(11),
    labelSmall = LvType.kicker,
)

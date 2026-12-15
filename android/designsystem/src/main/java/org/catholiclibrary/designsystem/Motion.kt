package org.catholiclibrary.designsystem

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import kotlin.math.PI
import kotlin.math.pow

/**
 * The iOS app's Motion.swift in Compose terms. A SwiftUI spring is given as
 * a response (seconds) and a damping fraction; Compose takes a stiffness
 * and a damping ratio, where stiffness = (2 pi / response)^2.
 */
object Motion {

    fun stiffness(response: Double): Float = (2 * PI / response).pow(2).toFloat()

    /** The strand sliding to the next bead. */
    fun <T> beadSlide(): FiniteAnimationSpec<T> = spring(dampingRatio = 0.82f, stiffness = stiffness(0.42))

    /** A bead coming to rest. */
    fun <T> beadSettle(): FiniteAnimationSpec<T> = spring(dampingRatio = 0.74f, stiffness = stiffness(0.36))

    /** Presses and toggles settling. */
    fun <T> settle(): FiniteAnimationSpec<T> = spring(dampingRatio = 0.80f, stiffness = stiffness(0.32))

    /** Panels and sheets. */
    fun <T> panel(): FiniteAnimationSpec<T> = spring(dampingRatio = 0.86f, stiffness = stiffness(0.42))

    /** SwiftUI's easeIn, easeOut and easeInOut curves. */
    val EaseIn = CubicBezierEasing(0.42f, 0f, 1f, 1f)
    val EaseOut = CubicBezierEasing(0f, 0f, 0.58f, 1f)
    val EaseInOut = CubicBezierEasing(0.42f, 0f, 0.58f, 1f)

    const val WORDS_MS = 300
    const val DECADE_TURN_MS = 450
    const val CHROME_MS = 350
    const val CROSSFADE_MS = 280
    const val CHOICE_MS = 250
    const val PRESS_MS = 180
    const val ENTRANCE_MS = 700

    /** The drift an entrance makes, in dp. */
    const val ENTRANCE_DRIFT = 14

    /** The bead under the hand breathes between 1.0 and 1.18, 0.7 s each way. */
    const val BREATH_SCALE = 1.18f
    const val BREATH_MS = 700

    /** Press styles: a card settles to 0.98, a call to action to 0.97. */
    const val CARD_PRESS_SCALE = 0.98f
    const val CARD_PRESS_ALPHA = 0.92f
    const val CTA_PRESS_SCALE = 0.97f

    fun <T> words(): FiniteAnimationSpec<T> = tween(WORDS_MS, easing = EaseOut)
    fun <T> decadeTurn(): FiniteAnimationSpec<T> = tween(DECADE_TURN_MS, easing = EaseInOut)
    fun <T> chrome(): FiniteAnimationSpec<T> = tween(CHROME_MS, easing = EaseInOut)
    fun <T> crossfade(): FiniteAnimationSpec<T> = tween(CROSSFADE_MS, easing = EaseInOut)
    fun <T> choice(): FiniteAnimationSpec<T> = tween(CHOICE_MS, easing = EaseInOut)
    fun <T> press(): FiniteAnimationSpec<T> = tween(PRESS_MS, easing = EaseOut)
    fun <T> entrance(): FiniteAnimationSpec<T> = tween(ENTRANCE_MS, easing = EaseOut)
}

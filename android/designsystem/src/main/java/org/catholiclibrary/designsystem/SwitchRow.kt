package org.catholiclibrary.designsystem

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.composeunstyled.Thumb
import com.composeunstyled.Track
import com.composeunstyled.UnstyledSwitch

/**
 * A setting that is on or off: its name, an optional italic line, and a switch at the end.
 *
 * Also the pattern for using Compose Unstyled (https://composeunstyled.com, MIT): the kit draws
 * nothing and gives the behaviour; LvColors, LvType and Motion give the look. The whole row is the
 * target, so the switch itself takes no taps and TalkBack reads one control, not two.
 */
@Composable
fun SwitchRow(
    title: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    line: String? = null,
) {
    Row(
        modifier
            .fillMaxWidth()
            .toggleable(value = checked, role = Role.Switch, onValueChange = onCheckedChange)
            .heightIn(min = 52.dp)
            .padding(vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(title, style = LvType.body(16), color = LvColors.Cream)
            if (line != null) Text(line, style = LvType.italic(14), color = LvColors.TextSecondary)
        }
        LvSwitch(checked)
    }
}

/** The switch alone: a hairline capsule, its thumb gold when on. [SwitchRow] owns the tap. */
@Composable
private fun LvSwitch(checked: Boolean) {
    val still = LocalReduceMotion.current
    val thumb by animateColorAsState(
        targetValue = if (checked) LvColors.Gold else LvColors.TextSecondary,
        animationSpec = if (still) snap() else Motion.choice(),
        label = "switch thumb",
    )
    UnstyledSwitch(
        checked = checked,
        onCheckedChange = null,
        modifier = Modifier.size(width = 48.dp, height = 28.dp),
    ) {
        Track(
            Modifier
                .fillMaxSize()
                .background(if (checked) LvColors.CardElevated else LvColors.Card, CircleShape)
                .border(1.dp, if (checked) LvColors.Gold.copy(alpha = 0.6f) else LvColors.GoldBorder, CircleShape),
        ) {
            Thumb(
                animationSpec = if (still) snap() else Motion.settle(),
                modifier = Modifier
                    .padding(4.dp)
                    .size(20.dp)
                    .background(thumb, CircleShape),
            )
        }
    }
}

@Preview
@Composable
private fun SwitchRowPreview() {
    LumenTheme {
        var latin by remember { mutableStateOf(true) }
        var numbers by remember { mutableStateOf(false) }
        Column(Modifier.background(LvColors.AppGradient).padding(24.dp)) {
            SwitchRow("Show the Latin", latin, { latin = it }, line = "The Vulgate beneath each verse")
            SwitchRow("Verse numbers", numbers, { numbers = it })
        }
    }
}

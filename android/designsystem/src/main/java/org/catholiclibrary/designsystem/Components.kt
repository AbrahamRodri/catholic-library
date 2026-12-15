package org.catholiclibrary.designsystem

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp

/**
 * The shared pieces of docs/screens.md, matching the iOS package's
 * `PageHeader`, `LedgerRow` and `GoldCTAButton`.
 */

/** A gold kicker (where or when) over a Cinzel title (what), and an optional italic line. */
@Composable
fun PageHeader(title: String, modifier: Modifier = Modifier, kicker: String? = null, line: String? = null) {
    Column(modifier, verticalArrangement = Arrangement.spacedBy(6.dp)) {
        if (kicker != null) Text(kicker.uppercase(), style = LvType.kicker, color = LvColors.Gold)
        Text(title, style = LvType.title(26, 0.5f), color = LvColors.Cream)
        if (line != null) Text(line, style = LvType.italic(15), color = LvColors.TextSecondary)
    }
}

/**
 * A row in a ruled ledger on the bare page: an optional lead (a Roman numeral, a day), a small
 * kicker, a Cinzel name and an italic line. A rule beneath, never a filled card.
 */
@Composable
fun LedgerRow(
    title: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    lead: String? = null,
    kicker: String? = null,
    line: String? = null,
    showsRule: Boolean = true,
) {
    val rule = LvColors.Gold.copy(alpha = 0.15f)
    Row(
        modifier
            .fillMaxWidth()
            .heightIn(min = 52.dp)
            .clickable(role = Role.Button, onClick = onClick)
            .drawBehind {
                if (showsRule) drawLine(rule, Offset(0f, size.height), Offset(size.width, size.height), strokeWidth = 2f)
            }
            .padding(vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        if (lead != null) {
            Text(lead, style = LvType.title(13), color = LvColors.Gold, textAlign = TextAlign.Center, modifier = Modifier.width(34.dp))
        }
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            if (kicker != null) Text(kicker.uppercase(), style = LvType.label(9, 2.5f), color = LvColors.Gold)
            Text(title, style = LvType.headline(16), color = LvColors.Cream)
            if (line != null) {
                Text(line, style = LvType.italic(14), color = LvColors.TextSecondary, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }
    }
}

/** The screen's one filled gold act. Never two on a screen. */
@Composable
fun GoldActButton(title: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Box(
        modifier
            .fillMaxWidth()
            .heightIn(min = 52.dp)
            .clip(CircleShape)
            .background(LvColors.GoldCta)
            .border(1.dp, LvColors.GoldLight.copy(alpha = 0.6f), CircleShape)
            .clickable(role = Role.Button, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Text(title.uppercase(), style = LvType.button(), color = LvColors.Background)
    }
}

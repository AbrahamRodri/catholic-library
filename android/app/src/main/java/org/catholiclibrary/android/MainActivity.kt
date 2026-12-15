package org.catholiclibrary.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import org.catholiclibrary.designsystem.LumenTheme
import org.catholiclibrary.designsystem.LvColors
import org.catholiclibrary.designsystem.LvType

/**
 * The app's one activity. Screens are Compose destinations; see
 * docs/screens.md for the five tabs (Today, Library, Bible, Prayers,
 * Calendar). This shows the ground and the header until Today is built.
 */
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        setContent {
            LumenTheme {
                TodayPlaceholder()
            }
        }
    }
}

@Composable
private fun TodayPlaceholder() {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(LvColors.AppGradient)
            .safeDrawingPadding()
            .padding(horizontal = 24.dp, vertical = 16.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp),
    ) {
        Text("TODAY", style = LvType.kicker, color = LvColors.Gold)
        Text("Catholic Library", style = LvType.title(26, 0.5f), color = LvColors.Cream)
    }
}

@Preview
@Composable
private fun TodayPlaceholderPreview() {
    LumenTheme { TodayPlaceholder() }
}

package id.petalytix.ayailmu

import android.graphics.Color
import android.os.Build
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.enableEdgeToEdge

/**
 * Edge-to-edge with the paper running behind both system bars on every screen.
 *
 * The default enableEdgeToEdge() keeps the platform's navigation-bar contrast enforcement on, so with 3-button
 * navigation Android draws its own near-white scrim over the paper: a white strip under every screen. Both bars
 * are transparent here, contrast enforcement is off, and SystemBarStyle.auto still picks dark icons on light paper
 * and light icons on night paper (AyaTheme follows the system's dark setting, like these styles). Screens keep
 * their content clear of the bars and the keyboard with safeDrawingPadding().
 */
fun ComponentActivity.enablePaperEdgeToEdge() {
    val clear = SystemBarStyle.auto(Color.TRANSPARENT, Color.TRANSPARENT)
    enableEdgeToEdge(statusBarStyle = clear, navigationBarStyle = clear)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        window.isNavigationBarContrastEnforced = false
        window.isStatusBarContrastEnforced = false
    }
}

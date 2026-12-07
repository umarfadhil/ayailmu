package id.petalytix.ayailmu

import android.app.Application
import android.graphics.Color
import androidx.activity.ComponentActivity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The paper must run behind the navigation bar: no colour of our own and no platform contrast scrim, which on
 * 3-button navigation showed as a white strip under every screen (Play screenshots, 2026-11-26).
 */
@RunWith(RobolectricTestRunner::class)
@Config(application = Application::class)
class SystemBarsTest {
    private fun styled(): ComponentActivity =
        Robolectric.buildActivity(ComponentActivity::class.java).setup().get().apply { enablePaperEdgeToEdge() }

    @Test
    @Config(sdk = [35])
    fun navigationBarIsClearWithoutContrastScrimOnCurrentAndroid() {
        val window = styled().window
        assertEquals(Color.TRANSPARENT, window.navigationBarColor)
        assertEquals(Color.TRANSPARENT, window.statusBarColor)
        assertFalse(window.isNavigationBarContrastEnforced)
    }

    @Test
    @Config(sdk = [29], qualifiers = "night")
    fun navigationBarIsClearInDarkModeOnOldestScrimAndroid() {
        val window = styled().window
        assertEquals(Color.TRANSPARENT, window.navigationBarColor)
        assertFalse(window.isNavigationBarContrastEnforced)
    }
}

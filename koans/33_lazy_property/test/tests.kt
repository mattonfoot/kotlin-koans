import org.junit.Assert
import org.junit.Test

class TestLazyProperty {
    @Test(timeout = 1000)
    fun testLazy() {
        var initialised = false
        val lazyProperty = LazyProperty { initialised = true; 42 }
        Assert.assertFalse("Property shouldn't be initialised before access", initialised)
        val result: Int = lazyProperty.lazy
        Assert.assertTrue("Property should be initialised after access", initialised)
        Assert.assertTrue("Property should be initialised after access", 42 == result)
    }

    @Test(timeout = 1000)
    fun initialisedOnce() {
        var initialised = 0
        val lazyProperty = LazyProperty { initialised++; 42 }
        lazyProperty.lazy
        lazyProperty.lazy
        Assert.assertEquals("Lazy property should be initialised only once", 1, initialised)

    }
}

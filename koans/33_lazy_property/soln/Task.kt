class LazyProperty(val initialiser: () -> Int) {
    var value: Int? = null
    val lazy: Int
        get() {
            if (value == null) {
                value = initialiser()
            }
            return value!!
        }
}

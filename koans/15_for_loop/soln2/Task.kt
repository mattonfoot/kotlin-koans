
class DateRange(val start: MyDate, val end: MyDate) : Iterable<MyDate> {
    override fun iterator() = object : Iterator<MyDate> {

        var current = start

        override fun hasNext() = current <= end

        override fun next(): MyDate {
            if (!hasNext()) throw NoSuchElementException()
            val result = current
            current = current.followingDate()
            return result
        }
    }
}

fun iterateOverDateRange(firstDate: MyDate, secondDate: MyDate, handler: (MyDate) -> Unit) {
    for (date in firstDate..secondDate) {
        handler(date)
    }
}

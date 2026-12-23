package com.example.u_download

/** Turns the engine's text output into one 0-100 progress value. */
class ProgressReader {
    var percent = 0.0
        private set
    var etaSeconds = -1
        private set
    var finishing = false
        private set

    private var parts = 1
    private var part = 0

    /** Returns true when the line changed something. */
    fun read(line: String): Boolean {
        FORMATS.find(line)?.let {
            parts = it.groupValues[1].count { c -> c == '+' } + 1
            return false
        }
        if (line.startsWith("[download] Destination:") || line.contains("has already been downloaded")) {
            part++
            return false
        }
        if (line.startsWith("[Merger]") || line.startsWith("[ExtractAudio]") || line.startsWith("[VideoRemuxer]")) {
            finishing = true
            etaSeconds = -1
            return true
        }
        val match = PERCENT.find(line) ?: return false
        val value = match.groupValues[1].toDouble()
        // Video and sound can come as two files. The first is much bigger.
        val total = when {
            parts < 2 -> value
            part <= 1 -> value * 0.9
            else -> 90 + value * 0.1
        }
        percent = maxOf(percent, total).coerceAtMost(100.0)
        etaSeconds = ETA.find(line)?.let { toSeconds(it.groupValues[1]) } ?: -1
        return true
    }

    private fun toSeconds(clock: String): Int =
        clock.split(":").fold(0) { sum, n -> sum * 60 + n.toInt() }

    private companion object {
        val FORMATS = Regex("""^\[info] .*Downloading \d+ format\(s\): (\S+)""")
        val PERCENT = Regex("""^\[download]\s+(\d+(?:\.\d+)?)% of""")
        val ETA = Regex("""ETA (\d+(?::\d+)+)""")
    }
}

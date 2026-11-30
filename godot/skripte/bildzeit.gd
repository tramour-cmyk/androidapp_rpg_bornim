class_name Bildzeit
# 2097 (Fund Carla 2085): Uhren, die Worte oder Bilder ueber die Bildzeit takten (Orts-, Kampfblende, Zwischensequenz, Vorspann),
# zaehlen ein langes Bild nur bis [DECKEL_MS] (wie Unity Time.maximumDeltaTime: „limits the value of Time.deltaTime in the following
# frame to avoid undesirable side-effects from very large deltaTime values“). Kalt dauert das erste Bild unter der Blende Sekunden
# (Lavapipe Dorf 28 s); ungedeckelt liefen die Worte darin ab. 50 ms = 20 Bilder je Sekunde: bei 30 oder 60 Bildern wie bisher, ein
# Haenger kostet die Worte hoechstens 50 ms (kleiner als die halbe Ausblendzeit jeder Blende, 100 ms und mehr).
const DECKEL_MS := 50.0

## die Zeit eines Bilds fuer solche Uhren, in ms
static func ms(dt: float) -> float: return minf(dt * 1000.0, DECKEL_MS)

# 1564 (Systemlösung Wasser; Chef 17.11., 12:22 zu 1563: „Teich in der Höhle am Ufer noch eckig und kantig“; Profil Welt „Ufer rund“):
# ein Wasserfeld für alle Bauskripte (dorf.py: village, forest, deep_forest; hoehle.py: cave). Fläche, Böschung, Maske und Platzierung
# am Wasser kommen daraus; das Ufer folgt dem Feld (w = 0,5), nicht der Kachelkante. Ohne bpy (nur numpy), Koordinaten in Kacheln.
# Das Feld selbst unverändert aus dorf.py wfield (348.6 Befund 4b, wie alt MapGround.waterAt).
import math
import numpy as np

def hv(ix, iy, s):
    n = (ix * 374761393 + iy * 668265263 + s * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFFFF) / float(0xFFFFFF)
def vnn(X, Y, cell, s):
    fx, fy = X / cell, Y / cell; ix, iy = np.floor(fx).astype(np.int64), np.floor(fy).astype(np.int64)
    u, v = fx - ix, fy - iy; u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v)
    return (hv(ix, iy, s) * (1 - u) + hv(ix + 1, iy, s) * u) * (1 - v) + (hv(ix, iy + 1, s) * (1 - u) + hv(ix + 1, iy + 1, s) * u) * v
def ss(a, b, x): t = min(1.0, max(0.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)

class Feld:
    """Wasserfeld aus einem Kachelraster wind[Zeile][Spalte] (1 Wasser, 0 Land; am Rand fortgesetzt)"""
    def __init__(self, wind):
        self.W = np.asarray(wind, np.float64); self.NR, self.NC = self.W.shape
    def __call__(self, X, Y):
        """348.6 (Befund 4b): Wasser wie MapGround.waterAt: Kacheln zwischen den Mitten weich verbunden (am Rand fortgesetzt),
        plus Rauschen (fbm 48 Bildpunkte = 0,75 Kachel, 3 Lagen, Staerke 0,55); ueber 0,5 ist Wasser. X, Y in Kacheln."""
        X = np.asarray(X, np.float64); Y = np.asarray(Y, np.float64)
        fx, fy = X - 0.5, Y - 0.5; ix, iy = np.floor(fx).astype(int), np.floor(fy).astype(int)
        u, v = fx - ix, fy - iy; u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v)
        W, NR, NC = self.W, self.NR, self.NC
        def at(i, j): return W[np.clip(j, 0, NR - 1), np.clip(i, 0, NC - 1)]
        f = (at(ix, iy) * (1 - u) + at(ix + 1, iy) * u) * (1 - v) + (at(ix, iy + 1) * (1 - u) + at(ix + 1, iy + 1) * u) * v
        n = (vnn(X, Y, 0.75, 11) + 0.5 * vnn(X, Y, 0.375, 28) + 0.25 * vnn(X, Y, 0.1875, 45)) / 1.75
        return f + (n - 0.5) * 0.55
    def boeschung(self, X, Y, tief=-34.0):
        """Hoehe des Bodens (cm) am Wasser: Boeschung zum Bett (tief), Wasserspiegel draussen -10 cm bei w = 0,5 (dorf.py vh)"""
        return tief * ss(0.4, 0.66, float(self(X, Y)))
    def netz_hoehe(self, h, X, Y, n):
        """Hoehe des gebauten Bodennetzes (Raster n je Kachel, Ecken h(X, Y)) bei X, Y: das tiefere der beiden Dreieckteilungen"""
        x0, y0 = math.floor(X * n) / n, math.floor(Y * n) / n; u, v = (X - x0) * n, (Y - y0) * n; e = 1.0 / n
        a, b, c, d = h(x0, y0), h(x0 + e, y0), h(x0, y0 + e), h(x0 + e, y0 + e)
        t1 = a + (b - a) * u + (c - a) * v if u + v <= 1 else d + (c - d) * (1 - u) + (b - d) * (1 - v)
        t2 = a + (b - a) * u + (d - b) * v if u >= v else a + (d - c) * u + (c - a) * v
        return min(t1, t2)
    def weg_vom_wasser(self, X, Y, schritt):
        """ein Schritt (Kacheln) gegen das Gefaelle des Felds"""
        e = 0.05; gx = float(self(X + e, Y) - self(X - e, Y)); gy = float(self(X, Y + e) - self(X, Y - e))
        g = math.hypot(gx, gy) or 1.0
        return X - gx / g * schritt, Y - gy / g * schritt
    def trocken(self, X, Y, grenze=0.36, rad=0.0):
        """Punkt (Kacheln) vom Wasser weg, bis w unter grenze liegt, auch im Umkreis rad (wie dorf.py trocken)"""
        ring = [(0.0, 0.0)] + ([(rad * math.cos(k * math.pi / 3), rad * math.sin(k * math.pi / 3)) for k in range(6)] if rad else [])
        for _ in range(40):
            if max(float(self(X + i, Y + j)) for i, j in ring) < grenze: return X, Y
            X, Y = self.weg_vom_wasser(X, Y, 0.06)
        return self.trocken(X, Y, grenze, rad * 0.5) if rad > 0.2 else (self.trocken(X, Y, grenze, 0.0) if rad > 0 else (X, Y))
    def auf_netz_trocken(self, h, X, Y, n, spiegel, rand=0.5):
        """1564 (c): Fuss am Ufer so weit zum Land, bis das gebaute Bodennetz dort ueber dem Wasserspiegel liegt (Zentimeterschritte)"""
        for _ in range(60):
            if self.netz_hoehe(h, X, Y, n) >= spiegel + rand: break
            X, Y = self.weg_vom_wasser(X, Y, 0.01)
        return X, Y
    def maske(self, X, Y):
        """Alpha der Bodenmaske (Tiefe fuer wasser.gdshader, Wasser ab 0,5)"""
        return np.clip(self(X, Y), 0, 1)
    def uferpunkte(self, X0, Y0, X1, Y1, w0, abstand, schritt=0.05):
        """Punkte auf der Linie w = w0 im Rechteck (Kacheln), mindestens abstand auseinander (fuer Sinter, Schilf)"""
        xs = np.arange(X0, X1 + 1e-9, schritt); ys = np.arange(Y0, Y1 + 1e-9, schritt)
        GX, GY = np.meshgrid(xs, ys); F = self(GX, GY) - w0
        pts = []
        for A, B, PX, PY, QX, QY in ((F[:, :-1], F[:, 1:], GX[:, :-1], GY[:, :-1], GX[:, 1:], GY[:, 1:]),
                                     (F[:-1, :], F[1:, :], GX[:-1, :], GY[:-1, :], GX[1:, :], GY[1:, :])):
            j, i = np.nonzero((A > 0) != (B > 0))
            t = A[j, i] / (A[j, i] - B[j, i])
            pts += list(zip(PX[j, i] + (QX[j, i] - PX[j, i]) * t, PY[j, i] + (QY[j, i] - PY[j, i]) * t))
        out = []
        for p in sorted(pts):
            if all((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 >= abstand * abstand for q in out): out.append(p)
        return out

// Webseite (252): Galeriebild antippen = Vollbild; wischen, Pfeiltasten oder Knöpfe zum Nächsten, Esc oder X schließt. Ohne fremde Bibliothek.
(function () {
  var links = Array.prototype.slice.call(document.querySelectorAll(".raster a"));
  if (!links.length) return;
  var en = document.documentElement.lang === "en";
  var box = document.createElement("figure");
  box.className = "lightbox";
  box.setAttribute("role", "dialog");
  box.setAttribute("aria-modal", "true");
  box.innerHTML = '<img alt=""><figcaption></figcaption>' +
    '<button class="zurueck" aria-label="' + (en ? "Previous" : "Zurück") + '">‹</button>' +
    '<button class="vor" aria-label="' + (en ? "Next" : "Weiter") + '">›</button>' +
    '<button class="zu" aria-label="' + (en ? "Close" : "Schließen") + '">×</button>';
  document.body.appendChild(box);
  var bild = box.querySelector("img"), text = box.querySelector("figcaption"), jetzt = 0, startX = null;
  function zeige(i) {
    jetzt = (i + links.length) % links.length;
    var a = links[jetzt], klein = a.querySelector("img");
    bild.src = a.href; bild.alt = klein.alt; text.textContent = klein.alt;
  }
  function zu() { box.classList.remove("offen"); document.body.style.overflow = ""; links[jetzt].focus(); }
  links.forEach(function (a, i) {
    a.addEventListener("click", function (e) {
      e.preventDefault(); zeige(i); box.classList.add("offen"); document.body.style.overflow = "hidden";
      box.querySelector(".zu").focus();
    });
  });
  box.querySelector(".zurueck").addEventListener("click", function (e) { e.stopPropagation(); zeige(jetzt - 1); });
  box.querySelector(".vor").addEventListener("click", function (e) { e.stopPropagation(); zeige(jetzt + 1); });
  box.querySelector(".zu").addEventListener("click", function (e) { e.stopPropagation(); zu(); });
  box.addEventListener("click", function (e) { if (e.target === box) zu(); });
  document.addEventListener("keydown", function (e) {
    if (!box.classList.contains("offen")) return;
    if (e.key === "Escape") zu();
    else if (e.key === "ArrowLeft") zeige(jetzt - 1);
    else if (e.key === "ArrowRight") zeige(jetzt + 1);
  });
  box.addEventListener("touchstart", function (e) { startX = e.touches[0].clientX; }, { passive: true });
  box.addEventListener("touchend", function (e) {
    if (startX === null) return;
    var dx = e.changedTouches[0].clientX - startX; startX = null;
    if (Math.abs(dx) > 40) zeige(jetzt + (dx < 0 ? 1 : -1));
  });
})();

// AJV Corporate Design und Hilfsfunktionen fuer Protokolle.
// Farben und Schriften stammen aus DESIGN.md und src/styles/global.css des ajv.ag-Repos.

// ---------------------------------------------------------------- Farben
#let brand-50 = rgb("#EEF4FF")
#let brand-100 = rgb("#DBEAFF")
#let brand-200 = rgb("#BFDAFF")
#let brand-500 = rgb("#3B6FE8")
#let brand-600 = rgb("#2A57C5")
#let brand-700 = rgb("#1E4299")
#let brand-900 = rgb("#0E2050")
#let stone-50 = rgb("#FAFAF8")
#let stone-100 = rgb("#F4F4F1")
#let stone-200 = rgb("#E2E2DC")
#let stone-500 = rgb("#7A7A72")
#let stone-600 = rgb("#5C5C55")
#let stone-800 = rgb("#2B2B28")
#let stone-900 = rgb("#1A1A18")

// ---------------------------------------------------------------- Schriften
// Ueberschriften: Plus Jakarta Sans, Fliesstext: DM Sans (beide SIL OFL 1.1).
// Fallbacks, falls die Schriftdateien aus fonts/ nicht mit --font-path geladen werden.
#let schrift-titel = ("Plus Jakarta Sans", "Liberation Sans", "DejaVu Sans")
#let schrift-text = ("DM Sans", "Liberation Sans", "DejaVu Sans")

#let verband-name = "Aargauer Judo und Ju-Jitsu Verband"
#let verband-kurz = "AJV"
#let verband-uid = "UID CHE-131.772.139"
#let verband-web = "ajv.ag"

// ---------------------------------------------------------------- Formatierung (Schweizer Stil)

// ISO-Datum (2026-12-09) nach 09.12.2026. Andere Eingaben werden unveraendert ausgegeben.
#let datum-ch(wert) = {
  if wert == none { return "" }
  let s = str(wert).trim()
  let m = s.match(regex("^(\\d{4})-(\\d{2})-(\\d{2})"))
  if m == none { return s }
  let (j, mo, t) = m.captures
  t + "." + mo + "." + j
}

// Uhrzeit 18:30 (auch 18.30 oder 18:30:00) nach "18:30 Uhr".
#let zeit-ch(wert) = {
  if wert == none { return "" }
  let s = str(wert).trim()
  let m = s.match(regex("^(\\d{1,2})[:.](\\d{2})"))
  if m == none { return s }
  let (h, mi) = m.captures
  (if h.len() == 1 { "0" + h } else { h }) + ":" + mi + " Uhr"
}

// Betrag nach CHF 1'234.50 (Tausendertrenner Apostroph, zwei Rappenstellen).
#let chf(betrag) = {
  if betrag == none { return "" }
  let rappen = calc.round(calc.abs(float(betrag)) * 100)
  let franken = str(calc.floor(rappen / 100))
  let rest = str(calc.rem(int(rappen), 100))
  if rest.len() == 1 { rest = "0" + rest }
  let teile = ()
  while franken.len() > 3 {
    teile.insert(0, franken.slice(franken.len() - 3))
    franken = franken.slice(0, franken.len() - 3)
  }
  teile.insert(0, franken)
  let vorzeichen = if float(betrag) < 0 { "-" } else { "" }
  "CHF " + vorzeichen + teile.join("'") + "." + rest
}

// Datum, Zeit und Ort der naechsten Sitzung (Text oder Dictionary mit datum, beginn, ort).
#let naechste-sitzung-text(wert) = {
  if wert == none { return none }
  if type(wert) == str { return wert }
  let teile = ()
  if wert.at("datum", default: none) != none { teile.push(datum-ch(wert.datum)) }
  if wert.at("beginn", default: none) != none { teile.push(zeit-ch(wert.beginn)) }
  if wert.at("ort", default: none) != none { teile.push(wert.ort) }
  teile.join(", ")
}

// ---------------------------------------------------------------- Bausteine

// Text mit Absaetzen (Leerzeile im YAML trennt Absaetze).
#let absaetze(s) = {
  let teile = str(s).split("\n\n").map(p => p.trim()).filter(p => p != "")
  teile.map(p => text(p)).join(parbreak())
}

// Kleines Etikett fuer den Traktandentyp (Info, Diskussion, Entscheid).
#let typ-etikett(typ) = {
  let t = lower(str(typ))
  let (fuell, schrift) = if t == "entscheid" {
    (brand-700, white)
  } else if t == "diskussion" {
    (brand-100, brand-700)
  } else {
    (stone-100, stone-600)
  }
  box(
    fill: fuell,
    radius: 3pt,
    inset: (x: 5pt, y: 2.5pt),
    outset: (y: 0pt),
    text(font: schrift-titel, weight: "semibold", size: 7.5pt, fill: schrift, tracking: 0.06em, upper(str(typ))),
  )
}

// Ueberschrift-Overline (Kapitaelchen-artig, wie auf ajv.ag).
#let overline(inhalt) = text(
  font: schrift-titel,
  weight: "semibold",
  size: 8pt,
  fill: brand-600,
  tracking: 0.22em,
  upper(inhalt),
)

// Abschnittstitel mit blauer Linie.
#let abschnitt(titel) = {
  v(14pt, weak: true)
  block(sticky: true, below: 8pt)[
    #text(font: schrift-titel, weight: "bold", size: 13pt, fill: stone-900, titel)
    #v(-4pt)
    #line(length: 28pt, stroke: 2pt + brand-500)
  ]
}

// Wasserzeichen "ENTWURF", diagonal ueber der Seite.
#let wasserzeichen(wort) = place(
  center + horizon,
  rotate(-35deg, text(
    font: schrift-titel,
    weight: "extrabold",
    size: 110pt,
    fill: brand-600.transparentize(92%),
    tracking: 0.08em,
    wort,
  )),
)

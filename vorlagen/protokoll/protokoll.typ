// AJV Protokollvorlage (Typst)
//
// Aufruf (aus dem Ordner vorlagen/protokoll):
//   typst compile --font-path fonts \
//     --input data=beispiel/protokoll-beispiel.yaml --input variante=vorstand \
//     protokoll.typ vorstandsprotokoll.pdf
//
// --input data=<Pfad zur YAML-Datei>   (Pflicht)
// --input variante=vorstand|beschluss  (Standard: vorstand)

#import "lib/ajv.typ": *

// ---------------------------------------------------------------- Eingabe
#let pfad = sys.inputs.at("data", default: none)
#assert(pfad != none, message: "Datendatei fehlt. Aufruf mit: --input data=beispiel/protokoll-beispiel.yaml")
#let daten = yaml(pfad)

#let variante = sys.inputs.at("variante", default: "vorstand")
#assert(
  variante in ("vorstand", "beschluss"),
  message: "Unbekannte Variante '" + variante + "'. Erlaubt: vorstand, beschluss",
)
#let vorstand = variante == "vorstand"

#let feld(schluessel, standard: none) = daten.at(schluessel, default: standard)

#let titel = feld("titel", standard: "Sitzung")
#let nummer = str(feld("sitzungsnummer", standard: ""))
#let status = feld("status", standard: "Entwurf")
#let ist-entwurf = lower(str(status)) == "entwurf"
#let anwesend = feld("anwesend", standard: ())
#let entschuldigt = feld("entschuldigt", standard: ())
#let traktanden = feld("traktanden", standard: ())
#let pendenzen = feld("pendenzen", standard: ())

#let dokumenttyp = if vorstand { "Vorstandsprotokoll" } else { "Beschlussprotokoll" }
#let kurztitel = titel + if nummer != "" { " " + nummer } else { "" }

// Hilfen fuer die Sichtbarkeit je Variante.
#let ist-intern(t) = t.at("intern", default: false) == true

// Beschluss, wie er in der gewaehlten Variante erscheint.
#let beschluss-von(t) = if vorstand {
  t.at("beschluss", default: none)
} else {
  t.at("beschluss_extern", default: if ist-intern(t) { none } else { t.at("beschluss", default: none) })
}

#let sichtbare-traktanden = if vorstand {
  traktanden
} else {
  traktanden.filter(t => beschluss-von(t) != none)
}

// ---------------------------------------------------------------- Dokument
#set document(
  title: dokumenttyp + " " + kurztitel,
  author: verband-name,
  keywords: ("Protokoll", verband-kurz),
)

#set text(font: schrift-text, size: 10pt, fill: stone-800, lang: "de", region: "ch")
#set par(leading: 0.62em, spacing: 0.9em)

#set page(
  paper: "a4",
  margin: (top: 3.7cm, bottom: 2.6cm, left: 2.4cm, right: 2.2cm),
  background: if ist-entwurf { wasserzeichen("ENTWURF") },
  header-ascent: 14pt,
  header: {
    grid(
      columns: (auto, 1fr, auto),
      column-gutter: 10pt,
      align: horizon,
      image("assets/ajv_logo.png", height: 1.5cm),
      text(font: schrift-titel, weight: "bold", size: 10pt, fill: brand-700, verband-name),
      align(right, text(size: 8.5pt, fill: stone-600)[
        #text(weight: "medium", fill: stone-900, kurztitel) \
        #dokumenttyp
      ]),
    )
    v(-2pt)
    line(length: 100%, stroke: 1.2pt + brand-500)
  },
  footer-descent: 12pt,
  footer: context {
    line(length: 100%, stroke: 0.6pt + stone-200)
    v(-2pt)
    set text(size: 8pt, fill: stone-500)
    grid(
      columns: (1fr, auto, 1fr),
      align: (left, center, right),
      [#verband-name, #verband-web],
      [Status: #text(weight: "bold", fill: if ist-entwurf { brand-600 } else { stone-800 }, str(status))],
      [Seite #counter(page).display() von #counter(page).final().first()],
    )
  },
)

// ---------------------------------------------------------------- Titelblock
#block(
  width: 100%,
  fill: brand-50,
  radius: 4pt,
  inset: (left: 16pt, rest: 14pt),
  stroke: (left: 4pt + brand-500),
)[
  #overline(dokumenttyp + if nummer != "" { ", Sitzung " + nummer })
  #v(5pt)
  #text(font: schrift-titel, weight: "extrabold", size: 21pt, fill: stone-900, titel)
  #if nummer != "" { text(font: schrift-titel, weight: "extrabold", size: 21pt, fill: brand-600, " " + nummer) }
  #v(2pt)
]

#v(6pt)

// Kopfdaten: Datum, Ort, Zeit, Protokollfuehrung.
#let kopfzeilen = {
  let zeilen = ()
  if feld("datum") != none { zeilen.push(("Datum", datum-ch(feld("datum")))) }
  if feld("ort") != none { zeilen.push(("Ort", feld("ort"))) }
  if feld("beginn") != none or feld("ende") != none {
    let von = if feld("beginn") != none { zeit-ch(feld("beginn")) } else { "" }
    let bis = if feld("ende") != none { zeit-ch(feld("ende")) } else { "" }
    zeilen.push(("Zeit", if bis == "" { "ab " + von } else if von == "" { "bis " + bis } else { von + " bis " + bis }))
  }
  if vorstand and feld("protokoll") != none { zeilen.push(("Protokoll", feld("protokoll"))) }
  if not vorstand and anwesend.len() > 0 {
    zeilen.push(("Teilnehmende", str(anwesend.len()) + " Vorstandsmitglieder anwesend"))
  }
  zeilen
}

#grid(
  columns: (3.1cm, 1fr),
  row-gutter: 7pt,
  ..kopfzeilen.map(z => (
    text(font: schrift-titel, weight: "semibold", size: 8.5pt, fill: stone-600, upper(z.at(0))),
    z.at(1),
  )).flatten(),
)

// ---------------------------------------------------------------- Anwesenheit (nur Vorstandsprotokoll)
#if vorstand and (anwesend.len() > 0 or entschuldigt.len() > 0) [
  #abschnitt("Anwesenheit")
  #grid(
    columns: (3.1cm, 1fr),
    row-gutter: 7pt,
    ..(
      if anwesend.len() > 0 {
        (
          text(font: schrift-titel, weight: "semibold", size: 8.5pt, fill: stone-600, upper("Anwesend")),
          anwesend.join(", "),
        )
      } else { () }
    ),
    ..(
      if entschuldigt.len() > 0 {
        (
          text(font: schrift-titel, weight: "semibold", size: 8.5pt, fill: stone-600, upper("Entschuldigt")),
          entschuldigt.join(", "),
        )
      } else { () }
    ),
  )
]

// ---------------------------------------------------------------- Traktanden
#let notizen-darstellen(t) = {
  let roh = t.at("notizen", default: none)
  if roh == none { return none }
  let eintraege = if type(roh) == array { roh } else { (roh,) }
  // Bei der Beschlussvariante gibt es keine Notizen. In der Vorstandsvariante sehen alle alles.
  let zeilen = eintraege.map(e => if type(e) == dictionary { e } else { (text: e, intern: false) })
  let punkte = zeilen.map(e => {
    let inhalt = absaetze(e.text)
    if e.at("intern", default: false) {
      [#inhalt #h(4pt) #box(fill: stone-100, radius: 2pt, inset: (x: 3pt, y: 1.5pt), text(size: 6.5pt, weight: "bold", fill: stone-600, tracking: 0.05em, "INTERN"))]
    } else { inhalt }
  })
  if type(roh) == array {
    list(marker: text(fill: brand-500, "•"), body-indent: 6pt, spacing: 0.6em, ..punkte)
  } else {
    punkte.first()
  }
}

// Kurze Traktanden werden nicht ueber einen Seitenumbruch getrennt, sehr lange duerfen umbrechen.
#let traktandum(t) = block(
  breakable: repr(t.at("notizen", default: "")).len() > 900,
  below: 14pt,
)[
  #grid(
    columns: (1cm, 1fr, auto),
    column-gutter: 4pt,
    align: (left + horizon, left + horizon, right + horizon),
    text(font: schrift-titel, weight: "extrabold", size: 12pt, fill: brand-600, str(t.at("nr", default: ""))),
    text(font: schrift-titel, weight: "bold", size: 11pt, fill: stone-900, t.titel),
    if t.at("typ", default: none) != none { typ-etikett(t.typ) },
  )
  #v(-3pt)
  #pad(left: 1cm + 4pt)[
    #if vorstand [
      #if t.at("notizen", default: none) != none { notizen-darstellen(t) }
      #if t.at("betrag", default: none) != none [
        #v(2pt)
        #text(size: 9pt, fill: stone-600)[Betrag: #text(weight: "bold", fill: stone-900, chf(t.betrag))]
      ]
    ]
    #let beschluss = beschluss-von(t)
    #if beschluss != none [
      #v(5pt)
      #block(
        width: 100%,
        breakable: false,
        fill: brand-50,
        radius: (right: 3pt),
        inset: (x: 10pt, y: 8pt),
        stroke: (left: 3pt + brand-500),
      )[
        #text(font: schrift-titel, weight: "bold", size: 7.5pt, fill: brand-600, tracking: 0.14em, upper("Beschluss")) \
        #v(2pt)
        #text(fill: stone-900, absaetze(beschluss))
      ]
    ]
  ]
]

#if sichtbare-traktanden.len() > 0 [
  #abschnitt(if vorstand { "Traktanden" } else { "Beschlüsse" })
  #for t in sichtbare-traktanden { traktandum(t) }
]

// ---------------------------------------------------------------- Pendenzen (nur Vorstandsprotokoll)
#if vorstand and pendenzen.len() > 0 [
  #abschnitt("Pendenzen")
  #table(
    columns: (1fr, 4cm, 2.4cm),
    inset: (x: 8pt, y: 7pt),
    stroke: (x, y) => (bottom: 0.6pt + stone-200),
    fill: (x, y) => if y == 0 { brand-700 },
    table.header(
      ..("Aufgabe", "Verantwortlich", "Fällig").map(h => text(font: schrift-titel, weight: "semibold", size: 8pt, fill: white, tracking: 0.06em, upper(h)))
    ),
    ..pendenzen.map(p => (
      p.aufgabe,
      p.at("verantwortlich", default: ""),
      datum-ch(p.at("faellig", default: none)),
    )).flatten(),
  )
]

// ---------------------------------------------------------------- Abschluss
#let naechste = naechste-sitzung-text(feld("naechste_sitzung"))
#if naechste != none [
  #v(10pt)
  #text(font: schrift-titel, weight: "semibold", size: 8.5pt, fill: stone-600, upper("Nächste Sitzung")) #h(8pt) #naechste
]

#if feld("freigabevermerk") != none [
  #v(12pt)
  #block(
    width: 100%,
    breakable: false,
    stroke: 0.8pt + stone-200,
    radius: 3pt,
    inset: 10pt,
  )[
    #text(font: schrift-titel, weight: "semibold", size: 8.5pt, fill: stone-600, upper("Freigabe")) \
    #v(2pt)
    #feld("freigabevermerk")
    #if not ist-entwurf [
      \ #text(size: 8.5pt, fill: stone-600)[Status: #str(status)]
    ]
  ]
]

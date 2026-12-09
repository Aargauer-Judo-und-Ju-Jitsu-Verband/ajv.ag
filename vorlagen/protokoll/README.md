# AJV Protokollvorlage (Typst)

Vorlage für Protokolle des Aargauer Judo und Ju-Jitsu Verbands im Corporate Design von ajv.ag. Aus **einer** YAML-Datei entstehen zwei PDFs:

1. **Vorstandsprotokoll** (intern, vollständig)
2. **Beschlussprotokoll** (kurz, für die Mitgliedclubs)

Getestet mit **Typst 0.15.1**.

## Voraussetzungen

Typst 0.15.1 (oder neuer) installieren, zum Beispiel das Release-Binary von <https://github.com/typst/typst/releases> oder `brew install typst` bzw. `cargo install typst-cli`. Prüfen mit `typst --version`.

Die Schriften liegen im Ordner `fonts/` und werden mit `--font-path fonts` geladen. Es muss nichts installiert werden.

## Kompilieren

Alle Befehle werden im Ordner `vorlagen/protokoll` ausgeführt.

Vorstandsprotokoll (intern):

```
typst compile --font-path fonts --input data=beispiel/protokoll-beispiel.yaml --input variante=vorstand protokoll.typ vorstandsprotokoll.pdf
```

Beschlussprotokoll (für die Mitgliedclubs):

```
typst compile --font-path fonts --input data=beispiel/protokoll-beispiel.yaml --input variante=beschluss protokoll.typ beschlussprotokoll.pdf
```

`--input variante=` darf weggelassen werden, Standard ist `vorstand`.

### Eigene Daten ausserhalb des Ordners

Typst liest nur Dateien unterhalb von `--root`. Liegt die YAML-Datei an einem anderen Ort, wird mit `--root /` gearbeitet und der Pfad **absolut** angegeben:

```
typst compile --root / --font-path fonts --input data=/pfad/zu/protokoll-5-2026.yaml --input variante=beschluss protokoll.typ beschlussprotokoll-5-2026.pdf
```

Echte Protokolle gehören nicht in dieses öffentliche Repository. Der Ordner `daten/` ist deshalb in `.gitignore` eingetragen, ebenso alle erzeugten `*.pdf`.

## Eingabeformat (YAML)

Ein vollständiges Beispiel mit Fantasiedaten steht in `beispiel/protokoll-beispiel.yaml`.

| Feld | Bedeutung |
|------|-----------|
| `titel` | Titel, z. B. `Vorstandssitzung` |
| `sitzungsnummer` | z. B. `5-2026` |
| `datum` | ISO-Datum `2026-12-09`, erscheint als 09.12.2026 |
| `ort` | Sitzungsort |
| `beginn`, `ende` | Uhrzeit, z. B. `"19:30"` (in Anführungszeichen), erscheint als 19:30 Uhr |
| `protokoll` | Protokollführung (nur Vorstandsprotokoll) |
| `status` | `Entwurf` (diagonales Wasserzeichen) oder `Final` (Vermerk in Fusszeile und Freigabefeld) |
| `anwesend`, `entschuldigt` | Listen mit Namen (nur Vorstandsprotokoll, im Beschlussprotokoll nur die Anzahl Anwesende) |
| `traktanden` | Liste, siehe unten |
| `pendenzen` | Liste mit `aufgabe`, `verantwortlich`, `faellig` (nur Vorstandsprotokoll) |
| `naechste_sitzung` | Text oder `datum`, `beginn`, `ort` |
| `freigabevermerk` | Text im Freigabefeld am Schluss (erscheint in beiden Varianten, bitte ohne Namen formulieren) |

Felder pro Traktandum:

| Feld | Bedeutung |
|------|-----------|
| `nr`, `titel` | Nummer und Titel |
| `typ` | `Info`, `Diskussion` oder `Entscheid` |
| `notizen` | Text oder Liste. Einzelne Listeneinträge können als `text: ...` mit `intern: true` markiert werden. Eine Leerzeile trennt Absätze. |
| `beschluss` | Beschlusstext (intern) |
| `beschluss_extern` | Alternativer Beschlusstext für die Mitgliedclubs, falls der interne Text Personen- oder Finanzdetails enthält |
| `betrag` | Optionaler Betrag als Zahl, erscheint als CHF 1'234.50 (nur Vorstandsprotokoll) |
| `intern` | `true` für Traktanden mit Personen- oder Finanzdetails: im Beschlussprotokoll nur sichtbar, wenn `beschluss_extern` gesetzt ist |

### Was die Varianten zeigen

| Inhalt | Vorstandsprotokoll | Beschlussprotokoll |
|--------|--------------------|--------------------|
| Datum, Ort, Zeit | ja | ja |
| Protokollführung, Namen der Anwesenden und Entschuldigten | ja | nein (nur Anzahl Anwesende) |
| Traktanden mit Notizen | alle | nein |
| Beschlüsse | ja | nur Traktanden mit Beschluss; `beschluss_extern` hat Vorrang; `intern: true` ohne `beschluss_extern` entfällt |
| Beträge | ja | nein |
| Pendenzen | ja | nein |
| Nächste Sitzung, Freigabevermerk | ja | ja |

## Corporate Design

Alle Werte stammen aus `DESIGN.md` und `src/styles/global.css` des ajv.ag-Repos und sind in `lib/ajv.typ` hinterlegt.

- **Farben:** Brand-Blau `#3B6FE8` (brand-500, Akzente und Linien), `#2A57C5` (brand-600, Labels), `#1E4299` (brand-700, Kopfzeile und Tabellenkopf), Hintergrund `#EEF4FF` (brand-50), Text `#2B2B28` (stone-800), Überschriften `#1A1A18` (stone-900), Linien `#E2E2DC` (stone-200).
- **Schriften:** Plus Jakarta Sans (Überschriften, Schnitte SemiBold, Bold, ExtraBold) und DM Sans (Fliesstext, Schnitte Regular, Medium, Bold, Italic). Beide Schriften stehen unter der **SIL Open Font License 1.1** und dürfen frei verwendet, eingebettet und weitergegeben werden. Die Lizenztexte liegen in `fonts/OFL-*.txt`. Typst unterstützt die variablen Originaldateien nur eingeschränkt, deshalb liegen statische Schnitte vor, die mit `fontTools` aus den variablen Google-Fonts-Dateien erzeugt wurden (DM Sans mit optischer Grösse 14). Fehlen die Dateien, fällt die Vorlage auf Liberation Sans bzw. DejaVu Sans zurück.
- **Logo:** `assets/ajv_logo.png`, Kopie von `public/images/logo/ajv_logo.webp` (Website-Logo), als PNG konvertiert.
- Die Fusszeile nennt den Verbandsnamen und ajv.ag.

## Dateien

| Datei | Zweck |
|-------|-------|
| `protokoll.typ` | Vorlage (Layout und Logik der beiden Varianten) |
| `lib/ajv.typ` | Farben, Schriften, Helfer (`datum-ch`, `zeit-ch`, `chf`, Wasserzeichen, Bausteine) |
| `beispiel/protokoll-beispiel.yaml` | Beispiel mit Fantasiedaten |
| `fonts/` | Schriften und Lizenztexte |
| `assets/ajv_logo.png` | Logo |

## Schreibweise

Schweizer Stil: Doppel-s statt Eszett, keine Gedankenstriche, Datum 09.12.2026, Beträge CHF 1'234.50. Die Formatierung erledigen die Helfer `datum-ch` und `chf` in `lib/ajv.typ`.

## Hinweis zum Website-Build

Der Ordner liegt ausserhalb von `src/` und `public/` und wird vom Astro- und Netlify-Build nicht berücksichtigt.

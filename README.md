<p align="center">
  <img src="assets/Icon-App-512x512.png" width="88" alt="Register-DeGoogled">
</p>

<h1 align="center">Register-DeGoogled</h1>

<p align="center">
  Inoffizielle Android-App für das Digitale Register in Südtirol.<br>
  Ohne Google-Dienste, ohne Analytics, ohne Konto beim Entwickler.
</p>

<p align="center">
  <a href="https://github.com/ZevroGD/Register-DeGoogled/releases/latest"><img src="https://img.shields.io/badge/Android_APK-GitHub_Releases-18181B?style=for-the-badge&logo=android&logoColor=white" alt="APK bei GitHub Releases herunterladen"></a>
</p>

## Installieren

Lade bei den [Releases](https://github.com/ZevroGD/Register-DeGoogled/releases/latest) die Datei **arm64-v8a** herunter (fast alle Smartphones seit 2017). Nur bei sehr alten Geräten: **armeabi-v7a**. Die App braucht weder Google Play noch die Google-Play-Dienste. Ohne Schulkonto kannst du sie mit Beispieldaten testen: Schule leer lassen, Benutzername und Passwort **`demo`**.

## Was die App kann

Noten (mit Diagramm, Prognose und Fächervergleich), Stundenplan und Kalender, Hausaufgaben und Tests, Mitteilungen, Abwesenheiten, Zeugnis, Unterrichtsinhalte, Benachrichtigungen der Schule und Export als PDF oder CSV. Deutsch, Italienisch, Englisch, Ladinisch. Hell und dunkel.

## Notenrechner

Alle Fächer sind mit deinen echten Noten schon geladen, zum Herumprobieren: Noten ändern, löschen oder dazuerfinden und sehen, wie sich die Durchschnitte bewegen. Pro Fach zeigt er auch, welche Note du für dein Ziel brauchst. Nichts wird gespeichert oder an die Schule geschickt.

## Was anders ist als im Original und bei Tobias Bucci

- **Keine Google-Dienste:** kein Firebase, keine Statistik, keine Absturzberichte. Die App läuft auch ohne Google Play.
- **Nur dein Schulserver:** die App spricht ausschließlich mit dem Server deiner Schule. Ankündigungen und Umfragen vom Server des Originalprojekts sind abgeschaltet.
- **Liquid Glass:** Popups aus Glas, das den Hintergrund bricht, wo das Handy es unterstützt. In den Einstellungen abschaltbar.
- **Glas-Schalter** (mit Liquid Glass): gleiten federnd, folgen dem Finger und werden beim Ziehen zur Linse.
- **Glas-Knöpfe:** Knöpfe mit Glanz und Glasrand. „Volles Liquid Glass“ (für schnellere Handys, standardmäßig aus) lässt sie auch den Hintergrund brechen.
- **Zusätzliche Animationen:** kurze Vibration beim Umschalten, abgerundete Markierungen und große Titel bei Noten und Einstellungen (Legacy-Design). Mit einem Schalter abschaltbar.
- **Übersichtliche Einstellungen** (Legacy-Design): Kategorien statt einer langen Liste, die Suche klappt über die Lupe auf.
- **Schnellerer Start:** eine kurze Überblendung statt der langen Startanimation.
- **Benachrichtigungen oben im Dashboard** (Legacy-Design), mit sanfter Animation beim Gelesen-Markieren.
- **Prüfintervall wählbar:** 15 Minuten bis 6 Stunden, in den Einstellungen der Benachrichtigungen.
- **Kleinere Downloads:** eine APK pro Prozessorart statt einer großen für alle.
- **Eigene App-ID** (`zevrogd.degoogled.register`): läuft neben anderen Versionen.
- **Jahreszeiten auf dem Dashboard:** dezenter Schnee (1. Dezember bis 6. Jänner), Feuerwerk an Silvester und Neujahr, Konfetti vom Unsinnigen Donnerstag bis Faschingsdienstag und eine Fledermaus zu Halloween. Abschaltbar, und aus, wenn die Systemanimationen aus sind.
- **Ruhigere Oberfläche:** Zurück-nach-oben-Taste blendet ein und aus, Nachrichten klappen weich auf.

## Projekt

Unabhängiger Fork von [Tobias Bucci](https://github.com/Tobias-Bucci/digitales_register), der auf dem [Original von miDeb](https://github.com/miDeb/digitales_register) beruht. Nur Android, nur APK über [GitHub Releases](https://github.com/ZevroGD/Register-DeGoogled/releases). Fehler oder Ideen: [Issues](https://github.com/ZevroGD/Register-DeGoogled/issues). Datenschutz: [PRIVACY.md](PRIVACY.md). Technik: [Android-Build](docs/ANDROID_BUILD.md).

### Build-Zeiten

| | Vorher | Jetzt |
| --- | --- | --- |
| Prüfungen nach einem Push | ~10 min | 5,5 min |
| Vom Push zum fertigen Release | ~20 min oder mehr | 12,5 min |

Lizenz: [GNU General Public License v3.0](LICENSE.txt).

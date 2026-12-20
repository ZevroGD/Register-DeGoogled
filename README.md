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

## Was anders ist als im Original und bei Tobias Bucci

- **Keine Google-Dienste:** kein Firebase, keine Statistik, keine Absturzberichte. Die App läuft auch ohne Google Play.
- **Nur dein Schulserver:** die App spricht ausschließlich mit dem Server deiner Schule. Ankündigungen und Umfragen vom Server des Originalprojekts sind abgeschaltet.
- **Schnellerer Start:** eine kurze Überblendung statt der langen Startanimation.
- **Benachrichtigungen oben im Dashboard** (Legacy-Design), mit sanfter Animation beim Gelesen-Markieren.
- **Prüfintervall wählbar:** 15 Minuten bis 6 Stunden, in den Einstellungen der Benachrichtigungen.
- **Kleinere Downloads:** eine APK pro Prozessorart statt einer großen für alle.
- **Eigene App-ID** (`zevrogd.degoogled.register`): läuft neben anderen Versionen.
- **Dezenter Schnee** im Winter (1. Dezember bis 6. Januar) auf dem Dashboard. Er verschwindet, wenn die Systemanimationen aus sind.
- **Ruhigere Oberfläche:** Zurück-nach-oben-Taste blendet ein und aus, Nachrichten klappen weich auf.

## Projekt

Unabhängiger Fork von [Tobias Bucci](https://github.com/Tobias-Bucci/digitales_register), der auf dem [Original von miDeb](https://github.com/miDeb/digitales_register) beruht. Nur Android, nur APK über [GitHub Releases](https://github.com/ZevroGD/Register-DeGoogled/releases). Fehler oder Ideen: [Issues](https://github.com/ZevroGD/Register-DeGoogled/issues). Datenschutz: [PRIVACY.md](PRIVACY.md). Technik: [Android-Build](docs/ANDROID_BUILD.md).

Lizenz: [GNU General Public License v3.0](LICENSE.txt).

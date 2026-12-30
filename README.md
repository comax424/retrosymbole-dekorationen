# Retrosymbole-Dekorationen

Zehn Fensterdekorationen für KDE Plasma 6 nach Vorbildern aus KDE 2 und 3 (B II, Keramik, Plastik, Modern System,
Quartz, Laptop, KStep, OpenLook, RISC OS, Glow). Sie passen zum Symbolthema
[Retrosymbole](https://github.com/comax424/retrosymbole) und übernehmen die Farben des eingestellten Farbschemas.

*Ten window decorations for KDE Plasma 6 modelled on KDE 2 and 3. Retro-B II can group windows of different programs as tabs.*

![Alle zehn Dekorationen, je mit grauem und blauem Farbschema](bilder/alle-zehn-echt.png)

## Installieren

1. [ZIP herunterladen](https://github.com/comax424/retrosymbole-dekorationen/archive/refs/heads/main.zip) und entpacken
2. Die Ordner `kwin4_decoration_qml_retro…` nach `~/.local/share/kwin/decorations/` kopieren (den Ordner bei Bedarf anlegen)
3. Systemeinstellungen → Fensterdekoration → eine der „Retro-…“-Dekorationen auswählen

Getestet mit Plasma/KWin 6.8.4 unter Wayland bei 100 % Skalierung.

## Fenster als Reiter verbinden (Retro-B II)

![Drei Programme in einem Fensterverbund](bilder/b2-reiterverbund.png)

- **Verbinden:** ein Fenster an seinem Reiter auf den Reiter eines anderen ziehen
- **Wechseln:** auf einen Reiter klicken
- **Lösen:** auf den Pfeil ↗ im vorderen Reiter klicken

Verschieben, Größe ändern, Maximieren und Minimieren gelten für den ganzen Verbund, Schließen nur für das vordere Fenster.

## Bekannte Grenzen

- Der Verbund nutzt KWins Skriptschnittstelle (`org.kde.kwin`) in einer Dekoration. Ein KWin-Update kann das stören.
- Verbünde werden nach dem Abmelden nicht wiederhergestellt.
- Fenster mit eigener Titelleiste (etwa viele GTK-Programme) nehmen nicht teil.
- Nicht getestet: Skalierung über 100 %, mehrere Bildschirme oder Arbeitsflächen im Verbund, ältere X11-Programme, durchsichtige Fenster.

## Selbst bauen

`python3 quelle/stile.py` erzeugt neun der zehn Pakete aus `quelle/`. Keramik wird direkt in seinem Ordner gepflegt.

## Lizenz und Urheber

GNU GPL, Version 2 oder später ([COPYING](COPYING)). Die Formen sind nach den alten KWin-Dekorationen neu gezeichnet,
ohne Originalgrafiken oder Originalcode. Die Urheber der Vorbilder stehen in [NACHWEISE.txt](NACHWEISE.txt).

Code und Zeichnungen entstanden mit Claude (Anthropic). Kein offizielles KDE-Projekt.

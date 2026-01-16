# Audio nach AAC Konverter

Ein CLI-Tool zur Konvertierung von Audio-Dateien (einzeln oder ganze Verzeichnisse) in das AAC-Format (.m4a) unter Verwendung von `ffmpeg` und `mise`.

## Voraussetzungen

- **mise**: Das Tool zur Verwaltung von Laufzeiten und Tools. [Installation von mise](https://mise.jdx.dev/getting-started.html).

Das Tool verwendet `mise`, um automatisch `ffmpeg` bereitzustellen.

## Installation

1. Stelle sicher, dass `mise` installiert ist.
2. Führe `mise install` im Projektverzeichnis aus, um ffmpeg zu installieren.

## Nutzung

Führe die Konvertierung über `mise` aus:

```bash
mise run convert [pfad] [Optionen]
```

### Optionen

- `path`: Pfad zu einer einzelnen Datei oder einem Verzeichnis. Wenn kein Pfad angegeben ist, wird das aktuelle Verzeichnis verwendet.
- `-o` oder `--output`: Zielverzeichnis für die konvertierten Dateien. Standardmäßig werden die Dateien im gleichen Verzeichnis wie die Quelldateien gespeichert.
- `-b` oder `--bitrate`: Bitrate für die AAC-Datei (Standard: `192k`).
- `-r` oder `--recursive`: Verzeichnisse rekursiv nach Audio-Dateien durchsuchen.
- `-d` oder `--delete`: Quelldateien nach erfolgreicher Konvertierung löschen (standardmäßig aus).

### Beispiele

```bash
# Aktuelles Verzeichnis konvertieren
mise run convert

# Einzelne Datei konvertieren
mise run convert song.wav

# Alle Audio-Dateien in einem Verzeichnis konvertieren
mise run convert ./mein_album

# Gesamtes Musik-Verzeichnis rekursiv konvertieren und in Zielordner speichern
mise run convert ~/Music -r -o ./output_aac -b 256k

# Dateien konvertieren und danach löschen
mise run convert ./temporaer -d
```

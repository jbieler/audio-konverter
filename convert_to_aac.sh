#!/usr/bin/env bash

# Standardwerte
BITRATE="256k"
OUTPUT_DIR=""
RECURSIVE=false
DELETE_INPUT=false
PATH_ARG=""

# Hilfe-Funktion
show_help() {
    echo "Nutzung: mise run convert [Optionen] [pfad]"
    echo ""
    echo "Optionen:"
    echo "  -o, --output <dir>    Zielverzeichnis"
    echo "  -b, --bitrate <rate>  Audio-Bitrate (Standard: 192k)"
    echo "  -r, --recursive       Verzeichnisse rekursiv durchsuchen"
    echo "  -d, --delete          Eingabedateien nach erfolgreicher Konvertierung löschen"
    echo "  -h, --help            Diese Hilfe anzeigen"
    echo ""
    echo "Wenn kein Pfad angegeben ist, wird das aktuelle Verzeichnis (.) verwendet."
}

# Argumente parsen
while [[ $# -gt 0 ]]; do
    case $1 in
        -o|--output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -b|--bitrate)
            BITRATE="$2"
            shift 2
            ;;
        -r|--recursive)
            RECURSIVE=true
            shift
            ;;
        -d|--delete)
            DELETE_INPUT=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            PATH_ARG="$1"
            shift
            ;;
    esac
done

# Wenn kein Pfad angegeben ist, aktuellen Pfad nutzen
if [[ -z "$PATH_ARG" ]]; then
    PATH_ARG="."
fi

if [[ ! -e "$PATH_ARG" ]]; then
    echo "Fehler: Pfad '$PATH_ARG' existiert nicht."
    exit 1
fi

# Konvertierungsfunktion
convert_file() {
    local input_file="$1"
    local target_file=""

    if [[ -n "$OUTPUT_DIR" ]]; then
        mkdir -p "$OUTPUT_DIR"
        local filename=$(basename "$input_file")
        local base="${filename%.*}"
        target_file="$OUTPUT_DIR/$base.m4a"
    else
        local base="${input_file%.*}"
        target_file="$base.m4a"
    fi

    # Vermeidung von Selbst-Überschreibung (falls Input schon .m4a ist)
    if [[ -e "$target_file" ]] && [[ "$(realpath "$input_file")" == "$(realpath "$target_file")" ]]; then
        echo "Überspringe: $input_file (Eingabe und Ausgabe sind identisch)"
        return 0
    fi

    echo "Konvertiere: $input_file -> $target_file ($BITRATE)..."
    ffmpeg -i "$input_file" -c:a aac -b:a "$BITRATE" -vn -y "$target_file" > /dev/null 2>&1
    
    if [[ $? -eq 0 ]]; then
        if [[ "$DELETE_INPUT" == true ]]; then
            rm "$input_file"
            echo "Gelöscht: $input_file"
        fi
        return 0
    else
        echo "Fehler bei der Konvertierung von $input_file"
        return 1
    fi
}

# Dateien finden
FILES=()
if [[ -f "$PATH_ARG" ]]; then
    FILES+=("$PATH_ARG")
elif [[ -d "$PATH_ARG" ]]; then
    if [[ "$RECURSIVE" == true ]]; then
        while IFS= read -r -d '' file; do
            FILES+=("$file")
        done < <(find "$PATH_ARG" -type f \( -iname "*.mp3" -o -iname "*.wav" -o -iname "*.flac" -o -iname "*.m4a" -o -iname "*.ogg" -o -iname "*.opus" -o -iname "*.alac" -o -iname "*.aiff" \) -print0)
    else
        while IFS= read -r -d '' file; do
            FILES+=("$file")
        done < <(find "$PATH_ARG" -maxdepth 1 -type f \( -iname "*.mp3" -o -iname "*.wav" -o -iname "*.flac" -o -iname "*.m4a" -o -iname "*.ogg" -o -iname "*.opus" -o -iname "*.alac" -o -iname "*.aiff" \) -print0)
    fi
fi

if [[ ${#FILES[@]} -eq 0 ]]; then
    echo "Keine unterstützten Audio-Dateien gefunden."
    exit 0
fi

echo "${#FILES[@]} Datei(en) gefunden."

SUCCESS_COUNT=0
for f in "${FILES[@]}"; do
    if convert_file "$f"; then
        ((SUCCESS_COUNT++))
    fi
done

echo ""
echo "Fertig! $SUCCESS_COUNT von ${#FILES[@]} Dateien erfolgreich konvertiert."

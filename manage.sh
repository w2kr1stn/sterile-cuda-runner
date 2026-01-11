#!/bin/bash

IMAGE_NAME="sterile-cuda-runner"
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Farben
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

show_help() {
    echo -e "${BLUE}Sterile CUDA Runner - Management Interface${NC}"
    echo "Nutzung: cudarunner [Befehl]"
    echo ""
    echo "Befehle:"
    echo "  start <file.py> [args]  Startet ein Python-Skript im isolierten Container"
    echo "  build                   Baut das Docker-Image manuell neu"
    echo "  clean                   Entfernt das Docker-Image und das Cache-Volume restlos"
    echo "  help                    Zeigt diese Hilfe an"
}

build_image() {
    echo -e "${GREEN}🏗️  Baue CUDA-Runner Image...${NC}"
    docker build -t "$IMAGE_NAME" "$BASE_DIR"
}

clean_resources() {
    echo -e "${RED}🧹 Räume sterile-cuda-runner Ressourcen auf...${NC}"
    
    # Container stoppen, falls sie noch laufen (optionaler Safety-Check)
    if [[ "$(docker ps -q -f ancestor=$IMAGE_NAME)" != "" ]]; then
        echo "Stoppe laufende Container..."
        docker stop $(docker ps -q -f ancestor=$IMAGE_NAME)
    fi

    # Image entfernen
    if [[ "$(docker images -q $IMAGE_NAME 2> /dev/null)" != "" ]]; then
        echo "Entferne Docker-Image: $IMAGE_NAME"
        docker rmi "$IMAGE_NAME"
    fi

    # Volume entfernen
    if [[ "$(docker volume ls -q -f name=uv-cache)" != "" ]]; then
        echo "Entferne Docker-Volume: uv-cache (Paket-Cache)"
        docker volume rm uv-cache
    fi
    
    echo -e "${GREEN}✅ System ist wieder steril.${NC}"
}

run_container() {
    if [[ -z "$1" ]]; then
        echo -e "${RED}❌ Fehler: Kein Python-Skript angegeben.${NC}"
        exit 1
    fi

    if [[ "$(docker images -q $IMAGE_NAME 2> /dev/null)" == "" ]]; then
        build_image
    fi

    echo -e "${GREEN}🚀 Starte isolierten Workload: $1${NC}"
    echo -e "${BLUE}📝 Live-Logs werden in '$(pwd)/cuda-run' gespeichert...${NC}"

    # Wir nutzen 'tee', um die Ausgabe im Terminal zu lassen UND zu speichern.
    # '2>&1' stellt sicher, dass auch Errors im File landen.
    # Wir entfernen '-t', damit keine hässlichen ANSI-Steuerzeichen (Farbcodes) 
    # das Log-File unleserlich machen, behalten aber '-i' für Interaktivität.
    docker run --rm -i \
        --gpus all \
        --user $(id -u):$(id -g) \
        --env HOME=/tmp \
        --env UV_CACHE_DIR=/tmp/uv-cache \
        --env UV_PYTHON_INSTALL_DIR=/opt/python \
        --env UV_PROJECT_ENVIRONMENT=/tmp/venv \
        -v "$(pwd):/app" \
        -v "uv-cache:/tmp/uv-cache" \
        "$IMAGE_NAME" \
        python "$@" 2>&1 | tee cuda-run
}

case "$1" in
    build) build_image ;;
    clean) clean_resources ;;
    start) shift; run_container "$@" ;;
    help|--help|-h) show_help ;;
    *) if [[ -n "$1" ]]; then echo -e "${RED}❌ Unbekannter Befehl: $1${NC}"; fi; show_help ;;
esac

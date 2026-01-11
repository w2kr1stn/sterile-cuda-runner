# Sterile CUDA Runner

Dieses Projekt bietet eine isolierte Umgebung für CUDA-beschleunigte Python-Workloads.

## Philosophie
- **No Footprint:** Der Container löscht sich nach der Ausführung selbst (`--rm`).
- **Clean Host:** Keine CUDA-Libraries oder Python-Venvs auf dem Host nötig.
- **Performance:** Nutzt `uv` für extrem schnelle Dependency-Auflösung und einen persistierten Docker-Volume-Cache.

## Nutzung
Der Runner wird über den ZSH-Alias `cuda-run` gestartet:
`cuda-run mein_script.py`

## Wartung
Falls das Dockerfile geändert wird, lösche das alte Image, der Alias baut es automatisch neu:
`docker rmi sterile-cuda-runner`

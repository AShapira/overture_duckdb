# Overture DuckDB GIS – Containerized Dev Setup

This repo provides a ready-to-use, containerized development environment for Python GIS work with Jupyter, DuckDB/Polars, and the geospatial stack (GeoPandas, Rasterio, Fiona, PROJ, GDAL, etc.). It also includes optional Google Drive access and GitHub CLI tooling.

## Prerequisites
- Docker Desktop (Windows/macOS/Linux)
- VS Code + Dev Containers extension (recommended)

## Quick Start (VS Code Dev Container)
1. Create an `.env` based on `.env.example` and set `GDRIVE_HOST_DIR` to your local Google Drive folder if you want it mounted.
2. In VS Code, run: “Dev Containers: Reopen in Container”.
3. After the first build, the `gis` Conda env is active. A Jupyter kernel named “Python (gis)” is registered.

To start Jupyter Lab in the container terminal:

```
jupyter lab --ip 0.0.0.0 --no-browser --NotebookApp.token=$JUPYTER_TOKEN
```

Then open http://localhost:8888 in your browser (token defaults to `dev`).

## Quick Start (Docker Compose only)
- Copy `.env.example` to `.env` and set `GDRIVE_HOST_DIR` as needed.
- Bring the container up:

```
docker compose up -d --build
```

- Exec into the container and start Jupyter:

```
docker exec -it overture_duckdb_dev bash -lc "jupyter lab --ip 0.0.0.0 --no-browser --NotebookApp.token=$JUPYTER_TOKEN"
```

## Project Layout
- `Dockerfile` – Micromamba/Conda-based image with geospatial stack
- `environment.yml` – Conda env for all Python + native GIS deps
- `docker-compose.yml` – Binds workspace and optional Google Drive
- `.devcontainer/devcontainer.json` – VS Code Dev Container config
- `.env.example` – Template for host paths (Google Drive mount)
- `.dockerignore` – Shrinks image build context

## Google Drive Access
There are two supported approaches:

- Host mount (recommended):
  - Set `GDRIVE_HOST_DIR` in `.env` to your Google Drive folder.
  - Access your files at `/data/gdrive` inside the container.

- Rclone remote (alternative):
  - `rclone` is installed in the container; run `rclone config` to add a `gdrive` remote.
  - List files: `rclone ls gdrive:`
  - Optionally mount (Linux-only inside container): `rclone mount gdrive: /data/gdrive &`
  - To reuse your host rclone config, mount it into the container (edit compose to bind `~/.config/rclone/rclone.conf` to `/home/vscode/.config/rclone/rclone.conf:ro`).

Note (Windows): Google Drive for desktop often lives under `C:\\Users\\<you>\\Google Drive\\My Drive` or `C:\\Users\\<you>\\My Drive`. Make sure the path is shared with Docker Desktop.

## Named Local Data Volume
By default a named Docker volume `overture_gis_data` is mounted at `/data` inside the container. It persists across container rebuilds and avoids host filesystem permission issues.

- The volume is created automatically when you run compose.
- To inspect: `docker volume ls | grep overture_gis_data`
- To remove (danger — deletes stored data): `docker volume rm overture_gis_data`

## GitHub Support
- `git` and `git-lfs` are installed in the image.
- GitHub CLI is preinstalled via Dev Container features.

Authenticate in the container:
```
gh auth login    # choose HTTPS + browser/device flow
```

- For SSH workflows, either:
  - Use PAT over HTTPS (easiest), or
  - Mount your SSH keys into the container (edit `docker-compose.yml`) and run `ssh -T git@github.com`.

## Using PostGIS or External DBs
`psycopg2` and `sqlalchemy` are included. Set connection strings via environment variables or notebook secrets. Example:
```
postgresql+psycopg2://user:password@host:5432/dbname
```

## Notes
- The environment uses conda-forge packages to avoid geospatial build headaches and ensure GDAL/PROJ/GEOS compatibility.
- If you add or change Python deps, prefer editing `environment.yml` and rebuilding the image to keep native libraries aligned.

## Troubleshooting
- Windows path sharing: Ensure the drive that hosts your project and Google Drive folder is shared in Docker Desktop.
- Port conflicts: Change the `8888:8888` mapping in `docker-compose.yml` if another app uses 8888.
- Slow solve: First build may take time as Conda resolves geospatial libs; subsequent builds are cached.

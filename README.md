# AT32 Work Bench for macOS

AT32 Work Bench is Artery Technology's graphical configuration utility for AT32 MCUs.  
It generates initialization code, BSP packages, and example projects but does **not** replace your editor/compiler toolchain. This repository packages the official Linux x86_64 release inside a Rosetta-enabled container so you can run the utility on Apple Silicon macOS while keeping BSP assets handy.

## Repository Layout

```sh
├── vendor/
│   ├── AT32_Work_Bench_Linux-x86_64_V1.2.04.deb
│   └── ...                    # Build picks the most recently modified matching .deb
├── Dockerfile                 # Builds the base image with GUI dependencies
├── docker-compose.yml         # OrbStack/Docker compose definition
├── bsp/                       # BSP / firmware library assets mounted to /bsp
├── config/                    # Optional persisted Work Bench config
└── README.md
```

The `bsp` directory is mounted at `/bsp` (read/write) inside the container so Work Bench can access and update firmware libraries or custom component packs.

## Requirements

1. [OrbStack](https://orbstack.dev/) with **x86 virtualization via Rosetta** enabled (Preferences → Containers → x86 virtualization).  
2. [XQuartz](https://www.xquartz.org/) or OrbStack's built-in X11 bridge. Before first launch run `xhost +localhost` to allow container clients.  
3. Docker CLI (`docker compose` command available). OrbStack already bundles it; Docker Desktop works too if configured for amd64.  
4. Optional: place your firmware repositories in the directory above this project so they are shared via the `/projects` volume.

> Not using OrbStack? You can still run the stack with Docker Desktop as long as:
> - Containers run with `--platform linux/amd64` (Rosetta translation).  
> - Your X11 server is reachable from the container and `DISPLAY` is set appropriately.

## Quick Start

```bash
# Build the image (first run or whenever the .deb changes)
docker compose build

# Launch AT32 Work Bench once
docker compose run --rm at32-workbench
```

The container executes `/usr/local/AT32_Work_Bench/AT32_Work_Bench.sh`, which brings up the GUI over X11.  
Need a persistent container? Use `docker compose up at32-workbench` and stop it when you are done.

### Mounted Volumes

- `./bsp → /bsp`: firmware libraries, components, or BSP archives (read/write by default; add `:ro` if you prefer a read-only mapping).  
- `../ → /projects`: exposes the parent directory so Work Bench can export projects next to your other repos.  
- (Optional) Uncomment `./config → /root/.config` in `docker-compose.yml` to persist Work Bench settings, license files, and recent projects.

### Interactive Shell

```bash
docker compose run --rm --entrypoint /bin/bash at32-workbench
```

This opens a shell inside the same environment (volumes + DISPLAY) for troubleshooting or installing extra tooling.

## Dockerfile Highlights

- Uses `ubuntu:22.04` with `--platform=linux/amd64` so Rosetta runs the binaries transparently.  
- Switches to the USTC mirror for faster downloads in mainland China and pre-installs common X11/Qt/GTK/OpenGL libraries to avoid runtime dependency errors.  
- Copies the whole `vendor/` directory into the build context and installs the most recently modified file matching `AT32_Work_Bench_Linux-x86_64_V*.deb`.  
- `CMD` points to the Work Bench launcher script so compose commands immediately pop up the UI.

## FAQ

| Issue | Explanation / Fix |
| --- | --- |
| No window appears | Ensure XQuartz (or OrbStack's X server) is running and that `DISPLAY=host.orb.internal:0` resolves. Run `xhost +localhost` after starting XQuartz. |
| Missing OpenGL/font libraries | Rebuild the image (`docker compose build --no-cache`). Add extra packages to the `Dockerfile` if your use case needs more. |
| Want a newer Work Bench release | Drop the new installer into `vendor/` with the same naming pattern and rebuild. The build selects the most recently modified matching file automatically. |
| Need access to more folders | Add new volume mappings under `volumes` in `docker-compose.yml`, e.g., `~/Firmware:/data/firmware:ro`. |

## Maintenance Tips

1. Avoid committing the vendor `.deb` to public repos; document where to obtain it instead.  
2. Consider tracking BSP libraries as Git submodules or archives so the container always sees the expected layout.  
3. Layer additional tools (e.g., CLI compilers, flashing utilities) in the `Dockerfile` if you want an all-in-one environment.  
4. Periodically prune images/containers with `docker image prune` / `docker system prune` to reclaim disk space.

## Handy Commands

```bash
# Follow logs (useful when debugging X11 or dependency issues)
docker compose logs -f at32-workbench

# Stop and remove containers/networks
docker compose down

# Force a clean rebuild
docker compose build --no-cache && docker compose up
```

---

Use this setup as a bridge: design peripheral configurations and export starter projects with AT32 Work Bench, then continue coding, compiling, and flashing with your preferred IDE or build system on macOS. Apply additional USB/serial mappings to `docker-compose.yml` if you need to pass hardware programmers into the container.

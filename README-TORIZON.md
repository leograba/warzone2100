# Warzone 2100 on Torizon OS 7

The `torizon-7` branch builds Warzone 2100 from upstream source and runs it
alongside Weston over Wayland. The Compose setup follows the Weston service
in the [Torizon IDE Extension V2 CMake GTK4 template][template]. Open
`warzone2100.code-workspace` to run the Compose tasks from VS Code with the
Torizon IDE Extension (ApolloX).

## Run a release

Download `docker-compose.yml` from a `torizon-7-*` [GitHub release][releases]
and run `docker compose up -d` from the download directory. If GHCR requires
authentication, download the matching architecture's image archive from the
same release, run `docker load -i <archive>`, then run
`WARZONE_IMAGE=warzone2100:torizon-7 docker compose up -d`.

## Build from source

Use Docker Engine with the Compose plugin on a Linux `arm64` or `amd64` target
with a display, a DRM/KMS device, and an available virtual terminal. Run the
commands on the target or use a Docker context connected to it. If the target
already runs a compositor, stop it before starting this stack.

```sh
git clone --branch torizon-7 --recurse-submodules https://github.com/leograba/warzone2100.git
cd warzone2100
docker compose up --build
```

For an existing checkout, run `git submodule update --init --recursive` before
building. Compose builds for the Docker engine's native architecture by default.
If the target is short on RAM, start with `BUILD_JOBS=1 docker compose up --build`.

Weston uses a separate container. The game uses Mesa software rendering by
default so it does not depend on a particular GPU vendor's user-space drivers.
Frame rate depends on the target CPU. For a target with Mesa-compatible GPU
drivers, set `LIBGL_ALWAYS_SOFTWARE=0` and, if necessary, set `RENDER_GID` to the
group ID of its render node. For ALSA audio, set `AUDIO_GID` if the target's
`/dev/snd` uses a different audio group ID.

## Select a Weston image

The default compositor is `torizon/weston:4.22.0` for Torizon OS 7
(Scarthgap). The game container uses Debian Forky to build against the SDL3
version required by current Warzone 2100. If the BSP requires a board-specific
Weston image, set `WESTON_IMAGE` in `.env`. For example, use
`torizon/weston-imx8:4.22.0` on supported i.MX 8 boards or
`torizon/weston-am62:4.22.0` on AM62. Set `ACCEPT_FSL_EULA=1` if your
selected image requires the NXP EULA and you accept its terms.

```dotenv
WESTON_IMAGE=torizon/weston-am62:4.22.0
```

Stop the stack with `docker compose down`. Named volumes retain game data and
preferences between runs.

[template]: https://github.com/torizon/vscode-torizon-templates/blob/66fd0fe/cmakeGTK4/docker-compose.yml
[releases]: https://github.com/leograba/warzone2100/releases

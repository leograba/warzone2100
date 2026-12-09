# Warzone 2100 on Torizon OS 8

The `torizon-8` branch builds Warzone 2100 from upstream source and runs it
alongside Weston over Wayland. The Compose setup follows the Weston service
in the [Torizon IDE Extension V2 CMake GTK4 template][template]. Open
`warzone2100.code-workspace` to run the Compose tasks from VS Code with the
Torizon IDE Extension (ApolloX).

## Preview status

The default `torizon/weston:wrynose-rc` image is not yet publicly available.
Release automation checks for both ARM64 and x86-64 Weston manifests before
building and publishing this preview. If you have access to a private nightly
or RC for your board, authenticate to its registry and set `WESTON_IMAGE` in
`.env` before running Compose.

For the stable Weston setup, see the [Torizon OS 7 branch][torizon7].

## Run a release

Download `docker-compose.yml` from a `torizon-8-*` [GitHub release][releases]
and run `docker compose up -d` from the download directory. If GHCR requires
authentication, download the matching architecture's image archive from the
same release, run `docker load -i <archive>`, then run
`WARZONE_IMAGE=warzone2100:torizon-8 docker compose up -d`.

## Build from source

Use Docker Engine with the Compose plugin on a Linux `arm64` or `amd64` target
with a display, a DRM/KMS device, and an available virtual terminal. Run the
commands on the target or use a Docker context connected to it. If the target
already runs a compositor, stop it before starting this stack.

```sh
git clone --branch torizon-8 --recurse-submodules https://github.com/leograba/warzone2100.git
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

Torizon OS 8 uses [Debian Forky and Yocto Wrynose][containers]. The
game uses a Debian Forky image and the compositor defaults to the Wrynose RC.
Use the RC for your board if the BSP requires a board-specific Weston image.
Set `ACCEPT_FSL_EULA=1` if the selected image requires the NXP EULA and you
accept its terms.

```dotenv
WESTON_IMAGE=torizon/weston-imx8:wrynose-rc
```

Stop the stack with `docker compose down`. Named volumes retain game data and
preferences between runs.

[template]: https://github.com/torizon/vscode-torizon-templates/blob/66fd0fe/cmakeGTK4/docker-compose.yml
[releases]: https://github.com/leograba/warzone2100/releases
[containers]: https://github.com/torizon/torizon-containers/tree/forky-wrynose
[torizon7]: https://github.com/leograba/warzone2100/tree/torizon-7

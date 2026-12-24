<p align="center"><img src="art/banner.png" alt="Undermind: an octopus under the surface holds up the web, worker and cleanup processes"></p>

# Undermind

[![CI](https://github.com/eznix86/undermind/actions/workflows/ci.yml/badge.svg)](https://github.com/eznix86/undermind/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/eznix86/undermind)](https://github.com/eznix86/undermind/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-d3202a)](LICENSE)

Run every process in your Procfile, and your cron jobs, from one small binary. Use the same Procfile on your Mac and as PID 1 in a Linux container.

- **One container, several processes.** Run web, workers and scheduled jobs together, without a cron daemon or an init system.
- **A correct PID 1.** Undermind forwards signals, reaps zombies and leaves no process behind.
- **Failures are visible.** When a required process exits, everything stops and the container exits with its code.
- **Built-in cron.** Time zones, timeouts and no overlapping runs.
- **Works in `scratch`.** The Linux binaries are static and need no shell.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/eznix86/undermind/main/install.sh | sh
```

This installs the latest release for Linux (x86-64, arm64) or macOS (Apple silicon), after checking its SHA-256 checksum. It never uses `sudo`.

| Variable | Default | What it sets |
|---|---|---|
| `INSTALL_PATH` | `/usr/local/bin` if writable, else `~/.local/bin` | Directory that receives `undermind` |
| `UNDERMIND_VERSION` | latest release | Release to install, such as `v0.1.0` |

Set a variable on the `sh` side of the pipe:

```sh
curl -fsSL https://raw.githubusercontent.com/eznix86/undermind/main/install.sh | INSTALL_PATH="$HOME/bin" sh
```

You can also download a binary from the [releases page](https://github.com/eznix86/undermind/releases).

## Quick start

Write a `Procfile` with one `name: command` line per process:

```
web: ./server -p $PORT
worker: ./worker
cleanup: ./cleanup
```

Check it, then start it:

```sh
undermind check --cron "cleanup=0 3 * * *"
undermind start --cron "cleanup=0 3 * * *"
```

`--cron` runs `cleanup` every day at 03:00. Without it, `cleanup` is a normal process, and its exit stops everything.

From another terminal:

```sh
undermind status
undermind restart worker
undermind run cleanup
```

## In a container

```dockerfile
FROM debian:trixie-slim
ADD --chmod=755 https://github.com/eznix86/undermind/releases/download/v0.1.0/undermind-linux-x86_64 /usr/local/bin/undermind
COPY . /app
WORKDIR /app
ENTRYPOINT ["undermind", "start", "--cron", "cleanup=0 3 * * *"]
HEALTHCHECK CMD ["undermind", "status"]
```

On arm64, use `undermind-linux-arm64`.

## Examples

| Example | What it shows |
|---|---|
| [`examples/shell`](examples/shell) | web, worker and a cron job as a non-root user |
| [`examples/scratch`](examples/scratch) | An image without a shell, with time zone files added |
| [`examples/playground`](examples/playground) | A mock program to try crashes, slow stops and restarts by hand on a Mac |

The two images choose the binary from Docker's `TARGETARCH`. They need BuildKit and the binaries from `scripts/build`.

```sh
docker build -f examples/shell/Dockerfile -t undermind-example-shell .
docker build -f examples/scratch/Dockerfile -t undermind-example-scratch .
```

## Commands and flags

| Command or flag | What it does |
|---|---|
| `undermind start` | Run the Procfile |
| `undermind check` | Validate the Procfile, schedules and flags, and show each job's next run |
| `undermind status` | List processes and jobs. Exit 0 only if all required processes run |
| `undermind restart NAME` | Stop and start one process or instance |
| `undermind run JOB` | Run one cron job now |
| `-f, --procfile PATH` | File to run (default `Procfile`) |
| `--only a,b`, `--except a,b` | Run only these, or skip these |
| `--scale web=2,worker=3` | Instances per process (default 1) |
| `--no-port` | Leave `PORT` as inherited |
| `--before NAME` | Run to completion first. A failure aborts startup |
| `--can-die a,b` | These can exit without stopping the rest |
| `--cron "NAME=SCHEDULE"` | Run an entry on a schedule. Repeat it for more jobs |
| `--no-cron` | Do not start scheduled jobs |
| `--cron-tz ZONE` | Time zone for schedules (default `TZ`, else UTC) |
| `--cron-timeout SECONDS` | Stop a job that runs longer |
| `--shell auto\|sh\|none` | How to run commands (default `auto`: `/bin/sh` if it exists) |
| `--grace SECONDS` | Wait between stop and kill (default 8) |
| `--log text\|json\|raw` | Log format (default `text`) |
| `--socket PATH` | Control socket (default `/tmp/undermind.sock`) |

The flags from `-f` down to `--log` work with `start` and `check`. `--socket` also works with `status`, `restart` and `run`. Each flag has an environment variable, such as `UNDERMIND_NO_CRON=1`. A flag wins over its variable.

## Build and test

`scripts/build` writes release binaries and `SHA256SUMS` into `dist/`. Name targets to build only some: `linux-x86_64`, `linux-arm64`, `macos-arm64`, `macos-x86_64`. Linux binaries are static and need Docker to build. macOS binaries need a Mac.

```sh
scripts/build
(cd dist && shasum -a 256 -c SHA256SUMS)
```

The unit tests run with Blood. The other suites need the built binaries. `tests/acceptance/run` and `tests/examples` also need Docker.

```sh
blood pkg fetch
blood check && blood lint && blood test
UNDERMIND_LINUX=dist/undermind-linux-arm64 UNDERMIND_MACOS=dist/undermind-macos-arm64 tests/acceptance/run
tests/examples
tests/playground
tests/install
```

On an x86-64 Docker host, use `dist/undermind-linux-x86_64`.

## Blood version

Undermind is built with Blood 0.0.20. The version is pinned in `docker/builder.Dockerfile`, and `scripts/build` refuses any other.

Blood is early pre-alpha, with no backward compatibility before 1.0, and its ownership checker has known gaps. Keep Undermind out of critical production.

## Limits

- A `scratch` image has only UTC unless you add the time zone files.
- Replicas do not coordinate cron. Set `--no-cron` on all but one replica.
- Jobs missed while Undermind was down or the machine slept are not run later.
- Processes are not restarted automatically. Let Docker or Kubernetes restart the container.
- `status`, `restart`, `run` and health checks need the control socket. In an image without `/tmp`, create it or set `--socket`.
- Do not use `docker run --init`. Undermind must be PID 1 to reap orphans.
- Undermind does not balance traffic. More than one `web` instance needs a proxy.
- Intel macOS is best effort. With Blood 0.0.20 it does not cross-compile from Apple Silicon.
- An inherited environment value that is not valid UTF-8 reaches the processes with its bad bytes replaced.
- Windows is not supported.

## Inspiration

Undermind builds on ideas from three projects:

- [tini](https://github.com/krallin/tini), a tiny init for containers: signal forwarding and zombie reaping as PID 1.
- [Hivemind](https://github.com/DarthSim/hivemind), a Procfile runner that keeps things simple.
- [Overmind](https://github.com/DarthSim/overmind), a Procfile manager that restarts one process without stopping the others.

## License

[MIT](LICENSE)

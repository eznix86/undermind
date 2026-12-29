# Development

## Build and test

`scripts/build` writes release binaries and `SHA256SUMS` into `dist/`. Name targets to build only some: `linux-amd64`, `linux-arm64`, `macos-arm64`, `macos-amd64`. Linux binaries are static and need Docker to build. macOS binaries need a Mac.

```sh
scripts/build
(cd dist && shasum -a 256 -c SHA256SUMS)
```

The unit tests run with Blood. The other suites need the built binaries. `tests/acceptance/run`, `tests/examples` and `tests/image` also need Docker.

```sh
blood pkg fetch
blood check && blood lint && blood test
UNDERMIND_LINUX=dist/undermind-linux-arm64 UNDERMIND_MACOS=dist/undermind-macos-arm64 tests/acceptance/run
tests/examples
tests/playground
tests/image
tests/install
```

On an amd64 Docker host, use `dist/undermind-linux-amd64`.

## Example images

Both choose the binary from Docker's `TARGETARCH`. They need BuildKit and the Linux binaries in `dist/`.

```sh
docker build -f examples/shell/Dockerfile -t undermind-example-shell .
docker build -f examples/scratch/Dockerfile -t undermind-example-scratch .
```

## Blood version

Undermind is built with Blood 0.0.26. The version is pinned in `docker/builder.Dockerfile` and in `mise.toml`, and `scripts/build` refuses any other than the first. `mise install` installs it.

Blood is early pre-alpha, with no backward compatibility before 1.0, and its ownership checker has known gaps. Keep Undermind out of critical production.

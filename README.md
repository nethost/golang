# nethost/golang

The `1.27.4` and `1.27` tags select Go 1.27.4 on `nethost/debian:13-slim` for Linux amd64 and arm64. The image includes the official Go toolchain, Git, CA certificates, GCC, G++, Make and pkg-config for cgo builds. The arm64 variant also includes the Gold linker.

When migrating from the Alpine-based 1.20 or 1.21 images, use a glibc-compatible runtime for dynamically linked cgo binaries built on Debian.

Tini runs the requested command as root. The default command is Bash in `/go`. `GOTOOLCHAIN=local` keeps builds on the bundled toolchain. With the default `GOPATH=/go`, executables installed by `go install` are on `PATH` under `/go/bin`.

```sh
docker run --rm nethost/golang:1.27.4 go version
```

To build a local module as your own UID and GID, give Go a writable home for its build cache. Run this from the directory containing `go.mod`.

```sh
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
  -v "$PWD:/src" -w /src nethost/golang:1.27 go build ./...
```

## Build and verify

The Bake wrapper builds both architectures. Use `--print` to inspect the version tags and platforms. Publishing to the four configured registries requires `--push`.

```sh
./debian-1.27/build.sh --print
./debian-1.27/build.sh
```

To load and test a single platform, run these commands from the repository root. Use `arm64` in place of `amd64` to test the arm64 image. The smoke test runs offline and uses an unprivileged UID to compile, externally link, install and run a Go program that calls C.

```sh
./debian-1.27/build.sh --set default.platform=linux/amd64 --load
docker run --rm -i --network none --platform linux/amd64 nethost/golang:1.27.4 \
  sh -s -- 1.27.4 amd64 < tests/smoke.sh
```

For a patch update, set `GOLANG_VERSION` in the Dockerfile and Bake file to the new release and pin the matching official `golang:<version>-trixie` index digest. The Dockerfile checks the installed Go version during the build.

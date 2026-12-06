#!/bin/sh
# Run inside the image with the expected Go version and architecture.
set -eu
version=${1:?expected Go version}
arch=${2:?expected Go architecture}

grep -qx 'VERSION_ID="13"' /etc/os-release
test "$(cat /proc/1/comm)" = tini
test "$(id -u)" = 0
test "$(pwd)" = /go
test "$GOPATH" = /go
test "$GOTOOLCHAIN" = local
test "$GOLANG_VERSION" = "$version"
test -s /etc/ssl/certs/ca-certificates.crt
test "$(go version)" = "go version go$version linux/$arch"

# Exercise the default workspace, C compiler, and install path as an unprivileged user.
setpriv --reuid=65534 --regid=65534 --clear-groups sh -eu <<'SH'
test -w "$GOPATH"
work=$(mktemp -d "$GOPATH/src/nethost-go-smoke.XXXXXXXX")
app=${work##*/}
trap 'rm -rf "$work" "$GOPATH/bin/$app"' 0
cd "$work"
export HOME="$work" GOPROXY=off GOTELEMETRY=off
go mod init "example.test/$app"
cat > main.go <<'GO'
package main

// #include <stdlib.h>
import "C"
import "fmt"

func main() {
	fmt.Println(C.abs(-42))
}
GO
go install -ldflags=-linkmode=external .
test "$(command -v "$app")" = "$GOPATH/bin/$app"
test "$("$app")" = 42
SH

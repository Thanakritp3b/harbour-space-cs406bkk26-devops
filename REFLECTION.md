# Reflection — introduction-to-builds

## What did I do?

I worked on the playground's jenkins machine with `main.go` in `~/app`. My first attempts failed: `./main` did not exist yet, `./main.go` gave "Permission denied" because source code is not an executable, and `go` was "command not found". After adding `/usr/local/go/bin` to `PATH`, `go version` showed go1.27.3 linux/amd64. `go build main.go` produced a `main` binary, and running it printed "Server started on port 4444". Calling `curl localhost:4444` returned `{"Name":"Hello","Description":"World","Url":"localhost:4444"}`. For the stretch tasks, I cross-compiled for linux/arm64 into `main-arm64` and built a stripped version with `-ldflags='-s -w'` into `main-stripped`.

## What was most surprising?

The `file` output was different in more than the CPU architecture. The native `main` is an x86-64 ELF that is **dynamically linked** and needs the interpreter `/lib64/ld-linux-x86-64.so.2`, while `main-arm64` is an ARM aarch64 ELF that is **statically linked**. The source was identical and both are 64-bit Linux ELF files. I had assumed Go binaries were always self-contained. My understanding is that cgo is enabled for native builds, so the `net` package can link against the system C library, and it is disabled by default when cross-compiling. This matters when copying a binary to a machine with an older glibc. Stripping was also a bigger saving than I expected: `du -b` showed 9,789,554 bytes for `main` and 6,643,975 bytes for `main-stripped`, about 32% smaller. The trade-off is losing the symbol table and DWARF debug information, which makes debugging with tools such as a debugger much harder.

## What's still unclear?

I don't fully understand how the linker decides which glibc symbol versions a dynamically linked binary requires. For example, if I build on a newer distribution, which functions pull in a requirement like `GLIBC_2.34`, and how can I check this before shipping? I also want to know what behaviour changes, such as DNS resolution, when I set `CGO_ENABLED=0` to get a static binary.

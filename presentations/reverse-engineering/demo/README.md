# Reverse engineering demo runbook

Story: an old Windows tool makes customer codes. The vendor is gone and the source code is lost.
We need the tool on macOS. Takes about 5 minutes.

We use our own program, so the demo is legal and safe. `original/encoder.c` is the "lost" source:
do not show it during the demo. `port/encoder.c` is the result of the reverse engineering.

## Requirements

- Ghidra (installed: `ghidraRun`).
- mingw-w64 cross-compiler, to build the .exe once: `brew install mingw-w64`.
- Wine, for route A. The Homebrew cask `wine-stable` is disabled since 2026-09-01 (fails
  Gatekeeper). Use a build from https://github.com/Gcenx/macOS_Wine_builds or a CrossOver trial.
  On Apple Silicon, Wine needs Rosetta 2: `softwareupdate --install-rosetta`.
- clang, from the Xcode command line tools, for route B.

## Before the session

```sh
x86_64-w64-mingw32-gcc -O2 -s -o legacy-encoder.exe original/encoder.c
```

`-s` strips the function names, like most real programs. Open Ghidra once, create a project,
import the .exe, and run the auto-analysis, so nothing slow happens live. Record a backup video.

## Live steps

| Step | Command | Say |
|------|---------|-----|
| 1 | `./legacy-encoder.exe Alice` | Fails: "exec format error". macOS cannot read this file. |
| 2 | `file legacy-encoder.exe` | PE32+, x86-64, for MS Windows. Wrong format, wrong CPU. |
| 3 | `strings legacy-encoder.exe \| grep -i -E "legacy\|usage\|code"` | Text gives hints for free. |
| 4 | `x86_64-w64-mingw32-objdump -p legacy-encoder.exe \| grep -E "DLL Name\|SetConsole\|printf\|puts"` | Imports: which Windows functions it calls. |
| 5 | Ghidra: Search, For Strings, "Customer code", follow the reference | This lands in `main`. |
| 6 | Ghidra: open the called function, rename it `legacy_hash` | Constant `0x1505` (5381), multiply by 33, XOR. Names are gone. |
| 7 | `wine legacy-encoder.exe Alice` | Route A: translate. Prints `Customer code: 0C421C47`. |
| 8 | `clang -O2 -o legacy-encoder port/encoder.c && ./legacy-encoder Alice` | Route B: rebuild. Same output. |
| 9 | `file legacy-encoder` | Mach-O, arm64. A real Mac program now. |

The compiler may write `h * 33` as `(h << 5) + h`, and `printf` as `puts`. Both are good
points to show: compiled code is not the code you wrote.

Expected output for `Alice` is `Customer code: 0C421C47`, checked against an independent
Python implementation.

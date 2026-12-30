# /tg/station build script

This build script is the recommended way to compile the game, including not only the DM code but also the JavaScript and any other dependencies.

- VSCode:
  a) Press `Ctrl+Shift+B` to build.
  b) Press `F5` to build and run with debugger attached.
- Windows:
  a) Double-click `BUILD.bat` in the repository root to build (will wait for a key press before it closes).
  b) Double-click `tools/build/build.bat` to build (will exit as soon as it finishes building).
- Linux:
  a) Run `tools/build/build` from the repository root.

The script will skip build steps whose inputs have not changed since the last run.

## Getting list of available targets

You can get a list of all targets that you can build by running the following command:

```
tools/build/build --help
```

## Dependencies

- On Windows, `build.bat` will automatically install a private (vendored) copy of Node.
- On Linux, install Node using your package manager or from <https://nodejs.org/en/download/>.
- On Linux, unless using tgs4 or later you will need to compile rust-g on the server and obtain a .so file, for instructions see https://github.com/tgstation/rust-g

### Updating rust-g

Use the 32-bit assets from the [rust-g release](https://github.com/tgstation/rust-g/releases).
Keep the tracked `rust_g.dll`, release tag, Rust toolchain and both SHA-256 digests in
`dependencies.sh` in sync. The official 7.1.0 Windows DLL reports 7.0.0 through
`get_version`, so verify the asset digest before deployment. TGS and Docker build the
tag with its Cargo.lock. Linux CI uses the release library on Ubuntu 24.04.

Run `tools/ci/rust_g_test.dme` in a separate DreamDaemon with the library on its search
path. Look for `rust-g checks passed`. The test registers a static graph that cannot be
reset within the same process. It does not change the game's pathfinding subsystem.

For Windows PowerShell with BYOND 515 or 516 on PATH, run from the project root:

```powershell
dm.exe tools/ci/rust_g_test.dme
dd.exe tools/ci/rust_g_test.dmb -close -trusted -verbose
```

## Why?

We used to include compiled versions of the tgui JavaScript code in the Git repository so that the project could be compiled using BYOND only. These pre-compiled files tended to have merge conflicts for no good reason. Using a build script lets us avoid this problem, while keeping builds convenient for people who are not modifying tgui.

This build script is based on [Juke Build](https://github.com/stylemistake/juke-build) - follow the link to read the documentation for the project and understand how it works and how to contribute.

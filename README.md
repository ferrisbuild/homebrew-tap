# Homebrew Tap for FerrisBuild

Install the single-binary local FerrisBuild server and CLI (`ferris`) on macOS (`arm64`) or Linux (`arm64`, `amd64`):

```bash
brew tap ferrisbuild/tap
brew install ferris
```

Quickstart:

```bash
ferris start
ferris env --write
bazel build --config=ferris //...
ferris ui
```

See [ferrisbuild/ferrisbuild](https://github.com/ferrisbuild/ferrisbuild) for full documentation.

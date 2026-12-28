# clap-validator-nix

An unofficial Nix package for [clap-validator](https://github.com/free-audio/clap-validator).

## Usage

### Validate a plug-in

```sh
nix run github:kentaro-tools/clap-validator-nix -- validate ./MyPlugin.clap
```

### Install into a profile

```sh
nix profile add github:kentaro-tools/clap-validator-nix
```

### Add to your own flake

```nix
inputs.clap-validator.url = "github:kentaro-tools/clap-validator-nix";
```

Add `clap-validator.packages.${system}.default` to your development shell.

## Supported platforms

| Platform | Nix system |
|----------|------------|
| macOS    | `aarch64-darwin` |
| Linux    | `x86_64-linux`, `aarch64-linux` |

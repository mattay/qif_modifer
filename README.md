# YNAB Import (qif_modifier)

Transforms raw QIF bank transaction files into a cleaned-up format ready for importing into **YNAB** (You Need A Budget).

## Features

- Strips common payee prefixes like `Online Purchase From`, `Payment To`, `Purchase At`, `To`, `From`, etc.
- Splits the payee field on ` - ` — the left side becomes the payee (`P`), the right side becomes the memo (`M`)
- Outputs consistent field ordering: `D`, `P`, `N`, `M`, `T`
- Handles multiple transactions in a single file

## Prerequisites

- [Rust](https://www.rust-lang.org/tools/install) toolchain

## Installation

```sh
git clone <repo-url> qif_modifer
cd qif_modifer
cargo build --release
```

The binary will be at `./target/release/ynab_import`.

## Usage

### Manual

```sh
./target/release/ynab_import input.qif output.qif
```

### Automated (via helper script)

```sh
./run.sh
```

The script:
1. Finds the newest `transactions*.qif` in `~/Downloads/`
2. Removes older duplicates
3. Runs `ynab_import` to produce `transactions_withMemos.qif`
4. Displays the output path

Set `DEV_MODE=true` in `run.sh` to use `cargo run` instead of the release binary.

## How it transforms QIF data

Before                            | After
-----------------------------------|-----------------------------------
`POnline Purchase From Store - shoes` | `PStore` / `Mshoes`
`PPayment To Electric Co`            | `PElectric Co` / `M` (empty)
`PTo Friend`                         | `PFriend` / `M` (empty)

Field ordering is also normalized to `D`, `P`, `N`, `M`, `T`.

## Project structure

```
src/main.rs    — core transformation logic (no external dependencies)
run.sh         — automation script for the download → import workflow
Cargo.toml     — crate manifest (name: ynab_import)
```

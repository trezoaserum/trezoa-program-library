#!/usr/bin/env bash
#
# Patches the TPL crates for developing against a local trezoa monorepo
#

solana_dir=$1
if [[ -z $solana_dir ]]; then
  echo "Usage: $0 <path-to-trezoa-monorepo>"
  exit 1
fi

workspace_crates=(
  Cargo.toml
  themis/client_ristretto/Cargo.toml
)

if [[ ! -r "$solana_dir"/scripts/read-cargo-variable.sh ]]; then
  echo "$solana_dir is not a path to the trezoa monorepo"
  exit 1
fi

set -e

solana_dir=$(cd "$solana_dir" && pwd)
cd "$(dirname "$0")"

source "$solana_dir"/scripts/read-cargo-variable.sh
solana_ver=$(readCargoVariable version "$solana_dir"/sdk/Cargo.toml)

echo "Patching in $solana_ver from $solana_dir"
echo
for crate in "${workspace_crates[@]}"; do
  if grep -q '\[patch.crates-io\]' "$crate"; then
    echo "$crate is already patched"
  else
    cat >> "$crate" <<PATCH
[patch.crates-io]
trezoa-account-decoder = {path = "$solana_dir/account-decoder" }
trezoa-banks-client = { path = "$solana_dir/banks-client"}
trezoa-banks-server = { path = "$solana_dir/banks-server"}
trezoa-bpf-loader-program = { path = "$solana_dir/programs/bpf_loader" }
trezoa-clap-utils = {path = "$solana_dir/clap-utils" }
trezoa-cli-config = {path = "$solana_dir/cli-config" }
trezoa-cli-output = {path = "$solana_dir/cli-output" }
trezoa-client = { path = "$solana_dir/client"}
trezoa-core = { path = "$solana_dir/core"}
trezoa-logger = {path = "$solana_dir/logger" }
trezoa-notifier = { path = "$solana_dir/notifier" }
trezoa-remote-wallet = {path = "$solana_dir/remote-wallet" }
trezoa-program = { path = "$solana_dir/sdk/program" }
trezoa-program-test = { path = "$solana_dir/program-test" }
trezoa-runtime = { path = "$solana_dir/runtime" }
trezoa-sdk = { path = "$solana_dir/sdk" }
trezoa-stake-program = { path = "$solana_dir/programs/stake" }
trezoa-transaction-status = { path = "$solana_dir/transaction-status" }
trezoa-vote-program = { path = "$solana_dir/programs/vote" }
PATCH
  fi
done

./update-trezoa-dependencies.sh "$solana_ver"

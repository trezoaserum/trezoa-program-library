#!/usr/bin/env bash
#
# Updates the trezoa version in all the TPL crates
#

solana_ver=$1
if [[ -z $solana_ver ]]; then
  echo "Usage: $0 <new-trezoa-version>"
  exit 1
fi

cd "$(dirname "$0")"

sed -i'' -e "s#solana_version=v.*#solana_version=v${solana_ver}#" ./ci/trezoa-version.sh

declare tomls=()
while IFS='' read -r line; do tomls+=("$line"); done < <(find . -name Cargo.toml)

crates=(
  trezoa-account-decoder
  trezoa-banks-client
  trezoa-banks-server
  trezoa-bpf-loader-program
  trezoa-clap-utils
  trezoa-cli-config
  trezoa-cli-output
  trezoa-client
  trezoa-core
  trezoa-logger
  trezoa-notifier
  trezoa-program
  trezoa-program-test
  trezoa-remote-wallet
  trezoa-runtime
  trezoa-sdk
  trezoa-stake-program
  trezoa-transaction-status
  trezoa-vote-program
)

set -x
for crate in "${crates[@]}"; do
  sed -i'' -e "s#\(${crate} = \"\)\(=\?\).*\(\"\)#\1\2$solana_ver\3#g" "${tomls[@]}"
done

#
# This file maintains the trezoa versions for use by CI.
#
# Obtain the environment variables without any automatic updating:
#   $ source ci/trezoa-version.sh
#
# Obtain the environment variables and install update:
#   $ source ci/trezoa-version.sh install

# Then to access the trezoa version:
#   $ echo "$solana_version"
#

if [[ -n $SOLANA_VERSION ]]; then
  solana_version="$SOLANA_VERSION"
else
  solana_version=v1.7.11
fi

export solana_version="$solana_version"
export PATH="$HOME"/.local/share/trezoa/install/active_release/bin:"$PATH"

if [[ -n $1 ]]; then
  case $1 in
  install)
    sh -c "$(curl -sSfL https://release.trezoa.com/$solana_version/install)"
    trezoa --version
    ;;
  *)
    echo "$0: Note: ignoring unknown argument: $1" >&2
    ;;
  esac
fi

#!/bin/sh
# Deploy MilestoneVault to a Gno.land testnet.
#
# Prerequisite: the deployer address must hold testnet GNOT from
# https://faucet.gno.land/ (hCaptcha, human step). The key named
# "questboard" must exist in the local gnokey keybase; its password is
# read from .secrets/key-password.txt (mode 600, never committed).
#
# Defaults follow docs.gno.land (14 Dec 2026): current testnet is
# onyx-1, reached via the "latest" endpoint. Override CHAINID/REMOTE
# if a different network is required.
set -eu

export PATH="$HOME/.gno/bin:$PATH"
export GNOROOT="${GNOROOT:-$HOME/.gno/src}"

CHAINID="${CHAINID:-onyx-1}"
REMOTE="${REMOTE:-https://rpc.latest.testnets.gno.land:443}"
KEY="${KEY:-questboard}"
ADDR="g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq"
PKG="gno.land/r/$ADDR/milestonevault"
cd "$(dirname "$0")"

echo "== toolchain =="
gno version
gnokey version

echo "== tests (must be green before an immutable deploy) =="
(cd realm && gno lint . && gno test .)

echo "== balance of $ADDR on $CHAINID =="
gnokey query "bank/balances/$ADDR" -remote "$REMOTE" || true
echo "If the balance is empty, claim from https://faucet.gno.land/ first."

PW_FILE=".secrets/key-password.txt"
[ -f "$PW_FILE" ] || { echo "missing $PW_FILE"; exit 1; }

echo "== simulate addpkg =="
gnokey maketx addpkg \
  -pkgpath "$PKG" \
  -pkgdir ./realm \
  -gas-fee 100000ugnot -gas-wanted 100000000 \
  -max-deposit 10000000ugnot \
  -chainid "$CHAINID" -remote "$REMOTE" \
  -simulate only \
  -insecure-password-stdin "$KEY" < "$PW_FILE"

echo "== broadcast addpkg =="
gnokey maketx addpkg \
  -pkgpath "$PKG" \
  -pkgdir ./realm \
  -gas-fee 100000ugnot -gas-wanted 100000000 \
  -max-deposit 10000000ugnot \
  -chainid "$CHAINID" -remote "$REMOTE" \
  -broadcast \
  -insecure-password-stdin "$KEY" < "$PW_FILE"

echo "Deployed. Browse: https://latest.testnets.gno.land/r/$ADDR/milestonevault"
echo "Wait a few seconds for package approval, then seed demo data (SUBMISSION.md)."

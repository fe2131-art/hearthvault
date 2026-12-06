#!/usr/bin/env bash
# HearthVault — deploy to the Onyx testnet and seed a live demo vault.
#
# Prerequisites:
#   1. Gno toolchain v1.8.x on PATH (gno, gnokey), GNOROOT set.
#   2. The deployer key funded with >= 10 test GNOT from
#      https://faucet.gno.land (Onyx Faucet) for address:
#        g1r3vl49fgey4m0tmy3z07lmk5f4vel2pxcllg9t
#   3. The local RPC relay running (gnokey's Go HTTP client cannot use
#      this VM's egress proxy directly):
#        python3 testnet/rpc_proxy.py 26658 &
#
# Keys (testnet-only, password "test", in testnet/keybase):
#   deployer g1r3vl49fgey4m0tmy3z07lmk5f4vel2pxcllg9t
#   partner  g1hhjqqlvza98crlc05ypsszw5x5th8t6957g3yj
#   payee    g1wcuppu2uz53avn4p6msrl5swd3jt3xlcnkw9ar
set -euo pipefail
cd "$(dirname "$0")"

DEPLOYER=g1r3vl49fgey4m0tmy3z07lmk5f4vel2pxcllg9t
PARTNER=g1hhjqqlvza98crlc05ypsszw5x5th8t6957g3yj
PAYEE=g1wcuppu2uz53avn4p6msrl5swd3jt3xlcnkw9ar
PKG="gno.land/r/$DEPLOYER/hearthvault"
REMOTE=127.0.0.1:26658
KB="-home testnet/keybase"
PW() { printf 'test\n'; }

echo "== deployer balance =="
gnokey query bank/balances/$DEPLOYER -remote $REMOTE

echo "== deploy realm =="
PW | gnokey maketx addpkg -insecure-password-stdin $KB \
  -pkgpath "$PKG" -pkgdir r/hearthvault \
  -gas-fee 20000ugnot -gas-wanted 20000000 \
  -chainid onyx-1 -remote $REMOTE deployer

echo "== fund partner with gas money (1 GNOT) =="
PW | gnokey maketx send -insecure-password-stdin $KB \
  -to $PARTNER -send 1000000ugnot \
  -gas-fee 10000ugnot -gas-wanted 5000000 \
  -chainid onyx-1 -remote $REMOTE deployer

call() { # key func args...
  local key=$1 func=$2; shift 2
  local args=()
  for a in "$@"; do args+=(-args "$a"); done
  PW | gnokey maketx call -insecure-password-stdin $KB \
    -pkgpath "$PKG" -func "$func" "${args[@]}" \
    -gas-fee 10000ugnot -gas-wanted 10000000 \
    -chainid onyx-1 -remote $REMOTE "$key"
}

echo "== seed: create 2-of-2 vault (deployer + partner) =="
call deployer CreateVault "Tavern Treasury" "$PARTNER" 2

echo "== seed: deposit 5 GNOT =="
PW | gnokey maketx call -insecure-password-stdin $KB \
  -pkgpath "$PKG" -func Deposit -args 1 -send 5000000ugnot \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote $REMOTE deployer

echo "== seed: propose 1 GNOT to payee =="
call deployer Propose 1 "$PAYEE" 1000000 "Demo payout from the tavern treasury"

echo "== seed: partner approves -> executes =="
call partner Approve 1

echo "== verify =="
gnokey query bank/balances/$PAYEE -remote $REMOTE
echo "Live board: https://onyx.testnets.gno.land/r/$DEPLOYER/hearthvault"

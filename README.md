# HearthVault — multisig treasuries for Gno.land

**HearthVault** is a shared-treasury realm for [Gno.land](https://gno.land):
a group of owners holds one vault, and money moves only when enough of
them approve the same transfer proposal. Think of it as the tavern's
strongbox — anyone can drop coins in, but the lid only opens when the
keyholders agree.

Built for the **Gnome Tavern Hackathon** (DoraHacks × Gno.land).

## Live deployment (Onyx testnet)

- Realm: `gno.land/r/g1r3vl49fgey4m0tmy3z07lmk5f4vel2pxcllg9t/hearthvault`
- gnoweb: https://onyx.testnets.gno.land/r/g1r3vl49fgey4m0tmy3z07lmk5f4vel2pxcllg9t/hearthvault
- Network: Onyx testnet, chain ID `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land:443`

## Why this exists

Gno.land has tokens (GRC20), NFTs (GRC721), games and boards — but no
simple shared-treasury primitive. Every team, DAO, hackathon squad or
group of friends that wants to hold funds together currently has to
trust one person's wallet. HearthVault is that missing primitive:
one realm, many independent vaults, each with its own owners, threshold
and ledger.

## How it works

| Step | Call | Who | What happens |
|---|---|---|---|
| 1 | `CreateVault(name, ownersCSV, threshold)` | anyone | Creates a vault. The caller is always an owner; `ownersCSV` lists the other owners (comma-separated bech32 addresses). Returns the vault ID. |
| 2 | `Deposit(vaultID)` with ugnot attached | anyone | Funds the vault. Only `ugnot` is accepted; deposits are credited to that vault's own ledger. |
| 3 | `Propose(vaultID, to, amountUgnot, memo)` | owners | Opens a transfer proposal. Proposing counts as the proposer's approval. |
| 4 | `Approve(proposalID)` | owners | Each owner approves once. The approval that reaches the threshold **executes the transfer in the same transaction**. |
| 5 | `CancelProposal(proposalID)` | proposer | Cancels an open proposal before execution. |

Safety properties, all enforced on-chain and covered by tests:

- Coins are custodied by the realm address; a per-vault internal ledger
  keeps vaults' funds strictly separate.
- `Deposit` only accepts direct user calls (`IsUserCall`) and reads the
  real sent envelope (`OriginSend`), so cross-realm callers cannot fake
  or consume a deposit.
- Execution re-checks the vault balance at the moment the threshold is
  reached: if an earlier proposal already spent the funds, the final
  approval aborts loudly (before the approval is recorded) and can be
  retried after a new deposit.
- No admin, no upgrade key, no way to move funds outside the
  propose/approve flow. Owners and threshold are fixed at creation.

The realm renders its own board on gnoweb (`Render`): a vault table on
the home page and, per vault, owners, balance and every proposal with
its approval count. User-supplied names and memos are escaped before
rendering.

## Layout

```
gnowork.toml                  workspace marker (offline dep resolution)
r/hearthvault/
  gnomod.toml
  hearthvault.gno             the realm: vaults, proposals, coin custody
  render.gno                  gnoweb board (home + per-vault pages)
  hearthvault_test.gno        10 unit tests (see below)
testdeps/                     vendored gno.land/p/nt/* test helpers
deploy.sh                     Onyx deployment + demo seeding script
demo/LOCAL_DEMO.md            verified local-devnet walkthrough transcript
```

## Run the tests

Requires the Gno toolchain v1.8.x (`gno`, `gnokey`, `gnodev`).

```sh
export GNOROOT=/path/to/gno   # a gnolang/gno checkout
gno test ./r/hearthvault/
```

All 10 tests pass: vault creation validation, owner dedup, deposit
rules (no-send and foreign-denom aborts, non-owner deposits), proposal
validation, threshold-1 immediate execution, the full 2-of-2 flow with
real coin movement, cancellation rules, the execution-time balance
re-check, rendering, and amount formatting.

The vendored `testdeps/` tree (copies of `gno.land/p/nt/testutils/v0`,
`uassert/v0`, `ufmt/v0` and `gno.land/p/onbloc/diff/v0` from the Gno
examples, Apache-2.0) plus the empty `gnowork.toml` make the tests run
fully offline; the realm itself has **no** `gno.land/p/...` imports —
only native `chain/*` packages — so what is deployed is exactly what is
in `r/hearthvault/`.

## Try it locally

```sh
gnodev local -add-account <your-address>=100000000000ugnot
# then, from another terminal (chain-id dev, remote 127.0.0.1:26657):
gnokey maketx call -pkgpath gno.land/r/hearthvault -func CreateVault \
  -args "Tavern Treasury" -args "<second-owner-address>" -args 2 \
  -gas-fee 10000ugnot -gas-wanted 10000000 -chainid dev \
  -remote 127.0.0.1:26657 <your-key>
```

`demo/LOCAL_DEMO.md` records a complete verified run: create a 2-of-2
vault, deposit 5 GNOT, propose 2 GNOT, second owner approves, recipient
balance increases by exactly 2 GNOT.

## Deploy to Onyx

```sh
./deploy.sh   # see the script header for the faucet + RPC-relay notes
```

## License

MIT for the HearthVault code in `r/hearthvault/`. Vendored files under
`testdeps/` keep their original Apache-2.0 license from the Gno project.

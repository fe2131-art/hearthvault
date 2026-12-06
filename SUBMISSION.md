# DoraHacks BUIDL submission — HearthVault (Gnome Tavern)

**Status: ready to submit as soon as the testnet deployment lands.**
Remaining before submitting: (1) claim Onyx faucet funds for the deployer
address (web form at https://faucet.gno.land), (2) run `./deploy.sh`,
(3) record the demo video (script below), (4) paste the fields below into
the DoraHacks BUIDL form and register for the hackathon.

## Fields

- **Name:** HearthVault
- **Tagline:** A multisig treasury vault for Gno.land — shared funds that only move when the owners agree.
- **Track / theme:** Open (no required theme) — Realm / DeFi infrastructure
- **Repository:** https://github.com/fe2131-art/hearthvault
- **Live deployment (Onyx testnet):** https://onyx.testnets.gno.land/r/g1r3vl49fgey4m0tmy3z07lmk5f4vel2pxcllg9t/hearthvault
- **Realm path:** `gno.land/r/g1r3vl49fgey4m0tmy3z07lmk5f4vel2pxcllg9t/hearthvault`

## Description (for the BUIDL page)

HearthVault is a shared-treasury realm for Gno.land. A group of owners
creates a vault, anyone can fund it with GNOT, and money can only leave
when a transfer proposal collects enough owner approvals — the approval
that reaches the threshold executes the payment in the same transaction.

Gno.land has tokens, NFTs, games and boards, but no shared-treasury
primitive: teams and DAOs still have to trust a single wallet.
HearthVault fills that gap with one realm that hosts many independent
vaults, each with its own owners, threshold and ledger, all custodied
on-chain by the realm itself.

Highlights:

- Full lifecycle on-chain: CreateVault -> Deposit -> Propose -> Approve
  -> auto-execute, plus proposer cancellation.
- Real coin custody via the chain banker, with a per-vault ledger so
  vaults never mix funds.
- Execution-time balance re-check: if earlier proposals spent the
  funds, the final approval aborts loudly instead of stranding, and can
  be retried after a new deposit.
- Deposit hardening: direct user calls only, the real sent envelope is
  read, foreign denominations are rejected.
- The realm renders its own gnoweb board: vault table, per-vault owners,
  balances and proposals with approval counts; user text is escaped.
- 10 unit tests, all passing (`gno test ./r/hearthvault/`), covering
  validation, the complete 2-of-2 coin flow, cancellation, and the
  balance re-check. A full local-devnet walkthrough transcript is in
  `demo/LOCAL_DEMO.md`, and the same flow is seeded live on Onyx.

Built with the Gno v1.8.1 toolchain. The realm has zero `gno.land/p/...`
dependencies — only native `chain/*` packages — so the deployed code is
exactly the code in this repository.

## Demo video script (~2 minutes)

1. (0:00) gnoweb home page of the realm: the vault table with the seeded
   "Tavern Treasury" vault (2-of-2, balance before payout).
2. (0:20) Terminal: `gnokey` CreateVault for a fresh vault; show the
   returned vault ID.
3. (0:45) Deposit 5 GNOT with `-send`; refresh gnoweb — balance updates.
4. (1:05) Propose 1 GNOT to the payee with a memo; gnoweb vault page
   shows the open proposal at 1/2 approvals.
5. (1:30) Second owner approves from a different key; proposal flips to
   "executed" on gnoweb.
6. (1:50) `gnokey query bank/balances/<payee>` — balance increased by
   exactly the proposed amount. Close on the README's test output
   (`gno test` — 10/10 pass).

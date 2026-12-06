# HearthVault local devnet demo — 2026-12-06T11:36:34Z

Flow executed via gnokey against gnodev (chain-id dev):
1. alice CreateVault("Tavern Treasury", bob, threshold=2) -> OK
2. alice Deposit(vault 1) -send 5000000ugnot -> OK
3. alice Propose(1, carol, 2000000ugnot, "Buy tavern supplies") -> OK (open, 1/2 approvals)
4. bob Approve(1) -> OK (executed)
5. carol balance after: 100002000000ugnot (started 100000000000; +2000000 = the proposed 2 GNOT)

## Render("") via gnoweb
 HearthVault — shared treasuries for Gno.land 

 
 

 
 
 <link rel="preload" href="/public/fonts/roboto/roboto-mono-normal.woff2" as="font" type="font/woff2"
 crossorigin />

 
 
 
 

 
 

 
 
 
 
 
 
 
 
 
 
 

 
--
 HearthVault — shared treasuries for Gno.land 
 A multisig vault: a group of owners holds one treasury, and money moves only when enough owners approve the same transfer proposal. Coins are custodied by this realm; each vault keeps its own ledger. 
 Vaults 

## Render("vault/1") via gnoweb
 Vault 1: Tavern Treasury 
 
 Balance: 3 GNOT (3000000 ugnot) 
 Threshold: 2 of 2 owners 
 Created by: g1tn6z00028uthkatmjv9tw2pmsp3kvjnn68tqyz 
 
 Owners 
 
 g1tn6z00028uthkatmjv9tw2pmsp3kvjnn68tqyz 
 g1ahv6k9hlhx46ct4eeyuw7n3ak5hagp5jm3fsy0 
 
 Proposals 
 Proposal 1 — executed 
 
 To: g10vnz3jrzatshpzz4zfq2k04svw3x09x25eev3g 
 Amount: 2 GNOT 
 Memo: Buy tavern supplies 
 Proposer: g1tn6z00028uthkatmjv9tw2pmsp3kvjnn68tqyz 
 Approvals: 2 / 2 
 
 Back to all vaults 
 
 
 
 
 
 
 
 
 
 <path

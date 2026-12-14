# MilestoneVault

**Multi-milestone escrow for freelance work, as a Gno.land realm.**

Clients fund freelance work milestone by milestone. Each milestone's GNOT
sits in the realm's escrow until the client approves the deliverable, the
client rejects it for fixes, the client cancels before work starts
(refund), or the review window lapses with no client action — in which
case anyone can trigger auto-release so a ghosting client can never trap
a freelancer's pay.

Built for the Gnome Tavern hackathon on DoraHacks (submissions close
18 Dec 2026, 01:00 UTC). Original project, MIT licensed.

- **Realm path:** `gno.land/r/g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq/milestonevault`
- **Deployer:** `g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq`
- **Status:** local build complete, tests green. Testnet deployment
  pending faucet funds (hCaptcha step, see below).
- **Toolchain:** Gno v1.8.1 (`gno`, `gnokey`), language version 0.9.

## How it works

1. **Client** calls `CreateContract(freelancer, title, reviewDays)` —
   `reviewDays` (1–30) is how long the client has to judge each
   submission.
2. **Client** funds slices of work with
   `AddMilestone(contractID, label, amount)`, attaching exactly `amount`
   ugnot. Up to 8 milestones per contract; coins stay in escrow.
3. **Freelancer** calls `SubmitMilestone(contractID, idx, deliverable)`
   with a link or short note. The review window starts.
4. **Client** calls `ApproveMilestone` to pay, or `RejectMilestone` to
   send it back for fixes (escrow stays locked, resubmission allowed).
5. If the client does neither before the window lapses, **anyone** can
   call `AutoRelease(contractID, idx)` and the freelancer is paid.
6. Before any submission, the client can `CancelMilestone` for a full
   refund. Once work is submitted, cancellation is impossible.
7. Anyone can `TipFreelancer(contractID, amount)` as a bonus; tips are
   forwarded in the same transaction and never touch escrow.

The realm's `Render` page is the public board: contract list, per-contract
milestone tables, a freelancer leaderboard (milestones paid / GNOT
earned), and a help page — no frontend or server needed to read state.
A static `frontend/index.html` explains the flow and links to the realm.

## Security notes

- Payable entry points require a direct user call
  (`runtime.AssertOriginCall` inline + `cur.Previous().IsUserCall()`)
  before `unsafe.OriginSend()` is read, so an intermediary realm can
  never present the origin-send envelope as its own payment.
- Attached coins must equal the milestone/tip amount exactly; wrong
  denom or amount reverts.
- State is updated before any coins move; payouts use a fresh
  `BankerTypeRealmSend` banker per call, never stored or passed.
- Tips use a `BankerTypeOriginSend` banker, which can only move that
  message's own coins — a tip bug cannot drain escrow.
- Non-payable entry points reject attached coins so nothing is stranded.
- User text (titles, labels, deliverables) rejects Markdown/HTML
  metacharacters, so `Render` output cannot be broken out of.
- Caller identity always comes from `cur.Previous().Address()`, never
  from an address parameter.

## Run the tests

Requires the Gno toolchain v1.8.1 and its source tree for the standard
library (`GNOROOT`):

```bash
export PATH="$HOME/.gno/bin:$PATH"
export GNOROOT="$HOME/.gno/src"   # unpacked gnolang/gno v1.8.1 source
cd realm
gno fmt -w .
gno lint .
gno test -v .
```

Expected: lint clean, **5/5 tests pass** (happy-path approval, reject +
resubmit + cancel refund, auto-release after the review window, guard
rails, tips + Render routes).

## Deploy (testnet)

1. **Faucet (human step):** claim testnet GNOT at
   https://faucet.gno.land/ for the deployer address above. It requires
   an hCaptcha. Pick the current testnet in the dropdown.
2. **Check the balance landed:**

   ```bash
   gnokey query bank/balances/g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq \
     -remote https://rpc.latest.testnets.gno.land:443
   ```

3. **Deploy** with the bundled script (simulates first, then broadcasts):

   ```bash
   ./deploy.sh
   ```

   Defaults target the current testnet (`onyx-1` via the `latest`
   endpoint, per docs.gno.land on 14 Dec 2026; the older test12 is
   archived and staging is down). Override with `CHAINID` / `REMOTE`
   env vars if the hackathon requires a different network. A public
   realm cannot be redeployed at the same path, so deploy only after
   `gno test` is green.
4. **Seed a demo contract** so judges see a live board (commands in
   `SUBMISSION.md`), then record the demo video from `VIDEO-SCRIPT.md`.

After deployment the realm is browsable at
`https://latest.testnets.gno.land/r/g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq/milestonevault`.

## Layout

```
realm/                  the Gno realm (deploy this directory)
  gnomod.toml           module = gno.land/r/<deployer>/milestonevault
  milestonevault.gno    escrow state, entry points, read API
  render.gno            gnoweb board / contract / leaderboard / help
  milestonevault_test.gno
frontend/index.html     static explainer page linking to the realm
deploy.sh               simulate + addpkg to the testnet
SUBMISSION.md           DoraHacks draft + seed commands + checklist
VIDEO-SCRIPT.md         demo video script (under 3 minutes)
```

## License

MIT — see `LICENSE`.

# DoraHacks submission draft — MilestoneVault

Deadline: **18 Dec 2026, 01:00 UTC (08:00 WIB)**. Do not submit until
the realm is deployed live and the demo video link exists.

## Fields

- **Project name:** MilestoneVault
- **Tagline:** Multi-milestone escrow for freelance work on Gno.land,
  with auto-release if the client goes silent.
- **Deployment link:**
  https://latest.testnets.gno.land/r/g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq/milestonevault
- **Realm path:**
  `gno.land/r/g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq/milestonevault`
- **Repository:** https://github.com/kar-agent-id/milestonevault
  (push pending browser login as Kar; secret audit clean 2026-12-14:
  no secret values in git history, `.secrets/` gitignored/untracked)
- **Demo video:** `video/milestonevault-demo.mp4` (captioned slides,
  ≤3 min; upload public/unlisted and paste URL here before submitting)

## Description (paste-ready)

MilestoneVault is a Gno.land realm that escrows freelance payments
milestone by milestone. A client opens a contract naming a freelancer
and a review window (1–30 days), then funds each milestone up front —
the GNOT sits in the realm, not in either party's wallet. The freelancer
submits a deliverable link; the client approves to pay or rejects for
fixes. If the client never decides, anyone can auto-release the payment
after the review window, so ghosting cannot trap a freelancer's earnings.
Before work starts, the client can cancel a milestone for a full refund,
and anyone can tip the freelancer as a bonus.

The realm's Render page is the public board: live contracts, milestone
states, escrow totals, and a freelancer reputation leaderboard, readable
with no frontend or server. A small static page explains the flow.

Security: payable calls require a direct user transaction before the
payment envelope is read, amounts must match exactly, state updates
before coins move, tips use an origin-send banker that cannot touch
escrow, and user text is sanitized against Markdown injection. The
package ships with a 5-test suite (approval, reject/resubmit, cancel
refund, auto-release, guards, tips, Render) — `gno test` green and
`gno lint` clean on Gno v1.8.1.

## Seed demo data (after deploy, before recording)

Uses the deployer key `questboard` as the client. For the freelancer
side of the video, create a second key and faucet-fund it too:

```bash
export PATH="$HOME/.gno/bin:$PATH" GNOROOT="$HOME/.gno/src"
PKG=gno.land/r/g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq/milestonevault
REMOTE=https://rpc.latest.testnets.gno.land:443

# 1. Freelancer demo key (save its mnemonic privately), then claim
#    faucet GNOT for its address at https://faucet.gno.land/
gnokey add freelancer-demo
gnokey list   # note the freelancer g1... address

# 2. Client opens a contract (review window 3 days)
gnokey maketx call -pkgpath $PKG -func CreateContract \
  -args <FREELANCER_G1> -args "Landing page build" -args 3 \
  -gas-fee 100000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote $REMOTE -broadcast questboard

# 3. Client funds two milestones (exact amounts attached)
gnokey maketx call -pkgpath $PKG -func AddMilestone \
  -args 1 -args "Design mockup" -args 2000000 -send 2000000ugnot \
  -gas-fee 100000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote $REMOTE -broadcast questboard
gnokey maketx call -pkgpath $PKG -func AddMilestone \
  -args 1 -args "Final build" -args 3000000 -send 3000000ugnot \
  -gas-fee 100000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote $REMOTE -broadcast questboard

# 4. Freelancer submits milestone 0
gnokey maketx call -pkgpath $PKG -func SubmitMilestone \
  -args 1 -args 0 -args "https://example.com/mockup-v1" \
  -gas-fee 100000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote $REMOTE -broadcast freelancer-demo

# 5. Client approves -> freelancer paid 2 GNOT from escrow
gnokey maketx call -pkgpath $PKG -func ApproveMilestone \
  -args 1 -args 0 \
  -gas-fee 100000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote $REMOTE -broadcast questboard
```

Password prompts: the `questboard` key password is in
`.secrets/key-password.txt` (local only, never commit `.secrets/`).

## Checklist

- [x] Faucet GNOT claimed for deployer `g1dqv5pp72zw3t87pdapgdsh984kq397ukv7j6uq` (hCaptcha, human)
- [x] Deployed on onyx-1 height 1858053, tx XeEFY1zoGSxSei5QrJ8q9VuffaqCIyioNj7u0eOLA34=; Render verified live (see EVIDENCE.md)
- [x] Demo contract seeded; board: Contracts 1, In escrow 3 GNOT, Paid out 2 GNOT (EVIDENCE.md)
- [ ] Public repo pushed (README, LICENSE, realm/, frontend/; **no `.secrets/`**)
- [ ] Demo video recorded + uploaded (VIDEO-SCRIPT.md), link public
- [ ] DoraHacks fields filled from this draft, submitted before 18 Dec 08:00 WIB
- [ ] If winner: KYC completed by 22 Dec for 23–24 Dec payout

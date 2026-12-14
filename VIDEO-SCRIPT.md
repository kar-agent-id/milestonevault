# Demo video script — MilestoneVault (target 2:30, max 3:00)

Record the screen at 1080p. Have ready: the realm board tab, a terminal
with `gnokey` commands from SUBMISSION.md, and the repo page. Speak in
English; keep each scene tight.

## 0:00–0:20 — Problem + hook (board on screen)

> "Freelancers get ghosted after delivering. Clients fear paying before
> work exists. MilestoneVault fixes both with on-chain escrow on
> Gno.land — funded milestone by milestone, released on approval, or
> automatically if the client goes silent."

Show the realm board: stats line (contracts, escrow, paid, refunded).

## 0:20–0:50 — Open + fund (terminal, then refresh board)

Run `CreateContract` (freelancer address, "Landing page build", 3-day
review), then `AddMilestone` twice with exact `-send` amounts.

> "The client opens a contract and funds two milestones. The GNOT now
> sits in the realm's escrow — neither side can touch it unilaterally."

Refresh: contract row appears, escrow total updates. Click into the
contract page, show the milestone table.

## 0:50–1:20 — Submit + approve (terminal, refresh)

Run `SubmitMilestone` as the freelancer, then `ApproveMilestone` as
the client. Query the freelancer balance before/after if time allows.

> "The freelancer submits a deliverable link. The client approves, and
> two GNOT move from escrow to the freelancer in the same transaction.
> Reputation is recorded on the leaderboard."

Show leaderboard page.

## 1:20–1:50 — The differentiator: auto-release + refunds

Show the help page / second milestone still funded.

> "If the client never decides, after the review window anyone can
> call AutoRelease and the freelancer is paid anyway. Before work
> starts, the client can cancel for a full refund. Reject sends a
> milestone back for fixes with the escrow still locked."

Optionally run `TipFreelancer` with 0.25 GNOT and refresh the contract
page to show the tip recorded.

## 1:50–2:20 — Code + tests (repo page, terminal)

> "It's one documented Gno realm plus a Render board — no server.
> Payable calls require a direct user transaction, amounts must match
> exactly, and tips can never touch escrow."

Run `gno test -v .` live: 5/5 pass. Flash `gno lint` clean.

## 2:20–2:30 — Close

> "MilestoneVault: freelance escrow that pays even when clients
> disappear. Realm path and repo are in the submission."

End on the board page with the realm URL visible.

## Recording checklist

- [ ] Realm deployed and seeded (SUBMISSION.md) before recording
- [ ] Terminal font large; no passwords/mnemonics on screen
- [ ] Video public (YouTube unlisted or similar), link in DoraHacks form

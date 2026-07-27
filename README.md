# Handoff

Handoff is a Flutter/Dart case study for agent-assisted local marketplace operations: listing drafts, human review diffs, delivery batching, and append-only audit logs.

It was built for the engineering direction described in Racct's public hiring post: Flutter/Dart, shared domain logic, marketplace flows, pickup/delivery, media upload, recommendations, and agent workflows where users draft, compare, preview, and confirm actions before anything customer-facing happens.

## Why This Should Get a Callback

This is not a clone and not a static landing page. It is a compact product module that shows judgment around the problems local marketplaces actually face:

- sellers post incomplete or risky listings;
- buyers need trust before committing;
- drivers lose money when dispatch is one-off and unbatched;
- AI features need confirmation, diffs, and auditability before they touch production.

The first screen now includes an **instant-offer proof console** that makes the working logic visible immediately: human review gate, route savings, risk flags, audit events, and delivery-window impact.

## What Works

- Upload an item photo in Flutter Web and preview it locally.
- Generate a listing draft from item signal, seller condition, and comparable-price bands.
- Edit the draft and see a real before/after diff.
- Approve the draft and write a structured audit event.
- Compare one-by-one delivery dispatch against a batched route plan.
- Calculate real distance, route time, delivery-window misses, payout, saved miles, and saved minutes from SF coordinates.
- Run a founder demo that simulates a complete operating day.
- Show proof metrics on the command center so a reviewer can see real computation without reading code first.

## What It Does Not Do

- It does not scrape Racct.
- It does not use Racct listings, users, payments, messages, or private APIs.
- It does not require paid API keys.
- It does not pretend to be production routing or fraud infrastructure.

## Stack

- Flutter 3.41
- Dart 3.11
- Flutter Web release build
- Shared Dart models and services inside `lib/main.dart`
- Browser-local file upload
- Local deterministic pricing, risk, diff, audit, and route-optimization logic

## Run

```bash
/Users/meghanarabba/flutter/bin/flutter run -d chrome
```

## Build

```bash
/Users/meghanarabba/flutter/bin/flutter build web --release
```

The release bundle is generated in `build/web`.

## Pitch

> I built Handoff as a working prototype for local marketplace scaling: AI can draft marketplace actions, but every high-impact change is reviewed, diffed, and audited before it affects sellers, buyers, or drivers. It also batches delivery work so handled logistics can stay affordable as local density grows.

## Message to Send

> Hi Jack, I saw the public Flutter/Dart product engineer post and built a small case study around local marketplace trust and dispatch. It is a Flutter Web prototype with shared Dart domain logic for draft, compare, confirm, audit, and route-batching flows. I avoided private data and paid APIs; the goal was to show product judgment and implementation taste rather than copy Racct. Would love to share if useful.

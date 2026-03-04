# Rockwell — Development Roadmap

> [!info] Source
> Parsed from [tasks.csv](tasks.csv) (ClickUp export, 115 tasks). Organized by feature area with priority and milestone tagging.
> Last updated: 2026-03-03

---

## Summary

| Area | MVP | V1 | Backlog (untagged) | Total |
|---|---|---|---|---|
| Bookings | 4 | 27 | 7 | **38** |
| Calendar | 4 | 5 | 5 | **14** |
| Talent | 3 | 10 | 1 | **14** |
| Accounting | 0 | 9 | 0 | **9** |
| Venue | 0 | 8 | 3 | **11** |
| Email / Notifications | 0 | 4 | 1 | **5** |
| Threads | 0 | 4 | 1 | **5** |
| Documents | 2 | 3 | 1 | **6** |
| Guidelines | 0 | 4 | 1 | **5** |
| Agency | 0 | 3 | 0 | **3** |
| System | 0 | 6 | 0 | **6** |
| **Total** | **13** | **83** | **20** | **116** |

### Status Breakdown

| Status | Count | Meaning |
|---|---|---|
| `ready` | 13 | Scoped and ready to build (all MVP) |
| `todo` | 73 | Accepted for V1, needs scheduling |
| `backlog` | 30 | Future / not yet prioritized |

### Priority Scale (P1–P4, lower = higher priority)

| Priority | Count | Interpretation |
|---|---|---|
| P2 (Highest) | 27 | Core features, blocking other work |
| P3 | 13 | Important but not blocking |
| P4 (Lowest) | 42 | Nice-to-have / polish |
| Unset | 34 | Needs triage (mostly MVP/ready items) |

---

## Milestone Definitions

> [!note] MVP (`#mvp`)
> Minimum feature set to launch. All items are status `ready`. These are foundational capabilities that other V1 features depend on. **Ship these first.**

> [!note] V1 (`#v1`)
> First full release. Includes booking lifecycle, notifications, invoicing, and agency mode. Bulk of the work lives here.

> [!note] Backlog (untagged)
> Future enhancements — Google Calendar sync, drag-and-drop, discover page, etc. Deferred until post-V1.

---

## MVP — Ready to Build

> [!success] These 13 items are scoped and unblocked. They represent the minimum viable platform.

### Talent #mvp
- [x] Add unavailability tab to see and manage unavailability `86b77x1h9`
- [x] Add functionality to add unavailability to talent `86b77x1nx`
- [x] Allow setting custom color for DJ (auto-generate if none selected) `86b77x1h7`

### Calendar #mvp
- [x] Add ability to filter by venue `86b77x1jb`
- [x] Add ability to filter by DJ `86b77x1jc`
- [x] Change calendar event display to "time – DJ – venue" `86b77x1jd`
- [x] Unavailability should show as dashed border `86b77x1jg`

### Bookings #mvp
- [x] Change "recurring" to "repeating" (series not linked) `86b77x1m2`
- [x] Remove never-ending recurring option `86b77x1m0`
- [x] Remove yearly recurring `86b77x1kz`
- [x] Max repeating events to 9 weeks `86b77x1m1`

### Documents #mvp
- [x] Add upload functionality `86b77x1qh`
- [x] Dropbox as storage backend `86b77x1qj`

> [!tip] MVP Insight
> The MVP is focused on three things: **calendar visibility** (filters + display), **talent availability** (unavailability CRUD + colors), and **booking constraints** (repeating event guardrails). Documents/uploads round it out. No notifications, no invoicing, no agency mode — those are V1.

---

## V1 — By Feature Area

### Bookings (27 tasks) #v1

The largest feature area. Bookings are the core domain object and touch nearly every other system.

#### Booking Lifecycle & Status Flow `P2`
- [ ] Change "advanced" to "booker advancing" — booker completes → talent advancing → advanced → reconfirm/final confirmation `86b8mww0j`
- [ ] Automatic start at set start time, or 15-min window for manual start check `86b8mww11`
- [ ] Timer check for date — can only start within a certain window `86b8mww0u` *(child of 86b8mww11)*
- [ ] Can only confirm week-of `86b8mwvyx`
- [ ] Does booking require advancement check to skip steps `86b8mww0j`

> [!warning] Lifecycle Complexity
> The advancing/confirmation flow is the most architecturally significant V1 feature. It implies a multi-step state machine with role-based transitions (booker → talent → system). This should be designed carefully alongside the existing XState booking machine in `app/src/machines/`.

#### Booking Creation & Configuration `P2`
- [ ] Add booking types: wedding, house party, private, corporate, venue booking `86b8mwvx7`
- [ ] Auto-select area if only 1 on list, or default to "event-space" `86b77x1kt`
- [ ] Make area and POC required fields `86b77x1kr`
- [ ] Booking setting: who pays (venue vs agency) `86b8mwvz4`
- [ ] Travel requirements checkbox: flight, stay, ground transport, details `86b8mwvxe`
- [ ] Payment terms mandatory — inherit for booking `86b8mww38`
- [ ] Set POC on booking as link to actual user `86b8mwvkv` `P4`
- [ ] Reset all data `86b8mww1h` `P4`

#### Booking Completion `P2`
- [ ] Questions on complete: time changes, pay impact (flat/hourly), feedback/rating, notes, venue staff feedback, pay confirmation `86b8mww1a`

#### Guidelines & Inheritance `P2`
- [ ] Bookings inherit guidelines from venue/area `86b77x1kv`
- [ ] Show inherited guidelines on booking `86b77x1kw`
- [ ] Ability to set event guidelines before creation `86b8nrq2u` / `86b77x1ky`

#### Repeating Events Bug `P4`
- [ ] Fix: repeating dates land on wrong day of week (e.g., Monday selected → recurs on Tuesday) `86b8nrmed`

> [!bug] Known Bug
> When creating a repeating booking, the first date is correct but subsequent dates shift by one day. This is a date calculation bug likely in the recurrence logic.

#### Financial / Rate Handling `P2`
- [ ] Rate margin or percentage when agency is involved `86b8mwvuc`
- [ ] Agent commission: agency keeps percentage difference `86b8mwvuj`
- [ ] When invoicing: talent agency gets commission, store rate `86b8mwvux`

#### Notifications & Workflow `P3–P4`
- [ ] Booking notifications (general) `86b8mwvng` `P3`
- [ ] Cancel/reassign for operations admin `86b8mwvv4` `P3`
- [ ] Notification that booking is not advancing (to talent or booker) `86b8mww35` `P4`

#### Bookings — Talent Side
- [ ] Add ability for talent to mark booking as complete `86b77x1ku` *(status: ready, no tag — likely MVP-adjacent)*

---

### Calendar (5 tasks) #v1

#### Display & Filtering
- [ ] Switch calendar events to use set time if available, otherwise show event time `86b77x1je` `P2`
- [ ] Add advanced view items: venue, area, POC, rate `86b77x1jj` `P4`
- [ ] Make border thicker on blackout dates `86b8mwvqt` `P4`
- [ ] Add filter to toggle blackout visibility `86b8mwvqz` `P4`
- [ ] Enable removing/clearing all calendar filters `86b8nrmj8` `P4`

---

### Talent (10 tasks) #v1

#### Onboarding
- [ ] Talent setup wizard: basic info, logo, W9, tech rider, hospitality rider, press pics `86b8mwvm1` `P2`

#### Availability & Scheduling
- [ ] Talent send avails `86b8mwvww` `P3`
- [ ] Week-of UI: talent confirms they are going to the booking `86b8mwvnn` `P3`
- [ ] Talent dashboard of confirmations `86b8mwvz9` `P3`
- [ ] Confirm week-of / reconfirm 10 days out `86b8mww2t` `P4`
- [ ] Every month send talent reminder of availability `86b8mwvzw` `P4`
- [ ] Calendar should be a copied/shareable link `86b8mww1t` `P4`

#### Admin Controls
- [ ] Disable admin from setting availability (talent-only) `86b8mww02` `P4`
- [ ] Option on talent for permanent blackouts `86b8mww0a` `P4`

---

### Accounting / Invoicing (9 tasks) #v1

> [!important] Architectural Decision Needed
> The accounting system requires decisions on: invoice generation flow, margin/commission calculation, payment term inheritance, and who-pays logic. This touches bookings, venues, and agency mode. Recommend designing the data model holistically before implementing individual tasks.

#### Invoice System `P2`
- [ ] Invoice system (core) `86b8nrqyw`
- [ ] Invoice flow `86b8mwvwm`
- [ ] Bill amount tracking `86b7vqnfa`
- [ ] Invoice target and margin/percentage selection — flag on booking, inherits from agency %, affects status flow `86b7vqn6f`
- [ ] Target/margin flag on booking, inherits from % from agency and venue preference `86b8mwvmv`

#### Payment Terms `P2`
- [ ] Venue payment terms: "they pay talent" vs "we pay talent" `86b7vqnj8`
- [ ] Configurable cancellation terms on venue/agency `86b8mwvvg`
- [ ] Cancellation fee goes to whoever gets the bill `86b8mwvvb`
- [ ] Steps/transitions after pay — for agency mode `86b8mwvvp`

---

### Venue (8 tasks) #v1

#### Onboarding & Profile `P2–P3`
- [ ] Venue setup wizard: manage areas, equipment rider, logo, music guidelines, parking `86b8mwvm6` `P2`
- [ ] Venue profile page `86b8mwvpb` `P3`
- [ ] Venue payment terms (we pay vs they pay) `86b8mwvmj` `P2`
- [ ] Payment terms mandatory on venue `86b8nrfx4` `P2`

#### Venue Operations `P4`
- [ ] Venue dashboard of confirmations `86b8nrdur`
- [ ] Venue calendar feed `86b8mww27`
- [ ] Email of venue's bookings this week `86b8mwvzj`

---

### Email / Notification System (4 tasks) #v1

- [ ] Notifications for booking submitted to DJ `86b77x1q4` `P4`
- [ ] Notifications for booking rejected or accepted by DJ `86b77x1q5` `P4`
- [ ] Notifications system in threads `86b77x1q3` `P4`
- [ ] Availability email: select DJs, dates, send with notes `86b8mwvwa` `P3`

---

### Threads (4 tasks) #v1

- [ ] Create thread as operations admin `86b8mwvpy` `P4`
- [ ] Draft notifications going to talent `86b8mwvq6` `P4`
- [ ] Add permissions on thread system events — hide things from DJ `86b77x1k9` `P4`
- [ ] Thread notifications `86b8mwvn6` `P4`

---

### Documents (3 tasks) #v1

- [ ] Add type to document (e.g., party logo) `86b8mwvrw` `P3`
- [ ] Allow multiple uploads (secondary logos, etc.) `86b8mwvt3` `P2`
- [ ] Add download link to documents `86b8mwvta` `P4`

---

### Guidelines (4 tasks) #v1

> [!info] Guidelines System
> Guidelines are instructional checklists attached to bookings, venues, or areas. They can be informational or actionable (to-do). Both sides (booker + talent) need to acknowledge them.

- [ ] Guidelines as info vs to-do: need-to-have list, both sides acknowledge `86b8mwvxu` `P2`
- [ ] Flyer-provided guideline type `86b8mwvy2` `P2`
- [ ] Upload attachments on guidelines `86b8mwvye` `P2`
- [ ] Completed/approved task tracking on guidelines `86b8mwvyr` `P2`

---

### Agency Mode (3 tasks) #v1

- [ ] Agency mode (core implementation) `86b8nrv04` `P2`
- [ ] Agency dashboard of confirmations `86b8nrdzu` `P4`
- [ ] In agency-managed mode, limit notifications to venue week-of only `86b8mww2z` `P4`

> [!warning] Agency Mode Dependencies
> Agency mode is a cross-cutting concern that affects: booking lifecycle (who advances), financial flows (commission/margin), notifications (what venues see), and invoicing. It should be one of the last V1 features implemented, after the underlying systems are stable.

---

### System / Infrastructure (6 tasks) #v1

- [ ] Session expired handling `86b8mwvtu` `P3`
- [ ] Browser notifications `86b8mwvrn` `P4`
- [ ] CI/CD backend pipeline `86b8nrpcy` `P4`
- [ ] Backend version control `86b8nrpe7` `P4`
- [ ] Frontend version control `86b8nrpdn` `P4`
- [ ] Terms generation for the lawyer `86b8mww3u` `P4`

#### Action Items (non-dev)
- [ ] Send Bryan list of mandatory guidelines `86b8nrh2h` `P4`

---

## Backlog — Post V1

> [!abstract] Deferred
> These items have no milestone tag. They represent future enhancements to revisit after V1 ships.

### Calendar
- [ ] Keyboard shortcuts `86b8nrpnr` / `86b77x1jf`
- [ ] Drag and drop on calendar `86b77x1jk`
- [ ] Google Calendar sync `86b77x1jm`
- [ ] More calendar filters `86b8mwvpq`

### Bookings
- [ ] Clone/duplicate a booking `86b77x1m3` / `86b8nrq8j`
- [ ] Select what options to duplicate `86b77x1m4` / `86b8nrq6n`
- [ ] Combine or override guidelines option `86b77x1kx` / `86b8nrq4m`
- [ ] Change DJ from talent cancellation or other options `86b8mwvu1`
- [ ] Color-coded booking status `86b8mwvp1`
- [ ] Proof of payment for talent `86b8mwvw2`

### Talent
- [ ] Clone unavailability `86b77x1p0`

### Venue
- [ ] Set POC on venue/area as link to actual user `86b8nr4v0`
- [ ] Link talent to specific venue (talent finder) `86b8mwvrd`
- [ ] Discover page `86b8mww3n`

### Threads
- [ ] Mark threads/messages as unread `86b77x1k8`

### Email
- [ ] Schedule recurring availability emails `86b8mwvwd`

### Documents
- [ ] Send documents to email `86b8mwvtg`

---

## Duplicate Detection

> [!caution] Potential Duplicates
> The following tasks appear to describe the same feature under different IDs. Recommend consolidating.

| Task A | Task B | Topic |
|---|---|---|
| `86b77x1m3` clone/duplicate booking | `86b8nrq8j` clone/duplicate booking | Identical |
| `86b77x1m4` select duplicate options | `86b8nrq6n` select duplicate options | Identical |
| `86b77x1kx` combine/override guidelines | `86b8nrq4m` combine/override guidelines | Identical |
| `86b77x1ky` set event guidelines before creating | `86b8nrq2u` set event guidelines before creation | Identical |
| `86b8nrpnr` keyboard shortcuts | `86b77x1jf` keyboard shortcuts to calendar | Overlapping |
| `86b8mwvmv` target/margin flag on booking | `86b7vqn6f` invoice target and margin | Overlapping — merge into one accounting task |
| `86b8mwvmj` venue payment terms | `86b7vqnj8` venue payment terms | Identical |

---

## Recommended Build Order

> [!tip] Suggested Implementation Sequence
> Based on dependency analysis and priority clustering.

### Phase 1 — Foundation (MVP)
1. **Documents**: Upload + Dropbox backend (unblocks attachments everywhere)
2. **Talent**: Unavailability CRUD + color assignment
3. **Calendar**: Filters (venue/DJ) + display format + dashed unavailability borders
4. **Bookings**: Repeating event constraints (rename, limits, remove yearly/never-ending)

### Phase 2 — Core Booking Lifecycle (V1 High Priority)
5. **Booking creation**: Types, required fields, area auto-select, travel requirements
6. **Guidelines system**: Info vs to-do, uploads, acknowledgment, inheritance
7. **Booking status flow**: Advancing rework (booker → talent → advanced → reconfirm)
8. **Booking completion**: Post-gig questionnaire

### Phase 3 — Onboarding & Profiles (V1 High Priority)
9. **Venue setup wizard** + payment terms + profile
10. **Talent setup wizard** + availability flows
11. **Documents**: Multiple uploads, types, downloads

### Phase 4 — Financial Layer (V1 High Priority)
12. **Payment terms**: Venue/agency who-pays logic
13. **Invoice system**: Core flow, margins, commission
14. **Cancellation terms** + fee routing

### Phase 5 — Communication (V1 Medium Priority)
15. **Email notifications**: Booking submitted/accepted/rejected
16. **Thread notifications** + permissions + operations admin threads
17. **Availability emails** (select DJs, dates, send with notes)

### Phase 6 — Agency Mode (V1, Last)
18. **Agency mode core**: Commission model, notification scoping, dashboard
19. **Agency-specific transitions** in booking flow

### Phase 7 — Polish & Infrastructure (V1 Low Priority)
20. **Session handling**, browser notifications
21. **CI/CD** + version control pipelines
22. **Dashboards**: Talent, venue, agency confirmation dashboards
23. **Calendar feeds** + weekly booking emails

---

*Generated from ClickUp export. Task IDs preserved for traceability.*

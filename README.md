# CareerHub — Assignment 1.1: The Job Model & First Widget

## Part 1 — Written Decisions

### Question 1 — Nullability Decisions

| Field | Decision | Domain justification |
|---|---|---|
| `title` | Non-nullable | A job listing without a title isn't a usable listing — it can't exist in any meaningful form. |
| `company` | Non-nullable | Every job is posted by a company; there's no such thing as an "unowned" listing. |
| `location` | Non-nullable | Even a remote job has a location value (e.g. "Remote") rather than being left empty. |
| `salary` | Nullable | Some employers deliberately choose not to disclose pay for a role. |
| `closingDate` | Nullable | Some listings are rolling/ongoing and have no fixed application deadline. |
| `description` | Non-nullable | A job needs some description to be understandable — this is core content, not optional metadata. |
| `employmentType` | Non-nullable | Basic classification (full-time/contract/etc.) is set by the employer on every listing, with no valid "unknown" state. |
| `isOpen` | Non-nullable | Status must always be knowable — a job is never in an undefined state. |

**Most dangerous nullable field:** `closingDate` is the most dangerous field to render without a null check. If forgotten, the card could either crash outright (calling `.day` on `null`) or silently display something like "Closes: null," which a JobSeeker could misread as the job having no deadline at all — leading them to miss an actual closing date, a real and damaging outcome compared to a purely cosmetic issue like a missing salary figure.

### Question 2 — The Salary Type Decision

**Chosen type: `String?`**

Real backend APIs rarely represent salary as a raw `double` or `int`, because pay is often expressed as a range (e.g. "R30 000 – R45 000") and tied to a currency and pay period. My prediction is that CareerHub's Week 2 API will return salary as a pre-formatted string (e.g. `"R30 000 – R45 000 per month"`) or `null`, since formatting money correctly is a business-logic decision usually owned by the backend rather than reconstructed client-side from raw numbers. On screen, the user sees this string directly via the `displaySalary` getter. For the confidential-salary case, the API simply sends `null` — no separate "confidential" flag is needed. `displaySalary` checks for `null` and returns `"Market-related"` instead, keeping one single source of truth and avoiding any risk of a crash or a literal `"null"` appearing on screen.

### Question 3 — Status Representation

**Chosen approach: `bool isOpen`**

**Limitation:** a boolean can only represent two states, but real listings also need `Draft` and `Expired` states. With only `isOpen`, there's no way to distinguish "closed because it expired" from "closed because the employer ended it early" from "not yet published as a draft" — modelling more states would require stacking on extra boolean flags, which quickly becomes error-prone and hard to keep consistent.

**Week 2 Day 2 fix:** Dart **enums** (enhanced enums). An enum like `enum JobStatus { active, closed, draft, expired }` is better because the compiler guarantees the job is always in exactly one of the four valid states, eliminating invalid or ambiguous flag combinations entirely.

### Question 4 — Named Constructor Justification

- **`Job.closed`** — Business scenario: an employer manually closes a listing early (position filled, budget pulled). This constructor forces `isOpen = false` and `closingDate = null` directly, so it's impossible to accidentally create a "closed" job that's still marked open — a mistake a default constructor call could easily make.
- **`Job.remote`** — Business scenario: CareerHub treats "remote" as a first-class hiring category that JobSeekers filter by, so this constructor guarantees `location` is always consistently set to `"Remote"`, avoiding typos or inconsistent phrasing ("remote", "WFH", "Remote work") across listings.

---

## Part 2 — The Job Model

Implemented in `lib/models/job.dart`, covering all fields, both named constructors, the `canApply` and `displaySalary` getters, and a custom `toString()`.

### Scratch Output (`scratch_part2.dart`)
Job(title: Flutter Developer, company: CareerHub, location: Johannesburg, isOpen: true, salary: R30 000 – R45 000 per month, closingDate: 2026-08-01T00:00:00.000)
canApply: true
displaySalary: R30 000 – R45 000 per month

Job(title: Backend Engineer, company: DataWorks, location: Cape Town, isOpen: true, salary: none, closingDate: none)
canApply: true
displaySalary: Market-related

Job(title: UX Designer, company: PixelCraft, location: Pretoria, isOpen: false, salary: none, closingDate: none)
canApply: false
displaySalary: Market-related

Job(title: DevOps Engineer, company: CloudNine, location: Remote, isOpen: true, salary: none, closingDate: none)
canApply: true
displaySalary: Market-related

This confirms: `canApply` is `false` only for the closed job (job 3); `displaySalary` correctly returns the formatted string for job 1 and `"Market-related"` for jobs 2–4; `toString()` produces readable, identifiable debug output for all four jobs.

---

## Part 3 — The JobCard Widget

Implemented in `lib/widgets/job_card.dart`. Accepts a single `Job` object, is const-constructible, uses collection-if to conditionally render the closing date, and calls `job.displaySalary` rather than touching the raw `salary` field.

**Manual verification results:**
- The job with no salary shows "Market-related" — confirmed, no "null" or blank line appears.
- The job with no closing date shows no closing date label at all — confirmed, no "Closes: " placeholder.
- The closed job's card visually communicates its status via a distinct badge colour and a muted accent rail (vs. an indigo rail for open jobs).
- The remote job's location renders correctly as "Remote."
- Toggling a job's `isOpen` value in the hardcoded list and hot-reloading updates the badge and accent rail instantly, without restarting the app — confirmed.

---

## Part 4 — The App Shell

Implemented in `lib/main.dart`. `HomeScreen` is a `StatelessWidget` containing a hardcoded list of four jobs covering all required edge cases: one fully populated open job, one open job with no salary, one closed job (via `Job.closed`), and one remote job (via `Job.remote`). The app title is set to "CareerHub" rather than the default "Flutter Demo."

**Colour choice:** The Material 3 seed colour is a deep indigo (`#4338CA`), chosen deliberately over the default blue to read as professional and trustworthy while still feeling energetic and ambitious — fitting tones for a career platform where users are actively pursuing opportunities.

---

# CareerHub — Assignment 1.2: Responsive List & Adaptive Theme

## Part 1 — Written Decisions

### Question 1 — The constraint your current layout depends on

`Scaffold.body` passes an **unbounded height constraint** down to its child (it only bounds width, not height, because the body is meant to be free to scroll). A `ListView` can accept that directly because `ListView` is designed to work with unbounded height — it uses the unbounded constraint to lay out an unlimited scrolling axis. The problem is the `Column` in between: `Column` gives each child **unbounded height** too (it doesn't parcel out a fixed height to each child), so when `ListView.builder` receives an unbounded height constraint from inside a `Column`, it doesn't know how tall to make itself and Flutter throws a layout error ("vertical viewport was given unbounded height"). The fix is to wrap the `ListView.builder` in an **`Expanded`** widget, so the `Column` allocates it exactly the remaining vertical space instead of an unbounded amount.

### Question 2 — The grid cell problem

**2a. Content inventory**

Looking at the real `JobCard.build()`, `displaySalary` always returns a string (the real salary or the fallback "Market-related"), so the salary row is **never actually conditional** — it always renders. `description` exists on the `Job` model but is not rendered in `JobCard` at all.

Always rendered (regardless of data):
- Title + status badge row
- Company · Location (`_IconRow`)
- Salary line (via `displaySalary` — always shows something)
- Employment type line

Conditionally rendered (only if data present):
- Closing date line — only when `job.closingDate != null`

Not rendered anywhere (currently):
- `description`

Height estimate:
- Margins: 7px × 2 = 14px
- Inner padding: 14px × 2 = 28px
- Title+badge row: ~24px
- Spacing: 8px
- Company/location row: ~20px + 4px spacing
- Salary row: ~20px + 4px spacing
- Employment type row: ~20px

**Minimal card (no closing date): ≈ 142px**
**Maximal card (with closing date): ≈ 166px** (+4px spacing + ~20px)

**2b. childAspectRatio derivation**

Cell width at a 390px screen, 2 columns, 8px outer padding + 8px cross spacing:

```
(390 - 16 - 8) / 2 ≈ 183px
```

Target height is the **maximal** case (166px), so nothing clips:

```
childAspectRatio = 183 / 166 ≈ 1.10
```

**Chosen value: `childAspectRatio: 1.1`**

This is deliberately different from a generic guess: because `displaySalary`'s fallback text means the salary row never disappears, the card doesn't swing wildly in height the way a "field sometimes missing entirely" card would — the only variable element is the one optional closing-date row (~24px).

**2c. What happens if sized for the minimal (142px) case instead?**

The closing-date row (~24px) has nowhere to go. Since the `Column` isn't wrapped in anything scrollable, Flutter throws the classic yellow-and-black diagonal-striped overflow warning at the bottom of the card ("A RenderFlex overflowed by 24 pixels"). It does not clip silently — it visibly breaks. **Not acceptable.** The fix is cheap here specifically because the overflow range is small (~24px): sizing for the max case costs almost nothing in wasted space on cards without a closing date.

### Question 3 — Dark mode breakage audit

| Element | Original code | Classification | Replace with | Why semantically correct |
|---|---|---|---|---|
| Card background | `Colors.white` | Hardcoded | `colorScheme.surface` | The neutral resting container for content — exactly what `surface` represents in both themes. |
| Shadow color | `Colors.black.withOpacity(0.04)` | Hardcoded | `colorScheme.shadow.withOpacity(0.04)` | M3 defines a dedicated shadow role so shadows stay correct instead of assuming black works in dark mode too. |
| Accent rail (open) | `Color(0xFF4338CA)` | Hardcoded | `colorScheme.primary` | This is the seed color — the brand's primary action color, so it is `primary`, not a coincidence. |
| Accent rail (closed) | `Color(0xFFD1D5DB)` | Hardcoded | `colorScheme.outlineVariant` | A muted, non-interactive divider-like color — exactly `outlineVariant`'s job. |
| Badge background (open) | `Color(0xFFFEF3C7)` | Hardcoded | `colorScheme.tertiaryContainer` | Represents a distinct "act now" highlight state — `tertiary` is M3's role for a contrasting accent used for emphasis, separate from the primary brand color. |
| Badge text (open) | `Color(0xFF92400E)` | Hardcoded | `colorScheme.onTertiaryContainer` | Paired "on" role guarantees contrast against `tertiaryContainer` in both themes. |
| Badge background (closed) | `Color(0xFFF3F4F6)` | Hardcoded | `colorScheme.surfaceContainerHighest` | A muted, low-emphasis neutral fill — the semantic slot for "present but inactive." |
| Badge text (closed) | `Color(0xFF4B5563)` | Hardcoded | `colorScheme.onSurfaceVariant` | Secondary/de-emphasized text on a neutral surface. |
| Icon color (`_IconRow`) | `Color(0xFF6B7280)` | Hardcoded | `colorScheme.onSurfaceVariant` | Icons here are supporting, not primary content. |
| Normal text (`_IconRow`) | `Color(0xFF374151)` | Hardcoded | `colorScheme.onSurface` | Primary readable text on the card surface. |
| Muted text — closing date (`_IconRow`) | `Color(0xFF9CA3AF)` | Hardcoded | `colorScheme.onSurfaceVariant` | Deliberately de-emphasized, matching the same role used elsewhere for secondary text. |
| Unused `statusColor` variable | `0xFFF59E0B` / `0xFF9CA3AF` | Hardcoded, dead code | Removed entirely | Computed but never used in the render tree — deleted rather than themed. |

**Text styles:** every `GoogleFonts.inter(fontSize: ..., fontWeight: ..., color: ...)` call in the badge and `_IconRow` was replaced with `Theme.of(context).textTheme.bodySmall` (badge, location line) or `.bodyMedium` (salary), with only `color` overridden via `colorScheme.*` where needed — not a fresh `TextStyle`.

### Question 4 — The extraction decision

**Component extracted:** `JobStatusBadge` (`lib/widgets/job_status_badge.dart`) — the "Open/Closed" pill, previously built inline inside `JobCard` as a `Container` + `Text`.

Applying the three criteria:

1. **Nameable in <5 words?**  "Displays open/closed status pill."
2. **Used in more than one place?**  The same badge will be needed on a job detail screen and an applications-tracking screen later — it's a status indicator, the kind of thing that shows up everywhere in an app like this.
3. **Testable in isolation?** ✅ It only needs a `bool isOpen` — not the whole `Job` object, and no dependency on `JobCard`'s layout or state.

**All three criteria are satisfied.**

**Cost of not extracting:** every future screen that needs to show a job's status would re-implement the same `Container` + `BoxDecoration` + conditional colors + `Text`, so a future design tweak (e.g. adding an "Interviewing" status) would mean hunting down and updating every copy instead of one file — and the status→color mapping couldn't be unit-tested without rendering an entire `JobCard`.

---

## Part 2 — ListView.builder Migration

- Jobs list moved to a `static final List<Job> _jobs` field at class level in `HomeScreen` (not inside `build()`), so Flutter doesn't rebuild the same job objects on every rebuild.
- Added a pinned filter chip row (`SingleChildScrollView` + horizontal `Row` of `ChoiceChip`s: "All", "Remote", "Full-time") above the list — visual only, no filtering logic yet.
- Applied the Question 1 fix: wrapped `ListView.builder` in `Expanded` inside the `Column`, giving it the bounded height it needs.
- `padding: const EdgeInsets.symmetric(vertical: 8)` kept on the `ListView.builder`.
- All four job variants from Assignment 1.1 (fully populated, no salary, closed, remote) are present.

**Verified:** app runs with the chip row pinned at the top (scrollable sideways if it overflows) and the job list scrolling independently below it, with no red error screen or overflow warning.

---

## Part 3 — Adaptive Theming

### 3a — System-aware theme

`main.dart` now defines both `theme` and `darkTheme` using `ColorScheme.fromSeed` with the same seed color, and sets `themeMode: ThemeMode.system`.

### 3b — Hardcoded colours removed

All hardcoded colours in `JobCard` and `JobStatusBadge` were replaced per the Question 3 table above. The unused `statusColor` variable (dead code) was deleted. The `google_fonts` import was removed from `job_card.dart` — all text now routes through `Theme.of(context).textTheme`, so there's a single source of truth for fonts instead of two.

### 3c — Dark mode verification

**Confirmed:**
- App bar, scaffold background, and card backgrounds all switch correctly to dark surfaces
- `JobStatusBadge` (Open/Closed) remains readable in both modes — no light-on-light or dark-on-dark contrast issues
- No hardcoded colours remain in `JobCard`; all colours now reference `colorScheme.*` roles as detailed in the Q3 colour audit table
- Accent rail remains visibly distinct in dark mode (indigo/purple strip, not blending into the background)
- No jarring flash of pure white or pure black

---

## Part 4 — Responsive Layout with LayoutBuilder

- `LayoutBuilder` wraps **only** the scrollable content (the `Expanded` region below the filter chip row) — not the whole `Scaffold`, not the chip row.
- Breakpoint: `constraints.maxWidth >= 600` → `GridView.builder` (two columns); otherwise → `ListView.builder` (single column).
- Shared `_buildCard(BuildContext context, int index)` method used as `itemBuilder` for **both** the list and the grid — no duplicated logic.
- Grid uses `SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.1, crossAxisSpacing: 8, mainAxisSpacing: 8)`, with `childAspectRatio: 1.1` matching the Question 2 derivation exactly.
- `padding: const EdgeInsets.all(8)` on the `GridView.builder`.
- Filter chip row remains pinned above both layouts.

**Layout screenshots:**

Portrait (list layout):
[insert screenshot]

Landscape (grid layout, Pixel 8 emulator, width > 600px):
[insert screenshot]

**Confirmed:** rotating to landscape switches to the two-column grid with the chip row still pinned above it and no overflow (even the card with the closing date row fits comfortably). Rotating back to portrait returns the single-column list.

---

## Part 5 — Widget Extraction

Extracted the "Open/Closed" pill into `lib/widgets/job_status_badge.dart` as `JobStatusBadge`, per the Question 4 justification.

- `StatelessWidget`, const-constructible (single `final bool isOpen` field, plain constructor).
- Accepts only `isOpen` — not the full `Job` object.
- Colours pulled from `colorScheme.tertiaryContainer` / `colorScheme.onTertiaryContainer` (open) and `colorScheme.surfaceContainerHighest` / `colorScheme.onSurfaceVariant` (closed) — no hardcoded colours.
- No business logic — purely presentational.
- `JobCard` updated to call `JobStatusBadge(isOpen: job.canApply)` in place of the inline `Container` + `Text`.

**Verified:** in the Flutter Outline panel, `JobStatusBadge` appears as its own named node inside `JobCard`'s widget tree — not an anonymous subtree. App behavior in light and dark mode is unchanged, since only the code location moved, not the colors or logic.

---

## Submission Checklist

**Part 1 — Written decisions**
- [x] Question 1: Crash explanation names the specific widget and the fix
- [x] Question 2: Grid aspect ratio is derived from content estimates, not guessed
- [x] Question 3: Every colour in JobCard and JobStatusBadge is classified and justified
- [x] Question 4: Extraction is justified against the three criteria — not just asserted

**Part 2 — ListView.builder**
- [x] Jobs list is `List<Job>` — not a wrapper type
- [x] Jobs list is `static final` at class level, not inside `build()`
- [x] `ListView.builder` with `itemCount` and `itemBuilder` is used
- [x] Filter chip row is present and pinned above the list
- [x] Layout does not crash when filter row and list are combined (Question 1 fix applied)
- [x] All four job variants from Assignment 1.1 are present

**Part 3 — Adaptive theming**
- [x] `darkTheme` added with same seed colour and `brightness: Brightness.dark`
- [x] `themeMode: ThemeMode.system` set
- [x] No hardcoded colour values remain in JobCard or JobStatusBadge
- [x] All text styles in JobCard use `textTheme.*` references

**Part 4 — LayoutBuilder**
- [x] LayoutBuilder controls list vs grid at the 600px breakpoint
- [x] Both layouts use the same `_buildCard` method — no duplicated itemBuilder logic
- [x] `childAspectRatio` matches the value justified in Question 2
- [x] Filter chip row remains above both layouts
- [x] Portrait (list) and landscape (grid) 

**Part 5 — Widget extraction**
- [x] Extracted widget is const-constructible
- [x] Extracted widget uses only theme colours
- [x] JobCard uses the extracted widget — no inline duplication
- [x] Extraction satisfies at least two of the three criteria from Question 4
- [x] README confirms which criteria are met

---

# CareerHub — Assignment 1.3: Live State & Reactive Filters

**Date:** 2026-07-12

---

## Part 1 — Written Decisions

### Question 1 — ref.watch versus ref.read

`ref.watch(provider)` does two things at once: it reads the provider's current
value, and it subscribes the calling widget to every future change in that
value. `ref.read(provider)` only does the first thing — it reads the value
one time, right now, with no subscription attached.

`build()` is the function whose entire job is to turn state into UI, and it
gets re-invoked by the framework whenever a widget needs to redraw. If a
provider's value changes but nothing told Flutter to rebuild this widget, the
new value simply never reaches the screen — so `build()` needs `watch`
specifically because `watch` is what wires "provider changed" to "widget
rebuilds." `ref.read` inside `build()` would fetch the correct value the
first time, but the subscription would never exist, so later changes are
invisible to this widget.

`onSelected` is a callback, not a render function — it runs once per tap,
performs a single action (update the provider), and returns. It has no
ongoing "build" to attach a subscription to, so a `watch` call there would
either throw or silently register a subscription that gets torn down and
re-created on every rebuild for no benefit. `read` is correct here because
the callback doesn't need to react to future changes — it needs to fire an
update and be done.

**What the user observes if this is reversed:**
- `read` in `build()`: tapping a filter chip appears to do nothing. The
  provider's value updates internally, but the screen is frozen on
  whatever it rendered on the first frame — this is the exact "looks
  interactive, does nothing" bug from Assignment 1.2, reintroduced through
  the provider layer instead of the missing callback.
- `watch` in `onSelected`: at best, wasted subscription churn on every
  rebuild; at worst, a Riverpod runtime error, because `watch` assumes it's
  being called during a widget's build phase and there isn't one here.

---

### Question 2 — Choosing the right provider for each piece of state

| Data | Provider type | Justification |
|---|---|---|
| Full list of jobs (async, simulated delay) | `FutureProvider<List<Job>>` | This is a one-shot asynchronous read that produces a single `List<Job>` result and naturally exposes `AsyncValue` (loading/data/error) for free — exactly the three UI states this assignment requires. |
| Selected filter label | `StateProvider<String>` | It's a single small piece of UI state that gets wholesale-replaced on each tap, with no derivation or async work involved — `StateProvider` is built exactly for "hold one value, let something set it directly." |
| Filtered list (derived) | `Provider<AsyncValue<List<Job>>>` | This value is never set directly by anyone — it only ever exists as a pure function of the other two providers. A plain `Provider` recomputes it automatically whenever either dependency changes, which is what "derived" means. |

**The manual-sync bug:** storing the filtered list in its own
`StateProvider<List<Job>>` and updating it by hand introduces a **stale
derived state bug** (a state-synchronization bug) — a copy of data that can
silently drift out of sync with its source because updating it is now a
manual step someone has to remember, rather than an automatic consequence of
the source changing.

**Concrete CareerHub scenario:** the user taps "Full-time," which updates
the manually-synced filtered list correctly. Then they hit the retry button
after a simulated network failure, and the jobs list reloads with a new
job added server-side. If the developer forgot to also re-run the filter
logic on this reload path (easy to forget — it's a second place, not the one
place), the screen keeps showing the *old* filtered list, now silently
missing the new job, with nothing about the UI indicating anything is wrong.

---

### Question 3 — AsyncValue and your UI contract

- **Loading:** show a centered spinner — the user should always get instant
  confirmation that something is happening rather than facing a blank
  screen and wondering if the app is frozen.
- **Error:** show an icon, a short human-readable message, and a retry
  button — the user should never see a raw exception or stack trace, and
  should always have an obvious way to try again without restarting the app.
- **Data:** hand the resolved list to the existing layout logic — once data
  exists, get out of the way and let the UI the user is used to (grid/list)
  render normally.

**The fourth condition:** within the data case, the widget must check
whether the *filtered* list is empty — not just whether the raw jobs list
loaded successfully. If this check is skipped, a filter with no matches (or
a first-load timing issue) renders a blank body with zero cards and zero
explanation, which reads to the user as a bug rather than "no results."
The fix is a simple `if (jobs.isEmpty)` branch inside the `data` callback
that renders a short "No jobs match this filter" message instead of an
empty list view.

---

### Question 4 — What your test is about to break and why

**Failure mode 1 — architecture change to ConsumerWidget.**
`HomeScreen` now reads from Riverpod providers, which only exist inside a
`ProviderScope`. The existing test pumps `CareerHubApp` (or `HomeScreen`)
directly with no `ProviderScope` ancestor, so any `ref.watch`/`ref.read`
call inside `build()` will throw at pump time because there's no provider
container to resolve against.
**Fix:** wrap the pumped widget in `ProviderScope(child: ...)` in the test.

**Failure mode 2 — async loading.**
The job list is no longer available synchronously on the first frame — it's
behind a `Future.delayed` inside `jobsProvider`. The existing test asserts
job card text immediately after `pumpWidget`, but at that point the provider
is still in its loading state, so the cards don't exist yet and the
assertions fail.
**Fix:** after `pumpWidget`, call `await tester.pump(const Duration(...))`
with a duration at least as long as the simulated delay (or
`pumpAndSettle()`) before asserting on card content, so Flutter's fake-async
clock actually advances past the `Future.delayed` and the provider resolves
to its data state.

---

## Part 2 checklist notes
- `flutter_riverpod` added to `pubspec.yaml`
- `ProviderScope` wraps `runApp` in `main.dart`
- Job data lives in `lib/providers/job_providers.dart`, not on `HomeScreen`
- Filter labels `Remote` and `Full-time` each match at least one job
  (`DevOps Engineer` → Remote; `Flutter Developer`, `UX Designer`,
  `DevOps Engineer` → Full-time)

-----

# CareerHub — Assignment 1.4: Deep Navigation & Route Architecture

**Date:** 2026-07-13

---

## Part 1 — Written Decisions

### Question 1 — Route tree
StatefulShellRoute.indexedStack
├── Branch 0 — Jobs tab
│   └── /jobs              → HomeScreen (jobs list)        [inside shell]
│       └── /jobs/:id      → JobDetailScreen                [inside shell]
├── Branch 1 — Saved tab
│   └── /saved             → SavedScreen                    [inside shell]

**Is the job detail screen inside or outside the shell?**
Inside — the NavigationBar stays visible. The App Store keeps its bottom
tab bar visible when you open an individual app's detail page; you're still
"browsing," not entering a separate flow like checkout. CareerHub's job
detail screen is the same kind of browsing action, not a modal task, so
hiding navigation there would remove a wayfinding cue the user doesn't
expect to lose mid-browse.

**Initial URL:** `/jobs` — the app opens directly on the Jobs tab root.

**URL when reading the third job's detail:** `/jobs/3` (assuming that job's
`id` is `3`). The URL encodes the job's identity, not its position, so this
is stable regardless of which filter was active when the user navigated in.

**Back button from the detail screen:** pops back to `/jobs`, staying on the
Jobs branch, NavigationBar still visible throughout.

**Back button after opening `/jobs/3` directly via a notification:** because
`/jobs/:id` is nested as a *child route* of `/jobs` in the tree (not a
sibling), GoRouter builds that branch's navigator stack as
`[/jobs, /jobs/3]` even on a cold, direct deep link. Pressing back lands the
user on the jobs list, not outside the app or on some undefined screen — the
route tree supports this by construction, with no extra code required.

---

### Question 2 — context.go vs context.push

| Action | Method | Why (in terms of what the user expects "back" to do) |
|---|---|---|
| a) Tap a job card → detail slides in | `context.push` | The user is drilling into detail; back should return them to exactly the list state they left, not somewhere else |
| b) Tap the "Saved" tab | `goBranch` (shell's equivalent — switches branch without adding a stack entry) | Tabs are parallel destinations, not a forward step in a flow; back shouldn't unwind across tabs |
| c) "Log Out" button | `context.go('/login')` | Logging out replaces the entire navigation state; back must never be able to return into now-invalid authenticated screens |
| d) "Browse Similar Roles" on the detail screen | `context.go('/jobs?filter=...')` | See below |

**The wrong choice for (d) is `context.push`.** If "Browse Similar Roles" pushes
a new jobs-list screen on top of the current detail screen every time it's
tapped, each tap adds another list screen to the stack. A user who taps a
job → browses similar → taps another job → browses similar again ends up
several screens deep, and pressing back doesn't return them to where they
expect — it unwinds through a pile of duplicate list screens one at a time
instead of just going back one meaningful step. `go` replaces the current
location on that branch instead, keeping the stack from growing unbounded.

---

### Question 3 — Why IDs in URLs, not objects or indices

**Scenario 1 — filter collision.** Under the "All" filter, index `2` in the
list might be *UX Designer*. Switch to the "Full-time" chip, and index `2`
in the *filtered* list is now a different job — filtering changes both
which jobs are included and their order. A URL built from index alone can't
disambiguate between these without also encoding which filter was active
at the time, which defeats the entire purpose of having a stable URL.

**Scenario 2 — data reload.** After a retry or a server-side refresh, the
underlying job list can be reordered or have entries added or removed.
Index `2` that pointed to one job before the reload can silently point to a
completely different job afterward — nobody edited anything on screen, the
data underneath the index just shifted.

**Push notification paragraph.** For a position-based URL to work correctly,
the app would need the exact same filter selected, the exact same sort
order, and the exact same underlying job list (no additions, removals, or
reorders) at the moment the notification is tapped as existed when that
index was originally generated — and the app would need all of that state
already loaded before routing, with nothing changing in between. None of
this can be guaranteed in practice: the notification is generated
server-side with no visibility into the client's current UI state, the app
may be launched cold (defaulting to "All" and a fresh network load), and
arbitrary time passes between when the notification is created and when
it's tapped, during which the list can easily change shape. A stable `id`
is the only thing that survives all of that.

---

### Question 4 — What the test is about to break and why

**Structural change.** Switching from `MaterialApp` (with a `home:` widget)
to `MaterialApp.router` hands control of the root `Navigator` to GoRouter's
`RouterDelegate` instead of building it directly from a single hardcoded
widget. The test engine now resolves the widget tree through that
delegate's route-matching/build cycle rather than a synchronous
constructor call — so the tree immediately after `pumpWidget` may not yet
fully reflect the router's resolved initial route without an additional
`pump()`.

**initialLocation behaviour.** With `initialLocation: '/jobs'`, the router
lands on the Jobs branch root, which renders `HomeScreen` — exactly what the
existing test assertions already expect. No test restructuring is needed
for *which* screen appears first, but an extra `await tester.pump()`
immediately after `pumpWidget` is good practice, to let the router's
initial route resolution settle before any assertions run. This is in
addition to, not instead of, the existing fix from Assignment 1.3 for
advancing fake time past the simulated network delay.

---

## Part 2 — Router architecture notes
- `go_router` added via `flutter pub add go_router`
- `id` field added to `Job`; all four jobs in `jobsProvider` have unique
  integer IDs (`1`–`4`)
- `GoRouter` configured with `StatefulShellRoute.indexedStack`, initial
  location `/jobs`
- `/jobs/:id` nested inside the Jobs branch, not a top-level sibling route —
  this is what makes back-navigation from a direct deep link behave
  correctly (see Question 1)
- `ScaffoldWithNavBar` reads `navigationShell.currentIndex` for the selected
  tab — never local widget state
- Tapping the already-active tab calls `goBranch` with
  `initialLocation: true`, resetting that branch's stack to its root

## Part 3 — Screens and navigation notes
- `JobDetailScreen` watches the **raw** `jobsProvider`, not
  `filteredJobsProvider` — commented in code. A job reached by ID (direct
  link, notification, or simply returning after the filter has since
  changed) must resolve correctly regardless of whatever filter happens to
  be active at that moment
- Invalid/unmatched job IDs render a "This job could not be found" message
  instead of crashing
- Job cards navigate via `context.push('/jobs/${job.id}')` — never list index
- `main.dart` uses `MaterialApp.router`; `home:` removed entirely

## Screenshots
*(Add these before submitting)*
- [ ] Loading state — spinner visible before data loads
- [ ] Detail screen — one job's full details rendered
- [ ] Filter preserved — filter active → card tapped → back pressed → filter
      still selected
- [ ] Tab state sequence (3 shots) — on detail screen → switch tab → switch
      back, back button still returns to the list



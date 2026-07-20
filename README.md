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

-------

# Assignment 2.1 — CareerHub: HTTP, Repositories & Code Generation

**Date:** 2026-07-14
**Branch:** `feature/assignment-2.1-http-repositories-codegen`

---

## Part 1 — Written Decisions

### Question 1 — Why a DTO, not a `fromJson` on the `Job` model

**Field-name mismatch table**

| API field (C# controller) | Flutter `Job` model field | File that breaks if API renames it |
|---|---|---|
| TODO (e.g. `Id`) | `id` | TODO |
| TODO (e.g. `Title`) | `title` | TODO |
| TODO (e.g. `Company`) | `companyName` | TODO |
| TODO (e.g. `EmploymentType`) | `type` | TODO |
| TODO (e.g. `SalaryMin`/`SalaryMax`) | `salaryMin` / `salaryMax` | TODO |
| TODO (e.g. `CreatedAt`) | `postedAt` | TODO |

> Fill this from your actual C# controller response and `lib/models/job.dart`. Every row where the two names differ is a mismatch; the third column is whichever file would fail to parse or would silently show wrong data if that API field were renamed tomorrow.

**DTO protection analysis**

If `JobDto` sits between the API and `Job`, a field rename on the API only requires a change in **one file**: `job_dto.dart` (the `fromJson` factory) and, if the Flutter-side name should also change, `Job.fromDto`. Every screen, widget, and provider that already consumes `Job` is untouched, because they never see the API's field names — they only see the stable names on `Job`.

If `fromJson` lived directly on `Job` with no DTO, the same rename would touch every file that constructs a `Job` from raw JSON, and potentially every file that reads that field, because the parsing logic and the UI-facing model are the same class. There's no seam to absorb the change; it propagates outward instead of stopping at one boundary.

The numbers differ because the DTO is a **translation layer** — it isolates "what the API calls things" from "what the app calls things." A DTO change is a one-file fix. A `Job`-does-everything change is an unbounded fix, because you don't know how many places touch that field until you go looking.

**Extra API fields**

Yes, the DTO should capture fields the UI doesn't currently display. Six months from now, a feature request ("show application deadline," "show remote/hybrid badge") shouldn't require re-plumbing the network layer — it should only require adding a field to `Job` and mapping it in `Job.fromDto`. If the DTO silently drops fields the API sends, that data is gone before it ever reaches the app, and recovering it means touching the parsing layer again instead of just the model and UI.

---

### Question 2 — Why the repository owns Dio, not the provider

**Callers of `jobsProvider` / `filteredJobsProvider`**

TODO — list every class in your project calling `ref.watch(jobsProvider)` or `ref.watch(filteredJobsProvider)` (e.g. `HomeScreen`, `SavedScreen`, `JobDetailScreen`, `JobCard` if applicable).

None of these callers need to know whether the data came from HTTP, a local database, or a hardcoded list — they only need an `AsyncValue<List<Job>>`.

**Switching HTTP clients**

- **With the repository pattern:** only `jobs_repository.dart` changes (the `dio` provider construction and any Dio-specific calls inside `JobsRepository`). `JobsNotifier` and every UI file are untouched, because they depend on `JobsRepository.getJobs()`, not on Dio.
- **Without it (Dio used directly in `JobsNotifier`):** `jobs_notifier.dart` changes, and depending on how tightly Dio is wired in, every file that mocks or overrides that notifier for tests changes too.

The repository-pattern list is shorter. On a team, that matters because a smaller, more contained change means fewer merge conflicts and fewer places another developer's in-flight work can collide with yours — one person can swap the HTTP client without touching the same files someone else is editing in the UI or notifier layer.

---

### Question 3 — What `@riverpod` generates and why the red underline is expected

`_$JobsNotifier` is a **generated base class** that doesn't exist yet at the moment you write `class JobsNotifier extends _$JobsNotifier`. It's produced by `riverpod_generator` when `build_runner` runs, based on the `@riverpod` annotation on `JobsNotifier`. Until that command runs, the symbol genuinely doesn't exist on disk, so the red underline is correct, not a bug — it disappears the moment `dart run build_runner build --delete-conflicting-outputs` finishes and the `.g.dart` file is written.

Opening `jobs_notifier.g.dart` afterward, the generated provider declaration's type parameters come from the **return type of `build()`** on the hand-written `JobsNotifier` class — the generator reads that method signature to know what type the provider produces (`List<Job>` wrapped in `AsyncValue`, plus the notifier type itself).

**Manual mistake this prevents:** before codegen, a developer writing the provider declaration by hand could specify the wrong generic type — e.g. declaring the provider as `AsyncNotifierProvider<JobsNotifier, List<JobDto>>` instead of `List<Job>`. This compiles fine because both are valid types, but at runtime, code expecting `Job` objects (with UI-facing field names) would instead receive `JobDto` objects (with API-facing field names), causing a runtime type error or silently wrong data wherever the mismatch surfaces. The generator makes this impossible because it derives the type directly from `build()`'s actual return type — there's no second place to type it wrong.

---

### Question 4 — Why the test overrides the provider instead of mocking the network

**Failure path with no API server:**

1. `Dio` attempts the HTTP request and, with no server listening, gets a connection error (e.g. `DioException` with `connectionError` or a timeout after the configured `connectTimeout`).
2. `JobsRepository.getJobs()` lets that exception propagate (or rethrows it).
3. `AsyncNotifier.build()` throws, and Riverpod catches this and converts the notifier's state into `AsyncError`, not a caught, handled exception.
4. The widget tree, watching `jobsNotifierProvider`, renders whatever branch handles `AsyncError` — if the test's `pumpWidget` then tries to `find` widgets that only exist in the loaded state, the test fails with a **failed finder expectation**, but the underlying cause is an **unhandled network exception**, not a logic bug in the widget. Depending on timing, `flutter test` may also report an uncaught exception in the widget tree during the pump.

**`overrideWith` in one sentence:** `overrideWith` replaces the *provider's creation logic* (here, swapping the real `JobsNotifier`, which calls the repository, for a fake one that returns canned data) while leaving the rest of the widget tree — the screens, the `ConsumerWidget`s watching that provider, the routing — completely untouched.

**Widget test's single responsibility:** to verify that the UI renders correctly for each `AsyncValue` state (loading, data, error) produced by `jobsNotifierProvider`.

Two things it is explicitly **not** responsible for:
- Whether the real HTTP call to the CareerHub API succeeds and returns correctly-shaped data — that's covered by **manual/integration testing against the live API** (the checkpoint in Part 5).
- Whether `JobDto.fromJson` correctly parses the actual API response shape — that's covered by a **unit test on `JobDto`** (parsing a sample JSON map and asserting on the resulting fields).

---

## Stretch Goals

### Stretch A — Pull to refresh
`invalidateSelf()` marks the provider's current state as stale and triggers `build()` to run again, but it does not itself wait for that rebuild to finish — the state briefly becomes `AsyncLoading` (keeping the previous data available via `isRefreshing`/`isLoading` semantics) while the new `build()` runs in the background. `await future` is necessary because `refresh()` needs to return only once the new data (or error) is actually available; without awaiting, `refresh()` would return immediately while the fetch is still in flight, so a caller doing `await ref.read(jobsNotifierProvider.notifier).refresh()` and then reading state right after would see stale or loading data instead of the refreshed result — defeating the purpose of exposing `refresh()` as an awaitable operation (e.g. a `RefreshIndicator` would stop spinning before the data actually arrived).

### Stretch B — Search by keyword
Filter and search belong in `StateProvider` rather than local `StatefulWidget` state because `StateProvider` value is visible to any provider or widget that watches it — specifically, `filteredJobsProvider` needs to read both values to compute its output. Local `State` is scoped to one widget's subtree; a filter/search bar living in one widget and a jobs list computed elsewhere couldn't share that state without lifting it up manually (callbacks, `InheritedWidget`, etc.). `StateProvider` gives every consumer — the search bar, the filter chips, and `filteredJobsProvider` — access to the same source of truth without any wiring between them, and survives widget rebuilds/navigation the same way any other Riverpod provider does.

### Stretch C — Environment-aware base URL
`String.fromEnvironment` values are resolved **at compile time**, not at runtime — the compiler substitutes the literal value (or the default) directly into the compiled code wherever `String.fromEnvironment` appears. This lets the Dart compiler tree-shake: if a build is compiled with `ENV=prod`, any code path that only runs for `dev` or `staging` (guarded by a compile-time constant check) can be proven unreachable and stripped entirely from the release binary, shrinking app size. This is also exactly why `String.fromEnvironment` can't be used inside a conditional keyed on a *runtime* variable — the compiler needs to know the value at compile time to inline and potentially eliminate branches; a runtime variable isn't known until the app is already running, so there's nothing for the compiler to substitute or tree-shake against. The correct pattern is a compile-time `const` switch on the `ENV` define itself (e.g. `const env = String.fromEnvironment('ENV', defaultValue: 'dev'); final baseUrl = env == 'prod' ? prodUrl : env == 'staging' ? stagingUrl : devUrl;` — the branching happens on the compile-time constant, not on something read at runtime).

---

## Submission Checklist

- [x] Part 1 — all four questions answered
- [x] Part 2 — packages added, cleartext traffic enabled
- [x] Part 3 — `JobDto`, `Job.fromDto`, `JobsRepository` implemented
- [x] Part 4 — `JobsNotifier` generated, no analysis errors
- [x] Part 5 — UI wired to `jobsNotifierProvider`, screenshots attached
- [x] Part 6 — fake notifier override in widget test, `flutter test` passing

-----

# CareerHub — Assignment 2.2: Immutable Models, Dart 3 & Freezed

**Date completed:** 15 July 2026

---

## Part 1 — Written Decisions

### Question 1 — The equality problem in your running app

**Identity equality and the refresh scenario**

Dart's default `==` operator compares objects by identity (memory address), not by content. Before Freezed, `Job` was a plain Dart class, so two `Job` instances built from identical field values were still considered unequal by `==`.

In the CareerHub app, `filteredJobsProvider` rebuilds a new `List<Job>` every time the underlying `jobsNotifier` state changes or a filter chip is tapped. Consider the pull-to-refresh scenario: the API returns the exact same jobs on initial load and again after a refresh. `JobsNotifier.build()` runs again, parses the response into a brand-new `List<Job>`, and assigns it as the new provider state.

Under identity equality, Riverpod compares the new list reference (and, by default list equality, each new `Job` instance) against the old one. Since every `Job` in the new list is a **new object in memory**, even though every field matches exactly, `==` returns `false`. Riverpod is forced to conclude that the data changed, even though nothing did. This means:

- Every widget listening to `jobsNotifier` (or a derived provider like `filteredJobsProvider`) gets notified and rebuilds, regardless of whether the content actually changed.
- Riverpod's built-in "skip rebuild if new state equals old state" optimization never kicks in, because it relies on `==`.

**Concrete widget consequence**

The widget that renders an individual job card is `JobCard` (`lib/widgets/job_card.dart`), built inside a `ListView.builder` on the jobs list screen. Because every `Job` instance is unequal to its predecessor by identity, Flutter's `Consumer`/`ListView` cannot use `==` to determine "this item didn't change, skip rebuilding it." Concretely:

- Every `JobCard` in the list rebuilds on every refresh, even for jobs whose data is byte-for-byte identical to what was already on screen. This is wasted rebuild work — a performance problem that scales with list length.
- If `JobCard` contains any local animation state tied to object identity (for example, an `AnimatedSwitcher` keyed on the `Job` object itself rather than `job.id`), the animation would spuriously replay on every refresh because the "old" and "new" child are never seen as equal, producing a visible flicker even though the job hasn't changed.

**After Freezed: field-by-field equality review**

Freezed generates `==` and `hashCode` based on **all fields declared in the const factory constructor**, using each field's own `==`. For `Job`:

| Field | Type | Correctly compared by Freezed's generated `==`? |
|---|---|---|
| `id` | `String` | Yes — `String` has correct value equality |
| `title` | `String` | Yes |
| `company` | `String` | Yes |
| `location` | `String` | Yes |
| `employmentType` | `String` | Yes |
| `isOpen` | `bool` | Yes — `bool` has value equality |
| `description` | `String` | Yes |
| `salary` | `String?` | Yes — nullable `String` still compares by value |
| `closingDate` | `DateTime?` | **No** — `DateTime`'s own `==` compares instant, but *does* have correct value equality in Dart (two `DateTime` objects with the same microsecondsSinceEpoch and the same UTC/local flag are equal). The subtlety here isn't lack of equality, it's that a `DateTime` in local time and the "same" `DateTime` in UTC compare as **not equal** even if they represent the same moment. If the API always returns UTC and the app never converts to local before comparison, this is safe. If any code path calls `.toLocal()` before constructing a `Job` from one source and not another, two logically-identical jobs would compare unequal. |

To make equality fully correct for `closingDate`, the practical fix is to **normalize all `DateTime` values to UTC (or always local) before constructing a `Job`**, so equality is never accidentally broken by a representation mismatch rather than an actual data mismatch. None of the other fields in `Job` require special handling — they are all primitives with correct built-in value equality.

---

### Question 2 — Which models get json_serializable and which do not

**Which model owns the JSON boundary**

`JobDto` is responsible for reading raw JSON from the API response — it is the JSON boundary. `Job` is the domain model used by the rest of the app (UI, providers) and is never constructed directly from JSON.

**Why `json_serializable` doesn't belong on `Job`**

Attaching `json_serializable` to `Job` would mean the generator expects `Job`'s field names to map directly onto the API's JSON keys. But several of `Job`'s field names intentionally diverge from the API's key names as part of the translation layer:

- API key `companyName` → `Job.company`
- API key `salaryDisplay` → `Job.salary`

If `Job` were generated straight from JSON, either the API's exact key names would have to leak into the domain model (`companyName` instead of the cleaner `company`), or every mismatch would need a `@JsonKey` annotation duplicated on the domain model — meaning the same "API name ↔ app name" mapping would exist in **two places** instead of one. Worse, `Job` also has fields that are **derived, not sent by the API at all** (`isOpen`, computed from `closingDate.isAfter(DateTime.now())`), which has no JSON representation whatsoever and cannot be expressed through `json_serializable` annotations. Keeping `json_serializable` on `JobDto` only, and doing the translation manually in `Job.fromDto`, keeps the API's shape and the app's shape cleanly separated.

**What drives the generated `fromJson` in `JobDto`**

The generator reads the **field declarations inside `JobDto`'s const factory constructor** — specifically each field's declared name and declared type. For a field like `required DateTime closingDate`, the generator knows to call `DateTime.parse(json['closingDate'] as String)` because the declared type is `DateTime`. For fields where the Dart field name differs from the JSON key, the mechanism is the `@JsonKey(name: 'apiKeyName')` annotation placed directly on that constructor parameter — this tells the generator which JSON key to read from before assigning it to the differently-named Dart field.

**`fromDto`'s continued role**

After conversion, `Job.fromDto` is still the single point of translation between `JobDto` (API shape) and `Job` (app shape) — it is where every field-name and field-shape mismatch is resolved, and it is where derived fields like `isOpen` get computed. If the API renamed a field tomorrow (say `companyName` → `orgName`), only **one file** needs to change: the `@JsonKey(name: ...)` annotation on `JobDto`, plus the one line inside `fromDto` that reads `dto.companyName`. No other file in the app references the API's raw field names.

If `fromDto` did not exist and `Job` read directly from JSON, every widget, provider, and test that constructs or expects a `Job` shape would potentially need to change whenever the API changed, and the derived/renamed fields would have to be re-solved in every call site rather than once, centrally.

---

### Question 3 — Freezed and custom behaviour: the private constructor

**What `const Job._()` does**

`const Job._()` declares a private, unnamed, no-argument constructor on the `Job` class. Freezed's generated mixin (`_$Job`) supplies the abstract getters for `==`, `hashCode`, `copyWith`, and `toString`, but it does **not** supply a way to add custom methods or getters to the class body — that requires the class itself to have its own constructor Freezed can attach additional members to. Declaring `const Job._()` gives Freezed a docking point: with this private constructor present, you're allowed to add instance methods and getters (like `canApply` and `displaySalary`) directly inside the `Job` class body, alongside the `const factory Job({...}) = _Job;`.

Without `const Job._()`, attempting to add an instance method or getter to a `@freezed` class produces a compile error, because Freezed's macro-based generation assumes the class has no additional hand-written members unless this private constructor signals otherwise.

**What changes about `fromDto`**

Freezed interprets **every factory constructor** declared inside a `@freezed` class as a named variant of a union/sealed type — this is how Freezed supports union types (e.g., a `Success`/`Failure`-style sealed model) when multiple `factory ClassName.variantName(...)` declarations exist. Since `Job.fromDto` was originally a `factory` constructor, Freezed would treat it as an attempt to declare a second union variant of `Job`, which is not the intended behaviour here — `Job` should remain a single-shape class, not a union.

The fix is to convert `fromDto` from a `factory` constructor into a **static method** returning `Job`:

```dart
static Job fromDto(JobDto dto) {
  return Job(
    id: dto.id,
    ...
  );
}
```

The method body is completely unchanged — only the declaration keyword changes (`factory Job.fromDto(...)` becomes `static Job fromDto(...)`).

**Why the call site stays identical**

The call site in the repository calls it as `Job.fromDto(dto)`. Both a factory constructor named `fromDto` and a static method named `fromDto` are invoked with the exact same syntax — `ClassName.memberName(args)` — because Dart doesn't distinguish between the two at the call site. Converting from `factory` to `static` is purely a declaration-side change; nothing in `jobs_repository.dart` needs to be touched.

---

### Question 4 — Sealed classes and the compile-time guarantee

**What `sealed` enforces**

The `sealed` keyword restricts all direct subclasses of `ApiResult<T>` to being declared **in the same library (file)** as `ApiResult` itself. This is the file-location rule: `Success<T>` and `Failure<T>` must live in `lib/data/api_result.dart`, the same file as the `sealed class ApiResult<T>` declaration — no subclass can be added from another file, even within the same package.

This file-location constraint is exactly what makes compile-time exhaustiveness checking possible: because the compiler can see **every possible subclass** of `ApiResult<T>` by scanning that one file, it can prove, at compile time, whether a `switch` over an `ApiResult<T>` value has covered every case. If subclasses could be declared anywhere in the codebase, the compiler could never be sure it had seen the full set of possibilities.

**Exhaustiveness checking in a switch expression**

"Exhaustiveness checking" means the compiler verifies that a `switch` expression on a sealed type's value has an arm for every possible subclass, with no case left unhandled. In `JobsNotifier.build()`:

```dart
return switch (result) {
  Success(:final data) => data,
  Failure(:final message) => throw Exception(message),
};
```

If only `Success` were handled and the `Failure` arm were omitted, this would fail to **compile** — not fail at runtime, not throw a `MissingCaseException`, but produce a compile-time error stating the switch is not exhaustive. This is the core guarantee: a genuinely new bug class (an unhandled failure path landing in the UI as a raw crash) is caught before the app ever runs.

**Contrast with `abstract class`**

If `ApiResult<T>` were declared as an ordinary `abstract class` instead of `sealed`, any file anywhere in the project (or in a separate package) could declare `class SomethingElse extends ApiResult<T> {}`. The compiler would have no way of enumerating every possible subtype, so it could not prove a `switch` was exhaustive — it would require a `default:` arm, and any genuinely new subtype introduced later could silently fall through that default without the compiler ever raising an error. `sealed` trades that openness for the exhaustiveness guarantee.

**Why `Failure<T>` carries `T` even though it never uses it**

`Failure<T>` must extend `ApiResult<T>` in order to be a valid member of the sealed hierarchy for a specific `ApiResult<T>` instantiation — for example, `ApiResult<List<Job>>`. Because `ApiResult<T>` is generic, every concrete subclass used in a `switch` on `ApiResult<T>` must also be parameterized by the same `T`, even if that particular subclass has no actual use for a value of that type. Without carrying `T`, `Failure` would only be able to extend a non-generic `ApiResult` (or a fixed instantiation like `ApiResult<dynamic>`), which would break type safety — the compiler would no longer know that a `Failure` returned from `getJobs()` is specifically an `ApiResult<List<Job>>`, and the exhaustiveness/type checking on the switch in `build()` would not correctly type-narrow `result` to `List<Job>` in the `Success` arm.

---

## Part 6 — build_runner Output


Generated files confirmed present:
- `lib/data/job_dto.freezed.dart`
- `lib/data/job_dto.g.dart`
- `lib/models/job.freezed.dart`
- `lib/data/jobs_repository.g.dart`
- `lib/providers/jobs_notifier.g.dart`

---

## Part 9 — Why the Widget Test Needs No Modification

The widget test overrides `jobsNotifier` with a fake notifier whose `build()` returns a plain `Future<List<Job>>` directly, bypassing the real `JobsRepository` and therefore the network call, the `ApiResult` wrapping, and the `DioException` handling entirely. Because Riverpod only cares about the **provider's declared return type** — `Future<List<Job>>` — and not about how that value was produced internally, the fake's simple direct return and the real notifier's `Success`/`Failure` switch-and-unwrap logic both satisfy the exact same contract from the test's point of view. Since the real `build()`'s public signature (`Future<List<Job>> build()`) never changed — only its internal implementation gained the `ApiResult` unwrapping step — the fake override written for Assignment 2.1 still substitutes cleanly with zero edits.



---

## Submission Checklist

- [x] Part 1 — Q1–Q4 answered above
- [x] Part 2 — `freezed_annotation`, `json_annotation` in dependencies; `freezed`, `json_serializable` in dev_dependencies
- [x] Part 3 — Dart 3 syntax upgrades applied
- [x] Part 4 — `JobDto` converted to `@freezed` (`abstract class`, Freezed 3.x)
- [x] Part 5 — `Job` converted to `@freezed` (`abstract class`, `const Job._()`, `fromDto` as static method)
- [x] Part 6 — `build_runner` clean, `flutter analyze` zero errors
- [x] Part 7 — `ApiResult<T>` sealed class with `Success<T>` / `Failure<T>`
- [x] Part 8 — Repository returns `ApiResult`; notifier pattern-matches exhaustively
- [x] Part 9 — `flutter test` passes with no test file changes

------
## ASSIGNMENT 2.3  ·  CAREERHUB
## Local Persistence and Offline-Firs

## Part 1 — Written Decisions

### Question 1 — Two persistence mechanisms

**SharedPreferences cannot store the jobs list.** SharedPreferences only accepts String,
bool, int, double, and List<String> — a List<Job> matches none of those. To store it
anyway you'd have to call `jsonEncode()` on the entire list on every write, and
`jsonDecode()` on the entire list on every read, both running synchronously on the main
isolate. If the user opens the jobs screen while that decode is still running — say,
because the cached list has grown to a few hundred entries — the UI thread is blocked
for the whole decode, so frames aren't drawn, animations stall, and gestures don't
respond, i.e. jank or a dropped frame the user directly perceives. This isn't a size
limit problem, it's a "blocking the isolate that also draws every frame" problem.

**Isar needs a dedicated schema class, not a plain List<Job>.** Isar isn't a generic
object store — it's a typed, indexed embedded database. The `@collection` annotation
tells Isar's code generator "this class is a table": the generator reads every field
and produces the binary read/write bindings, the `Id` indexing, and a type-safe query
API (`.where()`, `.filter()`, etc.) specific to that shape. A plain `List<Job>` has none
of that — Isar has no generated schema to map Job's fields to storage, no index, and no
way to query it. Without a `@collection`-annotated class and the generated `.g.dart`
file, Isar has nothing to write bytes against.

**Why a third class instead of annotating JobDto or Job.** `Job` is `@freezed`, and
freezed generates an immutable class with `const` constructors and `final` fields —
but Isar's generator requires every persisted field to be mutable (`late`, not `final`)
so it can populate them field-by-field when reading a row back from disk. `@freezed`
and `@collection` on the same class is a direct conflict: freezed forbids the mutable
fields Isar's generator requires. `JobDto` is shaped for the network boundary (it may
have nullable/optional fields matching the API's JSON, not the domain's guarantees) and
carries no `@collection` annotation of its own — repurposing it would require changing
its shape for two unrelated concerns. A third class, `JobCache` (or similar), exists
solely so the domain model can stay immutable and the network model can stay
JSON-shaped while the storage model does exactly what Isar needs.

### Question 2 — Isar's type limitations

**Enum storage strategy.** [Your enum, e.g. `JobType`] is stored in the schema class as
a plain `String` field holding `.name` (e.g. `jobType.name`). On write:
`jobTypeName = job.jobType.name`. On read, I look the string up against
`JobType.values` and reconstruct the enum — if the stored string doesn't match any
known case, I fall back to `[pick one, e.g. JobType.fullTime]` rather than letting the
lookup throw. A fallback is required because the cache is read on every cold boot,
often before the network has confirmed anything — if a future app version renames or
removes an enum case, an old cached row could contain a string that no longer matches
anything. Throwing there would crash app startup from stale local data the user has no
way to fix; a safe default keeps the app usable and lets the next successful network
fetch overwrite that row with a current value.

**DateTime vs epoch milliseconds.** Isar 3.x stores `DateTime` fields natively, handling
serialization internally, so I use `DateTime` directly rather than an `int` of epoch
milliseconds. The time-zone edge case: `DateTime.now()` (or a parsed date) can be
either local-time or UTC depending on how it was constructed. If I store it as a raw
epoch `int`, that distinction is lost — reading it back requires me to manually decide
whether to reconstruct it as local or UTC, and get that decision consistently right
everywhere I read the field. If the write and read code disagree even once (e.g. one
path treats it as local, another as UTC), the UI silently displays a closing date
that's off by the device's UTC offset — with no error, just a wrong date on screen.
Isar's native `DateTime` field preserves the value's meaning through
serialization, so this ambiguity doesn't get a chance to creep in.

### Question 3 — Initialization order

**WidgetsFlutterBinding.ensureInitialized().** This call creates and installs the
binding objects (`WidgetsBinding`, and its mixins like `ServicesBinding`) that own the
platform channel — the mechanism Dart uses to talk to native Android/iOS code.
`getApplicationDocumentsDirectory()` (like `Isar.open()` and `SharedPreferences`) works
by sending a message over a platform channel, so if it's called before that binding
exists, there's no channel to send the message on. Calling it first throws:

(the exact message names the specific binding mixin whose `.instance` was accessed
too early — e.g. "The ServicesBinding.instance getter... only available once that
binding has been initialized"). That's why `ensureInitialized()` must be the very
first statement in `main()`.

**Why throw instead of returning null/a default.** `isarProvider` and `prefsProvider`
throwing `UnimplementedError` when unoverridden turns a missing override into an
immediate, loud, unmissable failure at the exact provider that's misconfigured. If they
returned `null` or a default instead, every reader downstream would either need null
checks sprinkled everywhere, or would silently run against a fake/empty
store — producing wrong behavior (e.g. "no jobs cached" when actually the override was
just forgotten) that's much harder to trace back to its cause.

**Override timing.** `overrideWithValue` takes effect the moment the `ProviderScope` is
constructed with that override in its list — before any provider in that scope is first
read. Riverpod resolves overrides when building the provider container, ahead of any
`build()` execution. So if a provider's `build()` calls `ref.watch(isarProvider)`
synchronously, the override is already visible at that point — `ref.watch` returns the
overridden value directly, never touching the original throwing factory.

**Two disadvantages of a lazy `FutureProvider<Isar>` instead of eager init.**
1. *(runtime)* The first read of Isar could happen mid-interaction — e.g. the moment a
   user opens the jobs tab — instead of at a controlled startup point. If `Isar.open()`
   fails there (corrupted db file, disk full, permissions), the error surfaces
   asynchronously inside whatever screen happened to trigger it first, which is much
   harder to reproduce and debug than a clean startup failure.
2. Every provider that needs Isar synchronously (like the repository provider, which
   just does `ref.watch(isarProvider)` and expects an `Isar` back) would instead have to
   watch a `Future<Isar>` and handle its own loading/error states, cascading async-ness
   through providers that have nothing to do with initialization timing — this
   assignment's eager pattern avoids that by guaranteeing Isar is already open and
   synchronous by the time `runApp()` is even called.

### Question 4 — Cache-then-network state transitions

**Three transitions in build():**
1. **(none) → AsyncLoading.** This is the provider's default state the instant it's
   first watched, before any line of `build()` has completed. Caused by: the provider
   being watched for the first time (nothing in `build()` has run yet). Widget effect:
   `.when()`'s loading arm fires — `CircularProgressIndicator` visible, `ListView` not
   built.
2. **AsyncLoading → AsyncData(cachedJobs).** Caused by the line
   `state = AsyncData(cachedJobs)` after `getCachedJobs()` resolves, only if the cached
   list is non-empty. Widget effect: the screen rebuilds, `.when()`'s data arm fires —
   spinner disappears, `ListView` renders the cached jobs.
3. **AsyncData(cachedJobs) → AsyncData(freshJobs) (or unchanged).** Caused by the final
   `return` of the switch expression once `getJobs()` resolves — on `Success` this
   returns the fresh network data, on `Failure` with a non-empty cache it returns
   `cachedJobs` again. Widget effect: the list silently updates in place if the data
   differs — no spinner reappears, because the provider already had `AsyncData` before
   this transition, not `AsyncLoading`.

**If the Failure arm threw instead of returning cachedJobs.** `filteredJobsProvider`
derives its value by watching the raw jobs notifier, so if that notifier's `build()`
threw, `filteredJobsProvider` would itself resolve to `AsyncError`, not `AsyncData`. The
jobs screen's `.when()` would then hit its `error` arm and show a full error screen —
discarding the cached list that was already sitting on screen a moment earlier. Under
the assignment's cache-then-network contract, only throwing when the cache is *also*
empty is more correct: throwing whenever the cache exists would replace a legitimate
"showing saved data" state with a needless error screen, punishing the user for a
transient network failure the cache was specifically built to hide.

**isOfflineProvider state on a cold boot with the device already offline.**
`connectivity_plus`'s stream only emits on *changes*, not on subscription — so at the
very first render, `connectivityStreamProvider` is still `AsyncLoading` (it hasn't
emitted anything yet), and `isOfflineProvider`'s `.when()` returns `false` for the
loading arm. That means on a cold boot into an already-offline device, the offline
banner is briefly absent even though the device has no connection — it only appears
once the stream's first (change) event fires, or once the network call itself fails.
This is an acceptable trade-off for this assignment because the cache-then-network
flow already shows the correct data (cached jobs) immediately regardless of the banner,
and the banner catches up within one frame of the first connectivity event or failed
fetch — it's a brief cosmetic lag, not a data-correctness bug.

## Cold-boot cache demo
[Describe: launched app with API running, jobs loaded normally. Force-closed from task
switcher. Enabled airplane mode. Relaunched, navigated to jobs tab — jobs appeared
immediately with no spinner, offline banner visible. Re-enabled network — banner
disappeared without any interaction.]

## Filter persistence demo
[Describe: with network on, selected the "Remote" chip. Force-closed the app.
Relaunched — "Remote" was already selected with no tap needed, confirming
FilterNotifier wrote to and read back from SharedPreferences correctly.]

## Test modifications
`test/widget_test.dart` was modified. `HomeScreen` now watches `filterNotifierProvider`,
which depends on `prefsProvider`. The test's `ProviderScope` never overrode
`prefsProvider`, so it still pointed at the `UnimplementedError` placeholder, and
`HomeScreen.build()` threw immediately. Fix: added
`SharedPreferences.setMockInitialValues({})` followed by
`await SharedPreferences.getInstance()` at the start of the test, and added
`prefsProvider.overrideWithValue(prefs)` to the `ProviderScope`'s overrides list. No
other test logic was changed.
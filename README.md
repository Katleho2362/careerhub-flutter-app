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


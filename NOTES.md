# Engineering log

What broke, how it was found, and what the fix taught.

These are kept because the fixes are less interesting than the diagnoses. Most of them
share a shape: the code did exactly what it said, the thing it said was wrong, and
nothing complained. Type checks passed. Tests passed. The screen rendered. The number
was wrong by a factor of 875.

---

## 1 · The costing engine preferred a corrupt price book, by explicit rule

The single most expensive bug in the repository, in the function the application exists
to run.

`costing-resolver.ts` resolves what a kilo of paper costs. It had two sources: the cost
catalogue (maintained by the office) and the purchase-weighted average of actual
inventory lots. The rule was one line of comment and one line of code:

> *Prefer the real purchase-weighted cost when a matching material has lots.*

Reasonable. Actual purchases beat a list price. Except the seeded lots carried
`$3.20/kg` for board that the catalogue listed at `$2,800/kg` — three orders of
magnitude apart, because the two had been generated at different times by different
hands. The rule was unconditional, so the engine chose `$3.20` **every time**, on the
largest line item in any print job.

**Paper understated by 875×.**

And in the other direction: lots coexisted in kilos, reams and units with no conversion.
A price per ream charged as a price per kilo overstated by about 11×.

### How it was found

Not by reading the code — the code reads fine. By asking a different question: *given
the rows actually in this database, which number does this function return?* Then
running it. The answer was `3.2`.

### The fix

Preference became conditional on plausibility. [`material-price-sanity.ts`](src/lib/material-price-sanity.ts)
holds a sanity band per unit — a substrate priced per kilo is between $100 and $200,000,
full stop — and `chooseMaterialPrice` picks the credible candidate, converting between
units when it has the geometry to do so.

Then the same band went into the database as a `CHECK` constraint, so the bad data
cannot come back in silence:

```sql
ALTER TABLE public.inventory_items
  ADD CONSTRAINT inventory_items_precio_con_escala
  CHECK (estimated_unit_cost IS NULL OR unit <> 'kg' OR estimated_unit_cost >= 100);
```

### What it taught

A preference rule with no plausibility check is a bug waiting for bad data, and bad data
always arrives. *"Prefer the real value"* is only correct if you also decide what
disqualifies a value from being real.

---

## 2 · Everything converges on the sheet

The bug above exposed a deeper hole: `inventory_items` had no sheet geometry. Paper
arrived in kilos, in reams, and as units, and all three entered the costing engine as
`substrate_per_kg` without translation.

The physical truth is that a print shop **buys** paper however the mill sells it and
**produces** in sheets. The press and the guillotine are paid by the hour and their
throughput is measured in sheets per hour. The sheet is where the two halves of cost
meet:

```
sheets × $/sheet                   → material
sheets ÷ sheets-per-hour × $/hour  → machine
```

So [`paper-units.ts`](src/lib/paper-units.ts) exists, and it is small on purpose:

```ts
sheetWeightKg = (widthCm/100 × heightCm/100 × gsm) / 1000
```

Everything else — cost per sheet from a per-ream price, press hours for a sheet count —
follows from that one line plus the geometry the migration added.

One detail worth keeping: `pressHoursForSheets` uses the machine's **optimal** speed,
not its nominal one. Nominal is the manufacturer's catalogue figure, which no press
sustains with real paper and real make-ready. Costing against nominal quietly promises
delivery dates the shop cannot hit.

---

## 3 · The logo was invisible on desktop, and it had nothing to do with the logo

The hex mark rendered on mobile. On desktop, nothing — but the element was in the DOM,
had non-zero dimensions, and the SVG was well-formed.

The component was instantiated four times across the shell. Its gradients used
**hardcoded IDs**:

```tsx
<linearGradient id="ga-bg">…</linearGradient>
<path fill="url(#ga-bg)" />
```

In an SVG, `url(#ga-bg)` resolves to the *first* matching ID in the document. The first
instance in DOM order lived inside a `md:hidden` subtree — `display: none`. On desktop
that subtree is not rendered, so the gradient it owned did not exist, and the three
visible instances painted with a reference to nothing.

### How it was confirmed

Not by reasoning about it — by rewriting the IDs live in the running page and watching
the mark appear. A hypothesis about invisible rendering is worth very little until you
have made the thing appear and disappear on demand.

### The fix

```ts
const uid = useId().replace(/[^a-zA-Z0-9-_]/g, '');
const bgId = `ga-bg-${uid}`;
```

### What it taught

Any SVG component that can be mounted twice needs per-instance IDs. It is not a
theoretical concern; it fails specifically when one instance is hidden, which is exactly
what responsive layouts do all day.

---

## 4 · A chevron at x=1428 caused 12 pixels of horizontal overflow

The page scrolled sideways by a hair. The culprit was a sidebar collapse control:

```tsx
<aside className="…">              {/* position: static */}
  <button className="absolute top-5 -right-3">
```

`position: absolute` resolves against the nearest **positioned** ancestor. The `aside`
was `static`, so the offset parent walked all the way up to `<body>`, and `-right-3`
positioned the button three pixels past the right edge of the *document*, not of the
sidebar.

It had presumably looked correct at some viewport where the numbers coincided.

The control was deleted rather than fixed — it duplicated the hamburger, which is the
next entry.

---

## 5 · Two headers, zero landmarks, and more than one door for the same job

The application shell rendered two `<header>` elements and, because neither carried a
landmark role in a way assistive technology could use, a screen-reader landmark count of
**zero**. The header also occupied layout space at the top of every page, which the
owner described accurately as "a big unused gap".

Merging them into one `<header>` that floats over the content —
`pointer-events-none absolute inset-x-0 top-0 z-30`, with pointer events restored on the
controls themselves — fixed the gap, the landmark count, and the duplicate navigation
in one change.

This turned out to be an instance of the repository's most persistent pattern.

### The pattern: more than one door for the same job

| Two doors | Consequence | Resolved |
|---|---|---|
| `workstations` and `machines` | The same physical press existed twice; assignments split between them | Merged into `machines` |
| `workers` and `employees` | Two identities per person; labour cost resolved against whichever the query joined | Merged into `employees` |
| Three paper price books | The 875× bug above | One catalogue + sanity band |
| Two "Avance" columns | Two answers to *how far along is this?* | One |
| `KANBAN_GROUPS` and a copy of it | Phases drifted between screens | `PRODUCTION_PHASES`, one source |
| Two headers | Zero landmarks | One |

Every one of these was introduced by someone reasonable solving a real problem without
checking whether the problem already had a solution. None of them announced itself. They
were found by asking, repeatedly: *is there another place in this codebase that already
answers this question?*

---

## 6 · The regex that searched for the letter `d`

Shop-floor reports arrive as free-form Spanish over WhatsApp:

> `listo ot 40502, 45000 buenos, 900 de merma, 7.5 horas offset`

The parser builds patterns dynamically because the vocabulary for wasted paper is long
(*fallados, malogrados, perdidos, desechados, arruinados, desperdicio, desecho*). It was
written with a template literal:

```ts
const re = new RegExp(`([\d.]+)\s*(?:${PERDIDO})`, 'g');
```

Inside a JavaScript template literal, `\d` is not a regex token — it is an escape
sequence that the string parser resolves to the character `d`. The regex compiled
successfully and searched for a **character class containing the letter d and a period.**

It matched things. Occasionally the right things. It never threw.

```ts
// The fix: escaped strings, not template literals.
const PERDIDO = '(?:fallad|malogr|perdid|desechad|arruinad)[oa]s?|desperdicio|desecho';
const re = new RegExp('([\\d.]+)\\s*(?:de\\s+)?(?:' + PERDIDO + ')', 'g');
```

### And then the backtracking one

With the escaping fixed, "8000 pliegos fallados" was counted as **both** production and
waste. The production pattern excluded waste with a negative lookahead:

```
([\d.]+)\s*pliegos?(?!\s+(?:fallad…))
```

`pliegos?` is greedy but will backtrack. Given `pliegos fallados`, it matched `pliego`,
leaving `s fallados` — and `s` is not a space, so the lookahead found no waste qualifier
and happily allowed the match. Eight thousand ruined sheets entered the production count
*and* the waste count.

A single word boundary fixes it:

```
([\d.]+)\s*pliegos?\b(?!\s+(?:fallad…))
```

### What it taught

Both failures are silent by construction: a regex that compiles will run, and a regex
that backtracks will find *something*. The only defence is a test that asserts the
extracted **numbers**, not that parsing "worked". The parser now has both, and the demo
seed generates its messages as text and runs them through this same parser — so if it
regresses, fake data breaks in exactly the way real data would.

---

## 7 · What the database taught

Postgres was a better teacher than the ORM.

**`CREATE OR REPLACE VIEW` can only append columns.** It cannot insert one in the middle
or reorder. A migration adding sheet geometry to `material_cost_v` had to place the new
columns at the end, in an order chosen by the constraint rather than by readability.

**A `GENERATED ALWAYS` column inverts your arithmetic.** `ot_cost_lines.total` is
`ROUND(quantity * unit_cost)`, stored. You cannot write a total. So the seed derives
`unit_cost = total / quantity` — the reverse of the natural direction — because the
column that the reporting view sums is the computed one.

**RLS filters rows. It cannot hide a column.** Making employee contact details private
looked like a policy problem and was a `GRANT` problem: `REVOKE` on the table, then
column-level `GRANT` on the non-sensitive columns. A row policy that appears to protect
a column is worse than no protection, because it looks handled.

**A trigger can count something other than what you assume.** Before writing 1,700
labour shifts, reading `validate_worker_assignment_compliance` revealed that it sums the
duration of the **shift** — eight hours from the `shifts` table — not `hours_worked`. So
a person accepts exactly **one assignment per day**, regardless of how briefly they
actually worked. Writing the rows first and reading the trigger after would have meant a
half-seeded database and a Postgres error with no obvious cause.

That constraint became a tested scheduler rather than a comment:

```
✓ nadie tiene dos turnos el mismo día
✓ nadie pasa de cinco turnos en una semana
✓ todo turno tiene persona con nombre
```

**Dropping a column does not break the build.** Retiring `worker_legacy_id` left the
name in five files — inside PostgREST `select()` strings, which are ordinary strings.
`tsc` stayed green. The failures would have been runtime 400s in production. Found by
asking *what breaks when this lands?* rather than *does it compile?*

Similarly, retiring `workstations` nearly missed a foreign key on
`attendance_events.station_id` — not named `workstation_id`, so a name-based search
skipped it. The `DROP` caught it, which is an argument for letting the database enforce
rather than trusting a grep.

**And it does not break functions either — for months.** Retiring `workers` dropped
`worker_assignments.worker_id`. Three functions kept referencing it, and nothing
complained: `DROP COLUMN` does not validate plpgsql bodies, because Postgres checks a
function's SQL when it *runs*, not when it is created. The references sat there as inert
text through every deploy, every test run, and every type check.

They surfaced nine days later, one at a time, as the seed tried to write:

```
ERROR 42703: record "new" has no field "worker_id"
```

Which meant something worse than a broken seed: **the application could not assign a
worker to a machine for nine days.** The Planta board posts to
`/api/worker-assignments`, the row reaches the database, and the trigger kills it.
Nobody noticed because nobody was using it yet.

Fixing the trigger the error named was not enough — there were two triggers on that
table, and the second one had the same defect waiting. The right move was to stop
guessing and ask the database:

```sql
SELECT p.proname FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
 WHERE n.nspname = 'public'
   AND pg_get_functiondef(p.oid) ILIKE '%retired_column%';
```

That found three: the second trigger, an RLS helper, and `calculate_monthly_payroll` —
which is the nastier one, because nobody runs payroll daily. It would have failed on
pay day, with no apparent connection to a migration nine days earlier.

The query is now written into the migration that fixed them, because **the search is
worth more than the fix**. Retiring a column means grepping the code *and* asking
`pg_proc`. The second half is the one a TypeScript grep cannot see.

---

## 8 · Numbers that were wrong in the flattering direction

A category of bug worth naming separately, because nobody reports it.

**A margin of 100%.** The profitability screen showed 100% margin on orders with no
recorded cost. Technically `(revenue − 0) / revenue = 1`. Practically, a perfect margin
is not a triumph, it is an unfinished account.
[`margin-confidence.ts`](src/lib/margin-confidence.ts) now grades every margin —
`medido`, `sin_costo`, `estimado`, `sin_datos` — and the screen says *"there is no real
cost for this order: the margin is unknown, not 100%."*

**Waste measured against the wrong denominator.** Waste rate divided by *good* sheets
exceeds 100% when a job is lost entirely — which is precisely the case you need to
represent. It is measured against sheets **entered**: `merma ÷ (buenos + merma)`.

**Waste judged without context.** A flat threshold calls 8% bad. But make-ready consumes
sheets before the first good copy comes off in register, and that fixed cost weighs
enormously more on a short run. 8% of 500 sheets is forty sheets of setup — normal. 8%
of 100,000 is a machine with a problem. [`merma.ts`](src/lib/merma.ts) judges against
run length.

**Labour that cost nothing.** `worker_assignments.ot_id` was nullable and the UI left it
null. Every shift not tied to an order contributed zero to that order's cost, so margins
came out high and clean. The data looked complete. It was
then enforced server-side (`assignment-rules.ts`): if the machine produces, the
shift names the order. Delivery vehicles are exempt on purpose — a truck carries several
orders and forcing it to pick one would invent an attribution.

*Reversed 2026-10-28, and the reversal is the better lesson.* The plant corrected the rule:
people are paid monthly and stand at their machine whether or not there is work, and a
maintenance job is work with no OT. Requiring the order forced someone to invent, before
the shift happened, which job it would be charged to — the same invented attribution the
truck exemption existed to avoid, applied to everyone. An assignment now only says the
person **is at their post**. Labour reaches an order through the closed pass instead
(§18): the hours the OT actually spent on that machine, inside the shifts of the people
rostered there. Hours no pass covers are plant time — waiting, maintenance, cleaning —
counted as unattributed rather than silently zero. `assignment-rules.ts` was deleted.

---

## 9 · Ink cost as much as paper, and nobody had run the numbers

While building the demo seed, a representative job was pushed through the quoting engine
before writing anything — a 200,000-unit folding carton, 300gsm board, 4/0:

```
Sustrato/Papel   $15,033,704
Tintas           $11,273,367   ← 75% of the paper
```

In a print shop ink is on the order of 5% of sales and paper 35%. No quotation with that
ratio survives being looked at by a printer.

The constant said `0.003 kg` of ink per 70×100 sheet per colour — **4.3 g/m² per
colour**, a full solid lay-down across the entire sheet. The working band for offset at
medium coverage is 1 to 1.5 g/m².

The same probe found die-cutting costed at 1,200 sheets/hour while the shop's own
die-cutter row declares `optimal_speed_sheets_hr = 3500` — the same machine costed at a
third of the speed its own record claims. Fifty-seven invented hours on a 100,000-sheet
run.

The tests that now hold these fix **proportions, not numbers**, because the proportions
are what can be defended:

```ts
it('la tinta queda en la banda de 1 a 1,5 g/m² por color', …)
it('la tinta no compite con el papel en el costo del trabajo', …)   // ratio < 0.25
```

### What it taught

Neither error was findable by reading the constant. `0.003` looks like a plausible
number. They were findable only by running a realistic job through the engine and asking
whether the **shape** of the answer matched the trade — which is a different activity
from testing, and one that no amount of unit tests substitutes for.

---

## 10 · A seed that cannot lie

The existing demo data was internally inconsistent: the same material at two scales,
shop-floor reports citing orders that had been deleted, 56 labour shifts attached to no
order at all. Rebuilding it raised a design question worth more than the seed itself.

**A seed that re-implements the business arithmetic will drift from the application, and
the drift will be discovered by whoever is being demoed to.**

So [`scripts/seed/model.ts`](scripts/seed/model.ts) is pure — no database, no clock, no
`Math.random` — and it calls the *same* functions the quoting wizard calls. Sheets,
hours and estimated cost come from `computeOTCalculations` → `generateDefaultOperations`
→ `computeOTPricing`. There is no second arithmetic to diverge.

Real cost is not drawn at random either. The **reason** is drawn — waste above plan,
a re-run for colour registration, paper that rose between quote and purchase order, a
night shift to hit the date — and sheets, hours and money follow from it. Labour is the
sum of individual shifts at each person's actual rate, so the profitability screen and
the labour screen agree because they read the same people working the same hours.

The shop-floor messages are generated as **text** and parsed by the production parser.
A test closes the loop without going through the generator at all:

```ts
it('sumando los partes se reconstruye la merma del trabajo', () => {
  const leidos = j.captures.filter(c => c.kind === 'end')
                           .map(c => parseWhatsAppMessage(c.text).production_data!);
  const v = evaluateMerma({ merma: sum(leidos, 'merma'), buenos: sum(leidos, 'buenos') });
  expect(v.entered).toBe(j.sheetsEntered);
  expect(v.rate!).toBeCloseTo(j.sheetsWasted / j.sheetsEntered, 6);
});
```

### The message the parser could not read

The first draft wrote `45.000 pliegos buenos, 900 de merma`. The parser has a fallback
pattern `buenos?\s*([\d.]+)` — the number *after* the word — so it read **900** as the
good count. The generator now writes `45.000 buenos, 900 de merma`, which the parser
reads correctly, and a comment in the source explains why the wording is not free.

Writing data that a real parser has to accept is a much harder constraint than writing
JSON, and it found a genuine parser weakness in the process.

### And a constraint the seed discovered about the business

Targeting $300M CLP/month of gross margin, the plan demanded roughly 6,000 finishing
hours per month. The shop's six finishing machines at two shifts provide 2,112.

The honest response was not to pretend capacity. It was to model what a real converter
does — subcontract the overflow at a premium — so 144 of 245 jobs go outside at a 35%
markup, roughly $414M. That is now a question the database can answer instead of a
suspicion the plant manager carries around: **the bottleneck in this shop is finishing,
not the press.**

---

## 11 · Recurring, and worth stating plainly

**"The data exists, nobody consults it."** Found so many times it became a search
strategy. `rollupByClient` computed profitability per client. `/api/ots/cost-summary`
served it as `by_client`. **Zero components read it.** The question a profitability
module exists to answer was answered and stored. Machine competency requirements: the
entire skills spine was built and `machine_skill_requirements` held zero rows, so
`can_operate` always returned yes.

**Caching that bypasses its own invalidation.** `unstable_cache` keyed to a tag, with
`revalidateTag` on write — except a second write path did not go through the route that
revalidates. The cache was correct and the invalidation was unreachable.

**Verify causally, not plausibly.** Every diagnosis here that held up was confirmed by
making the symptom appear and disappear — rewriting SVG IDs in the live page, running
the resolver against the real rows, pushing a realistic job through the engine. Every
one that had to be retracted was a plausible story asserted without that step. Three
"bugs" reported in this repository turned out to be `grep`'s own escaping showing up in
the output.

---

## 12 · The audit nobody could see the results of

A full-application audit in August 2026 produced some thirty fixes. The most important
one was found last, and it retroactively changed what the other twenty-nine meant.

### Every Vercel build had been failing, and the site kept working

`next.config.js` set `output: 'standalone'` unconditionally. Vercel builds its own
serverless bundle and never generates the standalone trace manifest, so every build
there died on:

```
ENOENT .next/next-server.js.nft.json
npm run build exited with 1
```

A failed build on Vercel is not an outage. The platform keeps serving the last
successful deploy. So the site stayed up, responded normally, and served code from
weeks earlier, while `origin/master` accumulated merged, reviewed, passing work that
nobody was running. `/operaciones/lotes` had been in the repository for days and did
not exist for any user.

GitHub Actions was green throughout, and correctly so: its runner has no `VERCEL=1`,
so its `Build (production)` step took the self-host path, which genuinely works. **The
badge was reporting on a build configuration that production does not use.**

The fix is one expression — `output: process.env.VERCEL ? undefined : 'standalone'`.
The lesson is not about Next.js:

> A green pipeline attests to the build it ran, not to the build that ships. When the
> two differ by one environment variable, they are two builds, and only one is being
> watched.

### Most of the other twenty-nine had one of two shapes

**A query that fails reads exactly like a table that is empty.** PostgREST almost never
rejects the promise on a real error — a column that does not exist resolves with
`{data: null, error}`. Destructure only `data`, default it to `[]`, and a broken query
renders as a calm empty state:

```ts
const { data } = await supabase.from('ots').select('due_date');  // column never existed
const rows = data ?? [];                                          // "no hay OT activas"
```

Six screens were failing this way at once. `admin/diagnostics` — the page built to find
this class of bug — had the bug: thirteen queries behind `Promise.allSettled`, checking
`status === 'fulfilled'` and never `value.error`, so a genuine failure and an empty shop
produced the same zeroes.

The most expensive instance was not a read. `useStationsUnderMaintenance` did
`if (!res.ok) return {}` — an expired session read as *no station is blocked*, and the
Planta board would assign a person to a press physically under maintenance. It now
throws, and both the board and the auto-fill **fail closed**: *I don't know* is no
longer treated as *it's free*.

**Dead column references outlive the column, again.** §7 recorded this for plpgsql
bodies; the audit found the same thing in PostgREST `select()` strings across nine
screens. `worker_assignments.workstation_id`, `attendance_events.station_id`,
`ots.due_date`, `employees.employee_number`, four columns on `incentive_rules` — none
of them exist, all of them compile, because inside a `select()` string they are just
text. Four trace to one event: the `workstations` → `machines` merge from §5.

These were not all cosmetic: `attendance_events.station_id` meant every QR clock-in
click had been failing since the column was renamed, and the error it returned — *apply
the migration* — was itself false, because the table existed and only the column name
was wrong.

The same commit carried a defect of a different kind, found by following the golden
thread rather than by grepping for columns. `ot_real_costs` had been reconciled into
`ot_cost_lines` — the ledger every profitability screen reads — exactly once, by a
static backup on 2026-06-28, with no trigger behind it. Nothing was broken, nothing
errored; the two tables had simply never been wired together. **Every real cost posted
automatically for the two months since was invisible to margin.**

### The response was three tripwires, not thirty fixes

Fixing thirty instances of two patterns leaves the patterns. So:

- **An ESLint rule** for `const { data } = await supabase…` with `error` unread. It
  found ~50 preexisting sites on its first run — too many to correct in one pass with
  the individual verification each deserves, so it sits at `warn`: counted and visible,
  not blocking.
- **A global `QueryCache` `onError`.** 118 of 128 sampled components never read
  `isError`. Rather than add a branch to all of them, there is now a floor underneath
  the ones that lack one.
- **`npm run check:migrations`**, which lists every function that more than one
  migration defines, chronologically. This is the `pg_proc` query §7 describes as a
  manual ritual — made a script, because a ritual that depends on remembering is not a
  control.

### What it taught

Every check this repository owns stayed green through all of it. Type checks passed,
because a dead column inside a `select()` string is just text. Tests passed, because
they cover the domain and none of this was domain logic. CI passed, on a build
configuration production does not use. And none of it was running anyway.

**Every bug in this pass was invisible to every automated check the project had, and
visible within seconds to anyone who opened the screen and asked what the numbers
meant.** The checks are worth keeping and three more were added — but the thing that
found these was a person reading a screen and refusing to accept that the shop had no
work today.

---

## 13 · The fourth time was the one that got a control

`split_ot` failed on the board with

```
column "current_workstation_id" of relation "ots" does not exist
```

The column had been dropped on 2026-08-02 by `retirar_workstations` — correctly:
workstations had been merged into machines and the column held 0 values in 2 rows. What
was not done was asking who still named it. `split_ot`, written in June, copied it from
the parent OT to the fragment.

This is §7's lesson, for the fourth time. The mechanism never changes: a plpgsql body is
stored as **text** and its references resolve when the function *runs*. `DROP COLUMN`
does not inspect function bodies and does not fail. Neither does the deploy, the type
check, the test run, or any other query. The function sits broken and mute until someone
uses it — and the someone is always a person working, never a test.

Three and a half weeks, in this case. The previous three were nine days
(`worker_assignments` trigger), unknown (the cost timeline's six dead columns), and *not
yet* — `calculate_monthly_payroll` was found before payday rather than on it.

### The audit was worth more than the fix

Fixing the column the error named would have repeated §7's mistake, where fixing the
trigger the error named left a second trigger with the same defect. So: every one of the
62 columns `split_ot` writes, checked against the live schema. Only that one had
drifted.

Widening the grep found a second survivor the error had not mentioned:
`PATCH /api/ots/[id]` still accepted `current_workstation_id` in its Zod schema, and
that route spreads the validated object straight into `.update()`. Nothing in the app
sends it, so it was a loaded gun rather than a live bug — but it would have taken down
the *entire* OT edit, not one field.

### `npm run check:functions`

§7 ends with the right query written down, and §12 says it out loud: *a ritual that
depends on remembering is not a control*. The `pg_proc` query had been written, saved,
and quoted in a migration — and the defect happened again anyway, because nobody ran it.

So it is a script now. `catalogo_para_auditoria()` returns the raw material — function
bodies, real columns per table, which tables each trigger hangs off — and
`scripts/check-dead-function-refs.cjs` does the analysis in JavaScript, where it can be
read and corrected.

**It only reports references it can resolve to a concrete table.** Five forms: a
`%ROWTYPE` variable's fields, `NEW`/`OLD` inside a trigger, an `INSERT` column list, an
`UPDATE … SET` target, and a `FROM t alias` → `alias.col`. Anything it cannot tie to a
table, it stays quiet about. The easy version — flag any word that is not a known column
— would have found all four cases and roughly two hundred false positives, and a check
that is wrong that often does not get corrected, it gets switched off.

### Its first run found a real one, and lied twelve times

44 findings. Twelve were false, all from one function: `mirror_legacy_capture` is a
single trigger hanging off **two** tables, branching on `TG_TABLE_NAME`, touching fields
that exist in only one of them. That is correct plpgsql — the field access resolves when
the branch runs. The catalog was keeping one table per function, so it judged the
production branch against the warehouse table. Fixed forward in a second migration
rather than by editing the applied one, because a migration file that disagrees with the
database is the drift this control exists to catch.

The remaining 32 are one genuinely broken function. `get_order_labor_margin` references
eleven columns that do not exist:

```
worker_assignments.assignment_date      → the column is `date`
employment_contracts.contract_start_date → `start_date`
compensation_rates.effective_date        → `effective_from`
ots.revenue                              → `total_price`
ots.order_date, ots.completion_date      → `created_at`, `completed_at`
```

Confirmed by calling it: `42703 column ec.contract_start_date does not exist`. Nothing
in the application calls it yet, which is exactly the `calculate_monthly_payroll` shape
— it would have failed the first time someone wired it to a screen, with no visible
connection to the migration that broke it. It is left broken and **listed below**,
because guessing the intended column for `employee_incentives.payment_date` is a
business question, not a rename.

Which left the check permanently red, and a check that is permanently red is a check
someone eventually deletes. So those eleven references are named — individually, as
`function|table|column` — in an allowlist inside the script. It prints them on every run
and exits 0; **anything not on the list turns it red.** Verified by breaking one entry
on purpose and watching `ots.revenue` come back as a new finding. Same instinct as §12's
ESLint rule sitting at `warn` with fifty preexisting sites: counted and visible, not
blocking.

### What it taught

The gap was never knowledge. §7 diagnosed this precisely and wrote down the query. The
gap was that the knowledge lived in a document, and documents do not run on every
deploy. **A lesson is not learned until something other than a person is responsible for
remembering it.**

---

## 14 · The card always snapped back, and it looked like a missed drop

Dragging an order to another column on the production Kanban called `updateOTStatus`,
which does the standard optimistic-update dance: snapshot the cache, write the new
state immediately, call the server, roll back on failure.

```ts
const previousOTs = queryClient.getQueryData<any[]>(queryKeys.ots);
queryClient.setQueryData<any[]>(queryKeys.ots, (old = []) =>
  old.map(ot => ot.id === otId ? { ...ot, status: newStatus } : ot)
);
```

`<any[]>` is a lie the type checker was asked to believe. `useOTs()` does not store a
bare array under that key — it wraps it in `{ rows, total, isTruncated }`:

```ts
// use-workflow-queries.ts
// El corte en 200 ya se quedó corto una vez, en silencio: useOtCostSummary existe
// en parte porque este hook no avisaba cuando había más de 200 OT (234, en
// producción) — se le construyó un camino aparte en vez de arreglar éste.
return { rows: data, total, isTruncated: total > data.length };
```

That wrapping was deliberate, and the hook's own author had already thought about
breaking its callers: `useOTs()` returns `data: query.data?.rows` precisely so every
existing `const { data } = useOTs()` keeps working unchanged, and anyone who actually
needs to know whether they're looking at everything can check `isTruncated` instead of
trusting 200 rows blindly. Every caller going through the hook was safe.

`updateOTStatus` did not go through the hook. It read the TanStack Query cache directly
by key — `queryClient.getQueryData(queryKeys.ots)` — which is exactly the path the
hook's careful aliasing does not reach. `old` was always the wrapped object. `old.map`
is not a function on a plain object, so the optimistic write threw — synchronously,
before the function reached its own `fetch` call. Nothing downstream ever ran: no
request to `/api/ots/{id}/transition`, no toast, no rollback, because the exception
fired before there was anything to roll back. The card snapped back to its starting
column, which looked exactly like a drop that had missed by a few pixels, not like the
entire feature being unreachable.

### How it was found

Not by reading `updateOTStatus` — it reads correctly, if you already believe the
annotation. By dragging a real card across a real board during a live verification pass
and watching the console instead of the screen. The UI gave no error of its own;
`DragEndEvent` fired, no toast ever appeared, and only the browser console held
`TypeError: old.map is not a function`.

### The fix

Read and write the shape the hook actually produces, touching only the field that
changes:

```ts
const previousOTs = queryClient.getQueryData<{ rows: any[]; total: number; isTruncated: boolean }>(queryKeys.ots);
queryClient.setQueryData<{ rows: any[]; total: number; isTruncated: boolean }>(queryKeys.ots, (old) =>
  old ? { ...old, rows: old.rows.map(ot => ot.id === otId ? { ...ot, status: newStatus } : ot) } : old
);
```

### What it taught

A generic type parameter on a cache read is a promise the caller writes for itself —
`getQueryData<any[]>` passes `tsc` not because anything checked that the cache holds an
array, but because nothing can fail to typecheck an assertion. The real shape belongs to
the one function that calls `setQueryData` to put it there in the first place; every
other reader is trusting a copy of that decision it never verified and nothing kept in
sync. The hook's author had already protected every caller who asked *it* for the data —
the defect lived in the one place that reached past the hook into the shared cache
directly, the exact seam that aliasing cannot cover. Same lesson as §7 and §13's dead
column references, wearing a third costume: the fact lived in exactly one place the
whole time, and the bug was a second piece of code assuming its shape instead of reading
it from the function that owns it.

---

## 15 · Reading the migrations is not reading the database

The October security pass was planned from the migration files: parse every `CREATE
TABLE`, every `ENABLE ROW LEVEL SECURITY`, every policy, and count what is open. The
counts were confident. The database disagreed with them three times.

**The push failed twice, and both times it failed well.** Migration `120000` aborted
because `deprecated_worker_fields` does not exist — a file creates it with `IF NOT
EXISTS`, no file drops it, and it is not there. Migration `121000` aborted because
`DROP POLICY IF EXISTS … ON public.workstations` throws `42P01` when the *table* is
gone: the `IF EXISTS` guards the policy, not the table it hangs off. Each migration is a
transaction, so nothing applied halfway, and each failure corrected a count that static
analysis had got wrong.

**`user_roles` was readable by anyone.** The migration that creates it says `ENABLE ROW
LEVEL SECURITY`, and its one policy is `TO authenticated USING (auth.uid() = user_id)`.
On that reading, the publishable key sees zero rows. It saw all four — the map of who is
an administrator, in a key that ships in the browser bundle. RLS was off on the server.
The file was a claim about the database, and the claim had stopped being true.

**And the other direction.** The first run of the new drift check found eleven objects
that exist in the database and that no migration creates. One of them was `public.users`
— RLS off, no policies, two email addresses readable by the publishable key, and, per
Supabase's own documentation, writable by any role with a grant. It was scaffolding from
the project's first day; nothing in `src/` reads it.

**The grant nobody revoked.** A later audit against `pg_default_acl` found that the
default privileges of `postgres` in `public` gave `EXECUTE` to `anon` and
`authenticated` by name. The earlier hardening had revoked it from `PUBLIC` only. Every
function created or restored after that was born callable from the browser.

### What it taught

*"All migrations applied"* means the history table has a row for each file. It does not
mean each file ran, and it says nothing about what changed by hand since. Every number
derived from parsing SQL is a hypothesis until a query against the catalog confirms it.
The response was two probes that ask the server: `check:anon` (what does the publishable
key actually return?) and `check:rls-drift` (do the files and the catalog agree, in both
directions?). An orphan table without RLS now fails the second one.

---

## 16 · Planta was blind for three months, and it looked like nobody was assigning

`worker_assignments` has had RLS with no policies since August. Planta read it with the
browser client. That combination does not error: it returns zero rows. Every machine
showed `Capacity 0/N`, every operator showed as available, and an assignment — whose
write *did* go through the API — succeeded and then vanished from the screen.

The most likely reason the roster was empty is that the screen made assigning look
useless. The data loss was not in the database; it was in the people, who stopped
entering what the board would not show them.

Found by a test scenario that counted the same table twice: 28 rows with the service
role, 0 with the browser key. The fix moved the read behind `GET /api/worker-assignments`.
The later audit (H5) found 27 more direct browser reads and moved all of them behind the
server — existing routes, or a declared registry, `GET /api/reads/[name]`, where each
name fixes its table, columns, filters and roles.

### What it taught

A read without permission is not a failure, it is an empty world. RLS answers *"which
rows may you see?"* — and to a client with no matching policy, the honest answer is
*none*, delivered with a 200. The only screens that can tell *empty* from *forbidden* are
the ones that never ask with the wrong credentials.

---

## 17 · The migrations cannot rebuild the database

Tested on 2026-10-19 against the local stack: `supabase db reset` dies at migration 20 of
196, 62 of the rest fail after it, and two tables in daily use —
`maintenance_schedules`, `machine_downtime_logs` — are created by no migration at all.
The reset exits with code 0 even when it fails, so a script that trusts `$?` lies.

So the local database is restored from a dump of the cloud
(`npm run db:local:restore`), `config.toml` turns migrations off for the local stack so
`supabase start` does not die halfway, and the production database will be created from
a schema baseline rather than by replay (plan.md C1).

### What it taught

A migration folder is a history, not a recipe. It is only a recipe if someone has
replayed it from zero recently — and nobody had, so it was not.

---

## 18 · A cost enters the job when something is consumed

The owner's rule, 2026-11-10: real cost enters an OT only when something is consumed, at
the real cost of what was used. The estimate stays in its own lane, so the gap between
the two can be read. Before that rule, real cost had several doors and each one wrote
its own version.

After it, each kind of cost has exactly one writer, and a guard trigger,
`trg_actual_cost_only_when_consumed`, rejects any `actual` line for material, machine or
labour that did not come from its owner:

| Cost | The one writer | Triggered by |
|---|---|---|
| Material | `trg_cost_ot_material_movement`, at the lot's real cost | a lot movement — paper leaves the warehouse **once**, when the OT enters the first stage of its route |
| Machine | `stage-valuation.ts`, hours × the stage's rate | a closed pass |
| Labour | `labor-from-shifts.ts`, inside the same valuation | the people Planta put on that machine, during its shifts, at each person's rate on that date |
| Anything else | `cost-correction.ts`, with a required reason | a person, deliberately (§19) |

WhatsApp stopped writing costs at all: it contributes hours, sheets and waste, and the
owners turn them into money.

Pushing a real OT through that chain — warehouse → first cut → offset → die-cut — and
following its cost into the profitability screen found four things that were each
invisible on their own:

- **The quote had been saved as real cost.** The old stage dialog wrote a copy of the
  estimate into `ot_real_costs` at every stage: 101 rows, 9 OTs, $14.8M. OT 41240 went
  from **−234%** margin to **+4.8%** when they were removed.
- **A filter longer than the URL.** Three analytics routes filtered with `.in('ot_id',
  <250 ids>)`. The request URL overflowed; one route did not read `error` and showed
  *"250 of 250 OTs have no real cost"*, the other two answered 500.
- **A second labour truth.** Rentabilidad's labour tab recalculated from kiosk punches —
  the method retired the day before — and disagreed with the margin. It now reads the
  ledger's labour lines, the same ones the margin sums (224 OTs, $92.4M, exact match).
- **The live channel had never delivered an event.** The `supabase_realtime`
  publication was empty. Every screen subscribed, nothing was ever published, and every
  "real-time" update in the app had been a refetch on focus. The thirteen tables the
  provider listens to are now published, and the list lives in one place, `TABLE_SCOPE`.

The same week retired three second copies of a fact: `ot_machine_schedule.actual_hours`
(only the seed filled it), a per-screen hourly-rate lookup in Equipos → Economía that
compared every machine against the press operator's wage, and `machine_cost_entries` (0
rows). `golden-thread.ts` now names the owner of each datum, so the next person asks
there before adding a column.

### What it taught

*"One writer per fact"* is only true if something refuses the second writer. The guard
trigger is what turns the rule from a convention into a property of the database.

---

## 19 · The end-to-end walk found the blocker every unit test had stepped around

`src/__tests__/hilo-dorado.test.ts` walks one OT through the whole thread against the
local database: quote → convert → Pre-Prensa gates → the customer approves through the
public link → paper issued once at lot cost → passes valued from the board and from a
reviewed WhatsApp report → quality → dispatch → invoice → completed. Then it checks the
ledger: one material line, one machine line per pass, every move once in history, paper
out once.

Its first run could not finish. `moveOT`'s *"has real costs"* gate — the one that guards
dispatch and completion — still read `ot_real_costs`. Since §18, nothing wrote that
table. **No new OT could be dispatched or completed.** Every unit test of the gate passed,
because each test handed the gate a fixture that said *"yes, there are costs"*. Only a
test that produced its costs the way production does could see that the gate was asking
the wrong table.

The same walk raised the last question about that table: a manual cost-entry dialog
still wrote it and a cost-analysis report still read only it. The owner's decision
(2026-11-27): a manual entry is a **correction in the ledger** — `ref_type =
'correccion'`, a reason required — and paper, machine and labour are refused there and
corrected at their source (the lot, the pass, the shift). `ot_real_costs` was dropped.

Then the correction itself got the same treatment the ledger gives everything else: it
cannot be deleted. It is cancelled by a mirror entry — negative quantity, its own reason,
pointing at the correction — and a partial unique index allows exactly one such reversal
per correction, also under a race.

### What it taught

A unit test proves a function answers its question correctly. It cannot prove the
function is asking the right question. Only a walk that produces its inputs the way
production does can catch a gate wired to a table nobody writes anymore.

---

## 20 · Meta delivers at least once, so a message is claimed before it is processed

The webhook's idempotency lived in one place: a unique index on
`whatsapp_production_logs.external_message_id`. It protected start/end reports and
nothing else. Everything else a message can cause runs beside that insert and never sees
it: a maintenance reply closes a work order and logs downtime, a `cancel` searches for an
open start and rejects it, a photo is downloaded and recorded. On every redelivery from
Meta, each of those ran again, in full.

The fix is a lock taken **before** the work, not a check after it. The webhook inserts
`(channel, wamid)` into `whatsapp_inbound_claims` and proceeds only if the row is its
own — the primary key decides, not a prior `SELECT`, so two simultaneous deliveries
cannot both pass. If processing throws, or ends in 429/5xx, the claim is released, so the
retry is not swallowed by a lock on a message that never ran. Strict: no wamid, no lock,
no processing.

Writing the tests found two older bugs on the same path:

- **A compound message lost its second half.** *"Fin OT 40879, 7600 pliegos, entro OT
  40965"* is one wamid and two events. Both used the bare wamid as their key, so the
  START collided with the END and was dropped as a duplicate: the next OT never opened.
  Each event now keys `wamid`, `wamid#1`, … — the first keeps the bare wamid so rows
  already stored still match their redeliveries.
- **The warehouse deduplicated by a 60-second window.** Same item, same operator, same
  action, within a minute. A retry a few minutes later created a second pending
  movement, and approving both moved the stock twice. It now keys on the wamid too, with
  its own unique index as a backstop under the lock.

### What it taught

*"At least once"* is a promise about the sender, and it makes every side effect the
receiver's problem. A unique index on one table protects that table. A lock at the door
protects everything behind it.

---

## 21 · Two branches fixed the same bug, and the CLI said there was nothing to push

Merging `master` into the WhatsApp-lock branch on 2026-11-28 produced the conflicts git
can see — and three that it cannot.

**Two fixes for one bug.** Both branches had independently fixed the compound-message
key from §20, in two different schemes: `wamid#0, wamid#1` on one side, `wamid, wamid#1`
on the other. Git flagged the one call site. It could not flag that the two schemes
disagree on the first event, or that one of them was already live. Both branches had
also deduplicated the warehouse, one with a lock and one with a unique index. Neither is
a text conflict; both are behaviour. They were settled by asking, not by picking the
newer side: master's key scheme (already in production), both warehouse layers kept.

**Two migrations with one version.** Both branches had a file numbered
`20261116120000`. The CLI keys migrations by version, so the second one would have been
treated as applied and **never run** — silently, on a migration that adds columns the
code already reads. Renamed to a free version before the push.

**A migration that ran and was never recorded.** The lock's own migration had been
applied with `supabase db query --remote`, which executes a file without writing the
history row. The table existed in the cloud; the history said it did not. It was
idempotent, so the push re-ran it harmlessly — but a non-idempotent one in that state
fails on the second run, or worse, half-succeeds.

**And the push that said everything was fine.** `config.toml` turns migrations off on
purpose (§17). Both CLI v2 and v3 apply that switch to the *linked* project too, print
*"Skipping migrations because it is disabled"*, and then report **"Remote database is
up to date"** — with two migrations pending. The flag is now flipped only for the length
of the push, inside a `try/finally` that restores the file.

### What it taught

A merge tool reconciles text. When two lines of work fixed the same problem, the
dangerous conflict is the one with no conflict markers. And a tool that reports success
after skipping its own work is the green CI badge from §12 again, in a smaller costume:
**check what it did, not what it said.**

---

## 22 · Rolling back moved the card and nothing else

Three gaps in how an OT leaves the straight line, closed in one change because they share
a cause: each treated an exception as a change of column.

**A rollback counted the hours twice.** Moving an OT back changed `ots.status` and
nothing else. The passes for the stages it "un-did" stayed in `ot_stage_reports`, and
machine time and labour are valued from passes (§18). When the OT moved forward again,
`moveOT` wrote a *new* pass for the same stage: the hours were in the cost twice, and an
open pass from the first round kept blocking dispatch for a stage that had since been
closed again.

The rule that fixes it comes from what a pass *is*: the record of having **left** a
stage. An OT that returns to stage T has not left T or anything after it, so every pass
from T onwards stops counting, and their ledger lines go with them. Paper is the
opposite case, because paper leaves the warehouse on **entering** a stage: what left to
enter T stays (the OT is still inside T), and what left to enter a later stage comes
back through a return movement — never by deleting the issue, because the return is
what credits the cost. Manual corrections and the competency matrix's practice hours are
untouched: the person was at the machine, however the OT ended.

**A split fragment could not pass its own gates.** Splitting an OT creates a fragment
with its own id and no child rows. The schedule, the operations, the artwork, the
customer's approval, the requirements — all still hang off the parent. Every gate looked
them up by the fragment's id, found nothing, and the fragment could never move. Gates
now read the whole lineage, with one exception kept deliberately narrow: internal quality
approval belongs to the OT being moved, and is never satisfied by the public portal.

**There was no way to cancel.** The flow ended at `completed`. A job the customer
cancelled stayed in its column forever with its issued paper charged to it, or someone
rolled it back to Pre-Prensa to get it off the board. Cancelling is now a **mark**, not a
status — `cancelled_at`, a required reason, who did it — because `ot_status` is read by
every gate, the role matrix, every board and every report, and adding a value would have
forced each of them to learn what to do with it. The OT keeps the stage it reached, which
is the honest record of how far the work got, and disappears from every list unless
asked for. Paper returning to the warehouse is declared lot by lot by the person
cancelling: what was already cut or printed does not come back, and stays as real cost.

### What it taught

An exception to the flow is not a different column. It is a question about every fact
the normal flow wrote on the way: which of them are still true? Answering it per fact —
passes from when you *left*, paper from when you *entered* — is what made the rule
derivable instead of a list of special cases.

---

## 23 · The copy came out more open than the original

Two jobs needed a database built from scratch: testing a restore (plan E2) and preparing
production from a reviewed baseline instead of the 220 migrations that cannot replay
(§17, plan C1). Both were checked the same way — count the tables, functions, policies
and rows on each side, compare. The counts matched. The restore was declared identical.

It was not. A fresh Supabase database grants every new object to `anon` and
`authenticated` by default, and `pg_dump` writes the grants the source *has*, never
revocations of grants the source *lacks*. So every object staging had deliberately
locked down came back open: 14 tables and 42 functions more permissive than the cloud.
The publishable key — the one in every browser — could execute `calculate_monthly_payroll`
on the copy. It did, and that is how §26's bug was found.

Counts could not see it, because a permission is not a count. The fix was a reset step
after every load (`scripts/lib/acl-reset.mjs`: revoke everything, then replay exactly the
grants the source has) and a comparison per object, permissions included
(`compare-db-structure.mjs`). Staging was never affected; the copies were.

### What it taught

A restore is a security event, not only a data event. And "identical" has to be checked
on the property that matters, per object — a fingerprint that leaves out permissions will
call two very different databases the same.

---

## 24 · A checkpoint has to guard the border, not one door

The OT flow only moves forward, and it may skip stages — a job with no die-cutting jumps
past it. Four gates sit on that line: the customer's approval and the price reconfirmation
before buying paper, the requirements before storage, the quality review before delivery.
Each was written as *"if the destination is exactly this stage, check."*

So a long jump walked past all of them. `visto_bueno` straight to `in_storage` never had
`paper_purchase` as its destination, so the customer's approval was never asked for. The
same shape had been fixed once before, for Pre-Prensa, in August — and it had been fixed
for that gate only.

Every gate now asks whether a move **crosses** it: the job starts before the gate and ends
at or past it (`crosses()` in `ot-state-machine.ts`). The customer's approval and the
internal quality review are also judged separately now; one was able to stand in for the
other.

### What it taught

A gate on a line is a border, and a border is defined by the two sides, not by where the
traveller says they are going. When a bug of one shape is fixed, search for the shape, not
the instance — this one had been fixed once already, for one gate out of four.

---

## 25 · A mark that every reader has to learn

§22 made cancelling a mark (`cancelled_at`) rather than a status, so that the gates, the
role matrix and the boards would not each have to learn a new value. That was right. But it
moved the cost rather than removing it: every reader that selects OTs *by status* still saw
a cancelled OT as active, because it kept its status on purpose. Only `/api/ots` had been
taught. Fifty-two files read `ots` directly.

Planificación, Pre-Prensa, the open passes, the inbox, machine activity, the cost alerts
and the Resumen all listed cancelled jobs. Rentabilidad counted the price of a job the
customer had walked away from as revenue. Scanning paper into a cancelled OT worked,
because Escanear bypassed `moveOT`. A customer could approve a proof for a cancelled job,
because the approval was written before `moveOT` refused the move.

The reader-by-reader pass found that "hide it" is not the only right answer. Active lists
hide it. History — the OT file, the log, recall — must keep finding it. Money shows it
apart: real cost, $0 revenue. And the review queue *flags* it without hiding it: the owner
decided a cancelled job still accepts late costs, so a shop-floor report for it can be
approved, but the person reviewing has to see that the job was stopped. One helper
(`src/lib/ot-cancelled.ts`) carries all three behaviours, so the next reader picks one
instead of reinventing it.

### What it taught

Choosing a mark over a status is choosing *where* to pay, not whether to. The bill is a
decision per reader — hide, flag, keep, or value at zero — and a list of readers to make
it for. Write the list before shipping the mark.

---

## 26 · Code nobody had run, and a clock nobody wound

`calculate_monthly_payroll` had never once returned a row. Its output columns are named
`employee_id`, `base_pay`, `overtime_pay`… and so are the columns its own queries read. In
PL/pgSQL an output column is a variable, so every unqualified `employee_id` was ambiguous
and Postgres refused the call. No test called it; no screen in the pilot uses it; the copy
of §23 found it by letting a stranger run it. The fix is one line —
`#variable_conflict use_column` — written after a test that failed with the real error.

The same week found the operational version of the same blindness. Labour cost comes from
the people Planta assigns to each machine (§18), and Planta's shifts are generated four
weeks at a time by someone pressing a button. Nobody had pressed it since late November.
Every pass closed on staging after the 28th cost $0 of labour, silently — a number that is
wrong in the flattering direction (§8).

Neither was a code review problem. Both are now watched by things that run on their own:
a test for the function, and a weekly read-only health check
(`scripts/weekly-health.mjs`) that, among nightly jobs, stale reports and open passes,
fails loudly when Planta has no shifts for the coming week. Its first run found exactly
that.

### What it taught

What has never run is not known to work, however long it has existed. And a process that
depends on a person remembering to press a button needs a watchdog that notices when they
forget — the cost of forgetting arrives as a zero, and a zero does not look like an error.

---

## What is still wrong

Kept here rather than in a private list, because a log that only contains solved
problems is marketing.

- **The calibration gate has never been run.** The engine's own header asks for three
  historical jobs chosen by the plant supervisor, pushed through the wizard, with the
  constants tuned until estimates land within ±10%. The ink and die-cutting corrections
  above — and the guillotine, folder and laminator corrections in §12's pass — were
  argued from physics and from each machine's own record. That is better than what was
  there. It is not the same as agreeing with an invoice.
- **The guillotine is still costed in the wrong unit.** It cuts by the lift, roughly 500
  sheets per stroke, not sheet by sheet; costing it continuously priced a 25,770-sheet
  cut at 8.9 hours against 1–2 on the machine. The rate now carries lifts-per-hour
  *expressed* in sheets/hour so `FINISH_RATES` keeps its shape, but
  `machines.optimal_speed_sheets_hr` has the same defect underneath and needs a
  sheets-per-lift column to be fixed properly.
- **Forty of 129 libraries have no test file of their own.** Some of the most important
  are covered from outside instead — `ot-move`, `stage-valuation` and the paper issue by
  the end-to-end walk (§19), `whatsapp-ingest` and `whatsapp-claim` by the webhook
  idempotency tests (§20). Still uncovered by anything: `warehouse-parser`,
  `warehouse-photo-ingest`, `warehouse-qr`, `whatsapp-media`, `whatsapp-send`,
  `whatsapp-apply`, `whatsapp-cost-inference`, `whatsapp-maintenance-ingest`. The newest
  door into the domain is still the least tested one.
- **69 unread-`error` sites remain**, held at `warn` by the ESLint tripwire in §12 —
  *more* than the ~50 it found on its first run. A rule at `warn` counts the debt; it
  does not stop it growing. Each site still needs individual verification rather than a
  bulk edit, golden-thread routes first.
- **`LanguageContext` survives in five files** of an application that has decided to
  speak Spanish — another instance of §5 that has not been closed yet.
- **The migrations still cannot rebuild the database** (§17). A reviewed baseline now
  exists and was rehearsed identical to staging, permissions included (§23, plan C1),
  but production has not been created from it yet.
- **The local stack drifts from the cloud between dumps.** Migrations are applied to it
  by hand as they are written; anything pushed to the cloud from elsewhere only arrives
  with the next `npm run db:local:restore`.
- **Who may do what is written ~130 times.** Role checks in `src/app/api` are literal
  arrays, one per handler. Changing a permission means finding all of them (plan.md I6).
  `scripts/role-matrix.mjs --check` at least keeps the written matrix in step with them.
- **Planta's shifts lapse every four weeks.** Until someone generates the next four,
  labour costs $0 (§26). The weekly check catches it; nothing prevents it.
- **`get_order_labor_margin` is broken and unused.** Eleven dead column references,
  found by `check:functions` on its first run (§13). Repairing it is not a mechanical
  rename: `employee_incentives.payment_date` has no obvious successor, and the function
  computes a labour margin whose intended definition should be confirmed against how the
  shop actually thinks about it before the columns are guessed at. The eleven references
  are named in `check:functions`'s allowlist, so they print on every run without turning
  the check red; removing an entry is how the repair gets verified.
- **`check:functions` reads five reference forms, not all of them.** A dead column named
  in a bare `SELECT` list with no alias, or reached through a CTE, is still invisible to
  it. That is a deliberate trade for zero false positives, and it means the check
  narrows the hole rather than closing it.
- **The capture spine is still half-wired.** `capture_events` is fed by mirror triggers
  from the legacy WhatsApp tables (Phase B2); Phase B, which would repoint the webhooks
  to write it directly, never shipped. The scan station now emits capture events and the
  warehouse photo path writes them, but the two `whatsapp_*_logs` tables remain the
  system of record for text messages.
- **Nothing replies to an operator.** The WhatsApp paths — production reports,
  warehouse photos — compose an answer and return it in the webhook response, where only
  the simulator can see it. The one outbound sender is maintenance notices. Until replies
  are wired, a warehouse worker photographing a pallet gets silence, and silence is
  indistinguishable from failure.

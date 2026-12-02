# GonsAdmin

Production management for an offset printing press — quoting, scheduling, shop-floor
capture, and real cost per job.

Not a generic ERP with a printing skin. The domain is in the code: imposition across
sheet formats, make-ready versus run time, waste judged against run length, paper
bought by the kilo and consumed by the sheet, and margin per press-hour — because in a
print shop the press is the bottleneck and the job worth running is not the one with
the biggest margin.

**Stack** · Next.js 16 (App Router) · TypeScript · PostgreSQL/Supabase · React Query ·
Tailwind + Radix · Zod · Recharts · Vitest

```
223 migrations   184 API routes   132 domain libraries   1,426 tests + 9 files against a real database
```

---

## The problem it solves

A print shop knows what it billed. It rarely knows what a job **cost**, because the
cost is scattered: paper on a supplier invoice, hours in someone's head, waste in a
bin, machine time nowhere at all. The gap between the quote and the truth is where the
margin goes.

The application is built around one chain — internally called the *golden thread* —
and every feature either extends it or reads from it:

```
client → quote → work order → purchase order → paper lot
       → machine schedule → paper issued → stage pass (hours × rate + the people on shift)
       → shop-floor report → real cost → dispatch → invoice
```

Each link only exists because the previous one does. That constraint is what makes the
cost reconstructible: you can open any order and walk back to the WhatsApp message the
operator typed and the supplier invoice the paper came on.

The shop-floor report link is one pipeline in code, with one implementation per step,
listed in [`src/lib/golden-thread.ts`](src/lib/golden-thread.ts): every channel
(WhatsApp, simulator, warehouse photo) enters through ingest, every screen reviews
through `POST /api/captures/review`, and every approved report reaches real costs or
stock through a single database function, `apply_capture_event`. There are no
per-channel writers; a function named after one channel is a side door.

Real cost follows one rule: **it enters an order only when something is consumed**, at the
real cost of what was used, and each kind of cost has exactly one writer. A guard trigger
(`trg_actual_cost_only_when_consumed`) rejects any other:

| Cost | Its one writer | When |
|---|---|---|
| Paper and ink | the lot-movement trigger, at the lot's real cost | paper leaves the warehouse **once**, when the order enters the first stage of its declared route |
| Machine | [`stage-valuation.ts`](src/lib/stage-valuation.ts) | a stage pass closes (hours × the stage's rate) |
| Labour | [`labor-from-shifts.ts`](src/lib/labor-from-shifts.ts), inside the same valuation | the people Planta rostered on that machine during the pass, at each person's rate on that date |
| Anything else | [`cost-correction.ts`](src/lib/cost-correction.ts) | a person, with a required reason; cancelled by an opposite entry, never deleted |

Moving an order is one function too — [`ot-move.ts`](src/lib/ot-move.ts) — whether the
move comes from the board, a WhatsApp report or the customer's approval link. Going
backwards undoes the passes from the target stage on and returns later paper with a
return movement; cancelling is a mark with a reason, not a status; a split fragment is
gated on its whole lineage. [`golden-thread.ts`](src/lib/golden-thread.ts) names the owner
of every datum.

Two links in that chain are themselves three-lane ledgers, not single numbers — a
purchase order is a match between what you ordered, what arrived, and what you were
billed; a job's cost is a comparison between what it was quoted at and what it actually
took. Both report their gap instead of collapsing it, because a single "variance" figure
can net two real problems to zero:

```mermaid
flowchart LR
  subgraph OC["Purchase order — oc_conciliacion"]
    direction LR
    P["ordered"] --> R["received"] --> F["invoiced"]
  end
  P -. "warehouse gap" .-> R
  R -. "accounts-payable gap" .-> F

  subgraph OT["Job cost — ot_cost_lines"]
    direction LR
    E["estimate"] --> C2["committed"] --> A["actual"]
  end
  A --> S["cost_variance_snapshots"]
  S -. "today: a source edit, by hand" .-> M["CALIBRATION constants"]
  S == "proposed + audited, then applied" ==> V["estimator_calibration_proposals"]
```

The purchase-order match is load-bearing today: [`purchasing.ts`](src/lib/purchasing.ts)
computes it, the API refuses to let an invoice self-report as paid over a real
overcharge, and the UI shows both gaps side by side. The job-cost side measures its own
drift monthly but still turns a measured gap into a corrected estimate by hand — the
last mile of that loop is proposed, audited, and applied, not yet automatic.

---

## What's actually inside

The interesting code is not the CRUD. It's in `src/lib/`, where every piece of business
logic lives as a pure, tested module — never inside a component.

| Module | What it decides |
|---|---|
| [`ot-calculations.ts`](src/lib/ot-calculations.ts) | Imposition across sheet formats with gripper and bleed; pass-through-press timing (a 4/0 job on a four-colour press is **one** pass, not four); per-finish time models; process-aware waste |
| [`paper-units.ts`](src/lib/paper-units.ts) | Everything converges on the sheet. Paper is bought by the kilo or by the ream and consumed as sheets; sheet weight is area × gsm ÷ 1000 |
| [`costing-resolver.ts`](src/lib/costing-resolver.ts) | Which price the engine believes — purchase-weighted actual, or catalogue — and when to distrust the "real" one |
| [`material-price-sanity.ts`](src/lib/material-price-sanity.ts) | Sanity bands per unit. A substrate priced per kilo never costs cents |
| [`print-economics.ts`](src/lib/print-economics.ts) | Cost per thousand; make-ready versus run split; **margin per press-hour**, and the ranking that follows from it |
| [`merma.ts`](src/lib/merma.ts) | Waste as a share of paper **entered**, judged against run length — 8% on 500 sheets is normal, 8% on 100,000 is a broken machine |
| [`purchasing.ts`](src/lib/purchasing.ts) | The three-way match — ordered vs. received vs. invoiced, with the two gaps (warehouse, accounts payable) reported separately so they can't cancel out to zero |
| [`margin-confidence.ts`](src/lib/margin-confidence.ts) | Zero cost is not 100% margin. It is an unfinished account, and the screen says so |
| [`whatsapp-parser.ts`](src/lib/whatsapp-parser.ts) | Free-form Spanish from the shop floor into structured production data |
| [`machine-competency.ts`](src/lib/machine-competency.ts) | Whether a given person may run a given machine, from a skill tree |
| [`labor-from-shifts.ts`](src/lib/labor-from-shifts.ts) | A pass's hours placed backwards from its close, only inside that machine's staffed shifts, minus lunch; what no shift covers stays *unstaffed* rather than invented |
| [`rollback-reversal.ts`](src/lib/rollback-reversal.ts) | What going back to a stage undoes: passes are records of *leaving* a stage, paper leaves on *entering* one |
| [`ot-split-lineage.ts`](src/lib/ot-split-lineage.ts) | Which evidence a split fragment inherits from its parent, and the one approval it never does |
| [`whatsapp-claim.ts`](src/lib/whatsapp-claim.ts) | Meta delivers at least once: each message is claimed by its wamid before anything runs |
| [`production-scheduler.ts`](src/lib/production-scheduler.ts) | The machine Gantt: in-progress work first, then priority and due date, inside real staffed hours |
| [`shift-rotation.ts`](src/lib/shift-rotation.ts) | Crews that swap Mañana ⇄ Tarde every Monday, from one rule: team *p* works shift *(p + weeks) mod teams* |
| [`dte/`](src/lib/dte) | Electronic invoicing to Chile's SII through Nubox — built, validated, and switched off until the owner turns it on |

### One decision worth reading

`marginPerPressHour` is the smallest function with the largest consequence:

```
$400,000 margin over 8 press-hours  =  $50,000/hour
$200,000 margin over 2 press-hours  = $100,000/hour   ← run this one
```

Scheduling by absolute margin fills the press with big slow jobs and crowds out the
ones that pay better for the scarce resource. A test pins exactly that case: the
highest-margin job sorts **last**.

---

## Architecture notes

**Business logic never lives in a component.** If a number appears on screen, a pure
function in `src/lib` produced it and a test fixes its behaviour. Components fetch,
arrange, and render.

**Nothing is computed twice.** The demo seed calls the same engine the quoting wizard
calls; the shop-floor messages it generates are parsed by the real parser. Two
implementations of one calculation always drift, and the drift is always discovered by
a user.

**Empty states explain themselves.** Every analytics endpoint returns a `diagnostics`
block saying *why* there is nothing to show — "2 of 2 orders have no real cost loaded"
— instead of an empty array that the screen renders as a shrug.

**Refusal over invention.** When the data cannot support a claim, the function returns
`null` and the UI says what is missing. A cost per thousand with no sheet count is not
zero; a margin with no cost is not 100%.

**A failed query is not an empty table.** PostgREST resolves with `{data: null, error}`
rather than rejecting, so an unread `error` renders a broken screen as a calm empty
state. Screens distinguish the two, and anything gating a physical action — may this
person run this press? — **fails closed**: *unknown* is never treated as *permitted*.
An ESLint rule flags the pattern; see [NOTES.md](NOTES.md) §12.

**Row-level security for rows, GRANTs for columns.** RLS filters rows and cannot hide a
column — personal contact details are protected with column-level grants, not a policy
that looks like it works.

**The browser reads through the server.** A browser query that RLS does not allow
returns zero rows and no error, which renders as an empty plant rather than a forbidden
one. Screens read through API routes or the declared registry
`GET /api/reads/[name]`; the browser itself keeps only Realtime reads on the tables it
listens to and writes nothing. `check:anon` asks the live database what the publishable
key can actually see; `scripts/check-role-access.mjs` measures each role at the database
door and `scripts/role-matrix.mjs --check` keeps the role × screen matrix
([docs/matriz-roles.md](docs/matriz-roles.md)) in step with the API.

**The database is the fact; the migration files are a claim.** `check:rls-drift`
compares the two in both directions. The migrations cannot rebuild the database from
zero (replay dies at #20), so the local stack is restored from a dump of the cloud and
production will start from the reviewed baseline in
[`supabase/baseline/`](supabase/baseline/README.md). Any database built from a dump comes
out *more* open than its source — Supabase grants new objects to `anon` by default and
`pg_dump` never revokes — so every load ends with `scripts/lib/acl-reset.mjs`, and
`compare-db-structure.mjs` checks the result object by object (NOTES §23).

**A cancelled OT is a mark, not a status.** It keeps the stage it reached; active lists
hide it, history keeps it, money shows it at $0 revenue, and the review queue flags it
(`src/lib/ot-cancelled.ts`, NOTES §25).

---

## Running it

```bash
npm install
cp .env.example .env.local        # Supabase URL + keys
npm run db:local:restore          # local stack from a dump of the cloud (needs Docker)
npm run dev
```

The migrations are a history, not a recipe: `supabase db reset` cannot replay them (see
[NOTES.md](NOTES.md) §17), so `supabase/config.toml` keeps them off for the local stack.
New migrations are pushed to the linked project with `npx supabase db push --linked`
after a `--dry-run`. The CLI applies that same `enabled = false` to the linked project
and then reports *"up to date"*, so the flag is turned on for the push only and restored
afterwards (NOTES §21). Regenerate types from the database with
`npx supabase gen types typescript --linked --schema public`.

First admin account (no password in source control):

```bash
SEED_ADMIN_PASSWORD="<strong-password>" npx tsx scripts/seed-admin.ts
```

### Demo data

```bash
npm run seed:demo                 # rehearsal — prints the plan, writes nothing
npm run seed:demo -- --write      # applies it
```

Builds a complete shop: four months, ~260 orders, ~$300M CLP/month of gross margin,
1,700 labour shifts, 450 parsed shop-floor reports, purchase orders traceable to
certified paper lots. It computes every figure with the application's own engine, then
reads `ot_cost_summary` back out of the database to verify the result against the
target. See [`scripts/seed/model.ts`](scripts/seed/model.ts).

### Checks

```bash
npm run typecheck        # tsc --noEmit
npm test                 # 1,426 tests, 111 files (77 skip without the local database)
npm run lint
npm run test:e2e         # one OT, quote → invoice, against the local stack; audits the ledger
npm run test:integracion # 9 files against the local stack: read routes, closing from the label,
                         #   the end-to-end walk, cost corrections, money per role, price
                         #   reconfirmation, cancelled OTs, cancel/rollback/split, payroll
npm run qa:layout        # every screen at phone, laptop and wide widths
npm run verify:csp       # asserts no CDN escapes the Content-Security-Policy
npm run check:migrations # lists every function more than one migration defines
npm run check:functions  # lists every function naming a column that no longer exists
npm run check:anon       # what the publishable key can actually read, asked of the live DB
npm run check:rls-drift  # migration files vs. live catalog, both directions
npm run db:dry-run -- change.sql   # a data change inside BEGIN … ROLLBACK, before approval
node scripts/weekly-health.mjs     # read-only weekly check: nightly jobs, stale reports and
                                   #   passes, Planta shifts for next week, Supabase advisors
node scripts/check-realtime.mjs    # two signed-in browsers see each other's moves (production build)
node scripts/measure-screens.mjs   # each screen's load time on throttled Wi-Fi, median of 3
```

`check:functions` asks the database, not the source. `DROP COLUMN` does not validate
plpgsql bodies — Postgres resolves a function's references when it *runs* — so a dropped
column leaves functions that pass every deploy, type check and test, and fail the first
time a person uses one. It happened four times before it became a script; see
[NOTES.md](NOTES.md) §13.

---

## Repository map

```
src/
  app/              76 screens · 184 API route files · 198 handlers
  components/       UI, grouped by module
  lib/              ← the domain. pure, tested, no React
  lib/__tests__/    one test file per module
  integrations/     Supabase clients (browser anon vs. service role)
supabase/
  migrations/       223, ordered, each explaining its own reasoning
  baseline/         the reviewed schema production will start from
scripts/
  seed/             the demo shop: a pure model + a writer
docs/               design records and audits
plan.md             ← the plan to go live: gates, phases, what is left
NOTES.md            ← engineering log: the bugs worth reading about
MASTERCLASS.md      ← the domain science, techniques and tools, distilled
```

---

## A note on language

Interface copy and newer code comments are in **Spanish**, deliberately. The users are
Chilean printers and the domain vocabulary is theirs — *pliego*, *merma*, *arreglo*,
*tiraje*, *visto bueno*. Translating those into English would have meant maintaining a
glossary between the code and the people it describes, and inviting the kind of drift
where `workstation` and `machine` end up as two tables for one thing. (They did, once.
See [NOTES.md](NOTES.md).)

---

## [MASTERCLASS.md](MASTERCLASS.md)

The durable layer between the two: what a print shop taught about sheets, press passes,
make-ready and spoilage bands; the engineering techniques that came out of getting them
wrong — gates that name what is missing, blocking on impossible data but never on absent
data, deriving instead of storing a second truth, asking the catalog instead of the grep,
costing only what was consumed, taking the lock before the work, correcting with a new
line instead of an eraser; and what each tool in the stack actually taught. Ends with a
failure taxonomy and the short version of twenty-five working habits.

---

## [NOTES.md](NOTES.md)

The engineering log — what broke, how it was found, and what the fix taught. Written to
be read: a costing engine that preferred a corrupt price book by explicit rule, a logo
invisible on desktop for reasons that had nothing to do with the logo, a regex that
silently searched for the letter `d`, two months of green CI over a production
build that had been failing the whole time, a staffing screen that showed an empty plant
for three months without a single error, and a dispatch gate that would have let no new
order ship — found only by walking one order through the whole shop.

---

## License

Proprietary — all rights reserved. See [LICENSE](LICENSE). This is not open source
software; no permission is granted to use, copy, modify, or distribute it without
written authorization from the copyright holder.

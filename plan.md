# GonsAdmin — Master plan to go live

Last updated: 2026-12-22 · `master` (gap 2 deployed; changes by date at the end)

This file says where the project stands and what is left before the print shop
runs on it. Read it at the start of every session and tick items as they close.
Details live in the linked docs; this is the map.

**Legend.** Size: S ≤ ½ day · M 1–3 days · L 1–2 weeks.
Who: **Owner** = a decision or input only you can give · **Dev** = code/ops work.
Every step lists a *Done when* — the check that proves it, not "looks done".

---

## 0. Where we stand

**Built and live on staging** (workshop-manager-pi.vercel.app, Supabase
`sgnbbatucphbqhahgczq`):

- Quote → OT → route → planning → shop floor (Tablero + WhatsApp) → real cost →
  dispatch → invoice. One writer per fact (the "golden thread"): `moveOT` moves
  OTs, `apply_capture_event` applies reports, `stage-valuation` values machine
  time, the inventory trigger values material, Planta shifts value labour.
- Audits from 2026-10 and 2026-11 are closed (Phases 0–3 of
  [docs/plan-arreglos-y-pantallas-2026-11-25.md](docs/plan-arreglos-y-pantallas-2026-11-25.md)).
- Works on phone, laptop and wide screens; `npm run qa:layout` checks it (228
  page loads, 0 failures). Phone planning: heat map / now-next / risk + stage panel.
- 223 migrations; every one up to `20261201120000` is applied to the cloud and
  recorded in its history. `20261202120000` (Planta live hides cancelled OTs, B9) is applied locally;
  its cloud push is approved and follows this commit.
- A restore is tested (E2: 401 s, identical to the cloud) and a production
  database can be built from a reviewed baseline (C1, rehearsed identical).
- Every role has been measured at both doors — API and database — and the
  browser keeps only Realtime reads (B4). Daily health ping and a weekly
  read-only health check exist (C4, G3).
- OTs can be cancelled (a mark with a reason, not a status; the person declares
  per lot how many sheets go back to stock). A rollback asks why: *rework* keeps
  every cost incurred; *moved by mistake* voids the passes written since the OT
  last reached that stage and returns the paper issued for later stages. A
  split fragment is gated on its whole lineage (PR #3, `d9f77b4`). The gaps
  from that work — B8, B9, B10, F7 — are closed; I11 remains.
- Checks green (2026-12-02): typecheck, lint 0 errors, 1,426 unit tests
  passing (77 skipped — they need the local database — 111 files), 9
  integration files against the local stack (`npm run test:integracion`).

**Not ready for real use, in one sentence:** the database is all demo data, no
one but admins has used it in earnest, the hosting plans are the free ones, and
Phase A's owner decisions are still open.

---

## 1. Go-live gates (all must be true)

| # | Gate | Phase |
| --- | --- | --- |
| G1 | No known high/critical security issue; every role tested with a real non-admin account | B, F |
| G2 | Production database created from a clean baseline, with real data loaded and reconciled | C, D |
| G3 | A backup has been restored successfully at least once, and the downtime procedure is written | E |
| G4 | Each role has run a full day on staging; the golden-thread end-to-end test passes | F |
| G5 | Errors and downtime reach someone automatically | G |
| G6 | People are trained; a parallel run matched paper for at least 1 week | H |

---

## 1b. Gaps against the systems the plant uses today

*Approved by the owner 2026-12-21, with the answers below; the dates are targets.
Proposed 2026-12-16 after a read-only audit of the current inventory system,
the current quoting and costing system and the planning workbook. No real data is loaded until gaps 1–5
close.*

A new item enters this list only if the plant uses it daily today, or if it
feeds actual cost, and it must name the gap it replaces.

| # | Gap | Stage | Due | Done when |
| --- | --- | --- | --- | --- |
| 1 | One purchase order covering several OTs | 1 | 2027-01-15 | One order line splits across three OTs; a short delivery names the OT missing paper |
| 2 | Reserve paper for an OT that is not in the app | 1 | 2027-02-05 | That paper stops counting as free; withdrawing it clears the reservation. **Built 2026-12-21; on the cloud and on master 2026-12-22** |
| 3 | Movement types for internal use and supplier returns | 1 | 2027-02-12 | Both recorded without posing as losses. First to cut |
| 4 | Safe importer for the current system's stock file | 1 | 2027-01-29 | A closed month loads; an open month, a negative balance and a repeated code are refused |
| 5 | ±2% test week by week | 1 | 2027-02-12 | A paper that failed in week 1 still shows it in week 3 |
| 6 | Workshop print, by station and by delivery day | 2 | 2027-04-09 | The planning manager accepts it |
| 7 | The plant's varnish types | 2 | 2027-04-09 | They show on all three daily prints |
| 8 | OTs with several parts | 2 | 2027-05-07 | Cover and inside pages keep their own paper, machine and cost |
| 9 | Quote alternatives | 2 | 2027-05-07 | One quote holds several quantities and one is accepted |
| 10 | Complete actual cost: plates, and a «partial» margin state | 2 | 2027-05-28 | An OT with missing reports never reads as measured |
| 11 | Consigned inks | before switch-off | — | Ink stays the supplier's until it is charged to an OT |
| 12 | Commissions by the plant's real rule | before switch-off | — | One month matches today's calculation |

**Decided 2026-12-21 (Owner):** one item per paper, with the supplier on each
lot. Replaces option B of 2026-12-04 (one item per paper + supplier). It matches
the current system's one code per paper. A paper that really behaves differently
on press gets its own item, created on purpose.

**Owner answers, 2026-12-21** (they change the table above):
- **1:** one delivery = one lot, handed out to OTs as it leaves the warehouse.
  Paper is not split by OT when it is ordered or received. This replaces the
  original test for gap 1.
- **2:** a reservation is a warning, never a block. Today the database refuses a
  withdrawal that uses paper reserved for another OT: change it to warn, record
  who went ahead, and tell the other OT it is short.
- **3:** approved.
- **4:** negative balances are errors on our side: flag them for correction.
- **5:** approved: each week keeps its own result.
- **6:** approved and built 2026-12-21: Hoja de Producción → «Taller por
  estación» (`src/lib/workshop-sheet.ts`). Pending: the planning manager's OK.
- **7:** in-house varnish is Brillante or Opaco, a single run. UV is external.
- **8:** approved. The parts are one job: assembled and delivered together. Same
  for labels with several designs («motivos»).
- **9:** approved. Alternatives vary in quantity and in quality (paper,
  processes).
- **10:** approved, plus a separate flag on delivered OTs with missing costs.
- **11:** approved. Ink costs only once used.
- **12:** the salesperson earns it, on the sale, once the client pays; it is
  settled then. The percentage varies; what it varies by is still to be given.

**Proposed dates:** count weekend 2027-02-20/21, live 2027-02-22, earliest pass
2027-03-15. Until the current systems are switched off, the warehouse records
paper in both.

**Switch-off** comes after stage 3, not stage 2: the current costing system
still receives the production reports until then.

---

## Phase A — Owner decisions and inputs (start now; they gate the rest)

These cannot be answered from code. Each one blocks a later step.

**Answers from the owner Q&A (2026-12-04)** — supersede the table where they differ:
- **Scope (A2):** build everything; roll out in three stages — **1. Inventory →
  2. Programming → 3. Full workshop.**
- **Date (A2):** no deadline. Each stage starts when the previous one passes its
  exit test (stage 1: app stock matches the physical count within ±2% per paper,
  three weeks running — to be confirmed).
- **Stage 1, paper leaving the warehouse:** the **bodega person** records each
  withdrawal — lot, quantity and the paper OT number. Dev to do: a dedicated
  movement type «salida a OT externa» so these are not mixed with real losses
  (`adjustment_out`) in the waste/adjustment reports; the OT number goes in
  `reference_code` so stage 3 can link them later.
- **Accounts (A4):** one account per person, no shared accounts. Stage 1 names
  and roles still to come from the owner.
- **Opening stock (D2/D4):** one full physical count on a weekend with no
  withdrawals. One opening lot per paper type at the last purchase price
  (marked as opening value); real per-pallet lots from the first receipt after
  day zero. Dev to do: a count sheet from the paper catalogue with each
  paper's unit printed; load with Inventario → Importar.
  ✅ 2026-12-14: Inventario → **Conteo** tab: printable count sheet (one row
  per lot with stock, unit shown), counts saved without moving stock, an
  admin approves each difference (it becomes an adjustment) or rejects it
  with a reason, and the ±2%-per-paper result for the last 30 days.
  Migration `20261214120000` (table `inventory_counts` + 2 functions).
  ✅ 2026-12-14: Inventario → **Por papel**: one row per paper (material +
  grammage + size, either orientation) adding up every supplier's items, red
  under the summed minimum; opens to quantity, lots and average cost per
  supplier. Abastecimiento now gets lot costs (it was stripped by mistake);
  OT and machine money stay hidden from it.
- **Hosting (A1, C1–C2):** all development first, on staging and local; the
  owner buys Supabase Pro + Vercel Pro once it is built, before the count
  weekend, and the production project is created then.
- **Stage 1 exit test:** three consecutive weeks where the weekly count matches
  the app within ±2% **per paper type** and no withdrawal is missing. Weekly
  count covers the ~20 papers that move most; the rest every two weeks. Each
  difference over 2% gets a one-line written explanation before the week
  counts.
- **Off-site backup (E1):** the owner's in-house servers keep it, unencrypted
  (owner's call; access limited to the server's admins). A nightly scheduled
  task on the server pulls a dump (schema + data + migration history); keep 7
  daily, 4 weekly, 12 monthly; the weekly health check reports the newest
  copy's age. Pending: the server's operating system.
- **Alerts (G1/G2):** all admin users, by in-app notification (the bell).
  Caveat: when the app itself is down it cannot notify — downtime needs a
  channel outside the app (see Q&A note).
- *(Superseded 2026-12-21: the supplier goes on the lot, not in the item; see §1b.)*
- **Paper catalogue:** one item per material + grammage + stocked sheet size
  **+ supplier** (owner chose B). A lot = one delivery from one supplier at one
  point in time. Consequences: the count sheet and the ±2% test are per
  supplier-specific item; a quote picks a supplier-specific paper. Dev to do: a
  grouped view «stock por papel, todos los proveedores» so total stock of one
  paper is still one number.
- **Bodega + purchasing role:** a new role **«Abastecimiento»** (`abastecimiento`):
  receive, withdraw (incl. to external OT), count, lots, Escanear, purchase
  orders and supplier invoices. Sees purchase money (supplier prices, OC
  totals, supplier invoices); does NOT see quotes, OT costs, margins or sales
  invoices. Count differences become stock adjustments only after an admin
  approves them (recommended option; owner answered «all above»). Dev to do
  before day zero: enum migration, routes, navigation, role matrix, B4 probes.
  *Status 2026-12-10:* ✅ done — migrations `20261210120000` and
  `20261210120100` on the cloud (verified), types regenerated. Done: the role (sees Inventario and
  Compras only, lands on Inventario); stock, lot, purchase, supplier and
  movement-type routes open to it; adjustments from it refused with «lo
  aprueba un administrador» (the count → admin-approval flow is next);
  «Retiro para OT externa» (`issue_external_ot`): stock out, paper OT number
  required, no app OT, no cost line, counted as usage in consumption and
  turnover (`src/lib/stock-usage.ts`). DB probe: the role opens nothing
  directly (identical to vendedor). Not opened on purpose: Escanear and
  lot reservations (stage 2/3, against real app OTs). Tests:
  `abastecimiento.test.ts` (8, local DB).
- **Purchasing reports:** owner wants complete purchase reports made easy,
  including complex ones (predictive purchasing; e.g. couché 130 consumed vs
  bought over 6 months). **Decided: B + C + D** — a report builder, questions
  in plain Spanish, and export (Excel / BI). No per-query cloud AI credits:
  the owner wants a **local LLM on the in-house servers**, used for report
  questions AND WhatsApp intake/interpretation. Design notes: the LLM fills in
  the report builder's fields (paper, measure, period, grouping) and the
  builder runs the query — the model never writes free SQL nor does the
  arithmetic; WhatsApp keeps the tested rule-based parser as the first pass
  and the LLM handles what it cannot read, still through the single review
  door; the in-house server pulls work from a queue (no inbound ports), and if
  it is down intake degrades to the rule parser. The stage 1 count check stays
  a built-in screen (part of counting, not a report). Pending: server
  hardware (see Q&A 13).
- **Local LLM hardware (Q13):** quality over speed. Run the **largest model the
  server's RAM can hold**, on the CPU for now (slow is accepted); the owner
  upgrades the GPU over time. Cost/benefit (2026-12-10): a GPU does not pay
  back vs. per-query cloud at expected volume (4–7 years), so the case is
  control and privacy, not savings. Consequences: report questions and
  WhatsApp interpretation run as queued jobs that finish in minutes and
  notify through the bell; candidate models are still compared on the 450
  seed reports with known answers before choosing — biggest is not
  automatically best on the shop's Spanish. Pending: each server's OS, RAM,
  form factor (rack/tower) — RAM sets the largest model.
- **Stage 2 scope (Q14):** **quotes + OTs + planning** together. Sales quote
  only NEW jobs in the app from a set date; jobs already in progress enter as
  OTs at their current stage. From stage 2, bodega withdraws against the real
  OT (the external-OT movement retires). Proposed exit test: 2–3 weeks where
  every new job enters as quote → OT, the Gantt is the plan the supervisor
  follows (checked daily against what ran), and stage 1's stock test keeps
  passing.
- **Planta shifts (Q15):** automatic weekly top-up to 4 weeks ahead (honours
  approved leave and manual edits, never overwrites) + a Monday bell to
  supervisors to review. The owner's model is simple and is exactly the
  engine's rule: **two plant-wide teams, A and B, swap morning ⇄ evening every
  Monday.** Production gets ONE rotation «Planta: Equipo A / Equipo B» (each
  person = team + machine), not the four per-machine rotations of the seed.
  Dev to do: make that the default setup in Rotaciones and hide the
  three-team/night variants behind «avanzado».
- **Who works which machine (Q16):** mixed. Press/guillotine operators are
  fixed to their machine. The **digital printer operator also runs the
  polylaminadora**, and the manual **Taller** is highly cross-functional.
  Design: a person can belong to a **cell** (a group of machines — e.g.
  «Digital + Polylaminadora», «Taller»); their shift's labour is split across
  the cell's jobs by machine hours. Totals stay exact; only the per-job split
  is approximate. Daily reassignment remains available for exceptions. Dev to
  do: cells in Planta and in labour-from-shifts (today a person maps to one
  machine), with tests.
- **Lunch (A5, Q17):** lunch is **paid**; machines are kept running when
  possible but **usually stop**. So machine capacity (Gantt) keeps subtracting
  the lunch window, while labour pays the whole shift. The paid lunch hour has
  no job to land on: charge productive hours at a **loaded rate** (hourly cost
  × paid hours ÷ productive hours) so job costs carry the full payroll. Dev to
  do: `labor-from-shifts.ts` subtracts colación today; switch to the loaded
  rate, check `calculate_monthly_payroll` pays the lunch, tests for both.
  Exact shift times (start, end, lunch window) still to confirm at setup.
- **WhatsApp number (A7, Q18):** the shop's **current** number, via Meta's
  «coexistence» (Business app + Cloud API on one number). Conditions: it must
  be a WhatsApp **Business** app number (not personal) and be accepted by
  Meta; the phone must stay active (≈14 days idle disconnects the API);
  groups/calls stay app-only. Dev to do (blocking for stage 3): an
  **employee-only gate** — messages from phones not registered to an employee
  are ignored and not stored (customers and suppliers write to this number),
  and the app never auto-replies to a non-employee. Today unknown senders are
  logged with no operator, which would capture customer chats.
- **Downtime procedure (A6, Q19) — all four defaults accepted:** (1) new OTs
  take numbers from a **reserved block** (e.g. 99001–99050) kept on a card at
  the supervisor's desk, entered later with that exact number — dev to do:
  reserve the block so the normal sequence never reaches it; (2) shop-floor
  reports keep going by WhatsApp (Meta queues and redelivers; B3 dedupes);
  paper «parte de emergencia» only if the internet is down too; (3) the
  supervisor on duty tells the operators once an admin confirms the alert;
  (4) the shop runs one full working day without the app — print the next
  day's Hoja de Producción at the end of each shift (F6).
- **Quick-fire round (Q20):** (1) system emails go out from the **owner's own
  gonsa.cl mailbox** (owner's choice); app address proposed `app.gonsa.cl` —
  needs SPF/DKIM for the sending service, and replies land in the owner's
  inbox. (2) **Nubox: parallel accounting** — invoices keep being issued in
  Nubox; the app's invoicing runs alongside for comparison until it proves
  itself, then the integration is switched on with a numbering cut-over
  checklist. (3) GitHub CI runs typecheck, lint and unit tests with
  placeholder settings, no real keys; the database test files run locally
  before each release. (4) Stage 3 parallel run: **2 weeks**, current system
  and app side by side; pass = no lost report, cost per OT within 5% of the
  paper version, stock still within the 2% count. (5) The two August
  WhatsApp reports and two stale open passes on staging: explained to the
  owner, decision pending.
- **Local model (follow-up, 2026-12-10):** the owner wants the **best open
  model available**, regardless of server specs, upgrading hardware over time.
  As of December 2026 most leaderboards put Moonshot's Kimi K3.1 Pro first
  among open-weight models (rankings disagree; to re-verify at install on
  Artificial Analysis / Hugging Face, and confirm downloadable weights and a
  commercial-use licence). Frontier open models are ~1T-parameter
  mixture-of-experts needing hundreds of GB of memory, so the app is built
  model-agnostic (one standard interface) and runs the best model that loads
  on the hardware of the day; the 450-report test set decides between
  candidates. The owner creates **user accounts, the paper catalogue/opening
  inventory and purchase history** manually.

| # | Decision / input | Why it matters | Blocks |
| --- | --- | --- | --- |
| A1 | **Hosting plans.** ✅ Decided 2026-11-27: Vercel Pro + Supabase Pro, bought once the dev work is finished. | A business running on Free tiers breaks terms and has no safety net. | C1 (create step), E1 |
| A2 | **Go-live date and scope.** All modules at once, or pilot first (recommended: Cotizaciones + OT + Tablero + WhatsApp on one press line, then the rest). | Sets the order of D and H. | D, H |
| A3 | **Real data sources.** Who provides and checks each list in D2 (clients, suppliers, employees, machines and rates, paper/ink stock, price list, maintenance plans). | Data loading is the longest step and depends on people, not code. | D2 |
| A4 | **Users and roles.** List of every person, their role (admin, supervisor, manager, vendedor, técnico, bodega, hr_manager…) and their WhatsApp number. | Accounts, permissions and WhatsApp identity come from this. | B4, F2 |
| A5 | **Lunch hour.** Taller lunch is assumed 13:00–14:00 (unpaid). Confirm or correct. | Feeds payroll hours and the planning calendar. | D2 |
| A6 | **Downtime procedure.** Answer the four questions in [docs/backup-y-restauracion.md §5](docs/backup-y-restauracion.md): OT numbering without the app, where reports are written, who warns operators, how long the shop can run on paper. | Without it, a restored database still leaves a gap nobody knows how to fill. | E3 |
| A7 | **Meta WhatsApp.** Template approval (pending with Meta) and the production phone number. | Outbound messages (maintenance alerts, notices) need approved templates. | F4 |
| A8 | **Electronic invoicing (Nubox).** Owner decided 2026-11-25 it does not block launch. Confirm invoices keep being issued outside the app until it is switched on. | Legal invoicing must not fall in a gap during the switch. | I1 |
| A9 | **Domain and email.** App URL (e.g. `app.gonsa.cl`) and the sender address for system emails. | Customer approval links (`/track/…`) and quotes carry this URL. | C3 |

---

## Phase B — Security and safety fixes (Dev, before any real data)

**B1 · Patch dependencies (S).** ✅ 2026-11-27: zod 3 → 4.6.7 (`.uuid()` → `.guid()` keeps v3's loose check; `z.record` gets its key type), Sentry 10.78, patch fixes. No high/critical left; 5 moderate remain, all `glob` inside Sentry's build-time plugin — needs Sentry 11, moved to I8.
 `npm audit` reports 9 issues; one is high
(`zod` < 4.6.6, memory exhaustion on oversized input — GHSA-mrhx-c7xc-m3w5).
Steps: try `npm audit fix` (non-breaking ones); for zod, check whether the app
uses zod 3 (`^3.25.76`) and whether the advisory applies to it; upgrade or pin
the patched line; run typecheck, tests, build.
*Done when:* `npm audit --omit=dev` shows no high/critical.

**B2 · Customer approval goes through `moveOT` (M).** ✅ 2026-11-27. Also fixed: `moveOT` ignored a portal approval for the paper-purchase gate (rule now in `aprobacionParaMover`, tested).
 The approval link
(`src/app/api/track/[token]/approval/route.ts:205`) still updates `ots.status`
directly — the last side door from audit C-3. It skips whatever `moveOT` does
(history, alerts, paper rules, cache). Steps: call `moveOT` with a system actor;
keep the token as the only authorization; write a test where a customer
approval moves the OT and writes the same history as the Tablero.
*Done when:* `grep "from('ots').update" src/app/api` returns only `moveOT`'s own path.

**B3 · Webhook idempotency check (S).** ✅ 2026-11-27, migration `20261127120000` on the cloud. Completed 2026-11-28 by PR #3: a claim on `whatsapp_inbound_claims` before any processing (`src/lib/whatsapp-claim.ts`) covers maintenance replies, `cancel` and photos, which the per-table indexes never saw; bodega keeps both the claim and its unique index. Found two real bugs: (1) one message with FIN + INICIO lost the INICIO as a "duplicate" — each event now keys `wamid`, `wamid#1`…; (2) bodega deduped only within 60 s — now keyed by wamid with a unique index (`src/lib/warehouse-log.ts`). Signatures: fail closed, constant-time — OK.
 Confirm both WhatsApp webhooks
(production and bodega) dedupe on `(wamid, event_index)` and verify Meta's
signature. Add a test that sends the same message twice and one message with
END + START.
*Done when:* tests prove a duplicate delivery writes nothing twice.

**B4 · Test every role with a real account (M).** So far only admin accounts
exist in the cloud. The browser holds a real Supabase JWT, so RLS and grants
are the real boundary. Steps: create one account per role on staging; run
`node scripts/check-anon-visibility.mjs && node scripts/check-rls-drift.mjs`;
log in as each role and walk its screens; confirm a vendedor cannot see costs,
a técnico cannot see money, hr_manager sees only its tabs.
*Done when:* a written role × screen matrix with no unexpected access and no
broken screen.
*Status 2026-12-01:* ✅ dev part; ✅ migration `20261130120000` on the cloud
(verified: signed-in users read exactly the 14 listened tables, write none;
anon reads none); ⏳ one owner decision and the walk-through with real
accounts (also confirms Realtime refreshes on staging).
Report: [docs/b4-roles.md](docs/b4-roles.md); matrix: [docs/matriz-roles.md](docs/matriz-roles.md)
(`node scripts/role-matrix.mjs --check`); database door measured per role by
`node scripts/check-role-access.mjs` (local, all rolled back). Found: every
signed-in role could read lot/stock/material cost, each OT's budgeted cost,
purchase, supplier-invoice and **sales-invoice** amounts, and staff phones,
straight from the browser — and delete maintenance programs and the skills
catalog. The browser reads no table (only Realtime), so the migration removes
all direct rights except reading what Realtime listens to. At the API, a
technician got money on 5 routes and 3 money-only routes were open to all:
fixed (`src/lib/money-visibility.ts`, tested per route). **Owner decision
(2026-12-02):** the vendedor may see costs — the quote wizard keeps
computing them in the browser; nothing to change.

**B5 · Production switches (S).** Verify in the Vercel production env: dev
login bypass OFF, `NEXTAUTH_SECRET` strong and unique, no `localhost` URLs, no
service-role key in any `NEXT_PUBLIC_*` var. Rotate the service-role key and
WhatsApp tokens once before go-live (they lived in dev `.env` files).
Run `node scripts/verify-csp-wiring.cjs`.
*Done when:* a checklist of env vars signed off; old keys revoked.

**B6 · CI that actually runs (S).** ✅ 2026-12-15: green on every master push since 2026-12-01 (last: run 49312787187 on `d768e6b`) — typecheck, lint, duplicate-migration check, unit tests, production build + dev-bypass guard, CSP wiring, static auth/role coverage. Owner chose no secrets on GitHub (Q20, 2026-12-04): the dead-function check, the only step that needs them, is skipped there with a visible warning and runs locally after each migration. The phone-layout job stays local (it needs a running app). Was: CI failed in Nov for missing GitHub
secrets (`NEXT_PUBLIC_SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`) — **Owner**
adds them (or point CI at a throwaway project). Add `npm run qa:layout:phone`
as an optional job.
*Done when:* a push to master shows a green CI run.

**B7 · One store for real costs (M).** ✅ 2026-11-27 (owner chose: manual entry = a correction); migrations `20261127130000` and `20261127140000` on the cloud. Manual lines now go to the ledger as corrections with a required reason (`src/lib/cost-correction.ts`, `/api/ots/[id]/cost-corrections`); paper, machine and labour are refused and corrected at their source. Cost analysis reads the ledger by category (`src/lib/cost-analysis.ts`). The first migration sends reviewed WhatsApp extra lines straight to the ledger and drops `ot_real_costs`. Found by F1. Hardened the same day: a correction is cancelled by an opposite entry with its own reason, never deleted (`POST …/cost-corrections/[lineId]/reverse`; the second migration allows that negative line and a unique index stops a double reversal); unknown OT → 404, completed OT → 409, a cancelled OT still accepts corrections (owner, 2026-11-30: a late outsourced invoice goes to the OT that caused it); the analysis never adds sheets to kg (per-unit breakdown). Tested against the real DB in `src/__tests__/correccion-de-costo.test.ts`. `types.ts` regenerated from the cloud with `npx supabase gen types typescript --linked --schema public` (only additions: DTE columns, `whatsapp_inbound_claims`, `emitir_papel`, `devolver_salida_papel`; typecheck clean). Note: the cloud has `whatsapp_inbound_claims` and (since 2026-11-28) the OT-cancel columns; the local DB has neither — local drift, refresh it with the next dump (`npm run db:local:refresh`, E2).

*Original note:*
The ledger (`ot_cost_lines`, kind `actual`) is where paper, passes and labour
write. The old table `ot_real_costs` (1 row, last written 2026-09) still has a
writer and a reader: `RealCostEntryDialog` (OT management, manual real-cost
entry) writes it, and Rentabilidad's per-OT cost analysis
(`OTCostAnalysisReport` via `/api/ots/[id]/cost-analysis`) reads only it — so
that report shows no real cost for any OT costed today. Owner rule
(2026-11-10): cost only when consumed, never from manual entry. Proposal:
cost analysis reads the ledger; the manual-entry dialog is removed (or turned
into a correction on a pass/consumption); `ot_real_costs` is dropped after.
*Done when:* no code reads or writes `ot_real_costs`.

**B8 · The client sign-off can be skipped by jumping (S).** The forward-only
rule lets an OT go from `visto_bueno` straight to `in_storage` or later in one
move, and the client-approval gate only fires when the target is exactly
`paper_purchase` (`src/lib/ot-state-machine.ts:277`). Same shape as the
Pre-Prensa gate bug closed on 2026-08-30. The jump also works from
`pre_press` with a complete spec (gate 1 passes, gate 1b never looks), and the
price-drift gate right below it (`REPRICE_REQUIRED`, line 290) has the same
`toStatus === 'paper_purchase'` test, so a long jump skips it too. Steps: both
gates fire for any forward move that crosses `paper_purchase` (from before it
to at or past it), not only for that exact target; failing tests first (TDD
rule in AGENTS.md).
*Done when:* tests moving `visto_bueno` → `in_storage` and `pre_press` →
`in_storage` with no approval get `APPROVAL_REQUIRED`, the same jump with a
risen price gets `REPRICE_REQUIRED`, and the Tablero still lets an approved
OT through.
*Status 2026-12-01:* ✅ Wider than written: EVERY gate looked at the exact
destination, so a long jump skipped the client approval, the price
reconfirmation, the requirements (in_storage) and the quality review
(ready_for_delivery). Each now runs for any forward move that crosses it, and
the two approvals are judged separately (`hasClientApproval`,
`hasQualityApproval`). One old test had locked the bug in (pre_press →
in_storage with a complete spec passed with no approval); corrected. Failing
tests first: 6 red, then 60/60; end-to-end 9/9.

**B9 · Cancelled OTs still show outside the Tablero (M).** Only the
`/api/ots` lists hide them (`cancelled_at` is read in 3 places; 52 files in
`src/app/api`, `src/hooks`, `src/lib` query `ots` directly). Planning,
analytics, purchases, Pre-Prensa, open passes and the WhatsApp OT lookup will
still list a cancelled OT, and a cancelled OT's revenue still counts in
Rentabilidad. Steps: list every reader of `ots`; decide per screen (hide, or
show greyed with the reason); one shared filter helper rather than 52 copies.
*Done when:* a cancelled test OT appears in no active list and its margin is
shown apart in Rentabilidad.
*Status 2026-12-01:* ✅ Hidden from Planificación, the week schedule (its
blocks too: cancelling does not delete them), Pre-Prensa, open passes,
fulfilment, the inbox, machine activity, Resumen and cost alerts. Refused:
scanning paper into a cancelled OT (Escanear bypassed moveOT) and the client
approving one by link (the approval row was written before moveOT refused).
Rentabilidad: a cancelled OT counts $0 revenue with its real cost, badged
«Cancelada» with the reason. Shared helper `src/lib/ot-cancelled.ts`.
History, the OT file, recall and retention still show it, on purpose.
Proved by `src/__tests__/ot-cancelada.test.ts` (13/13): run against the
old code, 11 of those fail. **Not covered:** `planta_live` (a view — needs a
migration); machine activity (fixed, but the test cannot see it); WhatsApp
reports for a cancelled OT still land in review without a «cancelada» flag;
search and the reporting snapshots/trends views were not reviewed.
*Status 2026-12-10 (leftovers):* ✅ done — 6 new tests red on the old code, green on the fix; migration on the cloud.
WhatsApp reports for a cancelled OT are **flagged, not hidden** — red
«OT cancelada» badge in Capturas and on the WhatsApp dashboard, and a warning
with the reason when reviewing — because a cancelled OT still accepts late
costs (owner, 2026-11-30); helper `flagCancelled` in `src/lib/ot-cancelled.ts`.
Migration `20261202120000`: `planta_live` no longer shows a cancelled OT as a
machine's current job (the live definition plus one condition; permissions
unchanged). Hora de prensa drops cancelled OTs; Mano de obra keeps their
labour at $0 revenue, marked; the snapshot's in-production count excludes
them. Reviewed and left: Tendencias (revenue only from completed OTs, and a
cancelled OT can't complete), Maquetas (history), the global search (already
reads `/api/ots`; advanced search now returns `cancelled_at`). The
machine-activity test now compares the machine's «active now» count with the
database. Six new tests in `ot-cancelada.test.ts`.

**B10 · A risen price blocks the OT for good (S).** `moveOT` loads the quoted
and firm price and the gate asks for `metadata.reprice_approved`
(`src/lib/ot-move.ts:240`), but no screen, hook or route sends it (grep for
`reprice` outside `src/lib` finds nothing). An OT whose firm price rose above
the quote cannot reach `paper_purchase` from the Tablero, only by an admin
editing the price back down. Open since audit 3F (2026-10-14). Steps: when the
move returns `REPRICE_REQUIRED`, the Tablero shows the drift note and an
admin/supervisor "Reconfirmar precio" action that retries with the flag; record
who reconfirmed in the history row.
*Done when:* a test OT with a risen firm price is blocked, reconfirmed from the
Tablero, moves to `paper_purchase`, and the history shows who approved it.
*Status 2026-12-01:* ✅ The Tablero now asks admin/supervisor «El precio
subió desde la cotización» with the drift note and a **Reconfirmar precio**
button that repeats the move with `reprice_approved`; the history row keeps
who and the flag. The server now honours the flag only from admin or
supervisor (before, any role allowed to move could send it through the API —
today only those two may move to paper_purchase, so the gap was latent).
Tested: unit (role rule) and through the real route against the local DB
(`src/__tests__/reconfirmar-precio.test.ts`, 3/3, also covers the B8 jump).
Not exercised in a browser: the dialog itself — watch it in the B4 walk-through.

---

## Phase C — Production environment (Dev + Owner)

**C1 · Production database from a baseline (L).** The 220 migrations cannot
rebuild the database (they break at #20; see memory/docs S-2). Steps:
1. Dump the staging **schema only** (`supabase db dump`), review it, and save it
   as one baseline migration.
2. Create the production Supabase project (plan from A1).
3. Apply the baseline; add `pg_cron` jobs, storage buckets and the Realtime
   publication; run the RLS/anon audits against it.
4. From then on, new migrations go to staging first, then production.
*Done when:* an empty production DB passes `check-anon-visibility`,
`check-rls-drift`, and the app's health check.
*Status 2026-11-30:* ✅ dev part (step 1 and a full rehearsal); ⏳ steps 2–3
wait for the owner to create the production project (A1). The baseline is
not one migration but `supabase/baseline/` (schema, exact permissions,
platform, system config, and the 220 migrations marked applied — so
production shares staging's history and `db push` serves both). Runbook:
[supabase/baseline/README.md](supabase/baseline/README.md); scripts
`build-baseline.mjs`, `apply-baseline.ps1` (refuses staging and non-empty
DBs), `compare-db-structure.mjs`. Rehearsal on an empty second local stack:
applied in 18 s, 3,559 objects identical to staging including permissions,
both audits green, `/api/health` 200, 220/220 migrations paired.
**Security finding:** a fresh Supabase DB grants every new object to
anon/authenticated and pg_dump never revokes that — built naively, production
(and the E2 restore) came out more open than staging on 14 tables and 42
functions; anon could execute `calculate_monthly_payroll` (it ran, then hit a
bug). Fixed in both the baseline and the restore (`scripts/lib/acl-reset.mjs`);
local DB corrected. Staging itself was never affected.
**Bug fixed 2026-12-01 (90ffe01):** `calculate_monthly_payroll` failed with
"column reference employee_id is ambiguous" (its output columns share names
with its own query columns). Migration `20261201120000` adds
`#variable_conflict use_column` to the live definition, nothing else;
permissions unchanged. Test `src/__tests__/nomina-mensual.test.ts` (red first,
then 4/4); October on the staging copy: 28 people, CLP, gross = sum of parts.
Applied locally; pushed to the cloud 2026-12-01 (definition carries the fix,
recorded in schema_migrations, permissions still `postgres`/`service_role` only).

**C2 · Production Vercel project (S).** Point the production deploy at the new
DB; keep the current one as staging (from a `staging` branch).
*Done when:* two environments, each with its own DB, and you know which URL is which.

**C3 · Domain, email and webhooks (S).** Custom domain + HTTPS; Meta webhook
pointed at production (`/api/whatsapp/webhook`, handshake passes); the
quote/approval links use the new domain.
*Done when:* a test message from a phone reaches the production review queue.

**C4 · Scheduled jobs (S).** `vercel.json` has only the maintenance cron. Add
a daily `/api/health` ping (keeps the DB active and proves the app is up) and
confirm `pg_cron` jobs (cost-variance snapshot) exist in production.
*Done when:* each job shows a successful run in its log.
*Status 2026-12-01:* ✅ `vercel.json` pings `/api/health` daily (11:00 UTC) next
to the maintenance cron. The two pg_cron jobs exist on staging and ran 14 of
14 nights, 0 failures (`scripts/weekly-health.mjs` checks this every week).
On production they come from the baseline (`02_platform.sql`).

---

## Phase D — Real data and cutover (Owner + Dev; the longest phase)

**D1 · Cutover design (S).** Decide the cut date and the rule for OTs in
progress (recommended: open OTs entered with their current stage; closed
history not migrated, kept in the old files).
*Status 2026-12-15:* ✅ written — [docs/corte-a-produccion.md](docs/corte-a-produccion.md):
production prep (9 steps), then stage by stage: who does what, the count
weekend, the OT-in-progress rule (stage 2) and each exit test. The stage 2 cut
date is the owner's to set.

**D2 · Load master data (L).** One spreadsheet per list, checked by the person
who owns it (A3), loaded by a script that runs first with `npm run db:dry-run`:
- Company data, users and roles (A4), employees with contract and shift.
- Machines with types, rates per hour, make-ready (ajuste), click prices;
  shifts and rotations (Prensas A/B, guillotine, troqueladora).
- Clients (RUT, giro, región, comuna — needed later for DTE), contacts,
  suppliers.
- Paper and ink catalog; **opening stock as lots with their real cost**
  (material is costed at the actual lot cost on consumption).
- Price list / cost catalog used by quotes; die (troquel) shelf.
- Maintenance schedules and checklists per machine; part life where known.
*Done when:* each list is signed off by its owner.
*Status 2026-11-30:* ✅ the machinery; ⏳ the data (owners fill and sign).
Six templates (tarifas, clientes, proveedores, máquinas, personal, troqueles)
with an instructions sheet; `scripts/master-data.ts` checks them (errors by
row and column, in Spanish) and writes one SQL that goes through
`db:dry-run`. Loading twice never duplicates; a blank cell never erases.
Runbook: [docs/datos-maestros.md](docs/datos-maestros.md). Rehearsed with
invented data on an empty baseline DB, applied three times. Covered
elsewhere on purpose: users (created in the app), inventory and opening
stock (existing importer), shifts/rotations/maintenance (their screens).
Found and fixed on the way: the catalog's digital click price was never
read (costing always used $595, «tarifa supuesta»).
Open: comunas go as SII codes (no name list in the app yet); the template
lists no RUT for employees because the table has no such column.
**Review (same day):** WhatsApp sender lookup compared phone *text*, so
the 38 of 39 staging phones stored with spaces were never recognised —
reports arrived from an «unknown» sender. Fixed (`src/lib/phone-match.ts`,
digits only; a number shared by two people now goes to review instead of to
the first); probed on the staging copy: 39/39 right. **Staging data to fix
(owner):** the catalog row `barniz` is priced per kg ($25.000, tinta) but the
engine reads it as varnishing *per hour* — staging quotes varnish at
$25.000/h. The production template only accepts it per hour.

**D3 · Remove demo data (M).** The seed (QA-STRESS-TEST OTs, 218 seed OCs,
demo labour, cloned OTs 41260–41269…) must not reach production. Since
production starts empty (C1), this means: never copy staging data across.
Keep the seed on staging for training.
*Done when:* production has zero rows flagged `source = seed` and no QA OTs.

**D4 · Reconcile (M).** After loading: stock per paper equals the physical
count; open OTs show the right stage and route; one test OT quoted → produced →
dispatched → invoiced gives a margin that someone checks by hand.
*Done when:* stock, OT list and the test margin agree with the shop's own numbers.

---

## Phase E — Backup and recovery (Dev + Owner)

**E1 · Daily off-site backup (S).** Supabase Pro daily backups (A1) **plus**
our own daily dump (schema + data + auth + storage list) to a place outside
Supabase. The steps are in [docs/backup-y-restauracion.md](docs/backup-y-restauracion.md).
*Done when:* 7 consecutive daily dumps exist off-site.

**E2 · Test restore (M).** ✅ 2026-11-30. Restore the latest dump
into a scratch database and open the app against it.
*Done when:* the restored app shows the same OTs, stock and costs; restore
time written down.
*Result:* `scripts/local-db-restore.ps1 -Refresh` (fresh cloud dump → wiped
local stack) took **401 s** (6.7 min, dump included; 636 s on the first try,
2026-11-27). A 17-point fingerprint (counts plus checksums of OTs, lots/stock,
cost lines, totals, tables, functions, policies, auth users) matched the cloud
exactly. The app ran against it: OT 41118 shows the same real cost as the cloud
ledger ($41,379,509). Found and fixed: the dump never carried the migration
history (`supabase_migrations`), so a restored DB didn't know which migrations
it had — the script now dumps and loads it (220 entries). Known, harmless: two
empty auth tables (`custom_oauth_providers`, `saml_providers`) with newer
cloud columns. Scratch DB was the local Docker stack, not a new Supabase
project; repeat once against a new project when C1 creates production. **Correction (C1, same day):** the fingerprint did not check permissions, and they were NOT identical — the restore left 14 tables and 42 functions more open than the cloud. Fixed in the restore script and in the local DB; now verified item by item with `scripts/compare-db-structure.mjs`.

**E3 · Recovery runbook (S).** One page: who decides, how to restore, how the
shop works meanwhile (A6), how paper reports are loaded afterwards.
*Done when:* printed and kept at the plant.
*Status 2026-12-15:* ⏳ written — [docs/runbook-recuperacion.md](docs/runbook-recuperacion.md)
(first 15 minutes, working on paper, causes, restore, reloading afterwards,
contacts to fill in by hand). Waits for the owner to print it. Marks what is
not built yet: the nightly backup to the in-house server (E1) and the reserved
emergency OT block.

---

## Phase F — Testing and acceptance

**F1 · Golden-thread end-to-end test (M).** ✅ 2026-11-27 —
`src/__tests__/hilo-dorado.test.ts`, `npm run test:e2e` (8 steps, ~8 s, local
stack only, cleans up its ZZTEST rows). Quote → convert → Pre-Prensa gates →
customer approves by link (moveOT) → paper issued once at lot cost → passes
valued (Tablero + reviewed WhatsApp report) → quality → dispatch → invoice =
OT price → completed; then the ledger is checked (one material line, one
machine line per machine pass, each move once in history, paper out once).
**Found a launch blocker:** `moveOT`'s "has real costs" gate read the old
`ot_real_costs` table, so no new OT could be dispatched or completed — now
reads the ledger. Also found B7.
Add `npm run test:e2e` to the pre-deploy checks.

**F2 · A day per role on staging (M).** Each role (A4) runs a normal day with
the seed: vendedor quotes, supervisor plans and moves, operators report by
WhatsApp, bodega receives and issues, admin invoices. Collect issues in one
list; fix blockers.
*Done when:* every role signs off, or its blockers are fixed.

**F3 · Multi-user and real-time (S).** Two browsers on Tablero/Planificación:
one moves, the other updates without refresh. Not yet tested with two people.
*Done when:* changes appear on the second screen within seconds.
*Status 2026-12-01:* ✅ locally, three runs. Two isolated browsers signed in
for real (supervisor, manager) on a production build with the login on; A
moves OT 41215 offset → troquelado and undoes it (mistaken move). B's Tablero
showed the new stage in **0.6–1.2 s** and its Cronograma refetched in
**0.25–0.9 s**, with no reload; the test's machine cost nets to zero.
Repeat: `node scripts/check-realtime.mjs <cuentas.json> [base-url]` (accounts
file outside the repo). Realtime needs a real login: in dev-bypass mode the
browser listens as `anon`, which reads nothing since B4. Still to see on
staging: the B4 walk-through with real accounts covers it.

**F4 · WhatsApp from real phones (S).** Each operator sends start/end/merma
messages from their own phone; the supervisor reviews and approves; costs and
stock move once. Includes a maintenance "PAUTA … listo" reply.
*Done when:* 10 real messages processed with no duplicate and no lost report.

**F5 · Slow screens (M).** Certificaciones (~33 s), Habilidades (~31 s) and
Mecánica (~29 s) were slow on load. Fetch per tab and page long lists.
*Done when:* every screen opens in under 3 s on the plant's Wi-Fi.
*Status 2026-12-01:* ✅ locally. The 29–33 s no longer reproduce: the
screens now load per tab (likely since Fase 2, 2026-11-26), and Certificaciones
and Habilidades are tabs of /personas/talento. Measured on a production build,
cold cache, three runs (median): reasonable Wi-Fi (20 Mbps, 40 ms) usable in
~0.5 s and fully loaded in 1.4–1.7 s; poor Wi-Fi (5 Mbps, 120 ms) usable in
~1.2 s, fully loaded in 2.4–2.5 s — Talento, Mecánica, Calidad →
Certificaciones and the Tablero. The cold load is ~1.3 MB of app code, cached
after the first visit. Production adds ~90 ms per database query and a
one-off ~3–4 s server wake-up after a quiet spell. To measure on the plant's
real Wi-Fi: `node scripts/measure-screens.mjs <cuentas.json> <url> --sin-limite`.
Found on the way: the Incentivos tab was shown to the supervisor but its API
answered 403 — now shown only to admin/hr_manager; the role matrix listed
redirect pages as open to all — now shows their target's roles.

**F6 · Printouts (S).** Quote PDF, Hoja de Producción, OT ticket, labels/QR
print correctly on the plant's printers.

**F7 · Cancel, rollback and split on staging, with real paper (S).** PR #3 was
checked live on 2026-11-15 only for what touches no stock: the fragment gates
(visto bueno, Pre-Prensa, quality, costs) and the two rollback kinds on machine
hours (rework keeps $170.000 + $255.000; mistaken move removed only the wrong
$34.975). Never run live: cancelling an OT (the migration was not yet applied
then), paper going back to a lot on cancel or on a mistaken-move rollback, a
fragment whose parent has a pending requirement, a fragment split straight to
Completado getting `completed_at`, and a portal sign-off counting for paper
purchase. Steps: one throwaway OT on staging; issue paper from a seed lot;
cancel with a partial return; check the lot balance, the OT's material line and
the history row; repeat with a mistaken-move rollback; delete the test rows.
*Done when:* each case above has run once and the lot kardex nets to what was
declared.
*Status 2026-12-01:* ✅ locally, against the real routes and a real lot
(`src/__tests__/cancelar-retroceder-partir.test.ts`, 4/4): cancel with a
partial return (lot 4.000 → 4.300; the OT keeps 700 sheets' cost; status kept,
reason and history row written); a mistaken-move rollback returns the 500
sheets to the lot and takes them out of the cost; a fragment cannot enter
bodega while its owner has a pending requirement (no fragment is born); a
fragment split straight to Completado gets `completed_at` and the owner
stays. The portal sign-off for paper purchase is covered by F1. No bug found.
The staging run with real paper is still worth one pass with people watching.

---

## Phase G — Monitoring and operation

**G1 · Errors (S).** Sentry is wired in code (`sentry.*.config.ts`,
`instrumentation-client.ts`); confirm the DSN is set in production and send a
test error. Alerts go to email/WhatsApp of the admin.

**G2 · Uptime (S).** External monitor on `/api/health` (UptimeRobot or
similar) every 5 min.

**G3 · Weekly health check (S).** Supabase security/performance advisors, cron
logs, WhatsApp messages pending review, failed captures. List in
[docs/organism-vital-signs.md](docs/organism-vital-signs.md).
*Status 2026-12-01:* ✅ `node scripts/weekly-health.mjs` (read-only; `--remote=<url>`
for production): nightly jobs, WhatsApp reports waiting > 24 h, reports sent
back, passes open > 3 days, **Planta shifts for the next 7 days**, warehouse
queue, Supabase advisors; exits 1 on anything to act on. First run on staging:
✗ no Planta shifts after 2026-11-28 (labour costs $0 now); 2 old test reports
pending; 2 stale passes; 470 advisor warnings (mostly performance). The 9
«SECURITY DEFINER callable» warnings were checked: 6 are trigger functions (not
callable) and 3 are the role checks RLS needs — no change. **Owner:** turn on
*Leaked password protection* in Supabase Auth.

*Done when (G):* a forced error and a forced outage both reach a person.

---

## Phase H — Training and rollout

1. **H1 · Short guides per role (M).** One page each, with screenshots; a
   WhatsApp message card for operators (what to send, examples).
   *Status 2026-12-01:* ✅ first version — doc «Guías por rol»
   (https://claude.ai/artifact/SydNWLXudwbXxi2QjZTCgi, editable, exports to PDF):
   operario + WhatsApp card, bodega, supervisor, vendedor, gerencia, RR.HH.,
   administración, with 9 screenshots of the real screens (seed data; staff
   accounts cropped out). Every instruction checked against the code: the
   WhatsApp card uses the parser's own tested phrasings. Open, in the doc:
   vendedor sees cost? · WhatsApp number(s) · people and roles · who
   generates Planta shifts. Fixed on the way: Escanear's «Dónde» buttons ran
   off a phone screen; three roles showed untranslated in Usuarios.
   **Note:** Planta has no shifts generated for this week on the staging
   copy — labour on passes closed now costs $0 until someone presses
   «Generar próximas 4 semanas».
2. **H2 · Training sessions (M).** By role, on staging, with the seed data.
3. **H3 · Parallel run (L).** 1–2 weeks: paper and app together on the pilot
   line (A2). Each day compare OTs, sheets, merma and hours.
4. **H4 · Go / no-go meeting (S).** Review gates G1–G6.
5. **H5 · Cutover day (S).** Freeze, final data load (D2–D4), switch the
   WhatsApp number, announce.
6. **H6 · Hypercare (2 weeks).** Daily check of review queue, errors and
   costs; a fixed time to collect issues; fixes deployed with the same checks.

---

## Phase I — After launch (upgrades; not blockers)

Ordered by value to the shop.

| # | Item | Why | Size |
| --- | --- | --- | --- |
| I1 | **Nubox DTE on** — credentials, UAT test, "Enviar al SII" button; then guía de despacho (52), notas de crédito/débito (61/56), comuna selector. [docs/nubox-integracion.md](docs/nubox-integracion.md) | Legal invoicing from the job itself; code is built and off. | M–L |
| I2 | **OEE per machine** (availability × performance × quality) | All inputs already exist; cheapest high-value metric. | M |
| I3 | **Hours without an OT** attributed to the OTs the machine ran that shift | Today they are "plant time"; margin per OT misses them. | M |
| I4 | **Blocked-OT ETA** (paper arrival by OC, pending V°B°) | Planning can say when a blocked job can start. | M |
| I5 | **Offline shop-floor scanning** (PWA for `/escanear`; the `/estacion` kiosk was removed 2026-11-25) | Plant Wi-Fi drops; reports should queue and sync. | L |
| I6 | **One permissions module** (≈130 literal role checks in `src/app/api`) — audit C-5 | Changing who can do what in one place, not 130. | M |
| I7 | **Code health:** 258 `as any`, 131 lint warnings (69 of them an unread Postgrest `error` — up from ~50), big components (PlantaBoard 1,300 lines, OTGanttBoard 1,200), API response-shape sweep, tests for the warehouse/WhatsApp libraries that still have none | Safer changes, fewer hidden bugs. | L (ongoing) |
| I8 | **Dependency refresh** (supabase-js, Sentry, React Query, Vite config warnings) | Stay on supported versions. | M |
| I9 | **Leftovers:** `ot_machine_schedule.actual_hours` duplicates pass hours; maintenance Phase 7 (drop retired tables); two phone text-size warnings (Tendencias axis, Talento tree); `CompraDePapelDialog` is still mounted nowhere (audit 3B) — mount it or delete it once the reception reason is confirmed to have another path; two WhatsApp reports from August still sit in the review queue (`0ad03360…`, 2026-08-31, an "end" with no OT; and one from 2026-08-26) — reject or attach them so the queue starts empty | Remove the last second copies of a fact. | S–M |
| I10 | **Press integration** (JDF/JMF counters) | Automatic counts instead of typed ones, for bigger presses. | L |
| I11 | **Cancel / rollback / split leftovers (PR #3):** (a) `split_ot` copies a fixed column list and misses `sin_arte`, `ink_coverage` and the tooling columns (`die_*`, `cliche_code`, `relieve_matrix_code`, `lamination_type`) — `moveOT` fills them from the owner at gate time, but the fragment rows themselves stay incomplete; needs a forward migration. (b) The Pre-Prensa list (`/api/ots/pre-press`) counts schedule, operations and artwork per OT id, so a rolled-back fragment shows gaps the gate no longer enforces — use `lineageIds`. (c) A fragment can be dispatched while the pass that produced it is still open on the parent (passes hang from the parent). (d) No screen lists cancelled OTs or undoes a cancel (the API accepts `?cancelled=true`). (e) Cancel returns paper only; other material, and lots that cannot be converted to sheets, go back through Bodega. (f) Finding a fragment's birth pass on a mistaken-move rollback matches stage + units + time; if none or two match it warns instead of guessing. (g) Staging has 8 OT+stage pairs with a duplicate pass from rollbacks made before PR #3 (2 OTs) — demo data, so only worth cleaning if staging margins are used for training. | Each one makes a cancelled, rolled-back or split OT read slightly wrong somewhere. | S each |
| I12 | **Branch cleanup.** Every branch is merged into `master` (checked 2026-11-28). Delete the merged ones, local and on GitHub: `audit/captura-local-fase-1a`, `audit/ot-i18n-types-hardening` (its local-only commit `000b235` is already in `master`), `chore/audit-cleanup`, `chore/next-16.4.5-seguridad`, `docs/lecciones-2026-11`, `feat/cierre-de-etapa-y-captura-sin-teclado`, `fix/build-sin-secretos`, `lauren`. `chore/next-16.4.5-security` has one commit not in `master` (`69686a6`, Next 16.4.0 → 16.4.5), but `master` already has Next 16.4.5 through `-seguridad`, so it can be dropped too. Ask the owner before deleting remote branches. | Old branches make it unclear which one holds current work. | S |

---

## Working rules (so this plan stays true)

- One writer per fact; never add a per-channel writer — extend the shared one.
- Every migration: new timestamped file → `npm run db:dry-run` locally →
  explicit OK → push → apply locally → audits (§2 of [AGENTS.md](AGENTS.md)).
- Pushing migrations (NOTES.md §21): `config.toml` disables them on purpose and
  the CLI then skips the linked project too while saying "up to date". Turn the
  flag on only for the command, restore it in a `finally`, and always run
  `npx supabase@2 db push --linked --include-all --dry-run` first — the list
  it prints is the truth, not the last line. Never apply a migration file with
  `db query --remote`: it runs without a history row.
- After every merge: check `supabase/migrations` for two files with the same
  version (the second is treated as applied and never runs), and ask the owner
  about any behaviour both sides changed, even with no conflict markers.
- Before each deploy: `npx tsc --noEmit`, `npm run lint`, `npm test` (from
  PowerShell — Git Bash's `c:` path breaks Vitest), `npm run test:e2e`,
  `npm run qa:layout:phone`.
- Data changes on real records: ask first; dry-run first.
- Update this file when an item closes: tick it, add the commit hash.

## Progress log

| Date | Item | Commit |
| --- | --- | --- |
| 2026-11-27 | Plan written | — |
| 2026-11-27 | B1 deps, B2 portal → moveOT, B3 WhatsApp idempotency (migration on cloud) | 218bf40 |
| 2026-11-27 | F1 end-to-end test; dispatch gate reads the ledger; B7 raised | bed02e0 |
| 2026-11-27 | B7 code: corrections to the ledger, cost analysis on the ledger (migration pending) | 478f636 |
| 2026-11-27 | B7 hardening: reversal instead of delete, closed-OT guard, per-unit quantities | 8f1a9aa |
| 2026-11-27 | B7 closed: both migrations on the cloud; types.ts regenerated from the cloud | 337ce66 |
| 2026-11-30 | E2 test restore: 401 s, identical to the cloud; migration history now restored; cancelled OTs accept corrections (owner) | 56823bc |
| 2026-11-30 | C1 dev part: baseline + apply/compare scripts, rehearsal identical to staging; restore/baseline permission hole fixed | 819df8c |
| 2026-11-30 | C1 review fixes (password handling, column permissions, transactions) | 8e13ad1 |
| 2026-11-30 | D2 machinery: templates, checker, loader, runbook; digital click price now read from the catalog | f5e6443 |
| 2026-11-30 | D2 review: WhatsApp now recognises phones stored with spaces (38 of 39 staff were unmatched); loader guards (case, `$`, changed hire date, phones) | 61d5003 |
| 2026-12-01 | B4: role matrix, per-role DB probe, money hidden from technician at the API; migration closing direct browser access (local only) | eab6080 |
| 2026-12-01 | B4 migration 20261130120000 pushed to the cloud and verified; F3 set up, blocked by Docker | ca340c7 |
| 2026-12-01 | F3: realtime with two signed-in users — Tablero 0.6–1.2 s, Cronograma 0.25–0.9 s, no reload | 6440ebf |
| 2026-12-01 | F5: screens under 3 s on poor Wi-Fi (cold, median); Incentivos tab only for who can read it; matrix resolves redirects | 52a74e8 |
| 2026-12-01 | H1: role guides doc with screenshots and WhatsApp card; Escanear phone layout and role labels fixed | 1d08a1f |
| 2026-12-01 | B8: no forward jump skips a gate (approval, price, requirements, quality) | b260b8a |
| 2026-12-01 | B10: risen price reconfirmed from the Tablero by admin/supervisor, recorded; flag honoured only from them | 0425335 |
| 2026-12-01 | B9: cancelled OTs out of active lists, refused by scan and client link, apart in Rentabilidad | 3a9f11e |
| 2026-12-01 | F7: cancel, rollback and split with real paper, locally — no bug found | c468706 |
| 2026-12-01 | C4 daily health cron; G3 weekly health script (first run: Planta has no shifts) | 39090f9 |
| 2026-12-01 | Payroll function fixed (ambiguous column); migration local, cloud pending approval | 90ffe01 |
| 2026-12-02 | Payroll migration on the cloud; October run once there (read-only, rolled back): 28 people, gross = sum of parts | 3a4af11 |
| 2026-12-02 | Owner: the vendedor may see costs (B4 decision closed) | (this commit) |
| 2026-12-02 | B9 leftovers written (flag in review, `planta_live`, press-hour, labour, snapshot); tests wait for Docker | (this commit) |
| 2026-12-10 | Stage 1: Abastecimiento role + «Retiro para OT externa»; 2 migrations on the cloud; integration files run one at a time | b7fea36 |
| 2026-12-14 | Stage 1: physical count with admin approval and the ±2%-per-paper test (Inventario → Conteo); migration `20261214120000` on the cloud | 2fd37c6 |
| 2026-12-14 | Stage 1: stock per paper across all suppliers (Inventario → Por papel); Abastecimiento sees purchase costs only | d768e6b |
| 2026-12-21 | Gap 2: reservations warn instead of block. The movement records what it took from other OTs, managers and Abastecimiento are notified, the short OT is shown in Lotes and in its Compras window; paper can be reserved for an OT outside the app. Migration `20261221120000` must reach the cloud BEFORE this code | 6a003cd |
| 2026-12-22 | Gap 2 deployed: migration `20261221120000` on the cloud first (checked: objects in place, browser roles locked out, 0 of 15 active reservations short), then the code on master. Types regenerated from the cloud; they also pick up the physical-count table and functions of `20261214120000`, never regenerated before | (this commit) |
| 2026-12-21 | Gaps list approved with the owner's answers (§1b). One item per paper, supplier on the lot; purchase report split by supplier. Workshop sheet by station and delivery day. Fix: Hoja de Producción printed delivery dates one day early | (this commit) |
| 2026-12-15 | Purchase report fixes: (1) order only below a reorder point (usage over the delivery time + safety), then up to the target — a paper with 7.8 weeks of cover no longer says «order»; (2) the importer's opening balance (`purchase`, ref `IMPORT-…`) is shown as «saldo inicial», not as bought. Docs corrected: health-check reading, WhatsApp redelivery limit, and catalogue + opening stock must go in one import. 4 tests red on the old code, green now | (this commit) |
| 2026-12-15 | Compras → Reportes: bought vs used, stock today, weekly usage, weeks of cover and suggested order, by paper or by item, with Excel download (`/api/purchases/reports`, admin/manager/supervisor/abastecimiento). 3 unit + 4 database tests | (this commit) |
| 2026-12-15 | Purchase reports, logic only: `src/lib/purchase-reports.ts` (consumed vs bought by item or paper, weekly usage in Chile time, cover in weeks, reorder suggestion that refuses to guess under 6 weeks of history); 10 unit tests. Routes, screen and Excel export wait for Docker | (this commit) |
| 2026-12-15 | E3 recovery runbook and D1 cutover checklist written (docs/runbook-recuperacion.md, docs/corte-a-produccion.md) | (this commit) |
| 2026-12-15 | B6 closed: CI already green on master without secrets (owner Q20); plan updated | (this commit) |
| 2026-12-10 | B9 leftovers tested (6 red→green) and committed; 2 stale integration fixtures fixed (label closure ran for the first time since October) | (this commit) |
| 2026-12-02 | README, NOTES (§23–§26), MASTERCLASS and this plan brought up to date | (this commit) |
| 2026-11-28 | PR #3: WhatsApp claim before processing; master merged (owner settled the key scheme and both bodega layers); OT cancel, rollback reversal, split lineage. Migrations `20261115120000` (recorded) and `20261128120000` (renamed from a duplicate version) on the cloud | fe6349a |
| 2026-11-28 | README, NOTES (§15–§22), MASTERCLASS and this plan brought up to date | 6d1bcc6 |
| 2026-11-28 | PR #4 merged (docs); all branches synced with GitHub and found merged; I12 branch cleanup raised | 51a84fb |
| 2026-11-28 | Pending items from the PR #3 session written down: B8 (widened to the `pre_press` jump and the reprice gate), B9, B10 (reprice never sent, open since audit 3F), F7, I11 | (this commit) |
| 2026-11-28 | Rechecked the 2026-11-03 "approved WhatsApp report didn't reach the Tablero" diagnosis — all closed by `790bea7`: one review door (`/api/captures/review`), `invalidateAfterReview` refreshes the Tablero, stated hours go to the pass. Live: OT 41221's "fin … 6 horas" pass has 6 h and split 41221-B into offset. Only leftover: 2 stale August reports in the queue (I9) | (this commit) |

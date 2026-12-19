# Academic Calendar Leases for Hostels — Design

**Status:** Proposal, under team review. The open questions at the end must be
answered before Phase 2 starts; Phase 1 can start once the team agrees on the
data model.
**Date:** 2026-12-04.
**Review doc:** https://claude.ai/artifact/EU3bqVMgErEAGgsZUqjuFR
**Tasks:** RENTL-61 (parent), RENTL-61.1–61.6. Prerequisite bug: RENTL-60.

---

## Problem

A lease term today is `MoveInDate + StayDuration × StayDurationFrequency`
(`leaseEndDate` in `internal/services/lease.go`), and rent is one fixed fee per
billing period (`MaterialiseRentInstances` in
`internal/services/financials/materialise.go`).

Hostels rent by academic term, and the term has fixed calendar dates:

- UPSA-area hostels charge **per semester**.
- KNUST-area hostels charge **per academic year** (two semesters).

Consequences today:

- A late arrival also leaves late, because move-out is calculated from move-in. In a hostel,
  everyone leaves when the semester ends.
- Semesters are not a whole number of months, so no duration fits.
- Managers often don't know the official dates and should not have to track
  them every year.

---

## Decisions

1. **Opt-in per property.** `Property.LeaseTermMode` is `STANDARD` (default,
   today's behaviour) or `ACADEMIC`. Nothing changes for `STANDARD` properties.
2. **A lease belongs to a period.** In `ACADEMIC` mode an application and lease
   carry `AcademicPeriodId`. **Move-out = the period's end date**, whatever the
   move-in date.
3. **Billing level** is set on the property (`SEMESTER` | `YEAR`); a single
   lease may override it. Year billing spans both semesters; the student keeps
   the bed through the break.
4. **Rent is a price per period**, paid as a lump sum or in set instalments.
   Late arrivals pay full price by default; pro-rating is out of scope for v1.
5. **Two sources of dates.** *Custom*: the manager enters academic years and
   periods (Phase 1). *Follow a school*: the Rent-Loop team maintains school
   calendars in the admin portal and every following property sees them
   (Phase 2). A property may follow several schools; each lease records which
   school's period it belongs to. *Copy and edit* forks a school calendar into
   a custom one that no longer receives updates.
6. **School date changes never silently move an active lease.** Leases not yet
   started follow automatically; for active leases the manager is notified and
   can apply the change to all affected leases in one action. The move-out
   date is in a signed agreement and drives invoices.
7. **Provisional vs confirmed.** School calendars can be published as
   provisional (estimated from last year) so hostels can take bookings early.

---

## Data model (sketch)

Phase 1:

```go
type AcademicYear struct {
    BaseModelSoftDelete
    PropertyId string
    Name       string    // "2026/27"
    StartDate  time.Time
    EndDate    time.Time
    CopiedFromSchoolAcademicYearId *string // Phase 2
}

type AcademicPeriod struct {
    BaseModelSoftDelete
    AcademicYearId string
    Name           string    // "Semester 1"
    StartDate      time.Time
    EndDate        time.Time
    RentFee        int64
    RentFeeCurrency string
}
```

- `Property`: `LeaseTermMode string`, `AcademicBillingLevel *string`.
- `TenantApplication`, `Lease`: `AcademicPeriodId *string`. Null = today's
  duration-based behaviour.

Phase 2 adds `School`, `SchoolAcademicYear`, `SchoolAcademicPeriod` (with a
`PROVISIONAL` | `CONFIRMED` status) and a property ↔ school join. Whether a
property following a school stores references to the school's periods or
materialised copies is an open question (below).

Every model field change ships with a migration job in
`services/main/init/migration/jobs/`, not bare AutoMigrate.

---

## Change surface

### Backend (`services/main`)

- `leaseEndDate` (`internal/services/lease.go`), called from `CreateLease`, the
  lease update path and `renewal.go`: when the lease has a period, move-out is
  the period end date.
- `MaterialiseRentInstances` / `termEndDate`
  (`internal/services/financials/materialise.go`): a period lease produces one
  charge for the period, or one per instalment, instead of stepping by
  `PaymentFrequency`. Depends on RENTL-60.
- `assertUnitFreeForTerm` and `OverlapsParentTerm` keep working unchanged:
  they read the stored move-out date.
- Handlers `internal/handlers/lease.go` and `internal/handlers/tenant-application.go`
  accept `academic_period_id`; on an `ACADEMIC` property it is required and
  `stay_duration` becomes optional. Transformations expose the period.
- New property manager endpoints for academic years and periods and the property
  setting. Phase 2: admin endpoints for school calendars, a date-change
  propagation job, manager notifications, and an "apply to affected leases"
  endpoint.

### Property manager portal (`apps/property-manager`)

- New property settings page "Lease terms" next to
  `routes/_auth.properties.$propertyId.settings.*`.
- Application wizard steps `unit`, `financial`, `move-in` under
  `modules/properties/property/occupancy/applications/application/`: a period
  picker replaces the duration fields in academic mode.
- Lease detail, list and renewal screens show the period name. Renewal on an
  academic property means picking the next period.
- `api/leases`, `lib/resolve-template-fields.ts` (adds an `{{academic_period}}`
  template field), `lib/lease-checklist.utils.ts`.

### Admin portal (`apps/admin`) — Phase 2

- "Schools" pages: list, calendar editor, publish as provisional or confirmed.

### Mobile (`apps/go`, `apps/pm_mobile`)

- `lease_model.dart`, `tenant_application_model.dart` (+ regenerated `.g.dart`)
  read the period; lease screens show its name. Display only.

### Not affected

Bookings (short stays) and every `STANDARD` property.

---

## Phasing

1. **Phase 1: Custom calendars** — RENTL-61.1 (backend), 61.2 (portal),
   61.3 (mobile).
2. **Phase 2: Rent-Loop-managed school calendars** — RENTL-61.4 (backend),
   61.5 (admin portal), 61.6 (portal).

---

## Open questions

1. Which schools are supported first in Phase 2? Suggest the schools our current hostel
   customers serve.
2. Who on the team keeps school calendars current each year?
3. Is moving to the next period a renewal (existing parent-lease chain) or a new
   booking?
4. Is pro-rating for late arrivals needed in v1?
5. Do instalment schedules belong to the period or to each lease?
6. Does a property following a school reference the school's periods directly,
   or hold materialised copies kept in sync? References make propagation
   trivial; copies make per-property price and lease links simpler.

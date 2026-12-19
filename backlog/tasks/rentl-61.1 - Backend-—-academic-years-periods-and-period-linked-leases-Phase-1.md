---
id: RENTL-61.1
title: 'Backend — academic years, periods and period-linked leases (Phase 1)'
status: To Do
assignee: []
created_date: '2026-12-04 11:17'
labels:
  - leases
  - backend
milestone: m-1
dependencies:
  - RENTL-60
references:
  - services/main/internal/models/property.go
  - services/main/internal/models/lease.go
  - services/main/internal/models/tenant-application.go
  - services/main/internal/services/lease.go
  - services/main/internal/services/renewal.go
  - services/main/internal/services/financials/materialise.go
  - services/main/internal/handlers/lease.go
  - services/main/internal/handlers/tenant-application.go
  - services/main/init/migration/jobs/
documentation:
  - docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md
parent_task_id: RENTL-61
priority: medium
ordinal: 4000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Add custom academic calendars to properties and let applications and leases link to an academic period. This is the foundation; every other subtask depends on the payload shape it lands.

Read docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md first for the data model and decisions.

Scope: services/main only. Models, migration jobs, repository, services, handlers, transformations, Swagger.

Notes for whoever picks this up:
- leaseEndDate is the single place move-out is computed (CreateLease, the update path, renewal.go). Branch there on AcademicPeriodId; do not compute period dates in handlers.
- termEndDate in materialise.go duplicates leaseEndDate to avoid an import cycle. Pass the period dates and price in through MaterialiseRentInput rather than importing services.
- assertUnitFreeForTerm and OverlapsParentTerm read the stored move-out date and need no change; add a test proving an academic lease blocks the unit until the period end.
- Every model field change needs a migration job in init/migration/jobs, not bare AutoMigrate.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A property has a lease term mode (standard by default) and, in academic mode, a billing level of semester or year
- [ ] #2 Property managers can create, list, update and delete academic years and their periods for a property they can access
- [ ] #3 Applications and leases accept an academic period; on an academic property it is required and stay duration becomes optional
- [ ] #4 A period lease's move-out date is the period end date, whatever its move-in date, including on renewal
- [ ] #5 A period lease's rent is materialised as the period price, as a lump sum or the configured instalments
- [ ] #6 Leases on standard properties produce the same move-out dates and charges as before
- [ ] #7 Lease and application responses expose the period name and dates
- [ ] #8 Migration jobs add every new table and column, and Swagger is updated for every changed handler
<!-- AC:END -->

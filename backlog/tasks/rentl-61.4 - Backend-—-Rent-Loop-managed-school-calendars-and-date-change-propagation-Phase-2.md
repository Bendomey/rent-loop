---
id: RENTL-61.4
title: >-
  Backend — Rent-Loop-managed school calendars and date-change propagation
  (Phase 2)
status: To Do
assignee: []
created_date: '2026-12-04 11:17'
labels:
  - leases
  - backend
milestone: m-1
dependencies:
  - RENTL-61.1
references:
  - services/main/internal/router
  - services/main/internal/handlers/admin.go
  - services/main/internal/queue/lease_lifecycle.go
  - services/main/init/migration/jobs/
documentation:
  - docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md
parent_task_id: RENTL-61
priority: low
ordinal: 7000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Let the Rent-Loop team maintain school calendars that properties follow.

Read docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md first. Its open questions (which schools first, who maintains them, reference vs copy) must be answered before this starts.

- Models: School, SchoolAcademicYear, SchoolAcademicPeriod (PROVISIONAL | CONFIRMED), and a property-to-school join. A custom academic year can record the school year it was copied from.
- Admin routes to create and update schools and their calendars, and to publish them as provisional or confirmed.
- Property manager routes to follow and unfollow schools, and to copy a school year into a custom calendar.
- When a school period's dates change: leases that have not started follow automatically; active leases are not changed, and the property's managers are notified with the number of affected leases.
- A property manager endpoint applies a pending school date change to all affected active leases on a property, recomputing move-out and rent charges.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Admins can create schools and maintain their academic years and periods, published as provisional or confirmed
- [ ] #2 A property can follow several schools, and a lease records which school's period it belongs to
- [ ] #3 A school year can be copied into a property's custom calendar, which then stops receiving school updates
- [ ] #4 Changing a school period's dates updates leases that have not started and leaves active leases unchanged
- [ ] #5 Managers are notified of a date change with the number of affected active leases, and can apply it to all of them in one action
<!-- AC:END -->

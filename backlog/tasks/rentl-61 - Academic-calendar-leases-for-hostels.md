---
id: RENTL-61
title: Academic calendar leases for hostels
status: To Do
assignee: []
created_date: '2026-12-04 11:16'
labels:
  - leases
  - backend
  - frontend
  - mobile
milestone: m-1
dependencies: []
documentation:
  - docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md
priority: medium
ordinal: 3000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Hostels rent by semester or academic year, with fixed calendar dates. UPSA-area hostels charge per semester; KNUST-area hostels charge per academic year (two semesters). Today a lease term is move-in + N x unit, so a late arrival also leaves late, and semesters never fit a whole number of months.

This parent tracks an opt-in academic calendar mode across the backend, the property manager portal, the admin portal and both Flutter apps. The design, data model and change surface are in docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md. Read it before starting any subtask. The proposal is under team review; its open questions must be answered before Phase 2 starts.

Key decisions:
- Opt-in per property: LeaseTermMode STANDARD (default, unchanged) or ACADEMIC.
- A lease belongs to an academic period, and move-out = the period end date regardless of move-in.
- Billing per semester or per academic year, set on the property and overridable per lease; rent is a price per period, paid as a lump sum or in instalments.
- Phase 1: managers enter their own calendars. Phase 2: the Rent-Loop team maintains school calendars in the admin portal and properties follow one or more schools.
- School date changes never silently move an active lease; the manager is notified and applies them.

Prerequisite: RENTL-60 (OneTime creates no rent charge).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A property can switch between standard and academic lease terms, and standard properties behave exactly as today
- [ ] #2 On an academic property, a lease linked to a period ends on the period's end date whatever its move-in date
- [ ] #3 Rent for a period lease is charged as the period price, as a lump sum or in instalments
- [ ] #4 A property can follow one or more Rent-Loop-maintained school calendars and see their dates without entering them
- [ ] #5 A school date change updates leases that have not started, and notifies the manager about active ones instead of changing them
<!-- AC:END -->

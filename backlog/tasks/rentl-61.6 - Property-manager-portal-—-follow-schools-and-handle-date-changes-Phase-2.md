---
id: RENTL-61.6
title: Property manager portal — follow schools and handle date changes (Phase 2)
status: To Do
assignee: []
created_date: '2026-12-04 11:17'
labels:
  - leases
  - frontend
  - property-manager
milestone: m-1
dependencies:
  - RENTL-61.2
  - RENTL-61.4
documentation:
  - docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md
parent_task_id: RENTL-61
priority: low
ordinal: 9000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Extend the Lease terms settings from RENTL-61.2 so a property can follow Rent-Loop-maintained school calendars.

- In Lease terms settings, choose 'Follow schools' (pick one or more) or 'Custom', with a 'Copy and edit' action on a followed school year.
- Mark provisional school dates clearly wherever periods are picked.
- In the application wizard, when a property follows several schools, pick the school before the period.
- Show school date changes affecting active leases (for example 'UPSA extended Semester 1 to 19 Dec, 23 leases affected') with an 'Apply to all' action.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A manager can follow and unfollow schools for a property and see their periods without entering dates
- [ ] #2 A manager can copy a followed school year into a custom calendar
- [ ] #3 On a property following several schools, the application wizard asks for the school before the period
- [ ] #4 Provisional dates are labelled as provisional
- [ ] #5 A manager sees pending school date changes with the affected lease count and can apply them to all affected leases
<!-- AC:END -->

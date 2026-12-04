---
id: RENTL-61.3
title: Mobile apps — show the academic period on leases (Phase 1)
status: To Do
assignee: []
created_date: '2026-12-04 11:17'
labels:
  - leases
  - mobile
milestone: m-1
dependencies:
  - RENTL-61.1
references:
  - apps/go/lib/src/repository/models/lease_model.dart
  - apps/go/lib/src/repository/models/tenant_application_model.dart
  - apps/pm_mobile/lib/src/repository/models/lease_model.dart
  - apps/pm_mobile/lib/src/repository/models/tenant_application_model.dart
documentation:
  - docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md
parent_task_id: RENTL-61
priority: low
ordinal: 6000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Read the academic period fields added in RENTL-61.1 in both Flutter apps (apps/go for tenants, apps/pm_mobile for managers), and show the period name wherever a lease's duration is shown today.

Display only. Regenerate the .g.dart files after changing the models. Flutter is pinned to 3.32.8 on the dev machine.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Both apps parse lease and application responses that include an academic period, and ones that do not
- [ ] #2 Lease screens show the period name and dates for period leases and the duration for others
<!-- AC:END -->

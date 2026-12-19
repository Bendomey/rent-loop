---
id: RENTL-61.2
title: Property manager portal — lease terms settings and period picker (Phase 1)
status: To Do
assignee: []
created_date: '2026-12-04 11:17'
labels:
  - leases
  - frontend
  - property-manager
milestone: m-1
dependencies:
  - RENTL-61.1
references:
  - apps/property-manager/app/routes/_auth.properties.$propertyId.settings.tsx
  - >-
    apps/property-manager/app/modules/properties/property/occupancy/applications/application/unit/index.tsx
  - >-
    apps/property-manager/app/modules/properties/property/occupancy/applications/application/financial/index.tsx
  - >-
    apps/property-manager/app/modules/properties/property/occupancy/applications/application/move-in/index.tsx
  - >-
    apps/property-manager/app/modules/properties/property/occupancy/leases/lease/index.tsx
  - >-
    apps/property-manager/app/modules/properties/property/occupancy/leases/lease/renewal/index.tsx
  - apps/property-manager/app/api/leases/index.ts
  - apps/property-manager/app/lib/resolve-template-fields.ts
  - apps/property-manager/app/lib/lease-checklist.utils.ts
documentation:
  - docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md
parent_task_id: RENTL-61
priority: medium
ordinal: 5000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Expose the Phase 1 academic calendar in the property manager portal.

Read docs/superpowers/specs/2026-12-04-academic-calendar-leases-design.md first.

- A new 'Lease terms' page under property settings: standard/academic toggle, billing level, and an editor for academic years and periods with their prices.
- In academic mode, the application wizard (unit, financial, move-in steps) shows a period picker instead of the stay duration fields, and shows the period price as rent.
- Lease detail, lease lists and the renewal wizard show the period name instead of a duration. On an academic property, renewal means picking the next period.
- Add an {{academic_period}} agreement template field in resolve-template-fields.ts.
- Standard properties must look and behave exactly as today. Support both dark and light mode.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A manager can turn academic calendar on or off for a property and set its billing level
- [ ] #2 A manager can add, edit and delete academic years and periods with dates and prices
- [ ] #3 On an academic property the application wizard asks for a period instead of a duration
- [ ] #4 Lease screens and the renewal wizard show the period for period leases and the duration for others
- [ ] #5 Agreement templates can include the academic period
- [ ] #6 Standard properties show no academic calendar UI
- [ ] #7 New UI works in both light and dark mode
<!-- AC:END -->

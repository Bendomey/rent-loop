---
id: RENTL-60
title: OneTime payment frequency creates no rent charge
status: To Do
assignee: []
created_date: '2026-12-04 11:15'
labels:
  - backend
  - financials
  - bug
milestone: m-1
dependencies: []
references:
  - services/main/internal/services/financials/materialise.go
  - services/main/internal/services/financials/materialise_test.go
priority: high
ordinal: 2000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
MaterialiseRentInstances returns an empty slice when PaymentFrequency is OneTime: advance() returns nil on the first iteration and the function returns []ChargeInstanceDraft{}. A lease paid as a single lump sum therefore gets no rent charge and no invoice.

This affects every property, not only hostels, and blocks per-semester lump-sum billing in RENTL-61.

TestMaterialiseRentOneTimeProducesNothing currently asserts the buggy behaviour and must be changed with the fix.

Expected: OneTime produces exactly one draft covering the whole term (MoveInDate to termEndDate), for the full RentFee, due at MoveInDate plus the OneTime grace period.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A lease with PaymentFrequency OneTime produces exactly one rent charge for the full rent fee
- [ ] #2 That charge's period covers the whole lease term, from move-in to move-out
- [ ] #3 Recurring frequencies produce the same charges as before
- [ ] #4 The test asserting OneTime produces nothing is replaced by one asserting a single charge
<!-- AC:END -->

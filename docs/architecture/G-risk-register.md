# Deliverable G: Risk Register (draft, `unreviewed`)

| # | Risk | Severity | Mitigation |
|---|---|---|---|
| 1 | Wrong Quran/hadith text or attribution | Critical | Checksums, count tests, no edits to source text, reviewer sign-off, correction pipeline |
| 2 | Incorrect prayer times | Critical | Validate against official published timetables; show method; engine never its own reference |
| 3 | DST/time-zone bugs | High | IANA data, recompute never offset, transition tests, data update path |
| 4 | Location inaccuracy | Medium | Show source of location, manual override, last-known fallback |
| 5 | Wrong translation | High | Attributed, native and religious review, no machine translation |
| 6 | Licence violation | Critical | Registry with licence, redistribution and bundle flags enforced by validator; Tanzil translations non-commercial; gaps unshipped |
| 7 | Notification failure (OS limits, iOS 64 cap, Android exact alarm denied) | High | Rolling window, rescheduling, in-app status, honest limits |
| 8 | Offline data corruption | High | Checksums, atomic import, keep previous version |
| 9 | Audio misalignment | Medium | Provider timings only |
| 10 | Weak multilingual quality | High | Native QA gate per language |
| 11 | AI hallucination | Critical | Retrieval only, citations required, refuse when none |
| 12 | Privacy leak | High | Local-first, no analytics, minimal permissions |
| 13 | Poor performance on old devices | Medium | Budget tests, lazy loading |
| 14 | Overcomplicated UX | Medium | Five destinations, contextual cards optional |
| 15 | No cleared sources for core content | Critical | Gaps tracked; blocked features do not ship placeholder content |
| 16 | Platform differences surprise users | Medium | Capability table, clear unavailable messages |

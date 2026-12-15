# Source registry

`registry.yaml` lists every external source the app relies on: datasets, audio, fonts, packages, algorithms and platform documentation. Validate with `dart run tool/validate_registry.dart`.

Required fields per source: id, title, kind, author, edition, url, licence, retrieved (date the builder opened it), provides, limitations, offline, update_policy, fallback, redistribution_allowed, bundle_offline, review_status.

Rules:
- `review_status` is `unreviewed` or `gap`. The builder never writes `verified`; reviewers change it after their own check, and the validator must be updated by them to allow it.
- `gap` means no trusted, usable source was established (unclear licence, unreachable, or not found). The content is left out.
- A source with `redistribution_allowed: false` can never have `bundle_offline: true`.
- Claims here come only from pages the builder opened; the page is named in `research-notes.md` with its date.

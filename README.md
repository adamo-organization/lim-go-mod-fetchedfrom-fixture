# lim-go-mod-fetchedfrom-fixture

Go-mod test fixture for the LIM Go-mod analyzer's FetchedFrom classification (LIM-40677).
Complements [`lim-go-mod-replace-fixture`](https://github.com/adamo-organization/lim-go-mod-replace-fixture) (which focuses on the `replace`-directive node-identity behavior from LIM-42347).

## What each dependency exercises

| Dep | Type | Expected `FetchedFromSource` | Why it's here |
| --- | --- | --- | --- |
| `github.com/google/uuid v1.6.0` | direct require, no replace | `PublicRegistry` | Baseline — module fetched from `proxy.golang.org`, no replace involved. |
| `github.com/BurntSushi/toml v1.3.2` | direct require, uppercase in path | `PublicRegistry` | Verifies Go's `!`-escape decoding (`!burnt!sushi`) in the trace parser. |
| `golang.org/x/text v0.14.0` | direct require, dotted host with subdomain | `PublicRegistry` | Standard golang.org/x module path; sanity check for non-github hosts. |
| `rsc.io/quote v1.5.2` | direct require, short host | `PublicRegistry` | Vanity-import path that resolves through proxy.golang.org. |
| `rsc.io/sampler v1.3.0` | indirect (pulled in by `rsc.io/quote`) | `PublicRegistry` | Indirect dep — only reachable in `go mod download` output thanks to the `all` argument. If `all` were dropped this would land as `Unknown`. |
| `helper` (this repo's `./helper`) | local-path replace | `Local` (`file:./helper`) | Local-path replace synthesis path in `GoModuleFetchUrlsResolver`. |

## How to use

Point the LIM Go-mod analyzer (or the `/autofix-simulate` flow, or a microcosm) at this repo. After analysis, the resulting `DependencyDeclaration` rows should show:

- Five `FetchedFromSource = PublicRegistry` rows (the four public-registry direct deps + the indirect `rsc.io/sampler`).
- One `FetchedFromSource = Local` row for `helper`, with `FetchedFromSourceUrl = "file:./helper"`.
- No `Unknown` rows.

If any of those classifications are wrong, the analyzer regressed. The single most likely regression: dropping the `all` argument from `go mod download -x all` would silently make `rsc.io/sampler` go `Unknown`.

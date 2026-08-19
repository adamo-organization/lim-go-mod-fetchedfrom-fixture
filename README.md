# lim-go-mod-fetchedfrom-fixture

Go-mod acceptance fixtures for the LIM Go-mod analyzer's FetchedFrom classification.

Two halves:

- **Root module** — the *dynamic* path (LIM-40677). Resolves cleanly, so `GoModuleFetchUrlsResolver` supplies every classification.
- **`cases/`** — the *static* path (LIM-44347, [apiiro/lim#48303](https://github.com/apiiro/lim/pull/48303)). Local-path `replace` directives attributed by `GoModManifestCollector` from the manifest text alone, with no resolution.

Complements [`lim-go-mod-replace-fixture`](https://github.com/adamo-organization/lim-go-mod-replace-fixture) (replace-directive node identity, LIM-42347).

Everything here is synthetic. `example.com/*` module paths do not exist and are never meant to resolve.

## Root module — dynamic path (LIM-40677)

| Dep | Type | Expected `FetchedFromSource` | Why it's here |
| --- | --- | --- | --- |
| `github.com/google/uuid v1.6.0` | direct require, no replace | `PublicRegistry` | Baseline — module fetched from `proxy.golang.org`, no replace involved. |
| `github.com/BurntSushi/toml v1.3.2` | direct require, uppercase in path | `PublicRegistry` | Verifies Go's `!`-escape decoding (`!burnt!sushi`) in the trace parser. |
| `golang.org/x/text v0.14.0` | direct require, dotted host with subdomain | `PublicRegistry` | Standard golang.org/x module path; sanity check for non-github hosts. |
| `rsc.io/quote v1.5.2` | direct require, short host | `PublicRegistry` | Vanity-import path that resolves through proxy.golang.org. |
| `rsc.io/sampler v1.3.0` | indirect (pulled in by `rsc.io/quote`) | `PublicRegistry` | Indirect dep — only reachable in `go mod download` output thanks to the `all` argument. If `all` were dropped this would land as `Unknown`. |
| `helper` (this repo's `./helper`) | local-path replace | `Local` (`file:./helper`) | Local-path replace synthesis in `GoModuleFetchUrlsResolver`. |

This row is also the **agreement check** between the two paths: the static collector now stamps `helper` with exactly `file:./helper` too, so both halves produce the same node and the same URL. If they ever diverge, one of the two changed.

## `cases/` — static path (LIM-44347)

Each directory is its own module, so each is a separate manifest with its own dependency set. **They are parse-only by design** — `example.com/*` never resolves, and `cases/path-forms` isn't even valid for the go tool. That is the point: before LIM-44347 every dependency below came back `Unknown` on the static path, because the collector's replace parser dispatched on token count and silently dropped 2-token local replaces.

Versions are stored without the `v` prefix (`NormalizeVersion`), so inventory shows `1.0.0`, not `v1.0.0`.

### `cases/path-forms` — the five local-path forms

`GoModReplace.IsLocalPath` accepts `./`, `../`, `/`, `~` and a drive letter; `EnsureStartsWith("file:")` normalizes all five, since `FetchedFromClassifier.LocalProtocolPrefixes` only covers `./` and `../` on its own.

| Dep | Replacement as written | Expected `FetchedFromSource` | Expected `FetchedFromSourceUrl` |
| --- | --- | --- | --- |
| `example.com/dotslash 1.0.0` | `./vendor-dotslash` | `Local` | `file:./vendor-dotslash` |
| `example.com/dotdotslash 1.0.0` | `../shared-lib` | `Local` | `file:../shared-lib` |
| `example.com/absolute 1.0.0` | `/opt/synthetic/absmod` | `Local` | `file:/opt/synthetic/absmod` |
| `example.com/homedir 1.0.0` | `~/synthetic/homemod` | `Local` | `file:~/synthetic/homemod` |
| `example.com/windrive 1.0.0` | `C:\synthetic\winmod` | `Local` | `file:C:\synthetic\winmod` |

Only `./` and `../` are legal for the go tool, so `go mod graph` fails on this manifest. All five must still be attributed.

`cases/shared-lib` is the `../` target — a real module with no dependencies of its own.

### `cases/left-versioned` — a version on the left of the arrow

Go applies a left-versioned replace **only to that exact version**, so matching by name alone would false-attribute.

| Dep | Replace directive | Expected |
| --- | --- | --- |
| `example.com/pinned 2.0.0` | `replace example.com/pinned v2.0.0 => ./vendor-pinned` | `Local`, `file:./vendor-pinned` |
| `example.com/floating 1.0.0` | `replace example.com/floating v2.0.0 => ./vendor-floating` | **not stamped** — require is v1.0.0, replace targets v2.0.0 |

A stamped `example.com/floating` is the regression to watch for: it means the name-only fallback is being applied to the versioned form.

### `cases/comments` — the three shapes the old parser mangled

| Line | Expected |
| --- | --- |
| `// replace example.com/commented => ./vendor-commented` (fully commented out) | `example.com/commented 1.0.0` **not stamped**, and **no dependency named `//`** |
| `replace example.com/trailing => ./vendor-trailing // vendored while…` | `example.com/trailing 1.0.0` → `Local`, `file:./vendor-trailing`, and **no dependency named `//`** at version `vendored` |
| `replace example.com/modrepl v1.0.0 => example.com/fork v9.9.9 // switched…` | `example.com/fork 9.9.9` present — the trailing comment no longer hides the directive |

A dependency named `//` anywhere in this manifest means the old count-dispatching parser is back.

**Known pre-existing behaviour, not a regression:** `example.com/modrepl 1.0.0` stays in the set alongside `example.com/fork 9.9.9`. On the module-replace path the replaced-away module is never removed, because the removal targets the replacement key rather than the original. Untouched by LIM-44347 and flagged in the PR.

### `cases/main-module-replace` — attribution is per manifest

`go.mod` declares `replace example.com/sharedjob => ./vendor-sharedjob`; `sub/go.mod` requires the same module with no replace of its own.

| Manifest | Dep | Expected |
| --- | --- | --- |
| `cases/main-module-replace/go.mod` | `example.com/sharedjob 1.0.0` | `Local`, `file:./vendor-sharedjob` |
| `cases/main-module-replace/sub/go.mod` | `example.com/sharedjob 1.0.0` | **not stamped** |

Go itself would apply the main module's replace to the whole build, so the sub row is a deliberate under-attribution: the collector attributes per manifest and `MergeDependencies` requires both nodes to share a `ManifestFilePath`. Fail-closed — an attribution is missed, never fabricated. A `Local` stamp on the sub row would mean a nested module's replace can now overwrite a real fetch URL, which is the failure mode that guard exists to prevent.

## Node counts

Every expected value above was produced by running `GoModManifestCollector` over these files at [apiiro/lim#48303](https://github.com/apiiro/lim/pull/48303), not derived by reading the code. Node counts are the cheap checksum — a manifest that yields a different count has a parse regression regardless of what the attribution says:

| Manifest | Nodes |
| --- | --- |
| `go.mod` | 6 |
| `cases/path-forms/go.mod` | 5 |
| `cases/left-versioned/go.mod` | 2 |
| `cases/comments/go.mod` | 4 |
| `cases/main-module-replace/go.mod` | 1 |
| `cases/main-module-replace/sub/go.mod` | 1 |
| `cases/shared-lib/go.mod` | 0 |

`cases/comments` is 4 — the three `require`s plus `example.com/fork`. A 5th node, or any node named `//`, is the old parser.

## How to use

Point the LIM Go-mod analyzer (or `/autofix-simulate`, or a microcosm) at this repo and read back the `DependencyDeclaration` rows.

Root module: five `PublicRegistry` rows and one `Local` row for `helper`, no `Unknown`.

`cases/`: every "Expected `Local`" row above must carry the exact `FetchedFromSourceUrl` listed. The rows marked **not stamped** must have no `FetchedFromSource`, or `Unknown` — never `Local`.

Requires the `GoModManifest` extraction revision from apiiro/lim#48303 (4 → 5). On an older build the cluster cache will serve the previous, unattributed nodes.

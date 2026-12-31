# Items – notes for coding agents

The item data of Nadybot for RK4, RK5 and RK6. The published exports are always built from
`base.json` (the export of a client extraction) plus the patches, never edited in place, so
a new extraction does not lose our additions. Layout, building and the version: `README.md`.
The importer is Nadybot's
[ItemImporter.php](https://github.com/Nadybot/Nadybot/blob/nadybot7/src/Modules/ITEMS_MODULE/Import/ItemImporter.php).

## Decisions (by the maintainer; do not change without asking)

- **One repository:** the data and the merger live together, so the merger always knows the
  format of the data. Its binary is built when needed, not released.
- **Servers:** a patch in `patches/` applies to all, one in `patches/rk<n>/` only to that
  server. `not-in-game/all.json` and `not-in-game/rk<n>/*.json` work the same way: the lists
  are united, none takes an AOID away. Lost Eden (RK7) has its own export and is out of scope.
- **Version:** `<game version>-<yyyymmdd>.<n>`, counted from the git history per server
  (`bin/build.sh`), so a change of a patch is seen as well as a new one.
- **Merger:** Go, standard library only.
- **Site:** the README is its index, so links in it are absolute: they have to work on
  GitHub and on the site.
- **Patches never replace anything.** A patch only adds templates and/or
  families. The run aborts, without writing anything, if:
  - a patch template's AOID already exists in the base or in another patch,
    or twice in the same patch;
  - a family AOID has no template (in the base or any patch);
  - a family AOID is already in a base family or another patch family;
  - a QL is outside 1..500, low QL is above high QL, or an item has not 1 or 2
    steps;
  - a patch template has no `ql` and is in no family (it would never become
    an item);
  - a patch has a top-level key other than `templates`/`families`, a template
    or family has an unknown field (matched exactly, case-sensitive), a name is
    missing or empty, a buff is not an integer or non-empty integer list, or
    the patch adds nothing.
- **Patch format:** the export format, only `templates` and `families` (no
  `version`). Any JSON layout (pretty-printed is fine).

## Published layout

Must stay byte-identical to the existing exports, so that a run without
patches reproduces the base exactly (`TestRoundTrip`):

```
{"version":"18.08.58.03",
"families":[
{"items":[[[85738,1],[21793,199]],[[21793,200]]]},
{"name":"Clan Application Form","items":[[[81757,1]],[[81756,40]],[[81755,201]]]},
...
{"items":[[[306162,1],[306163,1]]]}
],
"templates":{
"21601":{"ql":1,"name":"Ammo: Flamethrower Ammunition","stats":{"0":-2143288317,"30":517,"76":0,"79":32168,"298":0}},
...
"306201":{"ql":250,"name":"Mausser Particle Railgun","types":["Weapon"],"buffs":{"168":50,"276":25,"277":25},"stats":{...},"froob_friendly":false}
}}
```

- One family or template per line; file ends with `}}\n`.
- Families: base order, then patch families in patch file order. Keys `name`
  (if any), `items`.
- Templates: sorted by AOID numerically. Template keys in the order `ql`,
  `name`, `types`, `buffs`, `stats`, `froob_friendly`; stat and buff IDs in
  numeric order. Base templates/families are copied as raw compact JSON and
  never re-encoded. No HTML escaping, UTF-8 as-is.

## Code

- `bin/build.sh`: versions, one merge per server, the lists of items not in
  the game, `SHA256SUMS`.
- `page/`: renders the README as `index.html` (goldmark), in the look of the Recipes site.
- `merger/export.go`: loading the base and patches, per-file checks, compact output.
- `merger/merge.go`: the version and the cross-file checks.
- `merger/main.go`: CLI, writing the files.
- `merger/merge_test.go`: round trip, merge output, every error case.

## Working rules

- After a change of a tool: `cd merger` (or `page`) `&& gofmt -l . && go vet ./... && go test ./...`;
  after any change `VERSION=test bin/build.sh`.
- Code, comments, docs and commit messages in English.
- No commits, all commits are done by a real person.
- Formats, names and interfaces are the maintainer's decisions: propose with a
  recommendation and an example, then wait.

# Items for Nadybot

The item data of [Nadybot](https://github.com/Nadybot/Nadybot) for RK4, RK5 and RK6: an
export of the game client, plus patches with the items it lacks. The bot does not ship the
items, it imports the export of its server from GitHub Pages.

The three servers share the same data. Lost Eden (RK7) publishes its own.

## Download

| Server | Items | Version | Not in the game |
|--------|-------|---------|-----------------|
| RK4 | [rk4-items.json](https://nadybot.github.io/Items/rk4-items.json) | [version](https://nadybot.github.io/Items/rk4-items.json.version) | [rk4-not-in-game.json](https://nadybot.github.io/Items/rk4-not-in-game.json) |
| RK5 | [rk5-items.json](https://nadybot.github.io/Items/rk5-items.json) | [version](https://nadybot.github.io/Items/rk5-items.json.version) | [rk5-not-in-game.json](https://nadybot.github.io/Items/rk5-not-in-game.json) |
| RK6 | [rk6-items.json](https://nadybot.github.io/Items/rk6-items.json) | [version](https://nadybot.github.io/Items/rk6-items.json.version) | [rk6-not-in-game.json](https://nadybot.github.io/Items/rk6-not-in-game.json) |

[SHA256SUMS](https://nadybot.github.io/Items/SHA256SUMS) has the checksums of all files. This page is also at
<https://nadybot.github.io/Items/>, the sources are at <https://github.com/Nadybot/Items>.

## Layout

```text
base.json                the export of the client, never edited by hand
patches/*.json           what we add to it on every server, one file per topic
patches/rk<n>/*.json     what we add on the server with the dimension number n only
not-in-game/all.json     the AOIDs of items that are in the game on no server
not-in-game/rk<n>/*.json more of them, for the server with the dimension number n only
merger/                  the tool that merges the patches into the base
page/                    the tool that renders this README as the page of the site
bin/build.sh             builds the exports and the page into dist/
```

The format of the export is described in Nadybot's
[ItemDataFormat.md](https://github.com/Nadybot/Nadybot/blob/nadybot7/src/Modules/ITEMS_MODULE/docs/ItemDataFormat.md).

## Patches

A patch has the format of the export, but only `templates` and/or `families`:

```json
{
	"templates": {
		"162222": {
			"name": "Programmed Photon Particle Emitter (Shape Soft Armor)",
			"ql": 60,
			"stats": {"0": 1, "30": 1, "79": 144476},
			"froob_friendly": true
		}
	},
	"families": [
		{"name": "Unfinished Summer SMP", "items": [[[157451, 1], [157452, 200]]]}
	]
}
```

Patches only add. The build fails if a patch would replace a template, put a template into
a second family, reference a missing template, use a QL outside 1..500, or contains unknown
keys. See [AGENTS.md](https://github.com/Nadybot/Items/blob/main/AGENTS.md) for the full list.

## Not in the game

The lists in `not-in-game/` are JSON lists of AOIDs. A server gets the ones of `all.json`
and of its own directory. A list can only add: an item that is in the game on one server
belongs in the directories of the others, not in `all.json`.

## Building

```sh
bin/build.sh                # needs git, go and jq
VERSION=test bin/build.sh   # before the data is committed
```

## Publishing

Every push and pull request builds the exports. A push to `main` also publishes them on
GitHub Pages, with this README as the index. The bots look for changes once a day, and
`!itemsupdate` imports them right away.

The version is `<game version>-<yyyymmdd>.<n>`, e.g. `18.08.58-20261231.1`: the UTC day of
the last commit that changed the base, a patch of that server or the merger, and the number
of such commits on that day. Other commits keep the version. The list of items not in the
game has no version, the bots compare its contents.

The repository is licensed [AGPL-3.0-or-later](https://github.com/Nadybot/Items/blob/main/LICENSE).

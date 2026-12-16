# Supplier catalog

The suppliers that Own Everything projects can make parts with or buy from. A project's agent reads `index.json`, picks the suppliers
that match the project (its delivery country, the processes its parts need, and the owner's aims: cost or finish, quantity, local or
worldwide, speed) and installs only those folders into the user's own builder. Nothing else is downloaded.

This repository is the catalog's one home. The builder keeps a copy of it on the user's computer, outside the builder, refreshed on first
use, on demand and once a day: anonymously once the repository is public, with a token while it is private. Every entry is checked before
use; an entry that fails the check is refused with its reason and is not used. The builder ships only a small fallback of its own, for a
fresh install without a network.

## Layout

```
index.json              one line per supplier: id, name, kind, processes, items, based, countries
schema.json             the format of supplier.json
<id>/supplier.json      the manifest: identity and site, processes, materials and thicknesses, delivery countries, buyers,
                        how to quote, file formats, the add-ons below, and every source with the date it was read
<id>/provider.json      add-on for a supplier that makes parts: design rules, stock, PCB rules, delivery and buyer evidence,
                        and how it quotes (its quote block: below)
<id>/shop.json          add-on for a shop: what it sells, delivery, buyers, minimum order, lead time and returns
```

## Add your company by pull request

[CONTRIBUTING.md](CONTRIBUTING.md) has the steps. In short:

1. Make a folder named with your id (lowercase words joined by hyphens) and write `supplier.json` to `schema.json`.
2. Add `provider.json` if you make parts from customer files, and `shop.json` if you sell parts or stock. Copy the structure of an
   existing folder (for example `laserteile4you/`). Every rule, stock gauge, delivery country and buyer policy needs a source: a public
   page of your own site, with the date it was read. Prices are never listed here; buyers quote on your site.
   A `provider.json` also says how you quote, in its `quote` block (see below).
3. Add your line to `index.json`, matching your manifest.
4. Check it with the builder's own validator, the same check your pull request passes: `tools/validate.sh` (it fetches the builder),
   or `python3 <builder>/v10/work/log.py suppliers check <this folder>` with a builder you have.

Keep claims to what your published pages say: a reviewer opens each source. Do not list contacts, staff or private data.

## How a maker quotes: the `quote` block of `provider.json`

```json
"quote": {
  "how": "calculator",
  "login": "required",
  "loginFor": "uploading your own files",
  "driver": "pcbway",
  "evidence": [{"url": "https://www.pcbway.com/rapid-prototyping/cnc-faq.html",
                "says": "You’ll need to signup for an account if you want to upload your own files.", "read": "2026-12-12"}]
}
```

- `how`: `api` (a public price API any buyer may use; one for approved partners only is not), `calculator` (an instant price on
  your site), `login-flow` (the price shows inside a signed-in account), `request` (a quote by request), or `unknown`.
- `login`: whether a buyer needs an account to get a price: `required`, `some` (only some quotes, said in `loginFor`), `none`, or
  `unknown`. Write `unknown` when your pages do not say it.
- `driver`: the builder's quote driver for your site (`pcbway`, `jlccnc`; `mock` in tests), or `null`.
- `evidence`: the sentences of your own pages that say it, each with its address and the date it was read.

The builder prefers makers it can quote now: an API or a calculator, or a login the user saved for one that needs it (Settings,
LOGINS: the secret stays in the user's system keychain, and a login is used for quotes only, never to order or pay). The validator
refuses a `provider.json` without this block, a sentence from another site, and a driver the builder does not have. Your `driver`
never decides where a saved login goes: the builder hands a login only to the driver it fixes for that maker itself (for now
PCBWay's), from that driver's own file.

## Suppliers a user adds

A supplier a user asks their agent to add (Manufacturing's Add supplier) is written in this format into that user's local data, not
here, and passes the same check. It can be proposed to this catalog by pull request once its sources are confirmed.

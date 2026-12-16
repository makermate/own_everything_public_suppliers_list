# Contributing a supplier

Suppliers add and change their own entry by pull request. One pull request per supplier keeps the review short.

## What an entry is

One folder named with your id (lowercase words joined by hyphens, for example `kiez-laser`), holding:

- `supplier.json`: your manifest, written to `schema.json`.
- `provider.json`, if you make parts from customer files: your design rules, stock, delivery regions and buyer terms, and how you quote
  (the `quote` block in [README.md](README.md)).
- `shop.json`, if you sell parts or stock: what you sell, where you deliver, who may buy, minimum order, lead time and returns.

Then one line for you in `index.json`, matching your manifest (id, name, kind, processes, items, based, countries).

## The rules a reviewer checks

- Every fact comes from a public page of your own site, listed with its address and the date it was read. A sentence from a forum, a
  marketplace or another company's site is refused.
- No prices: buyers get them from your site.
- No contacts, staff names or private data.
- Write `unknown` where your pages do not say something. A guess is refused.
- Change only your own folder and your own line in `index.json`.

## Check it before you open the pull request

The check is the Own Everything builder's own validator, the same one each builder runs on every entry before using it:

```sh
tools/validate.sh                      # fetches the builder into a temporary folder, then checks this folder
tools/validate.sh /path/to/builder     # or uses a builder you already have
```

Either way it runs `python3 <builder>/v10/work/log.py suppliers check <this folder>`. It prints `catalog valid: N suppliers`, or one line
per problem: the supplier's id and what is wrong. Fix each one and run it again.

A pull request passes the same check in `ci/validate.yml` once the catalog's owner turns that workflow on.

## After the merge

Each builder picks up the change at its next refresh (once a day, or at once with `python3 v10/work/log.py suppliers refresh`). An entry
that fails the check there is refused with its reason and not used; the builder's status (`log.py suppliers status`) names it.

# Export Trade Desk

A shared workspace for an export trading business: find buyers and suppliers, match demand to supply, quote by Incoterm, track every deal step by step through its documents, and see where the world buys and sells each product.

It is a single page (`trade-desk.html`) built as a [claude.ai Artifact](https://claude.ai). It stores its data in the artifact's shared database and calls the viewer's own Clay, Apollo.io and HubSpot connectors. It does **not** run as a plain static web page: the database, user and connector features need the claude.ai runtime (`window.claude`).

## What it does

| Area | What you get |
| --- | --- |
| Dashboard | Summary cards, KPIs from your own records, live HubSpot numbers, and a **world map** (market demand by product, your buyers, your deal routes) |
| Directory | Buyers and sellers with demand and supply in tonnes, verification checklist, requirements, deal history, repeat-buyer badge, assigned team member, filters |
| Find buyers & sellers | Company search through Clay and Apollo.io by product and country, products read from each company's profile, people search for decision makers |
| Deal room | Buyer and seller matching by product and tonnage, Incoterm quote builder, CBM and container calculator |
| Deals & targets | Quotes and deals with margin, payment terms and risk, a yearly target with pace line, weekly numbers |
| Documents | Each deal is a sequence of steps from inquiry to refund. The papers at each step depend on the Incoterm, payment terms, transport mode and product. Hold reasons, LC deadlines, refund match check |
| Compliance | IEC, GST, LUT, AD code, ICEGATE, RCMC, FSSAI with expiry reminders |
| Portals | Official government and trade sites for each step, linked from the steps they relate to |
| Lists | Admin-managed dropdown lists: products with HS codes, ports, roles, countries, hold reasons, error codes |

Two views: **Admin** (people with Editor access in the claude.ai Share menu) and **Team member** (Contributor). Costs and margins are stored in a separate collection that only admins can read.

## Files

| Path | Purpose |
| --- | --- |
| `trade-desk.html` | The whole app |
| `artifact.manifest.json` | The capabilities and database access rules the artifact is published with |
| `tools/serve.js` | Local preview server. `?shim=2` loads an in-memory database with sample buyers, sellers and deals |
| `tools/comtrade.js` | Downloads import and export values per product from the free UN Comtrade preview service |
| `tools/make-trade-js.js` | Turns that download into the `TRADE` data block inside the page |
| `tools/build-geo.js`, `tools/make-names.js` | Turn world-boundary data into the compact map paths inside the page |

## Preview locally

```
node tools/serve.js . 8765
```

Open `http://localhost:8765/?shim=2#kpis`. Connectors and sign-in are not available locally, so the sample data is fake and only used for testing.

## Publishing

Publish `trade-desk.html` as a claude.ai Artifact with the capabilities in `artifact.manifest.json` (database with the access rules shown there, user profile scope, downloads, sample, assets, and the three connectors).

## Data and sources

- **Trade figures on the map** are real: UN Comtrade, calendar year 2023, import and export values in US dollars as each country reported them. Source tools are in `tools/`. Rice figures cover all milled rice (HS 100630); basmati cannot be separated at this level. The figures are a snapshot and need refreshing each year.
- **World map shapes:** Natural Earth via the `world-atlas` 110m dataset (public domain), simplified and projected with Natural Earth 1.
- **Portal links** point to official sites and were checked for reachability when added. Government sites change addresses, so re-check them.
- **Company records** come from Clay and Apollo.io searches run by each person. The product tags are read from company profile text, so confirm what a company really trades before contacting it.
- **Document lists** follow common export practice. A contract or letter of credit always decides the exact papers. Confirm rules and time limits with a customs broker or CA.

## Refreshing the trade data

```
node tools/comtrade.js out/comtrade.json
node tools/make-names.js geo.js out/map-names.json
node tools/make-trade-js.js out/comtrade.json out/map-names.json out/trade-block.js
```

Then replace the `const TRADE=...` line in `trade-desk.html` with the generated block. The service is rate limited, so the download takes several minutes.

## Status

Built and tested interactively with sample data in a local browser. Not audited for security. No licence has been chosen.

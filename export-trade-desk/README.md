# Export Trade Desk

A shared workspace for an export trading business: find buyers and suppliers, match demand to supply, quote by Incoterm, track every deal step by step through its documents, and see where the world buys and sells each product.

It is a single page (`trade-desk.html`) built as a [claude.ai Artifact](https://claude.ai). It stores its data in the artifact's shared database and calls the viewer's own Clay, Apollo.io and HubSpot connectors. It does **not** run as a plain static web page: the database, user and connector features need the claude.ai runtime (`window.claude`).

## What it does

| Area | What you get |
| --- | --- |
| Guidance and motion | A "Start here" row on the Dashboard, a one-line tip on every page (hide or show with the ? button), pages that fade in, cards that lift on hover and numbers that count up. Animation is switched off for people whose device asks for reduced motion |
| Today | A daily work list: quick add of one or many leads, due follow-ups and new leads in one queue, one-click email text from the templates, replied or snooze or not-interested buttons, a daily target counter (default 20) and, for admins, leads worked per person |
| Quote and deal shortcuts | Make a quote straight from a lead, duplicate a deal for a repeat order, and download all documents of a deal in one click |
| Dashboard | Summary cards, KPIs from your own records, live HubSpot numbers, and a **world map** (market demand by product, your buyers, your deal routes) |
| Trade profile | Detects your country from the device time zone and language, lets you pick your state (India), and shows what that country sells and buys (real UN figures by product group), which of your tracked products it is strong in, and where to sell each product |
| Catalogs | Builds a branded catalogue from a seller's Directory record: products, specs, packaging, photos (up to 4 per product), customer reviews and a price pulled from the Deal room. The supplier's name is hidden by default. Downloads as PowerPoint or PDF and records what was sent to which buyer |
| Agreed terms and documents | Each deal's document panel has an Agreed terms sheet (buyer details, product, price, Incoterm, ports, payment, inspection, certificates, how and when it was agreed, locked with an amendments log) and downloads a proforma invoice, sales contract, commercial invoice, packing list and terms sheet as PDF, filled from that sheet and the Company profile. Costs and margins never appear in them |
| Colour themes | Six palettes (Indigo and saffron by default, Emerald, Saffron, Rose, Graphite, original Ocean teal) with Auto, Light or Dark, chosen at the bottom of the left menu and remembered on the device |
| Price calculator | Quantity in MT, kg, quintal, lb, US ton, carton, bag, piece, dozen, pair, set, litre, sq m, metre, box, pallet or container. For weight units it also shows the price per MT. Export price (cost, packing, transport, CHA, RoDTEP and drawback, margin, exchange rate to FOB, CFR and CIF per MT) and import landed cost (CIF, 1% landing charges, duty, surcharge, IGST, clearing, selling price). Duty and incentive rates are entered by the user |
| Process guide | Opens on Our deal flow (who does what): 23 steps with Team member or Admin, the page to use and rough app minutes, plus the export, import and trading flows. Step-by-step export, import and our own buy-and-sell trading flow, with the papers and where each step is done |
| EXIM licences | Tracks licences beyond the core registrations (RCMC, commodity boards, FSSAI, import authorisation, quarantine, product approvals, ECGC, AEO, DSC) with status, number, validity and certificate, and warns before expiry |
| Document locker | Shared folders for licences, certificates, contracts, shipping and bank papers, with search, links to companies and expiry warnings |
| Email templates | Twelve ready emails (introduction, follow-up, quotation, sample, terms confirmation, advance, shipment, documents, reminder, thanks, supplier enquiry) that fill from a deal or company |
| Incoterms 2020 | All eleven terms side by side (risk transfer, who clears export, pays freight, insures and clears import), a sea-only or any-transport filter, and a "which term fits this deal?" helper |
| HS code finder | Search by product, code or chapter across your product list, the map products and the HS chapters, with links to tariff sites to confirm duty |
| Company profile | Admin-only page for the legal name, address, GSTIN, IEC, AD code, bank details, signatory, logo and standard contract clauses that print on every document and catalog |
| Team | Admins see each person's leads, quotes, deals won, sales value, unpaid amounts and progress against a monthly target they set, with a leaderboard. Employees see only their own numbers and target |
| Directory | Buyers and sellers with demand and supply in tonnes, verification checklist, requirements, deal history, repeat-buyer badge, assigned team member, filters |
| Find buyers & sellers | Company search through Clay and Apollo.io by product and country, products read from each company's profile, people search for decision makers |
| Deal room | Buyer and seller matching by product and tonnage, Incoterm quote builder, CBM and container calculator |
| Deals & targets | Quotes and deals with margin, payment terms and risk, a yearly target with pace line, weekly numbers |
| Documents | Each deal is a sequence of steps from inquiry to refund. The papers at each step depend on the Incoterm, payment terms, transport mode and product. Hold reasons, LC deadlines, refund match check |
| Compliance | IEC, GST, LUT, AD code, ICEGATE, RCMC, FSSAI with expiry reminders |
| Portals | Official government and trade sites for each step, linked from the steps they relate to, plus a clearly labelled group of paid or freemium tools (Volza, Export Genius, Kompass, Freightos, Apollo.io) |
| Lists | Admin-managed dropdown lists: products with HS codes, ports, roles, countries, hold reasons, error codes |

Two views: **Admin** (people with Editor access in the claude.ai Share menu) and **Team member** (Contributor). Costs and margins are stored in a separate collection that only admins can read. Team targets and roles are stored in `plan/team`, which only admins can write.

## Files

| Path | Purpose |
| --- | --- |
| `trade-desk.html` | The whole app |
| `artifact.manifest.json` | The capabilities and database access rules the artifact is published with |
| `tools/serve.js` | Local preview server. `?shim=2` loads an in-memory database with sample buyers, sellers and deals |
| `tools/comtrade.js` | Downloads import and export values per product from the free UN Comtrade preview service |
| `tools/make-trade-js.js` | Turns that download into the `TRADE` data block inside the page |
| `tools/country-profiles.js`, `tools/make-profiles-js.js` | Download each country's export and import mix by HS chapter from UN Comtrade and turn it into the `ISO2` and `PROFILES` data blocks |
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
- **Generated documents and catalogs:** the contract wording and layouts are a practical starting point, not legal advice; have a lawyer or CA review them. PDFs use a standard Latin font, so buyer names in other scripts may not print. PDF and PowerPoint export load jsPDF 2.5.1 (cdnjs) and PptxGenJS 3.12.0 (jsDelivr) on first use. Only use seller photos and customer reviews you have permission to share.
- **Trade profile page:** country export and import mixes are real UN Comtrade figures (2023, by HS chapter) for about 34 countries; other countries show only the 26 tracked products. The country is detected from the device time zone and language, not from GPS or IP address, which claude.ai pages cannot use. The state strengths listed for about 16 Indian states are general knowledge, not official statistics.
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

Then replace the `const TRADE=...` line in `trade-desk.html` with the generated block.

Country profiles for the Trade profile page:

```
node tools/country-profiles.js Reporters.json out/map-names.json out/profiles.json "AE,SA,US,GB"
node tools/make-profiles-js.js out/profiles.json Reporters.json out/map-names.json out/profiles-block.js
```

`Reporters.json` is the UN Comtrade reporter list (`https://comtradeapi.un.org/files/v1/app/reference/Reporters.json`). Replace the `const ISO2=...` and `const PROFILES=...` lines in `trade-desk.html` with the generated block. Some countries have not reported the latest year and return nothing; the page then says their mix is not loaded. The service is rate limited, so the download takes several minutes.

## Status

Built and tested interactively with sample data in a local browser. Not audited for security. No licence has been chosen.

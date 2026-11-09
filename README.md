# Be On Trip

A marketplace for unsold travel inventory in India: secret-name hotel deals, villas and stays, empty-return cabs, tour packages and activities. This repository holds the demo site, the design files and the planning workbooks. The real software is not built yet.

## What is here
| Path | What it is |
|---|---|
| `be-on-trip.html` | Demo website: search, filters, map, member sign-in, deals. Open it through a local server (see below), because it loads `img/` |
| `img/` | Sample photos, for the demo only. Replace with our own photos before launch |
| `be-on-trip-crm.html` | Admin, lister and traveller CRM prototype with a support-ticket tracker |
| `be-on-trip-business-plan.html` | Business plan |
| `design/app-screens/` | Mobile app screens (`.dc.html` files, one per screen) |
| `design/logo/` | Wordmark, monogram and combination logo boards |
| `be-on-trip-monogram.svg` | Monogram |
| `Be-On-Trip-Project-Plan.xlsx` | 52-week plan, milestones, team, risks |
| `Be-On-Trip-12-Month-Forecast.xlsx` | 12-month forecast |
| `tools/` | Scripts that build the workbooks, and a small local server |

## Run the demo site
```powershell
powershell -ExecutionPolicy Bypass -File tools/serve.ps1 -Root .
```
Then open http://localhost:8765/be-on-trip.html

## Rules the software must follow
- **Cancellation:** free within 24 hours of booking, only if check-in is more than 72 hours away. Max 2 free cancels per person every 90 days, tracked by phone, UPI ID and device. Last-minute deals are final once the name is shown.
- **Check-in guarantee:** if the hotel can't honour the booking, full refund plus ₹500.
- **Problem swap only:** no change-of-mind swaps. A swap needs a reason and a photo, goes to another hotel in the same 3-hotel shortlist, and happens once per booking.
- **Pay ₹499 now, rest at hotel:** only when check-in is more than 72 hours away, one open part-paid booking per person. The ₹499 is kept on a no-show.
- **Hidden hotel names:** the name is revealed by the server only after payment. Show the rating as a band (for example 4.3–4.5), the review count as "1,000+", interior photos only, and an area circle instead of a map pin.
- **All-in prices:** GST included, no fees added at checkout.
- **Payments:** Razorpay Route splits money between us and listers. We do not hold lister money.
- **Legal:** do not build secret-name checkout until the lawyer confirms the selling model.

## Working together
- Work on a branch and open a pull request into `main`. Do not push straight to `main`.
- Never commit passwords, API keys or `.env` files.
- The full developer specification is in the Claude Docs file "Be On Trip: Marketplace Developer Specification" (ask the founder for access).

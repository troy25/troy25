# Be On Trip: instructions for Claude

## How to answer
- Keep messages short: 2 to 5 lines. Add one table only when it makes the answer clearer.
- Do not recap what you just did. Say what changed, what is unverified, and one next step.
- Use plain words. Use ₹, lakh and crore.
- Never invent facts, numbers, laws, names or contact details. Give a source for anything looked up. Label assumptions as assumptions.
- Ask the owner only about decisions that are theirs (money, legal choices, scope). Otherwise pick a sensible default and say which.
- Before saying something is done, check it: run it, read it back, or say it was not checked.

## What this project is
Be On Trip is an Indian marketplace for unsold travel inventory. The lead product is the secret hotel deal: stars, area, rating band and room photos are shown, and the hotel name is revealed only after the hotel confirms. Year 1 is hotels in Goa plus one more city, then villas and cabs, then packages and activities. Flights, buses and international are year 2.

## Rules that must never be broken
The full list is in the skill `beontrip-rules` (`.claude/skills/beontrip-rules/SKILL.md`). Read it before editing any spec, screen, page, form or reply. In short:
- No hotel name, exact rating, exact map pin or phone number before the hotel has confirmed.
- No free swap. Problem swap only.
- Prices are all-in: GST included, no fees added.
- Do not claim anything is legally approved. The lawyer and CA answers are pending.
- Do not spend or promise spending beyond the staged plan.

## Where things are
- Developer spec (the source of truth): https://claude.ai/artifact/MNw6BBiQqeVAbbNeH5bvHv. Its first section, "What changed", wins over older text.
- Project documentation: https://claude.ai/artifact/QUpjpPD6q2AMeaXBFntmuV
- Website demo `be-on-trip.html`, CRM `be-on-trip-crm.html`, forms `be-on-trip-forms.html`, app screens in `design/app-screens/`, investor deck in `design/investor-deck/`.
- Plan and forecast workbooks: `Be-On-Trip-Project-Plan.xlsx`, `Be-On-Trip-12-Month-Forecast.xlsx`.
- AI assistant files: `assistant/` (system prompt, tools, tests).

## Working rules
- Edit the existing files. Do not create new documents unless asked.
- After a change to a published page or doc, say which link changed.
- Brand: peacock #0C6660, marigold #E39B12, deep teal #0E2A28, mist #F2F5F3. Fonts: Bricolage Grotesque, Hind, IBM Plex Mono.
- Do not enter or ask for real PAN, GST, bank or ID numbers.
- Do not send messages, make payments or contact anyone on the owner's behalf without asking.

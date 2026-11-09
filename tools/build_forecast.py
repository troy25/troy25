import sys
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.worksheet.datavalidation import DataValidation
from openpyxl.comments import Comment
from openpyxl.utils import get_column_letter as L

out = sys.argv[1]
wb = Workbook()
F = "Arial"
BLUE = Font(name=F, color="0000FF")
BLACK = Font(name=F)
GREEN = Font(name=F, color="008000")
BOLD = Font(name=F, bold=True)
TITLE = Font(name=F, bold=True, size=14)
HDR = Font(name=F, bold=True, color="FFFFFF")
HFILL = PatternFill("solid", fgColor="0C6660")
SFILL = PatternFill("solid", fgColor="DCEDEA")
YEL = PatternFill("solid", fgColor="FFFF00")
TOP = Border(top=Side(style="thin"))
INR = '"₹"#,##0;("₹"#,##0);-'
NUM = '#,##0;(#,##0);-'
NUM1 = '#,##0.0;(#,##0.0);-'
PCT = '0.0%;(0.0%);-'

# ---------------- Assumptions ----------------
A = wb.active
A.title = "Assumptions"
A["A1"] = "Be On Trip – 12-Month Forecast Assumptions"; A["A1"].font = TITLE
A["A3"] = "Scenario (choose Lean or Standard)"; A["A3"].font = BOLD
A["B3"] = "Lean"; A["B3"].font = BLUE; A["B3"].fill = YEL
dv = DataValidation(type="list", formula1='"Lean,Standard"', allow_blank=False)
A.add_data_validation(dv); dv.add("B3")
A["A4"] = "How to use: change blue cells only. Yellow = key choice. Column D shows the value used for the selected scenario. All figures are estimates (late-2025 India market rates) – replace with real quotes."
A["A4"].font = Font(name=F, italic=True, color="555555")

rows = {}
r = 6
def header(text):
    global r
    for c, t in enumerate([text, "Lean", "Standard", "Used", "Notes / source"], 1):
        cell = A.cell(row=r, column=c, value=t); cell.font = HDR; cell.fill = HFILL
    r += 1

def item(key, label, lean, std, fmt, note):
    global r
    A.cell(row=r, column=1, value=label).font = BLACK
    for c, v in ((2, lean), (3, std)):
        cell = A.cell(row=r, column=c, value=v); cell.font = BLUE; cell.number_format = fmt
    d = A.cell(row=r, column=4, value=f'=IF($B$3="Lean",B{r},C{r})'); d.font = BLACK; d.number_format = fmt
    A.cell(row=r, column=5, value=note).font = Font(name=F, color="555555")
    rows[key] = r; r += 1

header("Bookings & pricing")
item("bpd", "Bookings per day in month 1", 3, 8, NUM1, "Assumption; WhatsApp + ads launch in 1–2 cities")
item("growth", "Monthly growth in bookings", 0.25, 0.30, PCT, "Assumption; early-stage growth, slows in reality")
item("days", "Days per month", 30, 30, NUM, "Simplification")
item("rate", "Average room rate per night incl. GST (₹)", 2400, 2400, INR, "Assumption; budget–midscale focus")
item("nights", "Average nights per booking", 1.6, 1.6, NUM1, "Assumption; weekend-heavy")
item("roomgst", "GST on room (rooms ≤ ₹7,500/night)", 0.05, 0.05, PCT, "Rate after Sept 2025 GST revision – verify with CA")
item("margin", "Your margin on room price (excl. room GST)", 0.13, 0.13, PCT, "Markup over supplier net rate")
item("svcgst", "GST on your margin (included in margin)", 0.18, 0.18, PCT, "Service GST – verify treatment with CA")
item("pgfee", "Payment gateway fee (% of booking value)", 0.018, 0.018, PCT, "Typical Razorpay/Cashfree blended rate")
item("reserve", "Refund / swap / check-in guarantee reserve", 0.025, 0.025, PCT, "Money set aside per booking")
r += 1
header("Extra income")
item("addon", "Add-on income per booking (₹)", 30, 50, INR, "Cabs, early check-in, insurance commission")
item("addonstart", "Add-ons start in month", 4, 3, NUM, "")
item("memprice", "Membership price per year incl. GST (₹)", 499, 499, INR, "Charged upfront")
item("memjoin", "Share of bookings that buy membership", 0.05, 0.06, PCT, "Assumption")
item("memstart", "Membership starts in month", 4, 4, NUM, "")
r += 1
header("Monthly fixed costs (₹)")
fixed = [
    ("c_host", "Hosting, domain, email, software", 10000, 30000),
    ("c_wa", "WhatsApp messages + provider fee", 5000, 30000),
    ("c_founder", "Founder salaries", 0, 150000),
    ("c_support", "Customer support team", 25000, 75000),
    ("c_dev", "Developer", 40000, 110000),
    ("c_mktexec", "Marketing executive", 0, 40000),
    ("c_ca", "CA / accountant (GST, TCS, TDS returns)", 10000, 25000),
    ("c_misc", "Office, travel, other", 10000, 50000),
    ("c_ads", "Marketing spend (ads, influencers, referral credits)", 125000, 450000),
]
for k, lab, a, b in fixed:
    item(k, lab, a, b, INR, "Estimate")
r += 1
header("One-time setup costs (₹)")
setup = [
    ("s_co", "Company setup, GST, startup registration", 15000, 30000),
    ("s_tm", "Trademark 'Be On Trip'", 10000, 30000),
    ("s_legal", "Legal: terms, privacy, hotel contract", 25000, 75000),
    ("s_brand", "Branding", 30000, 150000),
    ("s_tech", "Website + booking system", 200000, 1150000),
    ("s_bot", "WhatsApp booking bot", 50000, 250000),
    ("s_dep", "Supplier security deposit", 100000, 400000),
    ("s_pre", "Pre-launch marketing", 100000, 300000),
]
for k, lab, a, b in setup:
    item(k, lab, a, b, INR, "Estimate")
tr = r
A.cell(row=r, column=1, value="Total setup").font = BOLD
for c in (2, 3, 4):
    cl = L(c)
    cell = A.cell(row=r, column=c, value=f"=SUM({cl}{rows['s_co']}:{cl}{rows['s_pre']})")
    cell.font = BOLD; cell.number_format = INR; cell.border = TOP
rows["s_total"] = r; r += 2
header("Funding")
item("funding", "Capital put in at start (₹)", 4000000, 15000000, INR, "Founders / angels / seed grant")

A.column_dimensions["A"].width = 52
for c in "BCD": A.column_dimensions[c].width = 16
A.column_dimensions["E"].width = 50
A["A4"].alignment = Alignment(wrap_text=True, vertical="top")
A.merge_cells("A4:E4"); A.row_dimensions[4].height = 32
A.freeze_panes = "A6"

def AS(key):
    return f"Assumptions!$D${rows[key]}"

# ---------------- Forecast ----------------
W = wb.create_sheet("Forecast")
W["A1"] = "Be On Trip – 12-Month Forecast (₹)"; W["A1"].font = TITLE
W["A2"] = '="Scenario: "&Assumptions!$B$3'; W["A2"].font = GREEN
cols = list(range(2, 15))  # B..N = month 0..12
W.cell(row=3, column=1, value="Month").font = HDR; W.cell(row=3, column=1).fill = HFILL
W.cell(row=4, column=1, value="Month number").font = BLACK
for i, c in enumerate(cols):
    h = W.cell(row=3, column=c, value="Setup" if i == 0 else f"M{i}")
    h.font = HDR; h.fill = HFILL; h.alignment = Alignment(horizontal="center")
    W.cell(row=4, column=c, value=i).font = BLUE

fr = {}
cur = 6
def section(t):
    global cur
    cell = W.cell(row=cur, column=1, value=t); cell.font = BOLD
    for c in range(1, 15): W.cell(row=cur, column=c).fill = SFILL
    cur += 1

def line(key, label, f0, fn, fmt, bold=False, top=False):
    """f0: formula/value for month 0 (or None); fn: function(col_letter, prev_letter) -> formula"""
    global cur
    W.cell(row=cur, column=1, value=label).font = BOLD if bold else BLACK
    for i, c in enumerate(cols):
        cl = L(c); pl = L(c - 1)
        v = f0 if i == 0 else fn(cl, pl)
        if v is None: v = 0
        cell = W.cell(row=cur, column=c, value=v)
        cell.number_format = fmt
        is_link = isinstance(v, str) and "Assumptions!" in v and v.count("!") >= 1 and v.replace(" ", "").startswith("=Assumptions!")
        cell.font = Font(name=F, bold=bold, color="008000" if is_link else "000000")
        if top: cell.border = TOP
    fr[key] = cur; cur += 1

R = lambda k: fr[k]
section("Bookings")
line("bpd", "Bookings per day", None,
     lambda c, p: f"={AS('bpd')}" if c == "C" else f"={p}{R('bpd')}*(1+{AS('growth')})", NUM1)
line("bk", "Bookings per month", None, lambda c, p: f"={c}{R('bpd')}*{AS('days')}", NUM)
line("gmv", "Booking value incl. room GST", None, lambda c, p: f"={c}{R('bk')}*{AS('rate')}*{AS('nights')}", INR)
line("gmvx", "Booking value excl. room GST", None, lambda c, p: f"={c}{R('gmv')}/(1+{AS('roomgst')})", INR)
cur += 1
section("Income per month")
line("mg", "Gross margin on rooms", None, lambda c, p: f"={c}{R('gmvx')}*{AS('margin')}", INR)
line("gst", "Less: GST on margin", None, lambda c, p: f"=-{c}{R('mg')}*{AS('svcgst')}/(1+{AS('svcgst')})", INR)
line("pg", "Less: payment gateway fees", None, lambda c, p: f"=-{c}{R('gmv')}*{AS('pgfee')}", INR)
line("rs", "Less: refund / swap reserve", None, lambda c, p: f"=-{c}{R('gmv')}*{AS('reserve')}", INR)
line("ad", "Add-on income", None, lambda c, p: f"=IF({c}$4>={AS('addonstart')},{c}{R('bk')}*{AS('addon')},0)", INR)
line("mem", "Membership income (excl. GST)", None,
     lambda c, p: f"=IF({c}$4>={AS('memstart')},{c}{R('bk')}*{AS('memjoin')}*{AS('memprice')}/(1+{AS('svcgst')}),0)", INR)
line("ctb", "Contribution (income after per-booking costs)", None,
     lambda c, p: f"=SUM({c}{R('mg')}:{c}{R('mem')})", INR, bold=True, top=True)
line("cpb", "Contribution per booking", None,
     lambda c, p: f"=IFERROR({c}{R('ctb')}/{c}{R('bk')},0)", INR)
cur += 1
section("Fixed costs per month")
for k, lab, _, _ in fixed:
    line(k, lab, None, lambda c, p, k=k: f"={AS(k)}", INR)
line("fx", "Total fixed costs", None,
     lambda c, p: f"=SUM({c}{R(fixed[0][0])}:{c}{R(fixed[-1][0])})", INR, bold=True, top=True)
cur += 1
section("Profit and cash")
line("op", "Operating profit / (loss)", None, lambda c, p: f"={c}{R('ctb')}-{c}{R('fx')}", INR, bold=True)
line("be", "Break-even bookings per month", None,
     lambda c, p: f"=IFERROR({c}{R('fx')}/{c}{R('cpb')},0)", NUM)
line("prof", "Profitable this month? (1 = yes)", None, lambda c, p: f"=IF({c}{R('op')}>0,1,0)", NUM)
line("su", "Setup costs", f"=-{AS('s_total')}", lambda c, p: 0, INR)
line("fund", "Capital put in", f"={AS('funding')}", lambda c, p: 0, INR)
line("ncf", "Net cash flow", f"=B{R('su')}+B{R('fund')}",
     lambda c, p: f"={c}{R('op')}+{c}{R('su')}+{c}{R('fund')}", INR, bold=True, top=True)
line("cash", "Cash in bank (end of month)", f"=B{R('ncf')}",
     lambda c, p: f"={p}{R('cash')}+{c}{R('ncf')}", INR, bold=True)
line("burn", "Cumulative spend before funding", f"=B{R('su')}",
     lambda c, p: f"={p}{R('burn')}+{c}{R('op')}+{c}{R('su')}", INR)
# month-0 cells for operating rows are zero values written above; fix bookings rows blank -> 0 is fine

W.column_dimensions["A"].width = 50
for c in cols: W.column_dimensions[L(c)].width = 13
W.freeze_panes = "B5"

# ---------------- Summary ----------------
S = wb.create_sheet("Summary", 0)
S["A1"] = "Be On Trip – Year 1 Summary"; S["A1"].font = TITLE
S["A2"] = '="Scenario: "&Assumptions!$B$3&"  (change on the Assumptions sheet)"'; S["A2"].font = GREEN
fc = "Forecast!$C${r}:$N${r}"
items = [
    ("Total bookings (year 1)", f"=SUM({fc.format(r=R('bk'))})", NUM),
    ("Total booking value incl. GST", f"=SUM({fc.format(r=R('gmv'))})", INR),
    ("Total contribution", f"=SUM({fc.format(r=R('ctb'))})", INR),
    ("Total fixed costs", f"=SUM({fc.format(r=R('fx'))})", INR),
    ("Operating profit / (loss), year 1", f"=SUM({fc.format(r=R('op'))})", INR),
    ("One-time setup costs", f"=Assumptions!$D${rows['s_total']}", INR),
    ("Bookings per day in month 12", f"=Forecast!$N${R('bpd')}", NUM1),
    ("Contribution per booking (month 12)", f"=Forecast!$N${R('cpb')}", INR),
    ("Break-even bookings per month (month 12)", f"=Forecast!$N${R('be')}", NUM),
    ("First profitable month", f'=IFERROR(INDEX(Forecast!$C$3:$N$3,MATCH(1,Forecast!$C${R("prof")}:$N${R("prof")},0)),"Not in year 1")', "@"),
    ("Most cash needed (peak spend before funding)", f"=-MIN(Forecast!$B${R('burn')}:$N${R('burn')})", INR),
    ("Capital put in", f"=Assumptions!$D${rows['funding']}", INR),
    ("Lowest cash balance in year 1", f"=MIN(Forecast!$B${R('cash')}:$N${R('cash')})", INR),
    ("Cash in bank at end of month 12", f"=Forecast!$N${R('cash')}", INR),
]
S["A4"] = "Measure"; S["B4"] = "Value"
for c in ("A4", "B4"): S[c].font = HDR; S[c].fill = HFILL
for i, (lab, f, fmt) in enumerate(items, 5):
    S.cell(row=i, column=1, value=lab).font = BLACK
    cell = S.cell(row=i, column=2, value=f); cell.font = GREEN; cell.number_format = fmt
    cell.alignment = Alignment(horizontal="right")
n = 5 + len(items) + 1
S.cell(row=n, column=1, value=f'=IF(B{5+len(items)-2}<0,"Warning: cash goes negative – raise more capital or cut costs.","Cash stays positive through year 1 with this capital.")').font = BOLD
S.cell(row=n + 2, column=1, value="Notes").font = BOLD
notes = [
    "All numbers are planning estimates, not quotes. Replace blue cells on the Assumptions sheet with real figures.",
    "Tax rates (room GST 5%, service GST 18%) reflect rules as of late 2025 – confirm with a chartered accountant.",
    "TCS (0.5%) and TDS (0.1%) collected from hotels are pass-through and not shown as costs.",
    "Membership income is counted when paid (upfront), not spread over the year.",
]
for j, t in enumerate(notes):
    S.cell(row=n + 3 + j, column=1, value="• " + t).font = Font(name=F, color="555555")
S.column_dimensions["A"].width = 52; S.column_dimensions["B"].width = 20

for ws in wb.worksheets:
    for row in ws.iter_rows():
        for cell in row:
            if cell.font and cell.font.name != F:
                f0 = cell.font
                cell.font = Font(name=F, bold=f0.bold, italic=f0.italic, color=f0.color, size=f0.size)
wb.save(out)
print("saved", out)

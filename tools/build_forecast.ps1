param([string]$Out)
$ErrorActionPreference = "Stop"
$Rs = [string][char]0x20B9
$INR = '"' + $Rs + '"#,##0;("' + $Rs + '"#,##0);-'
$NUM = '#,##0;(#,##0);-'
$NUM1 = '#,##0.0;(#,##0.0);-'
$PCT = '0.0%;(0.0%);-'
$BLUE = 16711680; $GREEN = 32768; $BLACK = 0; $GREY = 5592405
$YEL = 65535; $HFILL = 6317580; $SFILL = 15396316; $WHITE = 16777215

function CL([int]$n) { [string][char](64 + $n) }

$xl = New-Object -ComObject Excel.Application
$xl.Visible = $false; $xl.DisplayAlerts = $false
$wb = $xl.Workbooks.Add()
while ($wb.Worksheets.Count -lt 3) { [void]$wb.Worksheets.Add() }
$S = $wb.Worksheets.Item(1); $S.Name = "Summary"
$A = $wb.Worksheets.Item(2); $A.Name = "Assumptions"
$W = $wb.Worksheets.Item(3); $W.Name = "Forecast"
foreach ($ws in @($S, $A, $W)) { $ws.Cells.Font.Name = "Arial"; $ws.Cells.Font.Size = 10 }

function Put($ws, [int]$r, [int]$c, $v, $fmt = $null, $color = 0, $bold = $false) {
  $cell = $ws.Cells.Item($r, $c)
  try {
    if ($v -is [string] -and $v.StartsWith("=")) { $cell.Formula = [string]$v }
    elseif ($v -is [string]) { $cell.Value2 = [string]$v }
    else { $cell.Formula = [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, "{0}", $v) }
  } catch { throw "Put failed at $($ws.Name) r$r c$c type=$($v.GetType().FullName) v=$v :: $($_.Exception.Message)" }
  if ($fmt) { $cell.NumberFormat = $fmt }
  $cell.Font.Color = $color; $cell.Font.Bold = $bold
  return $cell
}
function Hdr($ws, [int]$r, [int]$c, $t) {
  $cell = Put $ws $r $c $t $null $WHITE $true
  $cell.Interior.Color = $HFILL
}

# ---------------- Assumptions ----------------
$c = Put $A 1 1 "Be On Trip - 12-Month Forecast Assumptions" $null 0 $true; $c.Font.Size = 14
[void](Put $A 3 1 "Scenario (choose Lean or Standard)" $null 0 $true)
$c = Put $A 3 2 "Lean" $null $BLUE; $c.Interior.Color = $YEL
[void]$A.Range("B3").Validation.Add(3, 1, 1, "Lean,Standard")
$c = Put $A 4 1 "How to use: change blue cells only. Yellow = key choice. Column D shows the value used for the selected scenario. All figures are estimates (late-2025 India market rates) - replace with real quotes." $null $GREY
$c.Font.Italic = $true
$rows = @{}
$script:r = 6
function Header($t) {
  $i = 1
  foreach ($h in @($t, "Lean", "Standard", "Used", "Notes / source")) { Hdr $A $script:r $i $h; $i++ }
  $script:r++
}
function Item($key, $label, $lean, $std, $fmt, $note) {
  $rr = $script:r
  [void](Put $A $rr 1 $label)
  [void](Put $A $rr 2 $lean $fmt $BLUE)
  [void](Put $A $rr 3 $std $fmt $BLUE)
  [void](Put $A $rr 4 "=IF(`$B`$3=""Lean"",B$rr,C$rr)" $fmt)
  [void](Put $A $rr 5 $note $null $GREY)
  $rows[$key] = $rr; $script:r++
}
Header "Bookings & pricing"
Item "bpd" "Bookings per day in month 1" 3 8 $NUM1 "Assumption; WhatsApp + ads launch in 1-2 cities"
Item "growth" "Monthly growth in bookings" 0.25 0.30 $PCT "Assumption; early-stage growth, usually slows"
Item "days" "Days per month" 30 30 $NUM "Simplification"
Item "rate" "Average room rate per night incl. GST ($Rs)" 2400 2400 $INR "Assumption; budget to midscale hotels"
Item "nights" "Average nights per booking" 1.6 1.6 $NUM1 "Assumption; weekend-heavy"
Item "roomgst" "GST on room (rooms up to $Rs 7,500/night)" 0.05 0.05 $PCT "Rate after Sept 2025 GST revision - verify with CA"
Item "margin" "Your margin on room price (excl. room GST)" 0.13 0.13 $PCT "Markup over supplier net rate"
Item "svcgst" "GST on your margin (included in margin)" 0.18 0.18 $PCT "Service GST - verify treatment with CA"
Item "pgfee" "Payment gateway fee (% of booking value)" 0.018 0.018 $PCT "Typical Razorpay/Cashfree blended rate"
Item "reserve" "Refund / swap / check-in guarantee reserve" 0.025 0.025 $PCT "Money set aside per booking"
$script:r++
Header "Extra income"
Item "addon" "Add-on income per booking ($Rs)" 30 50 $INR "Cabs, early check-in, insurance commission"
Item "addonstart" "Add-ons start in month" 4 3 $NUM ""
Item "memprice" "Membership price per year incl. GST ($Rs)" 499 499 $INR "Charged upfront"
Item "memjoin" "Share of bookings that buy membership" 0.05 0.06 $PCT "Assumption"
Item "memstart" "Membership starts in month" 4 4 $NUM ""
$script:r++
Header "Monthly fixed costs ($Rs)"
$fixed = @(
  @("c_host", "Hosting, domain, email, software", 10000, 30000),
  @("c_wa", "WhatsApp messages + provider fee", 5000, 30000),
  @("c_founder", "Founder salaries", 0, 150000),
  @("c_support", "Customer support team", 25000, 75000),
  @("c_dev", "Developer", 40000, 110000),
  @("c_mktexec", "Marketing executive", 0, 40000),
  @("c_ca", "CA / accountant (GST, TCS, TDS returns)", 10000, 25000),
  @("c_misc", "Office, travel, other", 10000, 50000),
  @("c_ads", "Marketing spend (ads, influencers, referral credits)", 125000, 450000)
)
foreach ($f in $fixed) { Item $f[0] $f[1] $f[2] $f[3] $INR "Estimate" }
$script:r++
Header "One-time setup costs ($Rs)"
$setup = @(
  @("s_co", "Company setup, GST, startup registration", 15000, 30000),
  @("s_tm", "Trademark 'Be On Trip'", 10000, 30000),
  @("s_legal", "Legal: terms, privacy, hotel contract", 25000, 75000),
  @("s_brand", "Branding", 30000, 150000),
  @("s_tech", "Website + booking system", 200000, 1150000),
  @("s_bot", "WhatsApp booking bot", 50000, 250000),
  @("s_dep", "Supplier security deposit", 100000, 400000),
  @("s_pre", "Pre-launch marketing", 100000, 300000)
)
foreach ($f in $setup) { Item $f[0] $f[1] $f[2] $f[3] $INR "Estimate" }
$tr = $script:r
[void](Put $A $tr 1 "Total setup" $null 0 $true)
foreach ($col in 2..4) {
  $l = CL $col
  $c = Put $A $tr $col "=SUM($l$($rows['s_co']):$l$($rows['s_pre']))" $INR 0 $true
  $c.Borders.Item(8).LineStyle = 1
}
$rows["s_total"] = $tr; $script:r += 2
Header "Funding"
Item "funding" "Capital put in at start ($Rs)" 4000000 15000000 $INR "Founders / angels / seed grant"
$A.Columns.Item(1).ColumnWidth = 52
foreach ($col in 2..4) { $A.Columns.Item($col).ColumnWidth = 16 }
$A.Columns.Item(5).ColumnWidth = 50
$A.Range("A4:E4").Merge(); $A.Range("A4").WrapText = $true; $A.Rows.Item(4).RowHeight = 28

function AS($key) { "Assumptions!`$D`$$($rows[$key])" }

# ---------------- Forecast ----------------
$c = Put $W 1 1 "Be On Trip - 12-Month Forecast ($Rs)" $null 0 $true; $c.Font.Size = 14
[void](Put $W 2 1 "=""Scenario: ""&Assumptions!`$B`$3" $null $GREEN)
Hdr $W 3 1 "Month"
[void](Put $W 4 1 "Month number")
for ($i = 0; $i -le 12; $i++) {
  $col = $i + 2
  if ($i -eq 0) { $t = "Setup" } else { $t = "M$i" }
  Hdr $W 3 $col $t
  $W.Cells.Item(3, $col).HorizontalAlignment = -4108
  [void](Put $W 4 $col $i $NUM $BLUE)
}
$fr = @{}
$script:cur = 6
function Section($t) {
  [void](Put $W $script:cur 1 $t $null 0 $true)
  $W.Range("A$($script:cur):N$($script:cur)").Interior.Color = $SFILL
  $script:cur++
}
function Line($key, $label, $f0, [scriptblock]$fn, $fmt, $bold = $false, $top = $false) {
  $rr = $script:cur
  $fr[$key] = $rr
  [void](Put $W $rr 1 $label $null 0 $bold)
  for ($i = 0; $i -le 12; $i++) {
    $col = $i + 2; $cl = CL $col; $pl = CL ($col - 1)
    if ($i -eq 0) { $v = $f0 } else { $v = & $fn $cl $pl $rr }
    if ($null -eq $v) { $v = 0 }
    $color = 0
    if ($v -is [string] -and $v.StartsWith("=Assumptions!")) { $color = $GREEN }
    $cell = Put $W $rr $col $v $fmt $color $bold
    if ($top) { $cell.Borders.Item(8).LineStyle = 1 }
  }
  $script:cur++
}
Section "Bookings"
Line "bpd" "Bookings per day" $null { param($c, $p, $rr) if ($c -eq "C") { "=$(AS 'bpd')" } else { "=$p$rr*(1+$(AS 'growth'))" } } $NUM1
Line "bk" "Bookings per month" $null { param($c, $p, $rr) "=$c$($fr['bpd'])*$(AS 'days')" } $NUM
Line "gmv" "Booking value incl. room GST" $null { param($c, $p, $rr) "=$c$($fr['bk'])*$(AS 'rate')*$(AS 'nights')" } $INR
Line "gmvx" "Booking value excl. room GST" $null { param($c, $p, $rr) "=$c$($fr['gmv'])/(1+$(AS 'roomgst'))" } $INR
$script:cur++
Section "Income per month"
Line "mg" "Gross margin on rooms" $null { param($c, $p, $rr) "=$c$($fr['gmvx'])*$(AS 'margin')" } $INR
Line "gst" "Less: GST on margin" $null { param($c, $p, $rr) "=-$c$($fr['mg'])*$(AS 'svcgst')/(1+$(AS 'svcgst'))" } $INR
Line "pg" "Less: payment gateway fees" $null { param($c, $p, $rr) "=-$c$($fr['gmv'])*$(AS 'pgfee')" } $INR
Line "rs" "Less: refund / swap reserve" $null { param($c, $p, $rr) "=-$c$($fr['gmv'])*$(AS 'reserve')" } $INR
Line "ad" "Add-on income" $null { param($c, $p, $rr) "=IF($c`$4>=$(AS 'addonstart'),$c$($fr['bk'])*$(AS 'addon'),0)" } $INR
Line "mem" "Membership income (excl. GST)" $null { param($c, $p, $rr) "=IF($c`$4>=$(AS 'memstart'),$c$($fr['bk'])*$(AS 'memjoin')*$(AS 'memprice')/(1+$(AS 'svcgst')),0)" } $INR
Line "ctb" "Contribution (income after per-booking costs)" $null { param($c, $p, $rr) "=SUM($c$($fr['mg']):$c$($fr['mem']))" } $INR $true $true
Line "cpb" "Contribution per booking" $null { param($c, $p, $rr) "=IFERROR($c$($fr['ctb'])/$c$($fr['bk']),0)" } $INR
$script:cur++
Section "Fixed costs per month"
foreach ($f in $fixed) {
  $k = $f[0]
  $ref = AS $k
  Line $k $f[1] $null ([scriptblock]::Create("param(`$c,`$p,`$rr) '=$ref'")) $INR
}
$firstF = $fr[$fixed[0][0]]; $lastF = $fr[$fixed[-1][0]]
Line "fx" "Total fixed costs" $null { param($c, $p, $rr) "=SUM($c${firstF}:$c${lastF})" } $INR $true $true
$script:cur++
Section "Profit and cash"
Line "op" "Operating profit / (loss)" $null { param($c, $p, $rr) "=$c$($fr['ctb'])-$c$($fr['fx'])" } $INR $true
Line "be" "Break-even bookings per month" $null { param($c, $p, $rr) "=IFERROR($c$($fr['fx'])/$c$($fr['cpb']),0)" } $NUM
Line "prof" "Profitable this month? (1 = yes)" $null { param($c, $p, $rr) "=IF($c$($fr['op'])>0,1,0)" } $NUM
Line "su" "Setup costs" "=-$(AS 's_total')" { param($c, $p, $rr) 0 } $INR
Line "fund" "Capital put in" "=$(AS 'funding')" { param($c, $p, $rr) 0 } $INR
Line "ncf" "Net cash flow" "=B$($fr['su'])+B$($fr['fund'])" { param($c, $p, $rr) "=$c$($fr['op'])+$c$($fr['su'])+$c$($fr['fund'])" } $INR $true $true
Line "cash" "Cash in bank (end of month)" "=B$($script:cur - 1)" { param($c, $p, $rr) "=$p$rr+$c$($fr['ncf'])" } $INR $true
Line "burn" "Cumulative spend before funding" "=B$($fr['su'])" { param($c, $p, $rr) "=$p$rr+$c$($fr['op'])+$c$($fr['su'])" } $INR
$W.Columns.Item(1).ColumnWidth = 50
for ($col = 2; $col -le 14; $col++) { $W.Columns.Item($col).ColumnWidth = 13 }
$W.Activate(); $xl.ActiveWindow.SplitRow = 4; $xl.ActiveWindow.SplitColumn = 1; $xl.ActiveWindow.FreezePanes = $true

# ---------------- Summary ----------------
$c = Put $S 1 1 "Be On Trip - Year 1 Summary" $null 0 $true; $c.Font.Size = 14
[void](Put $S 2 1 "=""Scenario: ""&Assumptions!`$B`$3&""  (change it on the Assumptions sheet)""" $null $GREEN)
Hdr $S 4 1 "Measure"; Hdr $S 4 2 "Value"
function FcRange($k) { "Forecast!`$C`$$($fr[$k]):`$N`$$($fr[$k])" }
$items = @(
  @("Total bookings (year 1)", "=SUM($(FcRange 'bk'))", $NUM),
  @("Total booking value incl. GST", "=SUM($(FcRange 'gmv'))", $INR),
  @("Total contribution", "=SUM($(FcRange 'ctb'))", $INR),
  @("Total fixed costs", "=SUM($(FcRange 'fx'))", $INR),
  @("Operating profit / (loss), year 1", "=SUM($(FcRange 'op'))", $INR),
  @("One-time setup costs", "=$(AS 's_total')", $INR),
  @("Bookings per day in month 12", "=Forecast!`$N`$$($fr['bpd'])", $NUM1),
  @("Contribution per booking (month 12)", "=Forecast!`$N`$$($fr['cpb'])", $INR),
  @("Break-even bookings per month (month 12)", "=Forecast!`$N`$$($fr['be'])", $NUM),
  @("First profitable month", "=IFERROR(INDEX(Forecast!`$C`$3:`$N`$3,MATCH(1,$(FcRange 'prof'),0)),""Not in year 1"")", "General"),
  @("Most cash needed (peak spend before funding)", "=-MIN(Forecast!`$B`$$($fr['burn']):`$N`$$($fr['burn']))", $INR),
  @("Capital put in", "=$(AS 'funding')", $INR),
  @("Lowest cash balance in year 1", "=MIN(Forecast!`$B`$$($fr['cash']):`$N`$$($fr['cash']))", $INR),
  @("Cash in bank at end of month 12", "=Forecast!`$N`$$($fr['cash'])", $INR)
)
$i = 5
foreach ($it in $items) {
  [void](Put $S $i 1 $it[0])
  $c = Put $S $i 2 $it[1] $it[2] $GREEN
  $c.HorizontalAlignment = -4152
  $i++
}
$lowRow = 5 + 12
[void](Put $S ($i + 1) 1 "=IF(B$lowRow<0,""Warning: cash goes negative - raise more capital or cut costs."",""Cash stays positive through year 1 with this capital."")" $null 0 $true)
[void](Put $S ($i + 3) 1 "Notes" $null 0 $true)
$notes = @(
  "All numbers are planning estimates, not quotes. Replace blue cells on the Assumptions sheet with real figures.",
  "Tax rates (room GST 5%, service GST 18%) reflect rules as of late 2025 - confirm with a chartered accountant.",
  "TCS (0.5%) and TDS (0.1%) collected from hotels are pass-through and not shown as costs.",
  "Membership income is counted when paid (upfront), not spread over the year.",
  "Colour key: blue = input you can change, black = formula, green = linked from another sheet, yellow = key choice."
)
$j = $i + 4
foreach ($n in $notes) { [void](Put $S $j 1 ("- " + $n) $null $GREY); $j++ }
$S.Columns.Item(1).ColumnWidth = 52; $S.Columns.Item(2).ColumnWidth = 20
$S.Activate()

$xl.CalculateFull()
# Report key results and any errors
$errs = 0
foreach ($ws in @($S, $A, $W)) {
  foreach ($cell in $ws.UsedRange.Cells) { if ($cell.Text -like "#*") { $errs++; "ERR $($ws.Name)!$($cell.Address(0,0)) $($cell.Text)" } }
}
"Errors: $errs"
for ($k = 5; $k -lt 5 + $items.Count; $k++) { "{0} = {1}" -f $S.Cells.Item($k, 1).Text, $S.Cells.Item($k, 2).Text }
"Warning line: " + $S.Cells.Item($i + 1, 1).Text
# Standard scenario check
$A.Range("B3").Value2 = "Standard"; $xl.CalculateFull()
"--- Standard ---"
for ($k = 5; $k -lt 5 + $items.Count; $k++) { "{0} = {1}" -f $S.Cells.Item($k, 1).Text, $S.Cells.Item($k, 2).Text }
$A.Range("B3").Value2 = "Lean"; $xl.CalculateFull()
$wb.SaveAs($Out, 51)
$wb.Close($false); $xl.Quit()
[void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
"Saved $Out"


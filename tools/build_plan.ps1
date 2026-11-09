param([string]$Out)
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture

function C([int]$r,[int]$g,[int]$b){ return $r + $g*256 + $b*65536 }
$PEACOCK = C 12 102 96; $DARK = C 14 42 40; $LIGHT = C 230 239 236; $MARI = C 227 155 18
$GREEN = C 59 109 17; $RED = C 226 75 74; $WHITE = C 255 255 255; $GREY = C 213 222 218

# ID | Phase | Task | Owner | StartWk | Weeks | Depends | Done when
$tasks = @(
 @('1','Setup','Kick-off: confirm scope, Rs 40 lakh budget, launch targets','PM',1,1,'','Signed scope note'),
 @('2','Setup','Set up this tracker, Monday plan meeting, Friday status report','PM',1,1,'','Cadence running'),
 @('3','Setup','Approve developer spec and answer its open questions','Founder',1,2,'1','Spec signed off'),
 @('4','Legal & finance','Register company (Pvt Ltd), PAN, TAN','CA',1,3,'','Incorporation certificate'),
 @('5','Legal & finance','Domain, business email, WhatsApp Business number','PM',1,1,'','All live'),
 @('6','Legal & finance','File "Be On Trip" trademark','Lawyer',2,1,'','Application number'),
 @('7','Legal & finance','GST registration','CA',4,2,'4','GSTIN received'),
 @('8','Legal & finance','Open current bank account','Founder',4,2,'4','Account active'),
 @('9','Legal & finance','Razorpay account and KYC','Founder',6,2,'7,8','Live keys issued'),
 @('10','Legal & finance','Policies: terms, deal terms, privacy (DPDP), cancellation, grievance','Lawyer',6,4,'4','Final policy texts'),
 @('11','Legal & finance','Hotel partner and host agreements','Lawyer',8,3,'10','Signed-ready templates'),
 @('12','Legal & finance','GST, TCS and TDS process with CA','CA',10,2,'7','Filing checklist'),
 @('13','Team','Hire full-stack developer','PM',1,2,'','Contract signed'),
 @('14','Team','Hire UI designer (freelance)','PM',1,2,'','Contract signed'),
 @('15','Team','Hire operations lead','PM',5,3,'','Joined'),
 @('16','Team','Hire 2 support agents','Ops lead',12,2,'15','Joined'),
 @('17','Team','Train team on support and pitch playbook','Ops lead',14,1,'16','Role-play test passed'),
 @('18','Suppliers','Apply for TBO API (sandbox)','Founder',1,2,'','Sandbox keys'),
 @('19','Suppliers','Apply for RateHawk API','Founder',2,2,'','Sandbox keys'),
 @('20','Suppliers','TBO production certification','Developer',10,2,'18','Live keys'),
 @('21','Suppliers','Shortlist 150 hotels in Goa, Bengaluru, Jaipur','Ops lead',6,2,'15','Hotel list in CRM'),
 @('22','Suppliers','Pitch hotels and sign 30 direct partners','Ops lead',8,6,'11,21','30 signed hotels'),
 @('23','Suppliers','Cab partner agreement (Savaari or Gozo)','Founder',9,2,'','Agreement signed'),
 @('24','Suppliers','Collect secret-deal photo sets from hotels','Ops lead',11,4,'22','Approved photos for 30 hotels'),
 @('25','Demand test','Landing page and waitlist live','Designer',2,1,'5','Page live'),
 @('26','Demand test','Manual WhatsApp bookings (target 500 sign-ups, 30 bookings)','Founder',3,4,'25','Results sheet'),
 @('27','Milestone','Demand test go / no-go decision','PM',7,1,'26','Decision recorded'),
 @('28','Design','Brand kit and UI kit','Designer',3,2,'14','Approved kit'),
 @('29','Design','Wireframes for every sitemap page','Designer',3,3,'14','Approved wireframes'),
 @('30','Design','Final designs: home, search, deal, compare, checkout, reveal','Designer',5,3,'29','Figma signed off'),
 @('31','Design','Admin, hotel extranet and host portal screens','Designer',8,2,'30','Figma signed off'),
 @('32','Build','M1 Foundations: repo, staging, database, OTP and admin login','Developer',3,2,'3,13','Founder logs in on staging'),
 @('33','Build','M2 Search: TBO adapter, deal cards, hidden-name rules, pricing','Developer',5,3,'32,18','Section 6 tests pass'),
 @('34','Build','M3 Booking and payment: Razorpay, reveal, supplier booking, invoices','Developer',8,3,'33,9','Test booking end to end'),
 @('35','Build','M4 After-booking: swap, cancel, refunds, notifications, policy pages','Developer',11,2,'34,10','Section 10 rules shown on staging'),
 @('36','Build','WhatsApp Cloud API approval and message templates','PM',9,3,'5','Templates approved'),
 @('37','Build','M5 WhatsApp bot and RateHawk adapter','Developer',13,1,'35,36,19','Booking inside WhatsApp'),
 @('38','Build','M6 Launch readiness: reports, monitoring, backups, security, load test','Developer',14,1,'37','Checklist complete'),
 @('39','Content','City pages, FAQ, how it works, about copy','Marketing',8,3,'29','Copy approved'),
 @('40','Content','Analytics, sitemap.xml, Google Business profile','Marketing',13,1,'38','Tracking verified'),
 @('41','Testing','UAT: 50 test bookings on staging, hidden-name leak check','PM',14,1,'38','Zero blocking bugs'),
 @('42','Operations','Support hours, response targets, escalation rules','Ops lead',13,1,'16','Rota published'),
 @('43','Launch','Soft launch Goa (friends and family, 20 real bookings)','PM',15,1,'41,22','20 bookings, issues logged'),
 @('44','Launch','Fix soft-launch issues','Developer',15,1,'43','Fix list closed'),
 @('45','Milestone','Public launch: Goa','Founder',16,1,'44','Live and taking bookings'),
 @('46','Marketing','Social media setup and content calendar','Marketing',10,2,'28','Calendar for 8 weeks'),
 @('47','Marketing','Travel creators and influencers (Goa first)','Marketing',15,3,'46','5 creators posted'),
 @('48','Marketing','Paid ads: Meta and Google','Marketing',16,9,'45','Cost per booking tracked weekly'),
 @('49','Operations','Daily supplier checks, weekly hotel payouts','Ops lead',16,9,'45','No missed payouts'),
 @('50','Operations','Monthly GST and TCS filing','CA',17,8,'12','Filed on time'),
 @('51','Milestone','Launch Bengaluru and Jaipur','Founder',18,1,'45','Live in 3 cities'),
 @('52','Marketing','Referral and membership launch','Marketing',20,2,'51','Referral codes live'),
 @('53','Stays','Onboard 50 villas and homestays in Goa','Ops lead',17,4,'11','50 listings approved'),
 @('54','Stays','Build Stays: listings, iCal sync, deposit, host portal','Developer',17,4,'45','Host can list and get booked'),
 @('55','Milestone','Launch Be On Trip Stays','Founder',22,1,'53,54','First villa booking'),
 @('56','Milestone','Month-6 review against the forecast','PM',24,1,'48','Go / adjust plan'),
 @('57','Business portal','Spec the business portal: one listing model for every category, KYC per type, commission per category','PM',17,2,'45','Spec signed off'),
 @('58','Business portal','Design portal screens: sign-up, KYC, listings, calendar, payouts, dashboard','Designer',19,3,'57','Figma signed off'),
 @('59','Business portal','Build self-listing for hotels and villas (rooms, calendar, rates, photos)','Developer',21,5,'58,54','A hotel lists itself without staff help'),
 @('60','Business portal','KYC per business type (GST, PAN, bank, licences) and admin approval queue','Developer',24,3,'59','Approve or reject in admin'),
 @('61','Business portal','Fill-my-empty pricing rules: auto-discount and auto secret deal','Developer',26,4,'59','A rule drops the price in a staging test'),
 @('62','Team','Hire second developer','PM',26,3,'','Joined'),
 @('63','Business portal','Grow subscription plan: price, billing, featured placement','PM',28,3,'61','Price agreed and billing live'),
 @('64','Business portal','Pilot: 20 hotels and 20 villas self-listing in Goa','Ops lead',30,4,'60,61','40 businesses live, feedback logged'),
 @('65','Milestone','Business portal open to all hotels and villas','Founder',34,1,'64','Self sign-up live'),
 @('66','Packages & activities','Terms for packages and activities: marketplace liability, cancellation, safety','Lawyer',30,3,'10','Terms published'),
 @('67','Packages & activities','Package GST and TCS (overseas packages) setup with CA','CA',30,2,'12','CA sign-off'),
 @('68','Packages & activities','Sign up 40 package and activity operators in Goa and Jaipur','Ops lead',33,6,'66','40 operators live'),
 @('69','Packages & activities','Safety and insurance checks for activity operators','Ops lead',33,4,'66','Licence and insurance on file for every operator'),
 @('70','Packages & activities','Build packages and activities: time slots, group seats, flash deals','Developer',35,5,'65','Slot booking works end to end'),
 @('71','Cabs','Onboard 30 cab operators: permits and driver ID checks','Ops lead',34,4,'66','30 verified operators'),
 @('72','Cabs','Build empty-return cab deals (one-way drops)','Developer 2',36,4,'62,71','Return trip sold on staging'),
 @('73','Milestone','Launch packages, activities and cab deals in Goa and Jaipur','Founder',44,1,'67,68,69,70,72','First booking in each category'),
 @('74','Flights & buses','Flight consolidator agreement (or TBO air and bus API)','Founder',44,3,'','Agreement signed'),
 @('75','Flights & buses','Build flight and bus booking through the TBO API','Developer 2',46,5,'74','Ticket booked on staging'),
 @('76','International','International packages: suppliers, TCS collection, visa information','Ops lead',46,5,'67','10 international packages live'),
 @('77','Expansion','Choose and open the next 3 cities','PM',47,5,'73','Cities chosen, supply signed'),
 @('78','Milestone','Flights and buses live','Founder',51,1,'75','First ticket sold'),
 @('79','Milestone','Year-1 review and next-year plan','PM',52,1,'78','Plan approved')
)

$xl = New-Object -ComObject Excel.Application
$xl.Visible = $false; $xl.DisplayAlerts = $false
try {
$wb = $xl.Workbooks.Add()
while ($wb.Worksheets.Count -lt 5) { [void]$wb.Worksheets.Add([Type]::Missing, $wb.Worksheets.Item($wb.Worksheets.Count)) }
$ws = $wb.Worksheets.Item(1); $ws.Name = 'Plan'

$ws.Range('A1').Value2 = 'Be On Trip - Project plan and timeline (52 weeks)'
$ws.Range('A1').Font.Size = 16; $ws.Range('A1').Font.Bold = $true; $ws.Range('A1').Font.Color = $PEACOCK
$ws.Range('A2').Value2 = 'Project start (Monday):'
$serial = ([datetime]'2026-11-09' - [datetime]'1899-12-30').Days
$ws.Range('C2').Formula = [string]$serial
$ws.Range('C2').NumberFormat = 'dd mmm yyyy'; $ws.Range('C2').Interior.Color = (C 255 242 204); $ws.Range('C2').Font.Bold = $true
$ws.Range('D2').Value2 = 'Change this date and every date and bar moves. Update Status and % done each Friday.'
$ws.Range('D2').Font.Italic = $true
[void]$wb.Names.Add('ProjectStart', '=Plan!$C$2')

$hdr = @('ID','Phase','Task','Owner','Start wk','Weeks','Start date','End date','Depends on','Status','% done','Done when')
for ($i=0; $i -lt $hdr.Count; $i++) { $ws.Cells.Item(4, $i+1).Value2 = $hdr[$i] }
for ($w=1; $w -le 52; $w++) { $ws.Cells.Item(4, 12+$w).Formula = [string]$w }
$ws.Range('M3:BL3').Formula = '=ProjectStart+(M$4-1)*7'
$ws.Range('M3:BL3').NumberFormat = 'dd mmm'
$ws.Range('M3:BL3').Orientation = 90
$ws.Range('M3:BL3').Font.Size = 8
$ws.Range('L3').Value2 = 'Week starting'; $ws.Range('L3').HorizontalAlignment = -4152
$h = $ws.Range('A4:BL4'); $h.Interior.Color = $DARK; $h.Font.Color = $WHITE; $h.Font.Bold = $true; $h.WrapText = $true

$r = 5
foreach ($t in $tasks) {
  $ws.Cells.Item($r,1).Formula = $t[0]
  $ws.Cells.Item($r,2).Value2 = $t[1]
  $ws.Cells.Item($r,3).Value2 = $t[2]
  $ws.Cells.Item($r,4).Value2 = $t[3]
  $ws.Cells.Item($r,5).Formula = [string]$t[4]
  $ws.Cells.Item($r,6).Formula = [string]$t[5]
  $ws.Cells.Item($r,9).Value2 = "'" + $t[6]
  $ws.Cells.Item($r,10).Value2 = 'Not started'
  $ws.Cells.Item($r,11).Formula = '0'
  $ws.Cells.Item($r,12).Value2 = $t[7]
  if ($t[1] -eq 'Milestone') { $ws.Range("A$r`:L$r").Font.Bold = $true }
  $r++
}
$last = $r - 1
$ws.Range("G5:G$last").Formula = '=ProjectStart+(E5-1)*7'
$ws.Range("H5:H$last").Formula = '=G5+F5*7-3'
$ws.Range("G5:H$last").NumberFormat = 'ddd dd mmm yy'
$ws.Range("K5:K$last").NumberFormat = '0%'

$v = $ws.Range("J5:J$last").Validation; $v.Delete(); $v.Add(3,1,1,'Not started,In progress,Done,Blocked')
$v2 = $ws.Range("K5:K$last").Validation; $v2.Delete(); $v2.Add(2,1,1,'0','1')
$v2.ErrorMessage = 'Enter a percentage between 0% and 100%'

# Gantt rules (mutually exclusive)
$g = $ws.Range("M5:BL$last")
$bar = 'AND(M$4>=$E5,M$4<$E5+$F5)'
$fc = $g.FormatConditions.Add(2,0,"=AND($bar,`$J5=""Done"")"); $fc.Interior.Color = $GREEN
$fc = $g.FormatConditions.Add(2,0,"=AND($bar,`$J5=""Blocked"")"); $fc.Interior.Color = $RED
$fc = $g.FormatConditions.Add(2,0,"=AND($bar,`$B5=""Milestone"",`$J5<>""Done"",`$J5<>""Blocked"")"); $fc.Interior.Color = $MARI
$fc = $g.FormatConditions.Add(2,0,"=AND($bar,`$B5<>""Milestone"",`$J5<>""Done"",`$J5<>""Blocked"")"); $fc.Interior.Color = $PEACOCK
$g.Borders.Item(11).Color = $GREY; $g.Borders.Item(12).Color = $GREY

# Status colours
$s = $ws.Range("J5:J$last")
$fc = $s.FormatConditions.Add(1,3,'="Done"'); $fc.Interior.Color = (C 234 243 222); $fc.Font.Color = $GREEN
$fc = $s.FormatConditions.Add(1,3,'="Blocked"'); $fc.Interior.Color = (C 252 235 235); $fc.Font.Color = $RED
$fc = $s.FormatConditions.Add(1,3,'="In progress"'); $fc.Interior.Color = (C 250 238 218); $fc.Font.Color = (C 133 79 11)
# Current week highlight
$fc = $ws.Range('M3:BL4').FormatConditions.Add(2,0,'=AND(TODAY()>=M$3,TODAY()<M$3+7)'); $fc.Interior.Color = $MARI; $fc.Font.Color = $DARK
try { [void]$ws.Range("K5:K$last").FormatConditions.AddDatabar() } catch {}

# Phase banding
for ($i=5; $i -le $last; $i++) { if ($i % 2 -eq 0) { $ws.Range("A$i`:L$i").Interior.Color = $LIGHT } }
$ws.Range("A4:L$last").Borders.Item(12).Color = $GREY

$widths = @{1=5;2=14;3=58;4=11;5=7;6=7;7=14;8=14;9=10;10=12;11=8;12=30}
foreach ($k in $widths.Keys) { $ws.Columns.Item($k).ColumnWidth = $widths[$k] }
for ($c=13; $c -le 64; $c++) { $ws.Columns.Item($c).ColumnWidth = 3.4 }
$ws.Range("C5:C$last").WrapText = $true; $ws.Range("L5:L$last").WrapText = $true
$ws.Range("A5:L$last").VerticalAlignment = -4108
$ws.Rows.Item(3).RowHeight = 42
$ws.Range("A4:BL$last").AutoFilter() | Out-Null

$ws.Activate(); $xl.ActiveWindow.SplitRow = 0; $xl.ActiveWindow.SplitColumn = 0
$ws.Range('D5').Select(); $xl.ActiveWindow.FreezePanes = $true
$xl.ActiveWindow.Zoom = 90

$leg = $last + 2
$ws.Cells.Item($leg,3).Value2 = 'Bar colours:  teal = planned  |  amber = milestone  |  green = done  |  red = blocked  |  amber week header = this week'
$ws.Cells.Item($leg,3).Font.Italic = $true

# ---------- Milestones ----------
$m = $wb.Worksheets.Item(2); $m.Name = 'Milestones'
$m.Range('A1').Value2 = 'Key milestones (sign-off gates)'; $m.Range('A1').Font.Size = 14; $m.Range('A1').Font.Bold = $true; $m.Range('A1').Font.Color = $PEACOCK
$mh = @('Week','Due (Friday)','Milestone','Sign-off by','Gate: do not pass until','Status')
for ($i=0;$i -lt $mh.Count;$i++){ $m.Cells.Item(3,$i+1).Value2 = $mh[$i] }
$ms = @(
 @(1,'Kick-off approved','Founder','Scope, budget and this plan agreed'),
 @(4,'Company registered; developer and designer hired','PM','Incorporation certificate and contracts signed'),
 @(4,'Dev M1 Foundations','PM','Founder logs in on staging'),
 @(7,'Demand test go / no-go','Founder','500 sign-ups and 30 manual bookings, or a revised plan'),
 @(7,'Dev M2 Search','PM','Hidden-name tests in Section 6 pass'),
 @(10,'Dev M3 Booking and payment','PM','Test booking works end to end; failed booking auto-refunds'),
 @(12,'Dev M4 After-booking','PM','Swap, cancel and refund rules shown on staging'),
 @(13,'30 partner hotels signed','Ops lead','Contracts and photo sets received'),
 @(13,'Dev M5 WhatsApp bot','PM','Booking completed inside WhatsApp'),
 @(14,'Dev M6 Launch readiness','PM','Security review, load test, backups done'),
 @(14,'UAT passed','PM','50 test bookings, no hotel name leaks'),
 @(15,'Soft launch Goa','Founder','20 real bookings with no unsolved issue'),
 @(16,'Public launch Goa','Founder','Ads, support rota and payouts ready'),
 @(18,'Bengaluru and Jaipur live','Founder','Goa running for 2 weeks without major issues'),
 @(22,'Be On Trip Stays live','Founder','50 villas listed and first booking'),
 @(24,'Month-6 review','Founder','Bookings and cash compared with the forecast'),
 @(34,'Business portal open to all hotels and villas','Founder','40 businesses live in the pilot; KYC and fill-my-empty rules working'),
 @(44,'Packages, activities and cab deals live (Goa, Jaipur)','Founder','Operators verified with licences and insurance; terms published'),
 @(51,'Flights and buses live','Founder','Consolidator agreement signed; ticket booked end to end'),
 @(52,'Year-1 review','Founder','Every category compared with its targets; next-year plan approved')
)
$r=4; foreach ($x in $ms) {
  $m.Cells.Item($r,1).Formula = [string]$x[0]
  $m.Cells.Item($r,2).Formula = "=ProjectStart+(A$r-1)*7+4"
  $m.Cells.Item($r,3).Value2 = $x[1]; $m.Cells.Item($r,4).Value2 = $x[2]; $m.Cells.Item($r,5).Value2 = $x[3]
  $m.Cells.Item($r,6).Value2 = 'Not started'; $r++ }
$ml = $r-1
$m.Range("B4:B$ml").NumberFormat = 'ddd dd mmm yyyy'
$mv = $m.Range("F4:F$ml").Validation; $mv.Delete(); $mv.Add(3,1,1,'Not started,In progress,Done,Late')
$x = $m.Range('A3:F3'); $x.Interior.Color = $DARK; $x.Font.Color = $WHITE; $x.Font.Bold = $true
$m.Columns.Item(1).ColumnWidth = 7; $m.Columns.Item(2).ColumnWidth = 18; $m.Columns.Item(3).ColumnWidth = 46; $m.Columns.Item(4).ColumnWidth = 12; $m.Columns.Item(5).ColumnWidth = 58; $m.Columns.Item(6).ColumnWidth = 13
$m.Range("A3:F$ml").Borders.Item(12).Color = $GREY

# ---------- Team and cadence ----------
$t = $wb.Worksheets.Item(3); $t.Name = 'Team & cadence'
$t.Range('A1').Value2 = 'Team, responsibilities and meeting rhythm'; $t.Range('A1').Font.Size = 14; $t.Range('A1').Font.Bold = $true; $t.Range('A1').Font.Color = $PEACOCK
$th = @('Role','Name','Owns','From week'); for ($i=0;$i -lt 4;$i++){ $t.Cells.Item(3,$i+1).Value2 = $th[$i] }
$team = @(
 @('Project manager (you)','','Plan, weekly status, risks, budget, UAT, sign-off gates','1'),
 @('Founder','','Money, supplier and payment accounts, final decisions, launch','1'),
 @('Full-stack developer','','Build M1-M6, Stays build, fixes, production support','3'),
 @('UI designer (freelance)','','Brand kit, wireframes, final screens','3'),
 @('Operations lead','','Hotel and host sign-ups, photos, payouts, support team','5'),
 @('Support agents (2)','','WhatsApp and phone support, booking checks','12'),
 @('Marketing (freelance or agency)','','Content, social media, ads, creators','8'),
 @('Chartered accountant','','Company, GST, TCS, TDS, monthly filing','1'),
 @('Lawyer','','Trademark, policies, hotel and host agreements','2'),
 @('Second developer','','Business portal, cab deals, flights and buses','26')
)
$r=4; foreach ($x in $team){ for($i=0;$i -lt 4;$i++){ if ($i -eq 3) { $t.Cells.Item($r,4).Formula = $x[3] } else { $t.Cells.Item($r,$i+1).Value2 = $x[$i] } }; $r++ }
$tl = $r-1
$x = $t.Range('A3:D3'); $x.Interior.Color = $DARK; $x.Font.Color = $WHITE; $x.Font.Bold = $true
$t.Range("B4:B$tl").Interior.Color = (C 255 242 204)

$cr = $tl + 3
$t.Cells.Item($cr-1,1).Value2 = 'Meeting rhythm'; $t.Cells.Item($cr-1,1).Font.Bold = $true; $t.Cells.Item($cr-1,1).Font.Size = 12
$ch = @('When','Meeting','Who','Output'); for ($i=0;$i -lt 4;$i++){ $t.Cells.Item($cr,$i+1).Value2 = $ch[$i] }
$cad = @(
 @('Monday 10:00 (30 min)','Weekly plan','PM, founder, leads','This week''s tasks set in the Plan sheet'),
 @('Daily 10:00 (15 min)','Developer stand-up','PM, developer','Done yesterday, today, blockers'),
 @('Wednesday (30 min)','Hotel and host pipeline','PM, ops lead','Calls made, hotels signed, next targets'),
 @('Friday 16:00 (45 min)','Demo and status','Everyone','Staging demo, Status and % done updated, Weekly status row filled'),
 @('End of each dev milestone','Sign-off','Founder, PM, developer','Milestone accepted, payment released'),
 @('Last Friday of month','Budget review','Founder, PM, CA','Spend and bookings compared with the forecast')
)
$r=$cr+1; foreach ($x in $cad){ for($i=0;$i -lt 4;$i++){ $t.Cells.Item($r,$i+1).Value2 = $x[$i] }; $r++ }
$x = $t.Range("A$cr`:D$cr"); $x.Interior.Color = $DARK; $x.Font.Color = $WHITE; $x.Font.Bold = $true
$t.Columns.Item(1).ColumnWidth = 30; $t.Columns.Item(2).ColumnWidth = 26; $t.Columns.Item(3).ColumnWidth = 56; $t.Columns.Item(4).ColumnWidth = 58
$t.Range("A3:D$r").WrapText = $true

# ---------- Weekly status ----------
$w = $wb.Worksheets.Item(4); $w.Name = 'Weekly status'
$w.Range('A1').Value2 = 'Weekly status report (fill every Friday)'; $w.Range('A1').Font.Size = 14; $w.Range('A1').Font.Bold = $true; $w.Range('A1').Font.Color = $PEACOCK
$wh = @('Week','Week starting','Overall (RAG)','Done this week','Planned next week','Risks and blockers','Decisions needed','Spend this week (Rs)')
for ($i=0;$i -lt $wh.Count;$i++){ $w.Cells.Item(3,$i+1).Value2 = $wh[$i] }
for ($k=1;$k -le 52;$k++){ $rr=$k+3; $w.Cells.Item($rr,1).Formula = [string]$k; $w.Cells.Item($rr,2).Formula = "=ProjectStart+(A$rr-1)*7" }
$w.Range('B4:B55').NumberFormat = 'dd mmm yyyy'
$wv = $w.Range('C4:C55').Validation; $wv.Delete(); $wv.Add(3,1,1,'Green,Amber,Red')
$rg = $w.Range('C4:C55')
$fc = $rg.FormatConditions.Add(1,3,'="Green"'); $fc.Interior.Color = (C 234 243 222)
$fc = $rg.FormatConditions.Add(1,3,'="Amber"'); $fc.Interior.Color = (C 250 238 218)
$fc = $rg.FormatConditions.Add(1,3,'="Red"'); $fc.Interior.Color = (C 252 235 235)
$x = $w.Range('A3:H3'); $x.Interior.Color = $DARK; $x.Font.Color = $WHITE; $x.Font.Bold = $true; $x.WrapText = $true
$cw = @(6,14,12,40,40,36,30,14); for($i=0;$i -lt 8;$i++){ $w.Columns.Item($i+1).ColumnWidth = $cw[$i] }
$w.Range('A3:H55').Borders.Item(12).Color = $GREY; $w.Range('D4:G55').WrapText = $true

# ---------- Risks ----------
$k = $wb.Worksheets.Item(5); $k.Name = 'Risks'
$k.Range('A1').Value2 = 'Risk register (review every Monday)'; $k.Range('A1').Font.Size = 14; $k.Range('A1').Font.Bold = $true; $k.Range('A1').Font.Color = $PEACOCK
$kh = @('#','Risk','Impact','Likelihood','Owner','What we do about it','Status'); for($i=0;$i -lt 7;$i++){ $k.Cells.Item(3,$i+1).Value2 = $kh[$i] }
$risks = @(
 @('Supplier API approval (TBO or RateHawk) is slow','High','Medium','Founder','Apply in week 1; start with whichever approves first; manual WhatsApp bookings meanwhile'),
 @('Developer delay on a milestone','High','Medium','PM','Pay per milestone; daily stand-up; cut scope (WhatsApp bot can follow launch)'),
 @('Hotel name leaks before payment','High','Low','Developer','Section 6 tests in every release; UAT leak check; photo review'),
 @('Too few hotels sign direct deals','Medium','Medium','Ops lead','Launch on wholesale rates; keep pitching; offer zero-fee first 3 months'),
 @('Razorpay or GST registration delayed','High','Low','CA','Start company setup in week 1; keep documents ready'),
 @('Low demand in the test','High','Medium','Founder','Go / no-go in week 7; change city, price or message before building more'),
 @('Ad costs per booking too high','Medium','Medium','Marketing','Weekly cost check; shift to creators, referrals and WhatsApp groups'),
 @('Support overload at launch','Medium','Medium','Ops lead','Ready replies from the playbook; cap daily bookings during soft launch'),
 @('Tax rules applied wrongly','High','Low','CA','CA signs off GST, TCS and TDS setup before launch'),
 @('Accident or unsafe activity operator','High','Low','Ops lead','Licence and insurance check before listing; reviews; remove an operator on the first serious complaint'),
 @('Unclear liability as a marketplace','High','Medium','Lawyer','Terms make each business responsible for its service; grievance process; platform insurance'),
 @('Supply spread too thin across categories','Medium','High','PM','Go deep in one city first; add a category only when the last one has steady bookings'),
 @('Low margin on flights','Medium','High','Founder','Small fixed fee per ticket; use flights to win repeat customers and sell hotel and cab add-ons')
)
$r=4; $n=1; foreach ($x in $risks){ $k.Cells.Item($r,1).Formula = [string]$n; for($i=0;$i -lt 5;$i++){ $k.Cells.Item($r,$i+2).Value2 = $x[$i] }; $k.Cells.Item($r,7).Value2 = 'Open'; $r++; $n++ }
$kl=$r-1
$kv = $k.Range("G4:G$kl").Validation; $kv.Delete(); $kv.Add(3,1,1,'Open,Watching,Closed')
$x = $k.Range('A3:G3'); $x.Interior.Color = $DARK; $x.Font.Color = $WHITE; $x.Font.Bold = $true
$kw = @(4,44,9,11,12,70,10); for($i=0;$i -lt 7;$i++){ $k.Columns.Item($i+1).ColumnWidth = $kw[$i] }
$k.Range("A3:G$kl").WrapText = $true; $k.Range("A3:G$kl").VerticalAlignment = -4160
$k.Range("A3:G$kl").Borders.Item(12).Color = $GREY

foreach ($sh in @($ws,$m,$t,$w,$k)) { $sh.PageSetup.Orientation = 2 }
$ws.PageSetup.Zoom = $false; $ws.PageSetup.FitToPagesWide = 1; $ws.PageSetup.FitToPagesTall = $false
$ws.Activate()
$wb.SaveAs($Out, 51)
$wb.Close($false)
"Saved $Out with $($tasks.Count) tasks"
} finally {
  $xl.Quit()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
}

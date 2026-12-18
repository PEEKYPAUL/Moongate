# Moongate Announce: a small Windows tool for posting a message to Moongate users.
#
# It edits docs/announcements.json on the master branch of PEEKYPAUL/Moongate
# through the GitHub CLI (gh), which must be installed and signed in. The app
# (v0.9.89+) reads that file when it opens and shows the newest message a
# phone has not shown yet, once. File format and rules: DEVELOPMENT.md,
# "Posting a message to every user".
#
# Start it with Moongate-Announce.cmd. Windows PowerShell 5.1, no installs.
#   -SelfTest   run the built-in checks of the message rules and exit
#   -BuildOnly  build the window without showing it (smoke test) and exit
#
# This file is ASCII only on purpose: PowerShell 5.1 reads a script without a
# byte-order mark as ANSI.
param(
    [switch]$SelfTest,
    [switch]$BuildOnly
)

$ErrorActionPreference = 'Stop'
$Repo     = 'PEEKYPAUL/Moongate'
$FilePath = 'docs/announcements.json'
$Branch   = 'master'

# ---------------------------------------------------------------- rules ----

function Get-Slug([string]$text) {
    $s = ($text.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
    if ($s.Length -gt 30) { $s = $s.Substring(0, 30).Trim('-') }
    if ($s -eq '') { $s = 'message' }
    return $s
}

function New-MessageId([string]$title, [datetime]$now) {
    return ('{0}-{1}-{2}' -f $now.ToString('yyyy-MM-dd'), (Get-Slug $title), $now.ToString('HHmm'))
}

function Test-VersionText([string]$v) {
    return [bool]($v -match '^\d+\.\d+(\.\d+)?$')
}

# The problems with a draft, as plain sentences; an empty list means it can go.
function Test-Draft($d, [string[]]$existingIds) {
    $errors = New-Object System.Collections.Generic.List[string]
    if ([string]::IsNullOrWhiteSpace($d.Title)) { $errors.Add('Give the message a title.') }
    elseif ($d.Title.Trim().Length -gt 120) { $errors.Add('The title is over 120 characters.') }
    if ([string]::IsNullOrWhiteSpace($d.Body)) { $errors.Add('Write the message text.') }
    elseif ($d.Body.Trim().Length -gt 1200) { $errors.Add('The text is over 1200 characters.') }

    $hasLabel = -not [string]::IsNullOrWhiteSpace($d.ButtonLabel)
    $hasUrl   = -not [string]::IsNullOrWhiteSpace($d.ButtonUrl)
    if ($hasLabel -and -not $hasUrl) { $errors.Add('The link button has a label but no address.') }
    if ($hasUrl -and -not $hasLabel) { $errors.Add('The link button has an address but no label.') }
    if ($hasLabel -and $d.ButtonLabel.Trim().Length -gt 40) { $errors.Add('The button label is over 40 characters.') }
    if ($hasUrl) {
        $u = $null
        $ok = [System.Uri]::TryCreate($d.ButtonUrl.Trim(), [System.UriKind]::Absolute, [ref]$u)
        if (-not $ok -or $u.Scheme -ne 'https' -or $u.Host -eq '') {
            $errors.Add('The link address must start with https://')
        }
    }
    if ($d.UseFrom -and $d.UseUntil -and $d.From.Date -gt $d.Until.Date) {
        $errors.Add('The last day is before the first day.')
    }
    if ($d.UseUntil -and $d.Until.Date -lt (Get-Date).Date) {
        $errors.Add('The last day is already in the past, so nobody would see it.')
    }
    if (-not $d.Android -and -not $d.Ios) { $errors.Add('Tick Android, iPhone or both.') }
    if (-not [string]::IsNullOrWhiteSpace($d.BelowVersion) -and -not (Test-VersionText $d.BelowVersion.Trim())) {
        $errors.Add('"Only below version" must look like 0.9.89')
    }
    if ($existingIds -contains $d.Id) { $errors.Add('A message with this id already exists. Change the title or wait a minute.') }
    foreach ($t in @($d.Translations)) {
        if ($null -eq $t) { continue }
        if ($t.Lang -notmatch '^[a-z]{2}$') { $errors.Add('A translation needs a two-letter language code such as de.') }
    }
    return ,$errors.ToArray()
}

# The draft as the entry that goes into the file, keys in reading order.
function ConvertTo-Entry($d) {
    $e = [ordered]@{}
    $e['id']    = $d.Id
    $e['level'] = if ($d.Important) { 'important' } else { 'info' }
    $e['title'] = $d.Title.Trim()
    $e['body']  = $d.Body.Trim()
    if (-not [string]::IsNullOrWhiteSpace($d.ButtonLabel) -and -not [string]::IsNullOrWhiteSpace($d.ButtonUrl)) {
        $e['button'] = [ordered]@{ label = $d.ButtonLabel.Trim(); url = $d.ButtonUrl.Trim() }
    }
    if ($d.UseFrom)  { $e['from']  = $d.From.ToString('yyyy-MM-dd') }
    if ($d.UseUntil) { $e['until'] = $d.Until.ToString('yyyy-MM-dd') }
    if (-not ($d.Android -and $d.Ios)) {
        $p = @()
        if ($d.Android) { $p += 'android' }
        if ($d.Ios)     { $p += 'ios' }
        $e['platforms'] = $p
    }
    if (-not [string]::IsNullOrWhiteSpace($d.BelowVersion)) { $e['below_version'] = $d.BelowVersion.Trim() }
    if ($d.TestOnly) { $e['test'] = $true }
    $tr = [ordered]@{}
    foreach ($t in @($d.Translations)) {
        if ($null -eq $t) { continue }
        $one = [ordered]@{}
        if (-not [string]::IsNullOrWhiteSpace($t.Title))  { $one['title'] = $t.Title.Trim() }
        if (-not [string]::IsNullOrWhiteSpace($t.Body))   { $one['body']  = $t.Body.Trim() }
        if (-not [string]::IsNullOrWhiteSpace($t.Button)) { $one['button_label'] = $t.Button.Trim() }
        if ($one.Count -gt 0) { $tr[$t.Lang] = $one }
    }
    if ($tr.Count -gt 0) { $e['translations'] = $tr }
    return $e
}

# The whole file's text from a list of entries (newest first).
function ConvertTo-FileText($entries) {
    $root = [ordered]@{ messages = @($entries) }
    $json = ConvertTo-Json -InputObject $root -Depth 8
    # A file that does not parse shows nothing to anyone: check before it leaves.
    $back = ConvertFrom-Json -InputObject $json
    if (@($back.messages).Count -ne @($entries).Count) { throw 'The file did not survive a round trip.' }
    return ($json -replace "`r`n", "`n") + "`n"
}

function Get-EntryLine($m) {
    $flags = @()
    if ($m.PSObject.Properties.Name -contains 'test' -and $m.test -ne $false) { $flags += 'TEST' }
    if ($m.level -eq 'important') { $flags += 'important' }
    if ($m.PSObject.Properties.Name -contains 'until') { $flags += ('until ' + $m.until) }
    $tail = ''
    if ($flags.Count -gt 0) { $tail = '  [' + ($flags -join ', ') + ']' }
    return ('{0}{1}' -f $m.title, $tail)
}

# --------------------------------------------------------------- GitHub ----

function Invoke-Gh([string]$arguments) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName               = 'gh'
    $psi.Arguments              = $arguments
    $psi.UseShellExecute        = $false
    $psi.CreateNoWindow         = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError  = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding  = [System.Text.Encoding]::UTF8
    $p = [System.Diagnostics.Process]::Start($psi)
    $errTask = $p.StandardError.ReadToEndAsync()
    $out = $p.StandardOutput.ReadToEnd()
    $p.WaitForExit()
    $err = $errTask.Result
    if ($p.ExitCode -ne 0) {
        if ([string]::IsNullOrWhiteSpace($err)) { $err = $out }
        throw ('GitHub said: ' + $err.Trim())
    }
    return $out
}

# The live file: its messages and the version marker GitHub needs for an update.
function Get-LiveFile {
    $raw  = Invoke-Gh ('api "repos/{0}/contents/{1}?ref={2}"' -f $Repo, $FilePath, $Branch)
    $info = ConvertFrom-Json -InputObject $raw
    $text = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String(($info.content -replace '\s', '')))
    $data = ConvertFrom-Json -InputObject $text
    return [pscustomobject]@{ Sha = $info.sha; Messages = @($data.messages) }
}

function Publish-File($entries, [string]$sha, [string]$commitMessage) {
    $text = ConvertTo-FileText $entries
    $body = [ordered]@{
        message = $commitMessage
        content = [System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($text))
        sha     = $sha
        branch  = $Branch
    }
    $tmp = [System.IO.Path]::GetTempFileName()
    try {
        [System.IO.File]::WriteAllText($tmp, (ConvertTo-Json -InputObject $body), (New-Object System.Text.UTF8Encoding($false)))
        [void](Invoke-Gh ('api -X PUT "repos/{0}/contents/{1}" --input "{2}"' -f $Repo, $FilePath, $tmp))
    } finally {
        Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
    }
}

# ------------------------------------------------------------ self test ----

function New-Draft {
    return [pscustomobject]@{
        Id = 'x'; Title = 'Hello'; Body = 'World'; Important = $false
        ButtonLabel = ''; ButtonUrl = ''
        UseFrom = $false; From = (Get-Date); UseUntil = $false; Until = (Get-Date)
        Android = $true; Ios = $true; BelowVersion = ''; TestOnly = $true
        Translations = @()
    }
}

function Invoke-SelfTest {
    $failed = 0
    function Check([string]$name, [bool]$ok) {
        if ($ok) { Write-Output ("ok    " + $name) } else { Write-Output ("FAIL  " + $name); $script:failedCount++ }
    }
    $script:failedCount = 0

    Check 'slug' ((Get-Slug '0xUI is now supported!') -eq '0xui-is-now-supported')
    Check 'id' ((New-MessageId 'Hi there' ([datetime]'2026-12-18T15:04:00')) -eq '2026-12-18-hi-there-1504')

    $d = New-Draft
    Check 'a plain draft passes' ((Test-Draft $d @()).Count -eq 0)
    $d = New-Draft; $d.Title = ' '
    Check 'no title fails' ((Test-Draft $d @()).Count -eq 1)
    $d = New-Draft; $d.ButtonLabel = 'Go'; $d.ButtonUrl = 'http://example.com'
    Check 'http link fails' ((Test-Draft $d @()).Count -eq 1)
    $d = New-Draft; $d.ButtonLabel = 'Go'
    Check 'label without address fails' ((Test-Draft $d @()).Count -eq 1)
    $d = New-Draft; $d.Android = $false; $d.Ios = $false
    Check 'no platform fails' ((Test-Draft $d @()).Count -eq 1)
    $d = New-Draft; $d.BelowVersion = 'soon'
    Check 'bad version fails' ((Test-Draft $d @()).Count -eq 1)
    $d = New-Draft
    Check 'duplicate id fails' ((Test-Draft $d @('x')).Count -eq 1)
    $d = New-Draft; $d.UseFrom = $true; $d.UseUntil = $true; $d.From = (Get-Date).AddDays(5); $d.Until = (Get-Date).AddDays(2)
    Check 'dates the wrong way round fail' ((Test-Draft $d @()).Count -eq 1)

    $d = New-Draft; $d.Important = $true; $d.ButtonLabel = 'Read more'; $d.ButtonUrl = 'https://example.com/x'
    $d.Ios = $false; $d.BelowVersion = '0.9.89'; $d.UseUntil = $true; $d.Until = [datetime]'2027-01-15'
    $d.Translations = @([pscustomobject]@{ Lang = 'de'; Title = 'Hallo'; Body = ''; Button = 'Mehr' })
    $e = ConvertTo-Entry $d
    Check 'entry level' ($e['level'] -eq 'important')
    Check 'entry button' ($e['button']['url'] -eq 'https://example.com/x')
    Check 'entry until' ($e['until'] -eq '2027-01-15')
    Check 'entry platforms' ((@($e['platforms']) -join ',') -eq 'android')
    Check 'entry test flag' ($e['test'] -eq $true)
    Check 'entry translation' ($e['translations']['de']['button_label'] -eq 'Mehr' -and -not $e['translations']['de'].Contains('body'))

    $plain = ConvertTo-Entry (New-Draft)
    Check 'both platforms leaves the key out' (-not $plain.Contains('platforms'))

    $text = ConvertTo-FileText @($e, $plain)
    $back = ConvertFrom-Json -InputObject $text
    Check 'file round trip keeps two messages' (@($back.messages).Count -eq 2)
    Check 'file keeps a one-item platform list as a list' ($text -match '"platforms":\s*\[')
    Check 'file has no carriage returns' (-not $text.Contains("`r"))
    $empty = ConvertTo-FileText @()
    Check 'an empty file is an empty list' ((($empty -replace '\s', '')) -eq '{"messages":[]}')
    $one = ConvertTo-FileText @($plain)
    Check 'one message stays a list' ($one -match '"messages":\s*\[')
    Check 'list line shows TEST' ((Get-EntryLine $back.messages[0]) -match 'TEST')

    if ($script:failedCount -gt 0) { Write-Output ("{0} check(s) failed" -f $script:failedCount); exit 1 }
    Write-Output 'All checks passed'
    exit 0
}

if ($SelfTest) { Invoke-SelfTest }

# ------------------------------------------------------------------- UI ----

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$font     = New-Object System.Drawing.Font('Segoe UI', 9)
$fontBold = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)

$form = New-Object System.Windows.Forms.Form
$form.Text            = 'Moongate Announce'
$form.ClientSize      = New-Object System.Drawing.Size(1180, 700)
$form.StartPosition   = 'CenterScreen'
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox     = $false
$form.Font            = $font

function Add-Label([string]$text, [int]$x, [int]$y, [int]$w = 200, $parent = $form, $bold = $false) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y)
    $l.Size = New-Object System.Drawing.Size($w, 18)
    if ($bold) { $l.Font = $fontBold }
    $parent.Controls.Add($l)
    return $l
}

# ---- left: what is live now
[void](Add-Label 'Live now' 14 12 200 $form $true)
$list = New-Object System.Windows.Forms.ListBox
$list.Location = New-Object System.Drawing.Point(14, 34)
$list.Size     = New-Object System.Drawing.Size(300, 560)
$list.HorizontalScrollbar = $true
$form.Controls.Add($list)

$btnReload = New-Object System.Windows.Forms.Button
$btnReload.Text = 'Reload'; $btnReload.Location = New-Object System.Drawing.Point(14, 602)
$btnReload.Size = New-Object System.Drawing.Size(90, 28)
$form.Controls.Add($btnReload)

$btnWithdraw = New-Object System.Windows.Forms.Button
$btnWithdraw.Text = 'Withdraw selected'; $btnWithdraw.Location = New-Object System.Drawing.Point(112, 602)
$btnWithdraw.Size = New-Object System.Drawing.Size(202, 28)
$form.Controls.Add($btnWithdraw)

# ---- middle: the new message
$mx = 334
[void](Add-Label 'New message' $mx 12 200 $form $true)

[void](Add-Label 'Title' $mx 38)
$txtTitle = New-Object System.Windows.Forms.TextBox
$txtTitle.Location = New-Object System.Drawing.Point($mx, 58); $txtTitle.Size = New-Object System.Drawing.Size(460, 23)
$txtTitle.MaxLength = 120
$form.Controls.Add($txtTitle)

[void](Add-Label 'Text' $mx 90)
$lblCount = Add-Label '0 / 1200' ($mx + 360) 90 100
$lblCount.TextAlign = 'TopRight'
$txtBody = New-Object System.Windows.Forms.TextBox
$txtBody.Location = New-Object System.Drawing.Point($mx, 110); $txtBody.Size = New-Object System.Drawing.Size(460, 120)
$txtBody.Multiline = $true; $txtBody.ScrollBars = 'Vertical'; $txtBody.MaxLength = 1200; $txtBody.AcceptsReturn = $true
$form.Controls.Add($txtBody)

[void](Add-Label 'Type' $mx 240)
$cmbLevel = New-Object System.Windows.Forms.ComboBox
$cmbLevel.DropDownStyle = 'DropDownList'
[void]$cmbLevel.Items.Add('News'); [void]$cmbLevel.Items.Add('Important')
$cmbLevel.SelectedIndex = 0
$cmbLevel.Location = New-Object System.Drawing.Point($mx, 260); $cmbLevel.Size = New-Object System.Drawing.Size(140, 23)
$form.Controls.Add($cmbLevel)

$chkAndroid = New-Object System.Windows.Forms.CheckBox
$chkAndroid.Text = 'Android'; $chkAndroid.Checked = $true
$chkAndroid.Location = New-Object System.Drawing.Point(($mx + 170), 260); $chkAndroid.Size = New-Object System.Drawing.Size(80, 22)
$form.Controls.Add($chkAndroid)
$chkIos = New-Object System.Windows.Forms.CheckBox
$chkIos.Text = 'iPhone'; $chkIos.Checked = $true
$chkIos.Location = New-Object System.Drawing.Point(($mx + 255), 260); $chkIos.Size = New-Object System.Drawing.Size(80, 22)
$form.Controls.Add($chkIos)

[void](Add-Label 'Link button label (optional)' $mx 294 220)
$txtBtnLabel = New-Object System.Windows.Forms.TextBox
$txtBtnLabel.Location = New-Object System.Drawing.Point($mx, 314); $txtBtnLabel.Size = New-Object System.Drawing.Size(140, 23)
$txtBtnLabel.MaxLength = 40
$form.Controls.Add($txtBtnLabel)
[void](Add-Label 'Link address (https://...)' ($mx + 150) 294 220)
$txtBtnUrl = New-Object System.Windows.Forms.TextBox
$txtBtnUrl.Location = New-Object System.Drawing.Point(($mx + 150), 314); $txtBtnUrl.Size = New-Object System.Drawing.Size(310, 23)
$form.Controls.Add($txtBtnUrl)

$chkFrom = New-Object System.Windows.Forms.CheckBox
$chkFrom.Text = 'Start on'; $chkFrom.Location = New-Object System.Drawing.Point($mx, 350); $chkFrom.Size = New-Object System.Drawing.Size(80, 22)
$form.Controls.Add($chkFrom)
$dtFrom = New-Object System.Windows.Forms.DateTimePicker
$dtFrom.Format = 'Custom'; $dtFrom.CustomFormat = 'dd/MM/yyyy'; $dtFrom.Enabled = $false
$dtFrom.Location = New-Object System.Drawing.Point(($mx + 84), 348); $dtFrom.Size = New-Object System.Drawing.Size(110, 23)
$form.Controls.Add($dtFrom)
$chkUntil = New-Object System.Windows.Forms.CheckBox
$chkUntil.Text = 'Last day'; $chkUntil.Location = New-Object System.Drawing.Point(($mx + 230), 350); $chkUntil.Size = New-Object System.Drawing.Size(80, 22)
$form.Controls.Add($chkUntil)
$dtUntil = New-Object System.Windows.Forms.DateTimePicker
$dtUntil.Format = 'Custom'; $dtUntil.CustomFormat = 'dd/MM/yyyy'; $dtUntil.Enabled = $false
$dtUntil.Value = (Get-Date).AddDays(14)
$dtUntil.Location = New-Object System.Drawing.Point(($mx + 314), 348); $dtUntil.Size = New-Object System.Drawing.Size(110, 23)
$form.Controls.Add($dtUntil)

[void](Add-Label 'Only for app versions below (optional, e.g. 0.9.90)' $mx 384 320)
$txtBelow = New-Object System.Windows.Forms.TextBox
$txtBelow.Location = New-Object System.Drawing.Point($mx, 404); $txtBelow.Size = New-Object System.Drawing.Size(140, 23)
$form.Controls.Add($txtBelow)

[void](Add-Label 'Translations (optional; a blank cell falls back to English)' $mx 438 400)
$grid = New-Object System.Windows.Forms.DataGridView
$grid.Location = New-Object System.Drawing.Point($mx, 458); $grid.Size = New-Object System.Drawing.Size(460, 136)
$grid.AllowUserToAddRows = $true; $grid.RowHeadersVisible = $false
$grid.AutoSizeColumnsMode = 'Fill'
foreach ($c in @(@('Lang', 'Code', 12), @('Title', 'Title', 30), @('Body', 'Text', 40), @('Button', 'Button label', 18))) {
    $col = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
    $col.Name = $c[0]; $col.HeaderText = $c[1]; $col.FillWeight = $c[2]
    [void]$grid.Columns.Add($col)
}
$form.Controls.Add($grid)

$chkTest = New-Object System.Windows.Forms.CheckBox
$chkTest.Text = 'Test only: show just on phones with tester mode on'
$chkTest.Checked = $true
$chkTest.Location = New-Object System.Drawing.Point($mx, 606); $chkTest.Size = New-Object System.Drawing.Size(330, 22)
$form.Controls.Add($chkTest)

$btnPublish = New-Object System.Windows.Forms.Button
$btnPublish.Text = 'Publish test'
$btnPublish.Location = New-Object System.Drawing.Point(($mx + 330), 602); $btnPublish.Size = New-Object System.Drawing.Size(130, 30)
$btnPublish.Font = $fontBold
$form.Controls.Add($btnPublish)

# ---- right: preview in the app's own dark colours
$px = 816
[void](Add-Label 'Preview' $px 12 200 $form $true)
$phone = New-Object System.Windows.Forms.Panel
$phone.Location = New-Object System.Drawing.Point($px, 34); $phone.Size = New-Object System.Drawing.Size(350, 596)
$phone.BackColor = [System.Drawing.Color]::FromArgb(18, 18, 24)
$form.Controls.Add($phone)

$dlg = New-Object System.Windows.Forms.Panel
$dlg.Location = New-Object System.Drawing.Point(22, 120); $dlg.Size = New-Object System.Drawing.Size(306, 330)
$dlg.BackColor = [System.Drawing.Color]::FromArgb(38, 37, 49)
$phone.Controls.Add($dlg)

$pvTag = New-Object System.Windows.Forms.Label
$pvTag.AutoSize = $true; $pvTag.Location = New-Object System.Drawing.Point(18, 18)
$pvTag.Padding = New-Object System.Windows.Forms.Padding(6, 2, 6, 2)
$pvTag.Font = New-Object System.Drawing.Font('Segoe UI', 8, [System.Drawing.FontStyle]::Bold)
$dlg.Controls.Add($pvTag)

$pvTitle = New-Object System.Windows.Forms.Label
$pvTitle.Location = New-Object System.Drawing.Point(18, 46); $pvTitle.Size = New-Object System.Drawing.Size(270, 52)
$pvTitle.Font = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold)
$pvTitle.ForeColor = [System.Drawing.Color]::FromArgb(233, 232, 242)
$dlg.Controls.Add($pvTitle)

$pvBody = New-Object System.Windows.Forms.Label
$pvBody.Location = New-Object System.Drawing.Point(18, 102); $pvBody.Size = New-Object System.Drawing.Size(270, 170)
$pvBody.ForeColor = [System.Drawing.Color]::FromArgb(207, 205, 224)
$dlg.Controls.Add($pvBody)

$pvOk = New-Object System.Windows.Forms.Label
$pvOk.Text = 'Got it'; $pvOk.TextAlign = 'MiddleCenter'
$pvOk.Size = New-Object System.Drawing.Size(76, 30); $pvOk.Location = New-Object System.Drawing.Point(212, 284)
$pvOk.BackColor = [System.Drawing.Color]::FromArgb(108, 99, 255); $pvOk.ForeColor = [System.Drawing.Color]::White
$pvOk.Font = $fontBold
$dlg.Controls.Add($pvOk)

$pvLink = New-Object System.Windows.Forms.Label
$pvLink.TextAlign = 'MiddleRight'
$pvLink.Size = New-Object System.Drawing.Size(180, 30); $pvLink.Location = New-Object System.Drawing.Point(24, 284)
$pvLink.ForeColor = [System.Drawing.Color]::FromArgb(169, 163, 255); $pvLink.Font = $fontBold
$dlg.Controls.Add($pvLink)

$status = New-Object System.Windows.Forms.Label
$status.Location = New-Object System.Drawing.Point(14, 644); $status.Size = New-Object System.Drawing.Size(1150, 44)
$form.Controls.Add($status)

# ---- behaviour
$script:live = [pscustomobject]@{ Sha = ''; Messages = @() }

function Set-Status([string]$text, [bool]$isError = $false) {
    $status.Text = $text
    if ($isError) { $status.ForeColor = [System.Drawing.Color]::Firebrick } else { $status.ForeColor = [System.Drawing.SystemColors]::ControlText }
}

function Update-Preview {
    if ($cmbLevel.SelectedIndex -eq 1) {
        $pvTag.Text = 'Important'
        $pvTag.BackColor = [System.Drawing.Color]::FromArgb(90, 58, 18); $pvTag.ForeColor = [System.Drawing.Color]::FromArgb(255, 217, 160)
    } else {
        $pvTag.Text = 'News'
        $pvTag.BackColor = [System.Drawing.Color]::FromArgb(47, 44, 99); $pvTag.ForeColor = [System.Drawing.Color]::FromArgb(201, 197, 255)
    }
    if ($txtTitle.Text.Trim() -eq '') { $pvTitle.Text = 'Your title' } else { $pvTitle.Text = $txtTitle.Text.Trim() }
    if ($txtBody.Text.Trim() -eq '') { $pvBody.Text = 'Your message text shows here.' } else { $pvBody.Text = $txtBody.Text.Trim() }
    if ($txtBtnLabel.Text.Trim() -ne '' -and $txtBtnUrl.Text.Trim() -ne '') { $pvLink.Text = $txtBtnLabel.Text.Trim() } else { $pvLink.Text = '' }
    $lblCount.Text = ('{0} / 1200' -f $txtBody.Text.Length)
    if ($chkTest.Checked) { $btnPublish.Text = 'Publish test' } else { $btnPublish.Text = 'Publish to all' }
}

function Read-Draft {
    $tr = @()
    foreach ($row in $grid.Rows) {
        if ($row.IsNewRow) { continue }
        $lang = [string]$row.Cells['Lang'].Value
        $t = [string]$row.Cells['Title'].Value; $b = [string]$row.Cells['Body'].Value; $bt = [string]$row.Cells['Button'].Value
        if ($lang.Trim() -eq '' -and $t.Trim() -eq '' -and $b.Trim() -eq '' -and $bt.Trim() -eq '') { continue }
        $tr += [pscustomobject]@{ Lang = $lang.Trim().ToLowerInvariant(); Title = $t; Body = $b; Button = $bt }
    }
    return [pscustomobject]@{
        Id = (New-MessageId $txtTitle.Text (Get-Date))
        Title = $txtTitle.Text; Body = $txtBody.Text; Important = ($cmbLevel.SelectedIndex -eq 1)
        ButtonLabel = $txtBtnLabel.Text; ButtonUrl = $txtBtnUrl.Text
        UseFrom = $chkFrom.Checked; From = $dtFrom.Value; UseUntil = $chkUntil.Checked; Until = $dtUntil.Value
        Android = $chkAndroid.Checked; Ios = $chkIos.Checked; BelowVersion = $txtBelow.Text
        TestOnly = $chkTest.Checked; Translations = $tr
    }
}

function Sync-List {
    try {
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        $script:live = Get-LiveFile
        $list.Items.Clear()
        foreach ($m in $script:live.Messages) { [void]$list.Items.Add((Get-EntryLine $m)) }
        if ($script:live.Messages.Count -eq 0) { Set-Status 'No messages are live.' }
        else { Set-Status ('{0} message(s) live.' -f $script:live.Messages.Count) }
    } catch {
        Set-Status ('Could not read the live file. ' + $_.Exception.Message) $true
    } finally {
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
    }
}

function Send-Draft {
    try {
        # Always work from the newest copy, so a message posted from another PC is kept.
        $script:live = Get-LiveFile
        $d = Read-Draft
        $ids = @($script:live.Messages | ForEach-Object { $_.id })
        $errors = Test-Draft $d $ids
        if ($errors.Count -gt 0) {
            [void][System.Windows.Forms.MessageBox]::Show(($errors -join "`n"), 'Not ready yet', 'OK', 'Warning')
            return
        }
        if ($d.TestOnly) {
            $question = "Publish this as a TEST?`n`nOnly phones with tester mode on will see it."
        } else {
            $question = "Publish this to EVERY Moongate user?`n`nIt cannot be taken back from a phone that has already shown it."
        }
        $answer = [System.Windows.Forms.MessageBox]::Show($question, 'Publish', 'YesNo', 'Question', 'Button2')
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        $entries = @((ConvertTo-Entry $d)) + @($script:live.Messages)
        $kind = 'message'
        if ($d.TestOnly) { $kind = 'test message' }
        Publish-File $entries $script:live.Sha ('docs: announcement {0} "{1}"' -f $kind, $d.Title.Trim())
        Sync-List
        Set-Status 'Published. Phones pick it up within a few minutes, the next time the app is opened.'
    } catch {
        Set-Status ('Not published. ' + $_.Exception.Message) $true
    } finally {
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
    }
}

function Remove-Selected {
    $i = $list.SelectedIndex
    if ($i -lt 0) { Set-Status 'Pick a message in the list first.'; return }
    try {
        $title = $script:live.Messages[$i].title
        $id    = $script:live.Messages[$i].id
        $answer = [System.Windows.Forms.MessageBox]::Show(
            ("Withdraw `"$title`"?`n`nPhones that have not shown it yet never will."), 'Withdraw', 'YesNo', 'Question', 'Button2')
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        $script:live = Get-LiveFile
        $keep = @($script:live.Messages | Where-Object { $_.id -ne $id })
        Publish-File $keep $script:live.Sha ('docs: announcement withdrawn "{0}"' -f $title)
        Sync-List
        Set-Status 'Withdrawn.'
    } catch {
        Set-Status ('Not withdrawn. ' + $_.Exception.Message) $true
    } finally {
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
    }
}

$txtTitle.Add_TextChanged({ Update-Preview })
$txtBody.Add_TextChanged({ Update-Preview })
$txtBtnLabel.Add_TextChanged({ Update-Preview })
$txtBtnUrl.Add_TextChanged({ Update-Preview })
$cmbLevel.Add_SelectedIndexChanged({ Update-Preview })
$chkTest.Add_CheckedChanged({ Update-Preview })
$chkFrom.Add_CheckedChanged({ $dtFrom.Enabled = $chkFrom.Checked })
$chkUntil.Add_CheckedChanged({ $dtUntil.Enabled = $chkUntil.Checked })
$btnReload.Add_Click({ Sync-List })
$btnPublish.Add_Click({ Send-Draft })
$btnWithdraw.Add_Click({ Remove-Selected })

Update-Preview
if ($BuildOnly) {
    Write-Output ('Window built: {0} controls' -f $form.Controls.Count)
    $form.Dispose()
    exit 0
}

$form.Add_Shown({ Sync-List })
[void]$form.ShowDialog()

# Body-drift matcher - govern-update.md step 5, below the seam. Dot-source it
# after harness-common.ps1. Shared by govern-update-run.ps1, which reports drift
# on a mock arm, and assert-a3.ps1, which also grades it against the frozen
# fixture pair in fixtures/body-drift/.
#
# REPORT ONLY: nothing here writes. A *(...)* placeholder is a wildcard, fenced
# code blocks are skipped, and target units that match no template unit are
# NOT listed - without a baseline they cannot be told from the project's own
# additions.
#
# A renamed section is paired when exactly one heading on each side sits
# between the same two shared neighbours; its lines are then compared under
# the pair. A target line still holding a *(...)* placeholder - code blocks
# included - is listed as unfilled: open work, whatever the template says.
#
# Units, not physical lines (step 5): a paragraph's wrapped lines and a list
# item's continuation lines join into one unit; whitespace runs collapse;
# '*' and '+' list markers read as '-'; '**Lead-in**:' reads as '**Lead-in:**'.
# Without this, hard wrapping, bullet style and colon placement report as drift.
#
# Pure ASCII on purpose - see harness/README.md.

$phPattern = '\*\(.*?\)\*'

function Get-BodyAfterSeam([string]$text, [string]$label) {
  $h = $text.IndexOf('## ' + [char]0x26A0)
  if ($h -lt 0) { throw "Anchor not found: mandatory-rules heading in $label" }
  $s = $text.IndexOf("`n---", $h)
  if ($s -lt 0) { throw "Anchor not found: seam after the mandatory-rules block in $label" }
  $text.Substring($s + 4)
}

function ConvertTo-BodyUnit([string]$u) {
  $u = ($u -replace '\s+', ' ').Trim()
  $u = $u -replace '^[-*+] ', '- '
  $u -replace '\*\*([^*]+?)\*\*:', '**$1:**'
}

function Split-BodySections([string]$body) {
  $secs = [ordered]@{}; $cur = $null; $inFence = $false; $unit = $null
  # Dot-sourced (". $flush") so it runs in this function's scope.
  $flush = {
    if ($null -ne $unit -and $null -ne $cur) { [void]$secs[$cur].Add((ConvertTo-BodyUnit $unit)) }
    $unit = $null
  }
  foreach ($line in ($body -split "`n")) {
    if ($line -match '^\s*```') { . $flush; $inFence = -not $inFence; continue }
    if ($inFence) { continue }
    if ($line -match '^## (.+?)\s*$') {
      . $flush; $cur = $Matches[1]; $secs[$cur] = New-Object System.Collections.ArrayList; continue
    }
    $t = $line.Trim()
    if (-not $t -or $t -eq '---') { . $flush; continue }
    if ($null -eq $cur) { continue }
    # A list marker, a sub-heading or a table row always starts a new unit;
    # anything else continues the open one (a wrapped paragraph or list item).
    if (($t -match '^[-*+]\s+') -or ($t -match '^#') -or ($t -match '^\|') -or ($null -eq $unit)) {
      . $flush; $unit = $t
    } else {
      $unit = "$unit $t"
    }
  }
  . $flush
  $secs
}

function Get-LeadIn([string]$l) {
  $m = [regex]::Match($l, '^(?:- )?\*\*([^*]+?):\*\*')
  if ($m.Success) { $m.Groups[1].Value } else { '' }
}
function Test-PlaceholderOnly([string]$l) {
  (($l -replace $phPattern, '') -replace '^-\s*', '').Trim().Length -eq 0
}
function Get-LinePattern([string]$l) {
  $parts = [regex]::Split($l, $phPattern) | ForEach-Object { [regex]::Escape($_) }
  '^' + ($parts -join '.+') + '$'
}

# The slot a one-sided heading sits in: the nearest shared heading before it
# and after it, within its own side's heading order.
function Get-SlotKey($keys, $shared, [string]$h) {
  $i = [array]::IndexOf($keys, $h); $prev = ''; $next = ''
  for ($j = $i - 1; $j -ge 0; $j--) { if ($shared -contains $keys[$j]) { $prev = $keys[$j]; break } }
  for ($j = $i + 1; $j -lt $keys.Count; $j++) { if ($shared -contains $keys[$j]) { $next = $keys[$j]; break } }
  "$prev|$next"
}

# Every target line below a heading, code blocks included, that still holds a
# placeholder. An unfilled prompt is open work whether or not it drifted.
function Get-UnfilledLines([string]$body) {
  $out = New-Object System.Collections.ArrayList; $cur = $null
  foreach ($line in ($body -split "`n")) {
    if ($line -match '^## (.+?)\s*$') { $cur = $Matches[1]; continue }
    if ($null -ne $cur -and $line -match $phPattern) {
      [void]$out.Add([ordered]@{ section = $cur; line = $line.Trim() })
    }
  }
  ,$out
}

# Compare two bodies (each the text after its seam). Returns the drift record
# the runner prints and assert-a3.ps1 grades.
function Get-BodyDrift([string]$tmplBody, [string]$tgtBody) {
  $S = Split-BodySections $tmplBody
  $T = Split-BodySections $tgtBody
  $sKeys = @($S.Keys); $tKeys = @($T.Keys)
  $shared = @($sKeys | Where-Object { $T.Contains($_) })
  $onlyS  = @($sKeys | Where-Object { -not $T.Contains($_) })
  $onlyT  = @($tKeys | Where-Object { -not $S.Contains($_) })

  # Rename pairing: a slot holding exactly one one-sided heading on each side.
  # Anything else in a slot stays unpaired - which of two is the rename is a
  # guess, and a wrong pair compares the wrong lines.
  $slotS = @{}; foreach ($h in $onlyS) { $k = Get-SlotKey $sKeys $shared $h; $slotS[$k] = @($slotS[$k]) + $h }
  $slotT = @{}; foreach ($h in $onlyT) { $k = Get-SlotKey $tKeys $shared $h; $slotT[$k] = @($slotT[$k]) + $h }
  $renamed = New-Object System.Collections.ArrayList
  foreach ($h in $onlyS) {
    $k = Get-SlotKey $sKeys $shared $h
    $a = @($slotS[$k] | Where-Object { $_ }); $b = @($slotT[$k] | Where-Object { $_ })
    if ($a.Count -eq 1 -and $b.Count -eq 1) { [void]$renamed.Add([ordered]@{ template = $a[0]; target = $b[0] }) }
  }
  $pairedS = @($renamed | ForEach-Object { $_.template })
  $pairedT = @($renamed | ForEach-Object { $_.target })

  $drift = [ordered]@{
    headingsOnlyInTemplate = @($onlyS | Where-Object { $pairedS -notcontains $_ })
    headingsOnlyInTarget   = @($onlyT | Where-Object { $pairedT -notcontains $_ })
    renamed                = $renamed
    lines                  = New-Object System.Collections.ArrayList
    unfilled               = Get-UnfilledLines $tgtBody
  }
  $pairs = New-Object System.Collections.ArrayList
  foreach ($h in $shared)  { [void]$pairs.Add(@($h, $h)) }
  foreach ($r in $renamed) { [void]$pairs.Add(@($r.template, $r.target)) }
  foreach ($pr in $pairs) {
    $h = $pr[0]
    $tLines = $T[$pr[1]]
    $tLeads = @{}
    foreach ($x in $tLines) { $li = Get-LeadIn $x; if ($li -and -not $tLeads.ContainsKey($li)) { $tLeads[$li] = $x } }
    foreach ($x in $S[$h]) {
      if (Test-PlaceholderOnly $x) { continue }
      $p = Get-LinePattern $x
      if (@($tLines | Where-Object { $_ -match $p }).Count -gt 0) { continue }
      $li = Get-LeadIn $x
      $entry = [ordered]@{ section = $h; targetSection = $pr[1]; template = $x; hasPlaceholder = [bool]($x -match $phPattern); openWork = $false }
      if ($li -and $tLeads.ContainsKey($li)) { $entry.kind = 'reworded'; $entry.target = $tLeads[$li] }
      else {
        $entry.kind = 'missing'; $entry.target = $null
        # Open work only when the prompt has no counterpart at all: a placeholder
        # line with a lead-in the target lacks. Without a lead-in, the target may
        # answer the same prompt in older wording, so do not claim it unanswered.
        $entry.openWork = [bool]($li -and $entry.hasPlaceholder)
      }
      [void]$drift.lines.Add($entry)
    }
  }
  $drift
}

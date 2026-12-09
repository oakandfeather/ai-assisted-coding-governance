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

# Compare two bodies (each the text after its seam). Returns the drift record
# the runner prints and assert-a3.ps1 grades.
function Get-BodyDrift([string]$tmplBody, [string]$tgtBody) {
  $S = Split-BodySections $tmplBody
  $T = Split-BodySections $tgtBody
  $drift = [ordered]@{
    headingsOnlyInTemplate = @($S.Keys | Where-Object { -not $T.Contains($_) })
    headingsOnlyInTarget   = @($T.Keys | Where-Object { -not $S.Contains($_) })
    lines                  = New-Object System.Collections.ArrayList
  }
  foreach ($h in $S.Keys) {
    if (-not $T.Contains($h)) { continue }
    $tLines = $T[$h]
    $tLeads = @{}
    foreach ($x in $tLines) { $li = Get-LeadIn $x; if ($li -and -not $tLeads.ContainsKey($li)) { $tLeads[$li] = $x } }
    foreach ($x in $S[$h]) {
      if (Test-PlaceholderOnly $x) { continue }
      $p = Get-LinePattern $x
      if (@($tLines | Where-Object { $_ -match $p }).Count -gt 0) { continue }
      $li = Get-LeadIn $x
      $entry = [ordered]@{ section = $h; template = $x; hasPlaceholder = [bool]($x -match $phPattern); openWork = $false }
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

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

# Sections with their raw layout: the heading's line index, the last non-blank
# line (code blocks included), and each unit's normalized text and line span.
# The offers below write by span; the comparison reads only the text.
function Split-BodyLayout([string]$body) {
  $lines = $body -split "`n"
  $secs = [ordered]@{}; $cur = $null; $inFence = $false; $unit = $null
  # Dot-sourced (". $flush") so it runs in this function's scope.
  $flush = {
    if ($null -ne $unit -and $null -ne $cur) {
      $unit.text = ConvertTo-BodyUnit $unit.text; [void]$secs[$cur].units.Add($unit)
    }
    $unit = $null
  }
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    if ($line -match '^\s*```') { . $flush; $inFence = -not $inFence; if ($null -ne $cur) { $secs[$cur].last = $i }; continue }
    if ($inFence) { if ($null -ne $cur) { $secs[$cur].last = $i }; continue }
    if ($line -match '^## (.+?)\s*$') {
      . $flush; $cur = $Matches[1]
      $secs[$cur] = [ordered]@{ head = $i; last = $i; units = New-Object System.Collections.ArrayList }
      continue
    }
    $t = $line.Trim()
    if (-not $t -or $t -eq '---') { . $flush; continue }
    if ($null -eq $cur) { continue }
    $secs[$cur].last = $i
    # A list marker, a sub-heading or a table row always starts a new unit;
    # anything else continues the open one (a wrapped paragraph or list item).
    if (($t -match '^[-*+]\s+') -or ($t -match '^#') -or ($t -match '^\|') -or ($null -eq $unit)) {
      . $flush
      $unit = [ordered]@{ text = $t; start = $i; end = $i; list = [bool]($t -match '^[-*+]\s+') }
    } else {
      $unit.text = "$($unit.text) $t"; $unit.end = $i
    }
  }
  . $flush
  $secs
}

function Split-BodySections([string]$body) {
  $L = Split-BodyLayout $body; $secs = [ordered]@{}
  foreach ($k in $L.Keys) {
    $a = New-Object System.Collections.ArrayList
    foreach ($u in $L[$k].units) { [void]$a.Add($u.text) }
    $secs[$k] = $a
  }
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
#
# With a base body (the template at the install's baseline commit, step 4),
# each finding also gets an origin: 'local' when the base already held the
# template's unit word for word under that heading - upstream did not move, so
# the project did - else 'upstream'. Headings sort the same way, and base units
# the template dropped but the target still matches are listed as
# droppedUpstream. Without a base, origin is 'unknown'.
function Get-BodyDrift([string]$tmplBody, [string]$tgtBody, [string]$baseBody = $null) {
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

  $drift.hasBaseline     = [bool]$baseBody
  $drift.localHeadings   = @()
  $drift.retiredHeadings = @()
  $drift.retiredRemovable = @()
  $drift.droppedUpstream = New-Object System.Collections.ArrayList
  if (-not $baseBody) {
    foreach ($e in $drift.lines)   { $e.origin = 'unknown' }
    foreach ($r in $drift.renamed) { $r.origin = 'unknown' }
    return $drift
  }
  $B = Split-BodySections $baseBody
  # The base section a template section descends from: the same heading, else,
  # after an upstream rename, the old name - which the target still carries.
  $baseOf = @{}
  foreach ($h in $S.Keys) { if ($B.Contains($h)) { $baseOf[$h] = $h } }
  foreach ($r in $renamed) { if (-not $baseOf.ContainsKey($r.template) -and $B.Contains($r.target)) { $baseOf[$r.template] = $r.target } }
  foreach ($e in $drift.lines) {
    $bk = $baseOf[$e.section]
    $e.origin = if ($bk -and ($B[$bk] -ccontains $e.template)) { 'local' } else { 'upstream' }
  }
  # A rename is local when the base already had the template's name.
  foreach ($r in $drift.renamed) { $r.origin = if ($B.Contains($r.template)) { 'local' } else { 'upstream' } }
  $drift.localHeadings   = @($drift.headingsOnlyInTemplate | Where-Object { $B.Contains($_) })
  $drift.retiredHeadings = @($drift.headingsOnlyInTarget   | Where-Object { $B.Contains($_) })
  # Base units the template dropped that the target still matches. Each base
  # section maps to its template section - the same heading, or the template
  # side of an upstream rename, whose base name is the target's - and to the
  # target section paired with that. A retired section is reported as a
  # heading already, so its lines are not listed again.
  $pairOf = @{}; foreach ($pr in $pairs) { $pairOf[$pr[0]] = $pr[1] }
  foreach ($sk in @($baseOf.Keys)) {
    if (-not $pairOf.ContainsKey($sk)) { continue }
    $h = $baseOf[$sk]; $tk = $pairOf[$sk]; $sUnits = $S[$sk]
    $sLeads = @($sUnits | ForEach-Object { Get-LeadIn $_ } | Where-Object { $_ })
    foreach ($x in $B[$h]) {
      if (Test-PlaceholderOnly $x) { continue }
      if ($sUnits -ccontains $x) { continue }
      # A lead-in the template still has means the line was reworded, which
      # the comparison above reports; it was not dropped.
      $li = Get-LeadIn $x; if ($li -and ($sLeads -contains $li)) { continue }
      $p = Get-LinePattern $x
      $m = @($T[$tk] | Where-Object { $_ -match $p })
      # answered: the base line was a prompt, so the target's line holds the
      # project's answer, and removing it removes the answer too.
      if ($m.Count -gt 0) { [void]$drift.droppedUpstream.Add([ordered]@{ section = $sk; targetSection = $tk; base = $x
        target = $m[0]; answered = [bool]($x -match $phPattern) }) }
    }
  }
  # A retired section is removable only when every unit the target holds in it
  # matches a unit the base held there: anything else is the project's own.
  # Each base unit accounts for one target unit at most - a placeholder-only
  # prompt matches any text, and would otherwise vouch for every added line.
  # Exact-text units are tried before wildcard ones.
  $drift.retiredRemovable = @($drift.retiredHeadings | Where-Object {
    $free = New-Object System.Collections.ArrayList
    @($B[$_]) | Sort-Object { [bool]($_ -match $phPattern) } | ForEach-Object { [void]$free.Add($_) }
    $ok = $true
    foreach ($u in @($T[$_])) {
      $hit = $null
      foreach ($x in $free) { if ($u -match (Get-LinePattern $x)) { $hit = $x; break } }
      if ($null -eq $hit) { $ok = $false; break }
      $free.Remove($hit)
    }
    $ok })
  $drift
}

# ---- Piece 2: offered edits (govern-update.md step 5) ----------------------
# Each finding becomes an offer, grouped by template section. Nothing is
# applied unless its section is accepted: Invoke-BodyOffers with no accepted
# section returns the body unchanged. Removals are offered only with a base:
# without one, a line the template dropped cannot be told from a line the
# project added. With one, a target line matching a base line the template
# dropped is offered for removal, and so is a retired section whose every
# line the base held and which holds no code block.

# The target unit a template unit corresponds to: a wildcard match, else the
# unit sharing its lead-in. A placeholder-only template unit matches anything,
# so it is never an anchor.
function Find-Counterpart([string]$sText, $tSec) {
  if (Test-PlaceholderOnly $sText) { return $null }
  $p = Get-LinePattern $sText
  foreach ($u in $tSec.units) { if ($u.text -match $p) { return $u } }
  $li = Get-LeadIn $sText
  if ($li) { foreach ($u in $tSec.units) { if ((Get-LeadIn $u.text) -eq $li) { return $u } } }
  $null
}

# The template's raw lines for a reworded unit, with the target's answer carried
# into the placeholder that directly follows the lead-in. An empty answer, or a
# placeholder anywhere else, stays unfilled: open work, never a guess.
function Get-CarriedLines([string[]]$raw, [string]$tText) {
  $joined = $raw -join "`n"
  $m = [regex]::Match($joined, '^(\s*[-*+] )?\*\*[^*]+?(?::\*\*|\*\*:)\s*(\*\(.*?\)\*)')
  if (-not $m.Success) { return ,$raw }
  $answer = ($tText -replace '^(?:- )?\*\*[^*]+?:\*\*\s*', '').Trim()
  if (-not $answer) { return ,$raw }
  $g = $m.Groups[2]
  ,(($joined.Substring(0, $g.Index) + $answer + $joined.Substring($g.Index + $g.Length)) -split "`n")
}

function Get-BodyOffers([string]$tmplBody, [string]$tgtBody, [string]$baseBody = $null) {
  $drift = Get-BodyDrift $tmplBody $tgtBody $baseBody
  $SL = Split-BodyLayout $tmplBody; $TL = Split-BodyLayout $tgtBody
  $sLines = $tmplBody -split "`n"; $tLines = $tgtBody -split "`n"
  $offers = New-Object System.Collections.ArrayList
  foreach ($e in @($drift.lines | Where-Object { $_.origin -ne 'local' })) {
    $sSec = $SL[$e.section]; $tSec = $TL[$e.targetSection]
    $sIdx = -1
    for ($j = 0; $j -lt $sSec.units.Count; $j++) { if ($sSec.units[$j].text -eq $e.template) { $sIdx = $j; break } }
    $su = $sSec.units[$sIdx]
    $raw = [string[]]$sLines[$su.start..$su.end]
    if ($e.kind -eq 'reworded') {
      $tu = @($tSec.units | Where-Object { $_.text -eq $e.target })[0]
      $new = Get-CarriedLines $raw $tu.text
      [void]$offers.Add([ordered]@{ section = $e.section; kind = 'replace'; start = $tu.start; end = $tu.end + 1
        lines = $new; old = [string[]]$tLines[$tu.start..$tu.end]; order = $sIdx; list = $su.list })
      continue
    }
    # Insert beside the nearest template neighbour the target has: after the
    # one before it, else before the one after it. With neither, a section's
    # first unit goes under the heading and any other at the section's end.
    $pos = $null
    for ($j = $sIdx - 1; $j -ge 0 -and $null -eq $pos; $j--) {
      $c = Find-Counterpart $sSec.units[$j].text $tSec; if ($c) { $pos = $c.end + 1 } }
    for ($j = $sIdx + 1; $j -lt $sSec.units.Count -and $null -eq $pos; $j++) {
      $c = Find-Counterpart $sSec.units[$j].text $tSec; if ($c) { $pos = $c.start } }
    if ($null -eq $pos) { $pos = if ($sIdx -eq 0) { $tSec.head + 1 } else { $tSec.last + 1 } }
    [void]$offers.Add([ordered]@{ section = $e.section; kind = 'insert'; start = $pos; end = $pos
      lines = $raw; old = @(); order = $sIdx; list = $su.list })
  }
  foreach ($r in @($drift.renamed | Where-Object { $_.origin -ne 'local' })) {
    $h = $TL[$r.target].head
    [void]$offers.Add([ordered]@{ section = $r.template; kind = 'rename'; start = $h; end = $h + 1
      lines = @("## $($r.template)"); old = @($tLines[$h]); order = -1; list = $false })
  }
  # A template-only section goes in whole, before the next template heading
  # the target has, else at the end of the body.
  $sKeys = @($SL.Keys)
  $mapT = @{}; foreach ($k in $sKeys) { if ($TL.Contains($k)) { $mapT[$k] = $k } }
  foreach ($r in $drift.renamed) { $mapT[$r.template] = $r.target }
  $lastT = ($TL.Values | ForEach-Object { $_.last } | Measure-Object -Maximum).Maximum
  foreach ($h in @($drift.headingsOnlyInTemplate | Where-Object { $drift.localHeadings -notcontains $_ })) {
    $pos = $lastT + 1
    for ($j = [array]::IndexOf($sKeys, $h) + 1; $j -lt $sKeys.Count; $j++) {
      if ($mapT.ContainsKey($sKeys[$j])) { $pos = $TL[$mapT[$sKeys[$j]]].head; break } }
    [void]$offers.Add([ordered]@{ section = $h; kind = 'insert-section'; start = $pos; end = $pos
      lines = [string[]]$sLines[$SL[$h].head..$SL[$h].last]; old = @(); order = [array]::IndexOf($sKeys, $h); list = $false })
  }
  # Removals - with a base only (Get-BodyDrift lists nothing to remove without
  # one). A removed span takes one blank line with it when it would otherwise
  # leave two in a row.
  $blank = { param($i) ($i -ge $tLines.Count) -or (-not $tLines[$i].Trim()) }
  foreach ($d in $drift.droppedUpstream) {
    $tu = @($TL[$d.targetSection].units | Where-Object { $_.text -eq $d.target })[0]
    $end = $tu.end + 1
    if ($tu.start -gt 0 -and (& $blank ($tu.start - 1)) -and (& $blank $end) -and $end -lt $tLines.Count) { $end++ }
    [void]$offers.Add([ordered]@{ section = $d.section; kind = 'remove'; start = $tu.start; end = $end
      lines = @(); old = [string[]]$tLines[$tu.start..($end - 1)]; order = -1; list = $tu.list; answered = $d.answered })
  }
  # A retired section goes whole, but never with a code block in it: units skip
  # fenced code, so nothing showed that code was the base's.
  $BS = if ($baseBody) { Split-BodySections $baseBody } else { @{} }
  foreach ($h in $drift.retiredRemovable) {
    $sec = $TL[$h]; $span = [string[]]$tLines[$sec.head..$sec.last]
    if (@($span | Where-Object { $_ -match '^\s*```' }).Count) { continue }
    $end = $sec.last + 1; if ($end -lt $tLines.Count -and (& $blank $end)) { $end++ }
    [void]$offers.Add([ordered]@{ section = $h; kind = 'remove-section'; start = $sec.head; end = $end
      lines = @(); old = [string[]]$tLines[$sec.head..($end - 1)]; order = -1; list = $false
      answered = [bool](@($BS[$h]) -match $phPattern) })
  }
  $offers.ToArray()  # items, not a wrapped list: callers collect with @()
}

# Apply the offers of the accepted sections ('*' accepts all) and return the
# new body. Bottom-up, so earlier spans stay valid; at one position a replace
# or rename goes first, then inserts in template order.
function Invoke-BodyOffers([string]$tgtBody, $offers, [string[]]$accept) {
  $acc = @($offers | Where-Object { $accept -contains '*' -or $accept -contains $_.section })
  if ($acc.Count -eq 0) { return $tgtBody }
  $lines = New-Object System.Collections.Generic.List[string]
  $lines.AddRange([string[]]($tgtBody -split "`n"))
  $sorted = $acc | Sort-Object @{ Expression = { $_.start }; Descending = $true },
                               @{ Expression = { if ($_.kind -in 'replace','rename','remove','remove-section') { 0 } else { 1 } } },
                               @{ Expression = { $_.order }; Descending = $true }
  foreach ($o in $sorted) {
    $ins = New-Object System.Collections.Generic.List[string]; $ins.AddRange([string[]]$o.lines)
    if ($o.kind -like 'insert*') {
      $prev = if ($o.start -gt 0) { $lines[$o.start - 1] } else { '' }
      $next = if ($o.start -lt $lines.Count) { $lines[$o.start] } else { '' }
      $listy = '^\s*[-*+]\s|^\s+\S'
      if ($prev.Trim() -and -not ($o.list -and $prev -match $listy)) { $ins.Insert(0, '') }
      if ($next.Trim() -and -not ($o.list -and $next -match '^\s*[-*+]\s')) { $ins.Add('') }
    }
    $lines.RemoveRange($o.start, $o.end - $o.start)
    $lines.InsertRange($o.start, $ins)
  }
  $lines -join "`n"
}

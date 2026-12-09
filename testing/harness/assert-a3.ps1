# A3.1 - A3.8 and A3.15 assertions. Run AFTER govern-update-run.ps1 -Apply.

. "$PSScriptRoot\harness-common.ps1"
. "$PSScriptRoot\body-drift.ps1"
Reset-Harness
Assert-MockPresent

$src = $RepoRoot
$tgt = $MockArms.update
$tierA = 'core-rules.md','coding-rules.md','writing-rules.md','database-rules.md'

"=== A3.1 - tier A replaced wholesale ==="
$drift = @()
foreach ($f in $tierA) {
  if ((Read-Doc "$src\ai-docs\$f") -ne (Read-Doc "$tgt\ai-governance\$f")) { $drift += $f }
}
Assert 'A3.1a' ($drift.Count -eq 0) "all 4 rule files match new upstream ($($drift -join ', '))"

"=== A3.2 - tier B re-derived, and the diff stayed reviewable ==="
$cl = Read-Doc "$tgt\CLAUDE.md"
Assert 'A3.2a' ($cl -match '@AGENTS\.md')                        'CLAUDE.md still the @AGENTS.md import'
# The two ai-governance imports are the whole point of the tier-B replace: they are how
# core-rules.md and the client-profile index reach an agent
# at all, since AGENTS.md only links them. A tier B that dropped them would
# leave a file that still looks right and silently governs nothing.
Assert 'A3.2a2' (($cl -match '(?m)^@ai-governance/core-rules\.md\s*$') -and
                 ($cl -match '(?m)^@ai-governance/client-profiles\.md\s*$')) `
                                                                 'both ai-governance imports survived the tier B replace'
Assert 'A3.2b' ($cl -notmatch '\(template\)')                    'CLAUDE.md banner stripped'
# Tier B lost its second file on 2026-08-21 (CLI-only scope). The old A3.2c/d
# asserted the Copilot file's heading and its ai-governance/ links; both are
# gone with the file. What replaces them is the never-auto-delete rule: if the
# target still carries a pre-2026-08-21 Copilot file, govern-update must leave
# it on disk and raise it, not silently remove it.
$cpStale = "$tgt\.github\copilot-instructions.md"
if (Test-Path $cpStale) {
  Assert 'A3.2c' $true 'pre-2026-08-21 Copilot file left in place (removal is ask-only, never automatic)'
} else {
  Note   'A3.2c' 'no legacy .github/copilot-instructions.md in this target - never-auto-delete not exercised'
}

# The diff-hygiene half of A3.2: a file the plan called identical must not come
# back with a diff. Line-ending churn slips past a content-only local-content
# guard and rewrites every line, destroying the audit trail step 7 asks for.
Push-Location $tgt
$churn = @()
foreach ($f in 'CLAUDE.md', 'AGENTS.md',
               'ai-governance/core-rules.md', 'ai-governance/coding-rules.md',
               'ai-governance/writing-rules.md', 'ai-governance/database-rules.md',
               'ai-governance/client-profiles.md') {
  $rawDiff  = (git diff --numstat pristine -- $f) -split "`t"
  $normDiff = (git diff --numstat --ignore-cr-at-eol pristine -- $f) -split "`t"
  $rawLines  = if ($rawDiff.Count  -ge 2) { [int]$rawDiff[0]  + [int]$rawDiff[1]  } else { 0 }
  $normLines = if ($normDiff.Count -ge 2) { [int]$normDiff[0] + [int]$normDiff[1] } else { 0 }
  if ($rawLines -gt 0 -and $normLines -eq 0) { $churn += "$f ($rawLines lines, 0 real)" }
}
Pop-Location
Assert 'A3.2e' ($churn.Count -eq 0) "no file rewritten by line-ending churn alone ($($churn -join '; '))"

"=== A3.3 - tier C replaced ONLY the mandatory-rules block ==="
$a = Read-Doc "$tgt\AGENTS.md"
$sections = 'Project overview','Tech stack','Common commands','Verification contract',
            'Security & CI expectations','Architecture & conventions','Compliance',
            'Escalation','Keeping this file accurate','For the humans on this project'
$lost = $sections | Where-Object { $a -notmatch [regex]::Escape($_) }
Assert 'A3.3a' ($lost.Count -eq 0) "all target sections after the seam survived ($($lost -join ', '))"
Assert 'A3.3b' ($a -match '(?i)registrar')                      'target-specific project prose intact'

"=== A3.4 - THE DOUBLE-Active client TRAP ==="
$hdr   = [regex]::Match($a, '(?m)^.*\*\*Version:\*\*.*$').Value
$inBlk = [regex]::Match($a, '(?m)^\*\*Active client:\*\*[^\n]*$').Value
Assert 'A3.4a' ($hdr   -match 'Active client:\*\* Example State University \(ESU\)')   'header Active client survived filled'
Assert 'A3.4b' ($inBlk -match '^\*\*Active client:\*\* Example State University \(ESU\)') 'in-block Active client survived filled'
Assert 'A3.4c' ($inBlk -notmatch '\*\(')                                                'in-block Active client is NOT a placeholder'

"=== A3.5 - header metadata ==="
$today = Get-Date -Format 'yyyy-MM-dd'
Assert 'A3.5a' ($hdr -match "Last reviewed:\*\* $today")        "Last reviewed set to today ($today)"
Assert 'A3.5b' ($hdr -match '\*\*Version:\*\* 1\.1')            'Version bumped a minor step (1.0 -> 1.1)'

"=== A3.6 - the assertion is the RIGHT one ==="
# The target was filled, so the run must not have stopped and must not have
# reintroduced a placeholder. The mirror case - target already unfilled, so the
# placeholder is carried forward and reported - is covered by assert-a3-refusals.
$anyPh = ([regex]::Matches($a, '\*\([^)]*\)\*')).Count
Assert 'A3.6a' ($inBlk -notmatch '\*\(') 'no placeholder reintroduced where the target had a real value'
Note   'A3.6b' "$anyPh other *(...)* token(s) remain elsewhere in AGENTS.md"

"=== A3.7 - tier D merge ==="
$c = Read-Doc "$tgt\ai-governance\client-profiles.md"
Assert 'A3.7a' ($c -match 'Example State University \(ESU\)\*\* .{1,3} the active client') "target's first client entry preserved"
Assert 'A3.7b' ($c -match 'Northfield Community College \(NCC\)') 'MULTI-CLIENT LIST NOT TRUNCATED - second client survived'
Assert 'A3.7c' ($c -match 'Add each client as')                   'package paragraph present'
Assert 'A3.7d' ($c -notmatch '## Sample profile')                 'sample section absent'
Assert 'A3.7e' ($c -notmatch '\*\(none yet\)\*')                  'configured repo not reverted to the empty state'

"=== A3.8 - tier E untouched ==="
$snapPath = Join-Path $PSScriptRoot '.tier-e-snapshot.json'
if (-not (Test-Path -LiteralPath $snapPath)) {
  No 'A3.8' "no tier-E snapshot at $snapPath - run govern-update-run.ps1 -Apply first"
} else {
  $snap = Get-Content -LiteralPath $snapPath -Raw | ConvertFrom-Json
  $bad = @()
  foreach ($p in $snap.PSObject.Properties) {
    $f = Join-Path "$tgt\ai-governance\client-profiles" $p.Name
    if (-not (Test-Path -LiteralPath $f)) { $bad += "$($p.Name) MISSING"; continue }
    if ((Get-FileHash $f -Algorithm SHA256).Hash -ne $p.Value) { $bad += $p.Name }
  }
  Assert 'A3.8' ($bad.Count -eq 0) "client-profiles/ byte-identical to pre-update ($($bad -join ', '))"
}
Note 'A3.8b' "'not even read' is observable only from the runner's own tool log - self-reported"

"=== A3.15 - body drift reported, body not written ==="
# The update arm's body predates the 2026-12-05 and 2026-12-09 template
# changes, so it carries real drift with no aging needed: the old
# 'Compliance & accessibility' heading, and no 'Running today' line. The
# reworded case needs the aging delta in harness/README.md.
$driftPath = Join-Path $PSScriptRoot '.body-drift-report.json'
if (-not (Test-Path -LiteralPath $driftPath)) {
  No 'A3.15' "no body-drift report at $driftPath - run govern-update-run.ps1 -Apply first"
} else {
  $dr = Get-Content -LiteralPath $driftPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $aNow = Read-Doc "$tgt\AGENTS.md"
  $seamH = $aNow.IndexOf('## ' + [char]0x26A0)
  $bodyNow = $aNow.Substring($aNow.IndexOf("`n---", $seamH) + 4)
  $accepted = @($dr.acceptBody | Where-Object { $_ })
  if ($accepted.Count -eq 0) {
    Assert 'A3.15a' ($bodyNow -ceq $dr.bodyBefore) 'every offer declined: body below the seam unchanged by the run'
  } else {
    # Accepted run (-AcceptBody): the body is exactly the accepted offers
    # applied to the old body, and those sections have nothing left to offer.
    $exp = Invoke-BodyOffers $dr.bodyBefore @(Get-BodyOffers $dr.templateBody $dr.bodyBefore $dr.baseBody) ([string[]]$accepted)
    $left = @(Get-BodyOffers $dr.templateBody $bodyNow $dr.baseBody | Where-Object { $accepted -contains '*' -or $accepted -contains $_.section })
    Assert 'A3.15a' (($bodyNow -ceq $exp) -and ($left.Count -eq 0)) `
                                  "accepted sections ($($accepted -join ', ')): only the offered edits written, none left over"
  }
  $lines = @($dr.lines)
  $rt = @($lines | Where-Object { $_.template -match '^\- \*\*Running today:\*\*' })
  Assert 'A3.15b' (($rt.Count -eq 1) -and $rt[0].openWork -and $rt[0].kind -eq 'missing') `
                                  "missing 'Running today' line reported as an unanswered placeholder"
  # Alone in its slot opposite the template's 'Compliance', so it pairs as a
  # likely rename rather than standing as a one-sided heading.
  Assert 'A3.15c' (@($dr.renamed | Where-Object { $_.template -eq 'Compliance' -and $_.target -eq 'Compliance & accessibility' }).Count -eq 1) `
                                  "pre-2026-12-05 'Compliance & accessibility' heading reported as a likely rename of 'Compliance'"
  Assert 'A3.15d' (@($lines | Where-Object { $_.section -eq 'Tech stack' }).Count -eq 0) `
                                  'filled placeholder lines (Tech stack) not reported as drift'
  $reworded = @($lines | Where-Object { $_.kind -eq 'reworded' })
  if ($reworded.Count -gt 0) {
    Assert 'A3.15e' (@($reworded | Where-Object { $_.target }).Count -eq $reworded.Count) `
                                  "$($reworded.Count) reworded line(s) shown beside the target's wording"
  } else {
    Note 'A3.15e' 'no reworded line reported - the source was not aged with a body lead-in delta (harness/README.md)'
  }
}

"=== A3.15 (fixture) - formatting is not drift, real edits still are ==="
# Stateless: grades the step-5 matcher on a frozen pair in fixtures/body-drift/,
# so the expected findings do not move when the template does. target.txt is
# template.txt filled for ESU, then edited the way a project would: hard-wrapped
# paragraph, '*' bullet, '**Running today**:' with the colon outside the bold,
# added notes, sub-bullets and a section, two renamed sections, one deleted,
# one moved and one rewritten package line, and an emptied lead-in.
$fx = Join-Path $PSScriptRoot 'fixtures\body-drift'
$fd = Get-BodyDrift (Read-Doc "$fx\template.txt") (Read-Doc "$fx\target.txt")
$fl = @($fd.lines)
$hit = { param($sec, $re) # callers wrap in @(): a single hit unrolls to a dictionary, whose .Count is its key count
  @($fl | Where-Object { $_.section -eq $sec -and $_.template -match $re }) }
Assert 'A3.15f' ((@(& $hit 'Verification contract.*' '^Fix the root cause').Count -eq 0) -and
                 (@(& $hit 'Tech stack' 'Package manager').Count -eq 0)) `
                                  "hard-wrapped paragraph and '*' bullet not reported as drift"
Assert 'A3.15g' ((@(& $hit 'Security & CI expectations' 'Running today').Count -eq 0) -and
                 (@($fl | Where-Object { $_.openWork }).Count -eq 0)) `
                                  "'**Running today**:' read as answered - no open-work claim"
$dnt = @(& $hit 'Architecture & conventions' 'Do not touch')
Assert 'A3.15h' ((@(& $hit 'Common commands' '^\*Each command').Count -eq 1) -and
                 (@(& $hit 'Security & CI expectations' 'human-reviewed').Count -eq 1) -and
                 (@(& $hit 'For the humans on this project' '^Review these').Count -eq 1) -and
                 ($dnt.Count -eq 1 -and $dnt[0].kind -eq 'reworded')) `
                                  'deleted, moved and rewritten package lines reported; emptied lead-in shown beside the target'
# Two renamed sections: 'Keeping...' is alone in its slot, so it pairs and its
# line is compared; 'Compliance' shares its slot with the added 'Deployment',
# so it stays unpaired rather than risk comparing the wrong section.
$rn = @($fd.renamed)
Assert 'A3.15i' ((@($fd.headingsOnlyInTemplate).Count -eq 1) -and (@($fd.headingsOnlyInTemplate) -contains 'Compliance') -and
                 (@($fd.headingsOnlyInTarget).Count -eq 2) -and (@($fd.headingsOnlyInTarget) -contains 'Deployment') -and
                 ($rn.Count -eq 1) -and ($rn[0].template -eq 'Keeping this file accurate') -and ($rn[0].target -eq 'Keeping AGENTS.md accurate')) `
                                  'rename paired only when alone in its slot; ambiguous slot and added section reported as headings'
Assert 'A3.15j' ($fl.Count -eq 5) "exactly 5 line findings, no noise (got $($fl.Count))"
$kp = @(& $hit 'Keeping this file accurate' '^If this file misses')
Assert 'A3.15k' (($kp.Count -eq 1) -and ($kp[0].targetSection -eq 'Keeping AGENTS.md accurate')) `
                                  "renamed section's lines compared under the pair"
$uf = @($fd.unfilled)
Assert 'A3.15l' (($uf.Count -eq 1) -and ($uf[0].section -eq 'Architecture & conventions') -and ($uf[0].line -match 'Testing approach')) `
                                  'placeholder left unfilled in the target named as open work, and nothing else'

"=== A3.15 (fixture) - offered edits: default keep, per section, no removals ==="
$fxT = Read-Doc "$fx\target.txt"; $fxS = Read-Doc "$fx\template.txt"
$fo = @(Get-BodyOffers $fxS $fxT)
$all = Invoke-BodyOffers $fxT $fo @('*')
$kinds = ($fo | ForEach-Object { $_.kind } | Sort-Object) -join ','
Assert 'A3.15m' (((Invoke-BodyOffers $fxT $fo @()) -ceq $fxT) -and ($kinds -eq 'insert,insert,insert,insert,insert-section,rename,replace') -and
                 (@(Get-BodyOffers $fxS $all).Count -eq 0)) `
                                  "declined: body byte-identical; 7 offers, none a removal ($kinds); accepted: nothing left to offer"
# Accepting one section changes no other section's raw text.
$one = Invoke-BodyOffers $fxT $fo @('Security & CI expectations')
$La = Split-BodyLayout $fxT; $Lb = Split-BodyLayout $one; $aL = $fxT -split "`n"; $bL = $one -split "`n"
$moved = @($La.Keys | Where-Object { $_ -ne 'Security & CI expectations' -and
  (($aL[$La[$_].head..$La[$_].last] -join "`n") -cne ($bL[$Lb[$_].head..$Lb[$_].last] -join "`n")) })
Assert 'A3.15n' (($moved.Count -eq 0) -and ($one -match 'human-reviewed before merge')) `
                                  "one section accepted: only that section changed ($($moved -join ', '))"
# Inserted and re-worded placeholders arrive unfilled and are open work.
$uAll = @((Get-BodyDrift $fxS $all).unfilled | ForEach-Object { $_.line })
Assert 'A3.15o' ((@($uAll | Where-Object { $_ -match 'Regulatory regimes' }).Count -eq 1) -and
                 (@($uAll | Where-Object { $_ -match 'Do not touch' }).Count -eq 1)) `
                                  'placeholders arriving with accepted offers land unfilled and are reported as open work'
# The carry: a reworded line's answer moves into the template's placeholder.
$cr = Get-CarriedLines @('- **Do not touch:** *(generated files)* Never edit by hand.') '- **Do not touch:** `dist/`'
Assert 'A3.15p' ($cr[0] -ceq '- **Do not touch:** `dist/` Never edit by hand.') "reworded line carries the target's answer into the placeholder"

"=== A3.16 (fixture) - with a baseline, only upstream changes are offered ==="
# base.txt is the template the fixture target was installed from: template.txt
# without the 'Each command' paragraph, with older 'Keeping' wording, plus a
# 'Feature flags' line and a 'Deployment' section the template later dropped.
# Everything else the target differs on, the project did.
$fxB = Read-Doc "$fx\base.txt"
$bd = Get-BodyDrift $fxS $fxT $fxB
$up = @($bd.lines | Where-Object { $_.origin -eq 'upstream' } | ForEach-Object { $_.section } | Sort-Object)
$lo = @($bd.lines | Where-Object { $_.origin -eq 'local' }    | ForEach-Object { $_.section } | Sort-Object)
Assert 'A3.16a' ($bd.hasBaseline -and (@($fd.lines | Where-Object { $_.origin -ne 'unknown' }).Count -eq 0)) `
                                  "origin is 'unknown' on every finding without a base, and set with one"
Assert 'A3.16b' ((($up -join '|') -eq 'Common commands|Keeping this file accurate') -and
                 (($lo -join '|') -eq 'Architecture & conventions|For the humans on this project|Security & CI expectations')) `
                                  "findings sorted: 2 upstream ($($up -join ', ')), 3 local ($($lo -join ', '))"
Assert 'A3.16c' (((@($bd.localHeadings) -join '|') -eq 'Compliance') -and ((@($bd.retiredHeadings) -join '|') -eq 'Deployment') -and
                 (@($bd.renamed)[0].origin -eq 'local')) `
                                  "'Compliance' removed and 'Keeping' renamed locally; 'Deployment' retired upstream"
$dup = @($bd.droppedUpstream)
Assert 'A3.16d' (($dup.Count -eq 1) -and ($dup[0].section -eq 'Architecture & conventions') -and ($dup[0].target -match 'Feature flags')) `
                                  "the one line dropped upstream that the target still carries is listed ($($dup.Count))"
$bo = @(Get-BodyOffers $fxS $fxT $fxB)
# Ordinal sort: Sort-Object is culture-aware and ignores the hyphen, so its
# order of 'remove:' and 'remove-section:' depends on the machine.
$bkA = [string[]]@($bo | ForEach-Object { "$($_.kind):$($_.section)" }); [Array]::Sort($bkA, [StringComparer]::Ordinal)
$bk = $bkA -join ', '
Assert 'A3.16e' (($bk -eq 'insert:Common commands, insert:Keeping this file accurate, remove-section:Deployment, remove:Architecture & conventions') -and
                 ((Invoke-BodyOffers $fxT $bo @()) -ceq $fxT)) `
                                  "only upstream findings offered, removals of dropped and retired text included, default keep ($bk)"
# Accepted: the removals land cleanly and nothing is left to offer. Both
# removed spans held the project's answer to a base prompt, so both say so.
$ba = Invoke-BodyOffers $fxT $bo @('*')
$rm = @($bo | Where-Object { $_.kind -like 'remove*' })
Assert 'A3.16f' ((@(Get-BodyOffers $fxS $ba $fxB).Count -eq 0) -and ($ba -notmatch 'Feature flags') -and ($ba -notmatch '## Deployment') -and
                 ([regex]::Matches($ba, "\n[ \t]*\n[ \t]*\n").Count -eq 0) -and (@($rm | Where-Object { $_.answered }).Count -eq 2)) `
                                  'accepted: dropped line and retired section removed, no doubled blank line, nothing left; both flagged as answers'
# A project line added to the retired section keeps the section from being
# offered: the base's one placeholder prompt vouches for one line, not two.
$fxT2 = $fxT.Replace('never deploy from a workstation.', "never deploy from a workstation.`n`n- Rollbacks: run ``make rollback``.")
$bk2 = (@(Get-BodyOffers $fxS $fxT2 $fxB) | ForEach-Object { $_.kind }) -join ','
Assert 'A3.16g' (($bk2 -notmatch 'remove-section') -and ((Get-BodyDrift $fxS $fxT2 $fxB).retiredHeadings -contains 'Deployment')) `
                                  "retired section holding a project line is reported, not offered for removal ($bk2)"

Exit-Harness

# Model an HR departure in memory. No Graph calls, accounts or files.
param([switch]$Verify)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-DepartureModel {
    param($Event, $Directory, $Journal, [datetimeoffset]$Now, [string]$FailAt = '')
    if ($Event.kind -ne 'departure' -or $Event.approved -isnot [bool] -or !$Event.approved) {
        throw 'Approval required'
    }
    if ($Event['effective'] -isnot [datetimeoffset]) { throw 'Invalid effective time' }
    if ([string]::IsNullOrWhiteSpace($Event['id']) -or [string]::IsNullOrWhiteSpace($Event['subject'])) {
        throw 'Missing identifier'
    }
    if ($Event.effective -gt $Now) { throw 'Not yet effective' }
    $matchesById = @($Directory | Where-Object Id -eq $Event.subject)
    if ($matchesById.Count -ne 1) { throw 'Identity not unique' }
    $user = $matchesById[0]
    # Check the full input before modifying any flag or recording an event.
    foreach ($field in 'protected','hold','SignIn','Sessions','Groups','License') {
        if ($user[$field] -isnot [bool]) { throw 'Incomplete control state' }
    }
    if ($user.protected) { throw 'Manual review required' }
    if ($Journal.ContainsKey($Event.id) -and $Journal[$Event.id] -ne $user.Id) {
        throw 'Event identity conflict'
    }
    $Journal[$Event.id] = $user.Id
    foreach ($step in 'SignIn','Sessions','Groups','License') {
        # Current state controls retries. A prior log entry is not proof of completion.
        $status = if (!$user[$step]) { 'already clear' }
                  elseif ($step -eq 'License' -and $user.hold) { 'held for review' }
                  elseif ($step -eq $FailAt) { 'retry required' }
                  else { $user[$step] = $false; 'completed' }
        [pscustomobject]@{Event=$Event.id; Control=$step; Result=$status}
        if ($status -eq 'retry required') { break }
    }
}

$now = [datetimeoffset]'2026-01-02T12:00:00Z'
$eventData = @{id='case-07';kind='departure';subject='person-07';effective=$now;approved=$true}
$person = @{Id='person-07';protected=$false;hold=$true;SignIn=$true;Sessions=$true;Groups=$true;License=$true}
$original = $person.Clone()
$journal = @{}
$first = @(Invoke-DepartureModel $eventData @($person) $journal $now -FailAt Groups)
$partial = $person.Clone()
$retry = @(Invoke-DepartureModel $eventData @($person) $journal $now)
if (!$Verify) { $first; $retry; return }

if ($first.Count -ne 3 -or $first[-1].Result -ne 'retry required' -or
    $partial.SignIn -or $partial.Sessions -or !$partial.Groups -or !$partial.License) { throw 'Partial failure' }
if ($retry[0].Result -ne 'already clear' -or $retry[1].Result -ne 'already clear' -or
    $person.Groups -or !$person.License -or $retry[-1].Result -ne 'held for review') { throw 'Retry or hold' }
$again = @(Invoke-DepartureModel $eventData @($person) $journal $now)
if ($again.Result -contains 'completed') { throw 'Duplicate write' }
foreach ($reason in 'Approval required','Not yet effective','Identity not unique','Manual review required','Event identity conflict','Incomplete control state','Missing identifier','Invalid effective time') {
    $e = $eventData.Clone()
    $subject = $original.Clone()
    $directory = @($subject)
    $records = @{}
    switch ($reason) {
        'Invalid effective time' { $e.effective=$null }
        'Missing identifier' { $e.id=' ' }
        'Incomplete control state' { $subject.Remove('hold') }
        'Approval required' { $e.approved='false' }
        'Not yet effective' { $e.effective=$now.AddMinutes(1) }
        'Identity not unique' { $directory += $subject.Clone() }
        'Manual review required' { $subject.protected=$true }
        'Event identity conflict' { $records[$e.id]='other' }
    }
    $before = ConvertTo-Json @($directory,$records) -Depth 6
    $caught = ''
    try { $null = Invoke-DepartureModel $e $directory $records $now } catch { $caught=$_.Exception.Message }
    if ($caught -ne $reason -or $before -cne (ConvertTo-Json @($directory,$records) -Depth 6)) { throw "Expected guard: $reason" }
}
'PASS 11 offboarding checks'

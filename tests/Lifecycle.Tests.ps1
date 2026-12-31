Describe 'Departure decisions' {
    BeforeEach {
        Set-StrictMode -Version Latest
        $ErrorActionPreference = 'Stop'
        $root = Join-Path $PSScriptRoot '..'
        . "$root/src/Lifecycle.ps1"
        $cloud,$field = Get-Content "$root/samples/departures.json" -Raw | ConvertFrom-Json -DateKind String
        $start = [datetimeoffset]$cloud.effective
    }
    It 'includes the manager handoff and original groups' {
        $r = Get-LifecyclePlan $cloud $start
        if ($r.DayZeroHandoff.Count -ne 4 -or $r.OriginalGroups.Count -ne 2 -or $r.NotificationDue -notlike 'Notify*') {throw 'Handoff'}
    }
    It 'keeps field access separate from mailbox delegation' {
        $r = Get-LifecyclePlan $field $start
        if ($r.DayZeroHandoff.Count -or $r.DayZeroControls[-1] -notlike '*2026-01-02') {throw 'AD'}
    }
    It 'schedules both reminders and no extra day 27 reminder' {
        $actual = foreach($n in 23,27,29){(Get-LifecyclePlan $cloud $start.AddDays($n)).NotificationDue}
        if (($actual -join '/') -ne 'Seven days remaining/None/Final reminder') {throw 'Schedule'}
    }
    It 'distinguishes day 30 outcomes' {
        $r = @( & "$root/Preview-Lifecycle.ps1" | Where-Object Day -eq 30)
        if ($r[0].Retention -notlike '*Entra*' -or $r[1].Retention -notlike '*on-premises*') {throw 'Routes'}
    }
    It 'defers only the scoped employee and expires at day 37' {
        $r = @( & "$root/Preview-Lifecycle.ps1" -Extend | Where-Object Directory -eq Cloud)
        if ($r[1].NotificationDue -ne 'Exception schedule unverified' -or $r[2].NotificationDue -ne 'Exception schedule unverified') {throw 'Unverified reminder policy'}
        if ($r[3].Retention -ne 'Approved extension' -or $r[4].Retention -notlike '*Entra*' -or $r[3].DayZeroControls.Count -ne 3) {throw 'Exception'}
    }
    It 'flags exceptions without justification' {
        $cloud.extension = @{approved=$true;reason='';pullRequest='PR-1';days=10;employeeId=$cloud.employeeId}
        if ((Get-LifecyclePlan $cloud $start.AddDays(30)).Retention -ne 'Manual review') {throw 'Scope'}
    }
    It 'blocks delegation without a manager while preserving access removal' {
        $cloud.manager = $null
        $r = Get-LifecyclePlan $cloud $start.AddDays(30)
        if ($r.DayZeroHandoff.Count -or !$r.DayZeroControls.Count -or $r.Retention -ne 'Manual review') {throw 'Manager'}
    }
    It 'rejects protected subjects' {
        $cloud.protected = $true
        $msg = ''
        try { Get-LifecyclePlan $cloud $start } catch { $msg=$_.Exception.Message }
        if ($msg -ne 'Review identity and approval') {throw 'Protected'}
    }
}

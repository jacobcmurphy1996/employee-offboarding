# Offline plan for a point in time. No writes to a directory or notification service.
function Get-LifecyclePlan {
    param([Parameter(Mandatory)]$Person,[Parameter(Mandatory)][datetimeoffset]$AsOf)
    if (!$Person.employeeId -or $Person.directory -notin 'Cloud','Hybrid' -or
        $Person.approved -isnot [bool] -or !$Person.approved -or
        $Person.protected -isnot [bool] -or $Person.protected) { throw 'Review identity and approval' }
    if (!$Person.effective) { throw 'Missing effective time' }
    $start = [datetimeoffset]$Person.effective
    if ($start -gt $AsOf) { throw 'Not yet effective' }
    $day = [int][math]::Floor(($AsOf - $start).TotalDays)
    $cloud = $Person.directory -eq 'Cloud'
    $access = if ($cloud) {
        @('Block Entra sign-in','Revoke sessions','Remove group memberships')
    } else {
        @('Disable AD account','Remove field group',('Write AD description: Terminated ' + $start.UtcDateTime.ToString('yyyy-MM-dd')))
    }
    $handoff = @()
    $message = 'None'
    $state = 'Retain disabled account'
    $review = @()
    $held = $false
    if ($cloud) {
        if ([string]::IsNullOrWhiteSpace($Person.manager) -or $Person.manager -eq $Person.employeeId) {
            $review += 'Verify manager before delegating'
        } else {
            $handoff = @('Mailbox','OneDrive') + @($Person.owned)
        }
    }
    $x = $Person.extension
    if ($null -ne $x) {
        if ($x.approved -isnot [bool] -or !$x.approved -or !$x.pullRequest -or
            [string]::IsNullOrWhiteSpace($x.reason) -or ($x.days -isnot [long] -and $x.days -isnot [int]) -or
            $x.days -lt 1 -or $x.employeeId -ne $Person.employeeId) {
            $review += 'Verify exception scope and approval'
        } else {
            $held = $day -lt (30 + $x.days)
        }
    }
    if ($cloud -and $handoff.Count) {
        $message = switch ($day) {
            0 { 'Notify manager of departure, groups and handoff' }
            23 { if ($held) { 'Exception schedule unverified' } elseif (!$review.Count) { 'Seven days remaining' } else { 'None' } }
            29 { if ($held) { 'Exception schedule unverified' } elseif (!$review.Count) { 'Final reminder' } else { 'None' } }
            default { 'None' }
        }
    }
    if ($cloud -and $null -ne $x -and $day -ge 23) { $message = 'Exception schedule unverified' }
    if ($review.Count) { $state = 'Manual review' }
    elseif ($held) { $state = 'Approved extension' }
    elseif ($day -ge 30) {
        $state = if ($cloud) { 'Eligible for Entra soft deletion' } else { 'Eligible for on-premises AD deletion' }
    }
    [pscustomobject]@{
        Employee = $Person.employeeId
        Directory = $Person.directory
        Day = $day
        DayZeroControls = $access
        OriginalGroups = $Person.groups
        Manager = $Person.manager
        DayZeroHandoff = $handoff
        NotificationDue = $message
        Retention = $state
        Review = $review
    }
}

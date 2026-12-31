#Requires -Version 7.5
param([switch]$Extend)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/src/Lifecycle.ps1"
$people = Get-Content "$PSScriptRoot/samples/departures.json" -Raw | ConvertFrom-Json -DateKind String
if ($Extend) {
    $people[0].extension = @{employeeId=$people[0].employeeId;approved=$true;days=7;reason='Complete project handover';pullRequest='PR-17'}
}
foreach ($person in $people) {
    foreach ($day in 0,23,29,30,37) {
        Get-LifecyclePlan $person ([datetimeoffset]$person.effective).AddDays($day)
    }
}

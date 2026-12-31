# From termination to manager handoff

The original Azure Automation runbooks separated Entra and on-premises AD. The reconstructed [planner](src/Lifecycle.ps1) reports intended controls for a synthetic employee. It never changes accounts, delegates resources or sends mail.

| Operational step | Source reviewed | What to inspect |
| --- | --- | --- |
| Disable access | Invoke-TerminationAutomation and Invoke-LabNetworkTermination | The cloud workflow revokes sessions. AD receives a dated description. |
| Keep teams working | Invoke-MailboxDelegation and Invoke-TerminationAutomation | Mailbox, OneDrive and owned resources appear alongside prior group memberships. |
| Process retention | Invoke-TerminationRetentionLifecycle and Invoke-LabNetworkAccountDeletion | Compare reminders on days 23 and 29 with the directory-specific outcome on day 30. |

## Compare the plans

Run from this directory with PowerShell 7.5+.

~~~powershell
./Preview-Lifecycle.ps1 | Format-Table Employee,Day,NotificationDue,Retention
./Preview-Lifecycle.ps1 -Extend | Format-Table Employee,Day,NotificationDue,Retention
Invoke-Pester ./tests
~~~

The [sample](samples/departures.json) contains two independent identities. The lab assumes a seven-day extension approved before the first reminder. The hold applies only to the cloud example. It moves the simulated deletion review to day 37. The archive does not show what happened to reminders after exception approval. The model leaves that question open. The additional review gates for invalid exceptions and missing managers are illustrative safeguards. The planner uses elapsed UTC days, assumes approved inputs and does not verify actual completion, authenticate a PR or send reminders. Eligibility is a recommendation for review. See [retry controls](CONTROLS.md) for the separate failure simulation.

## Reminder evidence

The initial termination runbook wrote a termination date and two false sent flags. The lifecycle runbook used calendar days since that date. On or after day 23 and day 29 it checked each unsent notice separately and recorded successful sends. A missed run could trigger catch-up. Writing a fresh record would reset the flags, but the archive does not link that action to an exception. The planner shows scheduled milestones, not delivery history.

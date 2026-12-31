# Employee offboarding with PowerShell and Microsoft Entra ID

Managers used to open helpdesk tickets to retrieve files, access a departing employee’s mailbox or take over a distribution list. **I automated those handoffs alongside access removal**, so teams could keep working without waiting for routine reassignment requests.

The two identity environments covered roughly **8,000 accounts** in total. The resource handoff applied to about **4,000 member accounts**. The walkthrough shows how I handled incomplete access removal and gave managers time to transfer work.

**[Launch the interactive demo](https://jacobcmurphy1996.github.io/employee-offboarding/)** · 1 minute · [My role](#my-role) · [Technical evidence](#technical-evidence)

## Walkthrough

1. Follow Alex’s departure and see why blocking sign-in still leaves group memberships to resolve.
2. Retry the failed step and run the workflow again to check for duplicate changes.
3. Explore the manager handoff, reminders on days 23 and 29, and the day 30 outcome with and without an approved extension.

## My role

I configured separate Azure Automation Hybrid Runbook Workers for cloud-only and synchronized accounts. The workflow disabled access in Microsoft Entra ID or on-premises Active Directory. For licensed employees, it delegated mailbox and OneDrive access and transferred ownership of groups and SharePoint sites.

I also corrected missing identity attributes and set up Azure alerts to open tickets for accounts still missing required information after the onboarding grace period.

## Technical evidence

**[Explore the offline lab and eight regression tests](Engineering.md)**

| What to inspect | Where to find it |
| --- | --- |
| How the workflow recovers from a failed step | [Standalone PowerShell model](Offboarding.ps1) |
| How the model handles ambiguous identities and retained licenses | [Control evidence](CONTROLS.md) |
| How the two identity environments differ | Open **Architecture** in the demo and inspect the sanitized runbook excerpts. |

## Run locally

Download [index.html](index.html) and open it in a browser. The demo uses fictional records and runs offline. The separate PowerShell model operates in memory without changing any accounts.

To verify the model with PowerShell 7, run the following command from the repository directory.

```powershell
pwsh -NoProfile -File ./Offboarding.ps1 -Verify
```

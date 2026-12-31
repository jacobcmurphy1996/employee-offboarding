# Employee offboarding across Microsoft Entra ID and Active Directory

**[Try the one-minute demo](https://jacobcmurphy1996.github.io/employee-offboarding/)** · [PowerShell model](Offboarding.ps1) · [Control evidence](CONTROLS.md)

What happens if sign-in is blocked but 14 group memberships remain? Follow Alex’s departure, retry the failed step and run the workflow again to check for duplicate changes. Then see how the manager takes over mail, files and group ownership before deletion.

## What I built

I automated offboarding across two tenants with roughly 8,000 accounts in total. About 4,000 member accounts were in scope for the manager handoff. Delegating access during offboarding eliminated routine follow-up tickets for mailbox access and resource ownership.

- [Manager handoff](https://jacobcmurphy1996.github.io/employee-offboarding/#impact) covers reminders on days 23 and 29, deletion on day 30 and a reviewed extension.
- [Account quality](https://jacobcmurphy1996.github.io/employee-offboarding/#quality) shows how a seven-day grace period accommodated onboarding delays before missing attributes triggered a ticket.
- [Architecture](https://jacobcmurphy1996.github.io/employee-offboarding/#architecture) explains why cloud-only and synchronized accounts needed different paths.

## Verify locally

Open `index.html` directly in a browser. To test the standalone model in PowerShell 7, run

```powershell
pwsh -NoProfile -File ./Offboarding.ps1 -Verify
```

The browser uses synthetic records and JavaScript. Selected sanitized PowerShell excerpts illustrate the original implementation. The standalone model exercises approval, identity matching and recovery in memory. Neither simulation connects to a tenant or changes real accounts.

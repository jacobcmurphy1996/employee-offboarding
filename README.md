# Automated employee offboarding and manager handoff

I built a PowerShell workflow that disabled departing employees’ accounts and gave their managers access to mailboxes and OneDrive files. It also transferred ownership of groups and SharePoint sites, eliminating routine helpdesk tickets for those handoffs.

The workflow covered two tenants with roughly **8,000 accounts** across Microsoft Entra ID and on-premises Active Directory. About **4,000 member accounts** were in scope for the manager handoff.

**[Try the one-minute demo](https://jacobcmurphy1996.github.io/employee-offboarding/)** · [PowerShell model](Offboarding.ps1) · [Control evidence](CONTROLS.md)

## What to try in the demo

Follow Alex’s departure in a simulated environment. Sign-in is blocked, but group removal fails. Retry that step, verify that a second run makes no duplicate changes, then see what Alex’s manager receives before the 30-day deletion deadline.

- [Manager handoff](https://jacobcmurphy1996.github.io/employee-offboarding/#impact) covers reminders on days 23 and 29, deletion on day 30 and a reviewed extension.
- [Account quality](https://jacobcmurphy1996.github.io/employee-offboarding/#quality) shows how a seven-day grace period accommodated onboarding delays before missing attributes triggered a ticket.
- [Architecture](https://jacobcmurphy1996.github.io/employee-offboarding/#architecture) explains why cloud-only and synchronized accounts needed different paths.

## Verify locally

Open `index.html` directly in a browser. To test the standalone model in PowerShell 7, run

```powershell
pwsh -NoProfile -File ./Offboarding.ps1 -Verify
```

The browser uses synthetic records and JavaScript. Selected sanitized PowerShell excerpts illustrate the original implementation. The standalone model exercises approval, identity matching and recovery in memory. Neither simulation connects to a tenant or changes real accounts.

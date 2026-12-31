# Access review evidence

This is an illustrative control assessment for case `case-07`. It documents simulated observations and proposed ownership. It makes no compliance or certification claim.

| Risk | Expected control | Observed evidence | Residual risk and next owner |
| --- | --- | --- | --- |
| Wrong identity selected | Exactly one directory match | Duplicate identity fixture stops before sign-in changes | HR operations resolves ambiguous identifiers |
| Premature termination | Approval and effective time required | Future event and invalid approval both blocked | HR system owner must authenticate the source |
| Partial revocation | Retry incomplete steps without reopening access | Groups fail once, succeed on retry and remain clear | Identity operations verifies effective access in every target |
| Unintended license removal | Route exceptions for review | License stays assigned on both attempts | Records owner decides whether retention requirements permit release |

## Exception handling

Keep the license exception open while the hold flag remains set. Proposed review cadence is one business day. Escalate overdue decisions to the identity service owner. Record the approver, decision time, source case and downstream confirmation before closure. A successful script run alone cannot close the exception.

Reproduce the test evidence with `pwsh -NoProfile -File ./Offboarding.ps1 -Verify`. The fixture contains no employee records.

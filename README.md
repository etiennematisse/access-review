# Access Review

[![Access Review tests](https://github.com/etiennematisse/access-review/actions/workflows/tests.yml/badge.svg)](https://github.com/etiennematisse/access-review/actions/workflows/tests.yml)

A PowerShell tool for reviewing a snapshot of user accounts. It flags enabled accounts with ended employment, missing login history, or a last login at least 90 days before the review. Each finding includes the account's role so a reviewer can identify privileged access.

## Run the demo

From this directory, run the following in PowerShell. The sample contains five fictional accounts. A fixed review date makes the results reproducible.

```powershell
.\Review-Access.ps1 -Path .\accounts.csv -AsOf 2026-12-20
```

On Windows, if your shell disables local scripts, you can run the demo in a separate PowerShell process with a session-specific policy.

```powershell
powershell -NoProfile -ExecutionPolicy RemoteSigned -File .\Review-Access.ps1 -Path .\accounts.csv -AsOf 2026-12-20
```

| Account | Role | Finding |
| --- | --- | --- |
| demo-blair | admin | Employment ended |
| demo-casey | standard | Inactive for 90 days |
| demo-ellis | standard | Missing login history |

Blair signed in two days before the review. Checking employment status independently of login recency brings that enabled admin account to the reviewer's attention. Casey falls exactly on the inactivity threshold. Ellis needs follow-up because the export has no login date.

## What changes at 91 days?

```powershell
.\Review-Access.ps1 -Path .\accounts.csv -AsOf 2026-12-20 -InactiveDays 91
```

The same snapshot now produces two findings. Casey last signed in exactly 90 days before the review, so raising the cutoff by one day removes Casey from the report. Blair still appears because employment ended while admin access was enabled. Ellis still appears because a blank login date leaves the length of inactivity unknown.

## Use another snapshot

Supply a CSV with the same header as the sample. Each row represents one account. Use `yes` or `no` for enabled, `admin` or `standard` for role, and `active` or `ended` for employment. Login dates use `yyyy-MM-dd`. A blank date means unknown.

```powershell
.\Review-Access.ps1 -Path .\accounts.csv -AsOf 2026-12-20 -InactiveDays 60 |
    Export-Csv -Path .\findings.csv -NoTypeInformation
```

The tool reads a snapshot and emits one object per finding. A reviewer can confirm employment status with HR, verify whether login history is complete, and check with the account owner before changing access.

## Run the tests

With Pester 5 installed, run the suite from the repository directory.

```powershell
Invoke-Pester -Path ./tests -Output Detailed
```

GitHub Actions runs the suite on every push and pull request. One test checks that an enabled former employee who last signed in 90 days ago receives a separate finding for each condition.

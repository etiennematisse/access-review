param(
    [Parameter(Mandatory)][string]$Path,
    [Parameter(Mandatory)][datetime]$AsOf,
    [ValidateRange(1, 3650)][int]$InactiveDays = 90
)
$ErrorActionPreference = 'Stop'
$accounts = @(Import-Csv -LiteralPath $Path)
if ($accounts.Count -eq 0) { throw 'Expected at least one account in the CSV.' }
foreach ($column in 'account', 'enabled', 'role', 'employment', 'last_login') {
    if ($column -notin $accounts[0].PSObject.Properties.Name) { throw "Missing column: $column" }
}

$findings = foreach ($entry in $accounts) {
    if ([string]::IsNullOrWhiteSpace($entry.account)) { throw 'Account name is required.' }
    if ($entry.enabled -notin 'yes', 'no' -or $entry.employment -notin 'active', 'ended' -or
        $entry.role -notin 'admin', 'standard') { throw "Invalid account fields for $($entry.account)." }
    $days = $null
    if ($entry.last_login) {
        $login = [datetime]::ParseExact($entry.last_login, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture)
        $days = ($AsOf.Date - $login.Date).Days
        if ($days -lt 0) { throw "Future login for $($entry.account)." }
    }
    if ($entry.enabled -eq 'no') { continue }
    $reasons = @(
        if ($entry.employment -eq 'ended') { 'Employment ended' }
        if ($null -eq $days) { 'Missing login history' }
        elseif ($days -ge $InactiveDays) { "Inactive for $days days" }
    )
    foreach ($reason in $reasons) {
        [pscustomobject]@{ Account = $entry.account; Role = $entry.role; Finding = $reason }
    }
}
$findings

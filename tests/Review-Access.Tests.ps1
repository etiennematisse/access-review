Describe 'Access review findings for the sample snapshot' {
    BeforeAll {
        $root = Split-Path -Parent $PSScriptRoot
        $scriptPath = Join-Path $root 'Review-Access.ps1'
        $snapshot = Join-Path $root 'accounts.csv'
        $asOf = [datetime]'2026-12-20'
        $findings = @(& $scriptPath -Path $snapshot -AsOf $asOf)
    }

    It 'includes Casey on day 90 at the default cutoff' {
        $casey = @($findings | Where-Object Account -eq 'demo-casey')
        $casey.Count | Should -Be 1
        $casey[0].Finding | Should -Be 'Inactive for 90 days'
    }

    It 'drops only Casey when the cutoff moves to 91 days' {
        $later = @(& $scriptPath -Path $snapshot -AsOf $asOf -InactiveDays 91)
        $later.Count | Should -Be 2
        $later.Account | Should -Contain 'demo-blair'
        $later.Account | Should -Contain 'demo-ellis'
    }

    It 'flags an enabled former employee despite a recent login' {
        $blair = @($findings | Where-Object Account -eq 'demo-blair')
        $blair.Count | Should -Be 1
        $blair[0].Finding | Should -Be 'Employment ended'
    }

    It 'skips disabled accounts even when employment ended' {
        $findings.Account | Should -Not -Contain 'demo-drew'
    }

    It 'reports a blank login date as missing history' {
        $ellis = @($findings | Where-Object Account -eq 'demo-ellis')
        $ellis.Count | Should -Be 1
        $ellis[0].Finding | Should -Be 'Missing login history'
    }

    It 'reports both ended employment and 90 days of inactivity for the same account' {
        $casePath = Join-Path $TestDrive 'overlapping-findings.csv'
        Copy-Item -LiteralPath $snapshot -Destination $casePath
        Add-Content -LiteralPath $casePath -Value 'demo-morgan,yes,admin,ended,2026-09-21'

        $morgan = @(& $scriptPath -Path $casePath -AsOf $asOf | Where-Object Account -eq 'demo-morgan')
        $morgan.Count | Should -Be 2
        $morgan.Finding | Should -Contain 'Employment ended'
        $morgan.Finding | Should -Contain 'Inactive for 90 days'
    }
}

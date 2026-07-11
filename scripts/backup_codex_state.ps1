param(
    [string]$CodexHome = "$env:USERPROFILE\.codex",
    [string]$Tag = $(Get-Date -Format "yyyyMMdd-HHmmss")
)

$targets = @(
    "state_5.sqlite",
    "state_5.sqlite-wal",
    ".codex-global-state.json",
    "config.toml"
)

$results = @()

foreach ($target in $targets) {
    $source = Join-Path $CodexHome $target
    if (Test-Path -LiteralPath $source) {
        $destination = "$source.bak-$Tag"
        Copy-Item -LiteralPath $source -Destination $destination -Force
        $results += [pscustomobject]@{
            source = $source
            backup = $destination
            status = "backed_up"
        }
    } else {
        $results += [pscustomobject]@{
            source = $source
            backup = $null
            status = "missing"
        }
    }
}

$results | ConvertTo-Json -Depth 3

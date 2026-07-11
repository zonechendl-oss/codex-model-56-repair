param(
    [string]$CodexHome = "$env:USERPROFILE\.codex",
    [string]$Endpoint = "http://localhost:52638/v1/responses",
    [string]$Model = "gpt-5.6-sol"
)

$configPath = Join-Path $CodexHome "config.toml"
if (-not (Test-Path -LiteralPath $configPath)) {
    throw "Missing config.toml at $configPath"
}

$configText = Get-Content -LiteralPath $configPath -Raw
$tokenMatch = [regex]::Match($configText, 'experimental_bearer_token\s*=\s*"([^"]+)"')
if (-not $tokenMatch.Success) {
    throw "experimental_bearer_token not found in $configPath"
}

$token = $tokenMatch.Groups[1].Value
$expected = "OK $Model"
$body = @{
    model = $Model
    input = "Reply with exactly: $expected"
    stream = $false
} | ConvertTo-Json -Depth 4

$response = Invoke-RestMethod -Uri $Endpoint -Method Post -Headers @{
    Authorization = "Bearer $token"
    "Content-Type" = "application/json"
} -Body $body

$texts = @()
if ($response.output) {
    foreach ($item in $response.output) {
        if ($item.content) {
            foreach ($contentItem in $item.content) {
                if ($contentItem.text) {
                    $texts += $contentItem.text
                }
            }
        }
    }
}

$joined = ($texts -join "`n").Trim()

[pscustomobject]@{
    endpoint = $Endpoint
    model = $Model
    expected = $expected
    actual = $joined
    success = $joined -eq $expected
} | ConvertTo-Json -Depth 4

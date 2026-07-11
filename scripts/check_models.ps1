param(
    [string]$CodexHome = "$env:USERPROFILE\.codex",
    [string]$Endpoint = "http://localhost:52638/v1/models"
)

$configPath = Join-Path $CodexHome "config.toml"
if (-not (Test-Path -LiteralPath $configPath)) {
    throw "Missing config.toml at $configPath"
}

$configText = Get-Content -LiteralPath $configPath -Raw
$providerMatch = [regex]::Match($configText, 'model_provider\s*=\s*"([^"]+)"')
$tokenMatch = [regex]::Match($configText, 'experimental_bearer_token\s*=\s*"([^"]+)"')

if (-not $providerMatch.Success) {
    throw "model_provider not found in $configPath"
}
if (-not $tokenMatch.Success) {
    throw "experimental_bearer_token not found in $configPath"
}

$provider = $providerMatch.Groups[1].Value
$token = $tokenMatch.Groups[1].Value
$response = Invoke-RestMethod -Uri $Endpoint -Headers @{ Authorization = "Bearer $token" }
$modelIds = @($response.data | ForEach-Object { $_.id })

[pscustomobject]@{
    config_path = $configPath
    provider = $provider
    endpoint = $Endpoint
    has_gpt_56_sol = $modelIds -contains "gpt-5.6-sol"
    has_gpt_56_terra = $modelIds -contains "gpt-5.6-terra"
    has_gpt_56_luna = $modelIds -contains "gpt-5.6-luna"
    model_ids = $modelIds
} | ConvertTo-Json -Depth 4

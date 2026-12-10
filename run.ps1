param(
    [int]$Cycles = 2,
    [string]$Pairs = "",
    [switch]$Dry,
    [switch]$Build,
    [switch]$Iceberg
)

if (Test-Path "$PSScriptRoot\secrets.ps1") {
    . "$PSScriptRoot\secrets.ps1"
}

$env:QUOTE_ASSET = "USDT"
$env:MIN_ORDER = "10"
$env:LIVE_TOP_TREND = "5"
$env:LIVE_TOP_GAIN = "5"
$env:LIVE_MAX_PUMP_BPS = "800"
$env:OVERVIEW_CACHE = "60s"

$env:BUY_OFFSET_BPS = "0.5"   # beli sangat dekat dengan best bid (~0.005%)
$env:SELL_OFFSET_BPS = "1.0"  # jual dekat dengan best ask (~0.01%)

if ($Build) {
    go build -o "$PSScriptRoot\polyester-slot-bot.exe" "$PSScriptRoot"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

$env:BOT_LIVE = if ($Dry) { "0" } else { "1" }
$env:MAX_CYCLES = "$Cycles"
$env:PAIRS = $Pairs
$env:ICEBERG = if ($Iceberg) { "1" } else { "0" }

& "$PSScriptRoot\polyester-slot-bot.exe"
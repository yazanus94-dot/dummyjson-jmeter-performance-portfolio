param(
    [string]$JMeterHome = "C:\apache-jmeter-5.6.3",
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$Username,
    [string]$Password,
    [string]$ProductId = "1",
    [string]$BaseUrl = "dummyjson.com"
)

if ([string]::IsNullOrWhiteSpace($Username) -or $Username -eq "CHANGE_ME") {
    throw "A DummyJSON username is required. Pass -Username to the script."
}
if ([string]::IsNullOrWhiteSpace($Password) -or $Password -eq "CHANGE_ME") {
    throw "A DummyJSON password is required. Pass -Password to the script."
}

$jmeter = Join-Path $JMeterHome "bin\jmeter.bat"
$testPlan = Join-Path $ProjectRoot "test-plans\dummyjson-api-performance.jmx"
$resultsDir = Join-Path $ProjectRoot "results"
$reportDir = Join-Path $ProjectRoot "reports\HTML_Report_Final"
$jtl = Join-Path $resultsDir "dummyjson-performance.jtl"

if (-not (Test-Path $jmeter)) { throw "JMeter not found at $jmeter" }
if (-not (Test-Path $testPlan)) { throw "Test plan not found at $testPlan" }
if (-not (Test-Path $resultsDir)) { New-Item -ItemType Directory -Path $resultsDir | Out-Null }
if (Test-Path $reportDir) { Remove-Item -Recurse -Force $reportDir }
New-Item -ItemType Directory -Path $reportDir | Out-Null
if (Test-Path $jtl) { Remove-Item -Force $jtl }

$jmeterArgs = @(
    "-n",
    "-t", $testPlan,
    "-Jbase_url=$BaseUrl",
    "-Jproduct_id=$ProductId",
    "-Jusername=$Username",
    "-Jpassword=$Password",
    "-l", $jtl,
    "-e", "-o", $reportDir
)

& $jmeter @jmeterArgs
$jmeterExitCode = $LASTEXITCODE

if ($jmeterExitCode -ne 0) {
    Write-Error "JMeter exited with code $jmeterExitCode."
    exit $jmeterExitCode
}

if (-not (Test-Path $jtl)) {
    Write-Error "JMeter finished without producing $jtl."
    exit 1
}

$failedSamples = @(Import-Csv -Path $jtl -ErrorAction Stop | Where-Object { $_.success -ne "true" })
if ($failedSamples.Count -gt 0) {
    Write-Error "JMeter completed but $($failedSamples.Count) sample(s) failed. See $jtl."
    exit 1
}

if (-not (Test-Path (Join-Path $reportDir "index.html"))) {
    Write-Error "JMeter did not generate the HTML dashboard at $reportDir."
    exit 1
}

Write-Host "JMeter run completed successfully: $jtl"
exit 0

param(
    [string]$JMeterHome = "C:\apache-jmeter-5.6.3",
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$Username,
    [string]$Password,
    [string]$ProductId = "1",
    [string]$BaseUrl = "dummyjson.com"
)

$jmeter = Join-Path $JMeterHome "bin\jmeter.bat"
$testPlan = Join-Path $ProjectRoot "test-plans\dummyjson-api-performance.jmx"
$resultsDir = Join-Path $ProjectRoot "results"
$reportDir = Join-Path $ProjectRoot "reports\HTML_Report_Final"
$jtl = Join-Path $resultsDir "dummyjson-performance.jtl"

if (-not (Test-Path $jmeter)) { throw "JMeter not found at $jmeter" }
if (Test-Path $reportDir) { Remove-Item -Recurse -Force $reportDir }
New-Item -ItemType Directory -Path $reportDir | Out-Null
if (Test-Path $jtl) { Remove-Item -Force $jtl }

$jmeterArgs = @("-n", "-t", $testPlan, "-Jbase_url=$BaseUrl", "-Jproduct_id=$ProductId", "-l", $jtl, "-e", "-o", $reportDir)
if ($Username) { $jmeterArgs += "-Jusername=$Username" }
if ($Password) { $jmeterArgs += "-Jpassword=$Password" }

& $jmeter @jmeterArgs
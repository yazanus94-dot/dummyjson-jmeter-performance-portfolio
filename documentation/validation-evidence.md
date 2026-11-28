# Validation Evidence

This document records the final acceptance checks for the DummyJSON JMeter
portfolio. All output below was produced by the commands shown; local paths and
runtime credentials are sanitized. No password or token is stored in this
repository.

The commit that contains this file is the validation commit. Use
`git log -1 --format=%H` to read its SHA.

## 1. Environment

Apache JMeter was already installed locally; it is not bundled with the
repository.

```text
$ jmeter --version
    _    ____   _    ____ _   _ _____       _ __  __ _____ _____ _____ ____
   / \  |  _ \ / \  / ___| | | | ____|     | |  \/  | ____|_   _| ____|  _ \
  / _ \ | |_) / _ \| |   | |_| |  _|    _  | | |\/| |  _|   | | |  _| | |_) |
 / ___ \|  __/ ___ \ |___|  _  | |___  | |_| | |  | | |___  | | | |___|  _ <
/_/   \_\_| /_/   \_\____|_| |_|_____|  \___/|_|  |_|_____| |_| |_____|_| \_\ 5.6.3

Copyright (c) 1999-2024 The Apache Software Foundation
```

- JMeter version: **5.6.3**
- JMeter home (sanitized): `<jmeter-home>`
- Test plan: `test-plans/dummyjson-api-performance.jmx`
- Java warnings about `sun.misc.Unsafe` are emitted by the bundled XStream
  library on the installed JDK; they do not affect the run.

## 2. Execution command

Credentials were supplied at runtime and are not committed. The runner refuses
to start without them.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass `
  -File "scripts\run-performance-test.ps1" `
  -JMeterHome "<jmeter-home>" `
  -Username "<dummyjson-user>" `
  -Password "<redacted>"
```

The script runs JMeter in non-GUI mode, writes
`results/dummyjson-performance.jtl`, regenerates
`reports/HTML_Report_Final`, propagates JMeter's exit code, and exits `1` if any
sample failed or the dashboard is missing.

## 3. Actual execution output

Sanitized console output from the validated run:

```text
Creating summariser <summary>
Created the tree successfully using <repo>\test-plans\dummyjson-api-performance.jmx
Starting standalone test @ 2026 Nov 28 16:14:40 GMT+04:00 (1795868080096)
Waiting for possible Shutdown/StopTestNow/HeapDump/ThreadDump message on port 4445
summary =      8 in 00:00:04 =    1.8/s Avg:   345 Min:   186 Max:   973 Err:     0 (0.00%)
Tidying up ...    @ 2026 Nov 28 16:14:45 GMT+04:00 (1795868085024)
... end of run
JMeter run completed successfully: <repo>\results\dummyjson-performance.jtl
```

**Runner exit code: 0.** The success message is printed only after the JTL
failure check and the dashboard existence check pass. Failure paths were tested
separately (section 7).

## 4. Results from the JTL

Source: `results/dummyjson-performance.jtl` (8 rows).

| Metric | Value |
| --- | --- |
| Total requests | 8 |
| Successful requests | 8 |
| Failed requests | 0 |
| Error percentage | 0.00 % |
| Average response time | 345.00 ms |
| Median response time | 223.00 ms |
| P90 | 973.00 ms |
| P95 | 973.00 ms |
| P99 | 973.00 ms |
| Minimum | 186 ms |
| Maximum | 973 ms |
| Throughput | 2.10084 requests/second |
| Received | 7.83 KB/second |
| Sent | 0.59 KB/second |

Per-scenario results (dashboard values):

| Scenario | Samples | Mean (ms) | Median (ms) | Min (ms) | Max (ms) | HTTP status |
| --- | --- | --- | --- | --- | --- | --- |
| Login | 2 | 756.00 | 756.00 | 539 | 973 | 200 |
| Authenticated Profile | 2 | 214.50 | 214.50 | 198 | 231 | 200 |
| Browse Products | 2 | 209.00 | 209.00 | 187 | 231 | 200 |
| Add Product To Cart | 2 | 200.50 | 200.50 | 186 | 215 | 201 |

All status assertions, response-content assertions and the access-token
assertion passed.

## 5. Dashboard regeneration and rendering

The previous `reports/HTML_Report_Final` directory was deleted and regenerated
from the JTL by JMeter (`-e -o`). The dashboard reports:

- Source file: `dummyjson-performance.jtl`
- Start/end time: `11/28/26, 4:14 PM`
- 190 local `href`/`src` references checked: **0 missing**

The report was opened locally in headless Chrome through the DevTools protocol.
Rendered results:

| Page | Rendered content |
| --- | --- |
| `index.html` | Statistics table (7 rows), Apdex table (6 rows), 2 chart canvases, `PASS 100%` |
| `content/pages/OverTime.html` | 4 chart canvases, response-time and thread charts |
| `content/pages/Throughput.html` | 4 chart canvases, hits/codes/transactions charts |
| `content/pages/ResponseTimes.html` | 4 chart canvases, percentile/overview/distribution charts |
| `content/pages/CustomsGraphs.html` | Empty `#graphContainer` — JMeter's template placeholder for user-defined graphs, not a broken chart |

Rendered `Total` row of the statistics table:

```text
Total 8 0 0.00% 345.00 186 973 223.00 973.00 973.00 973.00 2.10 7.83 0.59
```

Columns: Label, #Samples, FAIL, Error %, Average, Min, Max, Median, 90th pct,
95th pct, 99th pct, Transactions/s, Received, Sent.

## 6. JTL and dashboard cross-check

```text
JTL samples: 8 success: 8 errors: 0
JTL mean: 345.0
Dashboard samples: 8 errors: 0 mean: 345.0
Dashboard p90/p95/p99: 973.0 973.0 973.0
Dashboard throughput: 2.10084
MATCH samples: True
MATCH errors: True
MATCH mean: True
```

The README, `documentation/results-analysis.md` and the dashboard quote the
same values.

## 7. Test plan and failure-path validation

The JMX is well-formed XML and contains:

- 4 HTTP samplers: Login, Authenticated Profile, Browse Products,
  Add Product To Cart
- 8 response assertions: status codes 200/200/200/201 plus response-content
  checks (`accessToken`, `username`, `products`, `products`)
- 1 JSR223 (Groovy) assertion: access token is not empty and not `NOT_FOUND`
- 2 listeners: Summary Report and Aggregate Report

Negative checks:

| Check | Result |
| --- | --- |
| Wrong password | 4 failed samples, runner exit `1` |
| Bad credentials with status/content assertions disabled | JSR223 failure: `Access token was not extracted (value: NOT_FOUND)` |
| Malformed JMX | runner exit `1` |
| Simulated JMeter exit code `5` | runner exit `5` |
| Missing credentials | runner exit `1` |

## 8. Security checks

- A scan of the current committed tree for the demo password, GitHub tokens and
  local user paths returned **no matches**.
- `config/user.properties` is ignored by Git; only
  `config/user.properties.example` with `CHANGE_ME` placeholders is committed.
- `.gitignore` excludes `config/user.properties`, `jmeter.log` and OS noise.
- Credentials are passed at runtime with `-J` properties; they are not written
  to the test plan or the JTL.
- `jmeter.log` can contain request data and is Git-ignored; the log produced
  during validation was deleted.
- An earlier commit in the repository history (`d6fb077`) contains the public
  DummyJSON demo credential that was originally hard-coded in the JMX. It was
  removed from the current tree. Removing it from history would require a
  force-push, which this task prohibits. It is a public demo credential, not a
  private secret. Current `HEAD` is clean.
- The external task file containing a GitHub token is outside the repository
  and was not committed.

## 9. Third-party license review

`THIRD_PARTY_NOTICES.md` inventories the bundled dashboard libraries with
names, versions, copyright attribution and license references, including
Apache JMeter, SB Admin 2, Bootstrap/Glyphicons, jQuery/Sizzle, jQuery UI,
Flot and its plugins, metisMenu, Font Awesome, jQuery Cookie,
jquery.numberformatter, tablesorter, CurvedLines, jahashtable and excanvas.
Original copyright and license notices in the bundled files were preserved.
The notice also records the SB Admin 2 metadata discrepancy (its `bower.json`
declares older jQuery/Bootstrap versions than the files actually bundled).

## 10. Limitations

- This is a baseline/smoke run: 2 virtual users × 1 iteration × 4 scenarios =
  8 HTTP samples. It is not a stress, load, soak or scalability test.
- Public DummyJSON latency and demo data vary between runs; the numbers above
  describe this specific run only.
- With `n = 8`, the percentiles equal the maximum response time under JMeter's
  estimator. See the README for the calculation method.

## 11. Reproduce

```powershell
# From the repository root, with JMeter 5.6.3 installed:
powershell -NoProfile -ExecutionPolicy Bypass `
  -File "scripts\run-performance-test.ps1" `
  -JMeterHome "<jmeter-home>" `
  -Username "<dummyjson-user>" `
  -Password "<dummyjson-password>"

# Then open:
# reports/HTML_Report_Final/index.html
```

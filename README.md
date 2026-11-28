# DummyJSON JMeter Performance Testing Portfolio

## Project Overview

An independently developed API performance-testing portfolio project that
targets the public [DummyJSON](https://dummyjson.com) API with Apache JMeter.
The repository contains the test plan, the measured JTL results and a JMeter
HTML dashboard generated from those results.

## API Under Test

- Base URL: `https://dummyjson.com`

## Testing Objectives

- Measure response times for common API workflows.
- Validate that authentication extracts a usable access token.
- Validate response status codes and meaningful response content.
- Generate a JMeter HTML dashboard from the project's own results.

## JMeter Version

Apache JMeter **5.6.3**.

## Test Scenarios and Assertions

| # | Scenario | Request | Assertions |
| --- | --- | --- | --- |
| 1 | Login | `POST /auth/login` | HTTP 200; response contains `accessToken`; extracted token is not empty and not `NOT_FOUND` |
| 2 | Authenticated Profile | `GET /auth/me` with `Authorization: Bearer ${accessToken}` | HTTP 200; response contains `username` |
| 3 | Browse Products | `GET /products?limit=5` | HTTP 200; response contains `products` |
| 4 | Add Product To Cart | `POST /carts/add` | HTTP 201; response contains `products` |

The test plan also contains a **Summary Report** and an **Aggregate Report**
listener. Result capture for command-line runs is controlled by the `-l` JTL
file and the `-e -o` dashboard output.

## Workload Configuration

- Virtual users: 2
- Iterations: 1 per user
- Ramp-up: 1 second
- Think time: 500 ms
- Total HTTP samples in the baseline: 8

## Configuration

The test plan reads its inputs from JMeter properties:

| Property | Default | Purpose |
| --- | --- | --- |
| `base_url` | `dummyjson.com` | Host used by the HTTP Request Defaults (HTTPS is always used) |
| `product_id` | `1` | Product used by the add-to-cart request |
| `username` | _(none)_ | DummyJSON account for the authenticated scenarios |
| `password` | _(none)_ | Password for that account |

A documented example lives in [`config/user.properties.example`](config/user.properties.example).
Copy it to `config/user.properties` and replace the placeholders, or pass the
values with `-J` on the command line.

> **Credentials are required.** The runner script refuses to start without a
> username and password. `config/user.properties` is ignored by Git; only the
> placeholder example is committed. Do not commit real credentials.

## PowerShell Usage Examples

### Option 1 — runner script (recommended)

```powershell
.\scripts\run-performance-test.ps1 `
  -JMeterHome "C:\apache-jmeter-5.6.3" `
  -Username "<dummyjson-username>" `
  -Password "<dummyjson-password>"
```

Optional parameters: `-BaseUrl`, `-ProductId`, `-ProjectRoot`.

The script:

- requires `-Username` and `-Password`;
- deletes the previous JTL and dashboard before the run;
- exits with JMeter's non-zero exit code if JMeter fails;
- exits `1` if the JTL contains failed samples or the dashboard is missing.

### Option 2 — direct JMeter command

```powershell
jmeter -n -t test-plans/dummyjson-api-performance.jmx `
  -Jbase_url=dummyjson.com `
  -Jproduct_id=1 `
  -Jusername="<dummyjson-username>" `
  -Jpassword="<dummyjson-password>" `
  -l results/dummyjson-performance.jtl `
  -e -o reports/HTML_Report_Final
```

### Option 3 — property file

```powershell
Copy-Item config\user.properties.example config\user.properties
# edit config\user.properties and replace CHANGE_ME
jmeter -n -t test-plans/dummyjson-api-performance.jmx `
  -p config\user.properties `
  -l results/dummyjson-performance.jtl `
  -e -o reports/HTML_Report_Final
```

## Performance Metrics

Latest verified run (2 virtual users, 1 iteration each, 8 samples):

| Metric | Value |
| --- | --- |
| Total requests | 8 |
| Successful requests | 8 |
| Failed requests | 0 |
| Error rate | 0.00 % |
| Throughput | **2.10 requests/second** (2.10084 req/s in the dashboard) |
| Received | 7.83 KB/second |
| Sent | 0.59 KB/second |
| Average response time | 345.00 ms (dashboard: 345.0 ms) |
| Median | 223.00 ms |
| 90th percentile | 973.00 ms |
| 95th percentile | 973.00 ms |
| 99th percentile | 973.00 ms |
| Minimum | 186 ms |
| Maximum | 973 ms |

Per-scenario dashboard values:

| Scenario | Samples | Mean (ms) | Median (ms) | Min (ms) | Max (ms) |
| --- | --- | --- | --- | --- | --- |
| Login | 2 | 756.00 | 756.00 | 539 | 973 |
| Authenticated Profile | 2 | 214.50 | 214.50 | 198 | 231 |
| Browse Products | 2 | 209.00 | 209.00 | 187 | 231 |
| Add Product To Cart | 2 | 200.50 | 200.50 | 186 | 215 |

### Metric definitions

- **Total requests** — number of HTTP sampler executions recorded in the JTL
  file. Each of the four scenarios runs once per virtual user, so 2 users ×
  4 scenarios = 8 requests.
- **Successful / failed requests** — samples whose `success` flag is `true` /
  `false`. A response assertion or JSR223 assertion can mark a sample failed
  even when the HTTP status code is 200.
- **Error percentage** — failed requests ÷ total requests × 100.
- **Average response time** — arithmetic mean of the `elapsed` time (in
  milliseconds) of all samples.
- **Median response time** — the 50th percentile: half of the samples are
  faster and half are slower.
- **Percentiles (P90, P95, P99)** — the response time at or below which 90 %,
  95 % and 99 % of samples completed. These values come from the JMeter HTML
  dashboard, which uses the estimator described below.
- **Throughput** — completed requests per second over the measured test
  duration (the dashboard's `Transactions/s` column).

### Percentile calculation method

The P90/P95/P99 values above are taken from the JMeter HTML dashboard
(`statistics.json`, fields `pct1ResTime`, `pct2ResTime`, `pct3ResTime`).
JMeter uses Apache Commons Math's legacy percentile estimator:

```
rank = p × (n + 1) / 100
```

The rank is clamped to the sample range, and linear interpolation is used when
the rank is fractional. With only 8 samples, the rank for 90 %, 95 % and 99 %
falls at or beyond the largest observation, so all three percentiles equal the
maximum response time (973 ms). Quoting the dashboard values keeps the README
and the generated report aligned; a different estimator (for example linear
interpolation between order statistics) can produce different numbers.

### Baseline, not a stress test

This is a **low-volume baseline/smoke run**: 2 virtual users × 1 iteration =
8 HTTP samples. It is **not** a stress, load, soak or scalability test. With
`n = 8`, the averages and percentiles are indicative only and should not be
used to size production capacity.

## HTML Report Access

Open [`reports/HTML_Report_Final/index.html`](reports/HTML_Report_Final/index.html)
in a browser. The dashboard was generated from `results/dummyjson-performance.jtl`
by the same run that produced the metrics above.

## Results Analysis

See [`documentation/results-analysis.md`](documentation/results-analysis.md).

## Limitations

- Low-volume public-API test only (8 samples).
- No stress, load, soak or scalability testing performed.
- Public DummyJSON availability, latency and demo data may change between runs.
- JMeter is not bundled with this repository.

## Third-Party Attribution

See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) for the full list of
libraries bundled in the generated dashboard, their versions and licenses.
Apache JMeter 5.6.3 and the DummyJSON API are the primary third-party
components.

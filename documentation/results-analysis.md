# Results Analysis

Latest verified run: 2 virtual users, 1 iteration each, 500 ms think time,
8 HTTP samples. The dashboard was generated from
`results/dummyjson-performance.jtl`.

## Overall results

| Metric | Value |
| --- | --- |
| Total requests | 8 |
| Successful requests | 8 |
| Failed requests | 0 |
| Error rate | 0.00 % |
| Throughput | 1.86 requests/second (1.855 req/s) |
| Received | 6.92 KB/second |
| Sent | 0.52 KB/second |
| Average response time | 413.13 ms (dashboard: 413.125 ms) |
| Median | 222.50 ms |
| 90th percentile | 1314.00 ms |
| 95th percentile | 1314.00 ms |
| 99th percentile | 1314.00 ms |
| Minimum | 209 ms |
| Maximum | 1314 ms |

## Per-scenario results

| Scenario | Samples | Mean (ms) | Median (ms) | Min (ms) | Max (ms) | Status |
| --- | --- | --- | --- | --- | --- | --- |
| Login | 2 | 1002.50 | 1002.50 | 691 | 1314 | 200 |
| Authenticated Profile | 2 | 210.00 | 210.00 | 210 | 210 | 200 |
| Browse Products | 2 | 214.50 | 214.50 | 209 | 220 | 200 |
| Add Product To Cart | 2 | 225.50 | 225.50 | 225 | 226 | 201 |

All response-code, response-content and access-token assertions passed.

## Interpretation

- Login is the slowest scenario in this run (mean 1002.50 ms); the other three
  scenarios are clustered around 210–226 ms.
- The run contains only eight samples, so the average and the P90/P95/P99
  values are indicative only.
- The P90/P95/P99 values are the dashboard values. JMeter uses Apache Commons
  Math's legacy percentile estimator (`rank = p × (n + 1) / 100`, clamped to
  the sample range, with linear interpolation for fractional ranks). With
  `n = 8`, the 90th, 95th and 99th ranks all fall at or beyond the largest
  observation, so all three equal the maximum (1314 ms).
- This is a baseline/smoke run, not a stress or load test.

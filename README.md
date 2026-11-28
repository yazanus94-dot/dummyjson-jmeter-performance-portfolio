# DummyJSON JMeter Performance Testing Portfolio

## Project Overview

This is an independently developed API performance testing portfolio project targeting the public DummyJSON API using Apache JMeter 5.6.3.

## API Under Test

- Base URL: https://dummyjson.com

## Testing Objectives

- Measure response times for common API workflows.
- Validate authentication token extraction.
- Verify endpoint assertions.
- Generate a JMeter HTML dashboard from actual results.

## JMeter Version

Apache JMeter 5.6.3

## Test Scenarios

1. Authentication/login
2. Retrieve authenticated user profile
3. Browse products
4. Add a product to cart

## Workload Configuration

- Virtual users: 2
- Iterations: 1 per user
- Ramp-up: 1 second
- Think time: 500 ms

## Execution Instructions

Run:

```powershell
jmeter -n -t test-plans/dummyjson-api-performance.jmx -Jusername=<username> -Jpassword=<password> -l results/dummyjson-performance.jtl -e -o reports/HTML_Report_Final
```

Or use `scripts/run-performance-test.ps1`.

## Performance Metrics

Latest successful run:

- Total requests: 8
- Successful requests: 8
- Error percentage: 0%
- Average response time: 429.00 ms
- Median: 220.00 ms
- P90: 854.60 ms
- P95: 967.30 ms
- P99: 1057.46 ms
- Minimum: 207 ms
- Maximum: 1080 ms

## HTML Report Access

Open `reports/HTML_Report_Final/index.html` in a browser.

## Results Analysis

See `documentation/results-analysis.md`.

## Limitations

- Low-volume public API test only.
- No stress or load testing performed.
- Public DummyJSON API availability and data may change.

## Third-Party Attribution

- Apache JMeter 5.6.3
- DummyJSON API
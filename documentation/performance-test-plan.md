# Performance Test Plan

## Scope

Low-volume baseline performance test of the public DummyJSON API
(`https://dummyjson.com`). This is not a stress or load test.

## Tooling

- Apache JMeter 5.6.3
- JMeter HTML dashboard generated with `-e -o`

## Workload

- Thread group: 2 virtual users
- Loop count: 1 iteration per user
- Ramp-up: 1 second
- Think time: 500 ms
- Total HTTP samples: 8

## Scenarios and assertions

| Scenario | Request | Assertions |
| --- | --- | --- |
| Login | `POST /auth/login` | Status 200; response contains `accessToken`; extracted token is not empty / not `NOT_FOUND` |
| Authenticated Profile | `GET /auth/me` | Status 200; response contains `username` |
| Browse Products | `GET /products?limit=5` | Status 200; response contains `products` |
| Add Product To Cart | `POST /carts/add` | Status 201; response contains `products` |

The login sampler uses a JSON extractor (`$.accessToken`) with the default
value `NOT_FOUND`, so a missing token is detected by both the JSON extractor
and the JSR223 assertion.

## Listeners

- Summary Report
- Aggregate Report

## Configuration

Properties: `base_url`, `product_id`, `username`, `password`. See
`config/user.properties.example`. Real credentials are supplied at run time and
are not committed.

## Output

- Raw results: `results/dummyjson-performance.jtl`
- Dashboard: `reports/HTML_Report_Final/index.html`
- Dashboard statistics: `reports/HTML_Report_Final/statistics.json`

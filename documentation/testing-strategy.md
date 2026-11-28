# Testing Strategy

This project uses Apache JMeter 5.6.3 to perform a low-volume baseline test of
the public DummyJSON API.

## Scenarios

1. Authentication/login (`POST /auth/login`)
2. Retrieve authenticated user profile (`GET /auth/me`)
3. Browse products (`GET /products?limit=5`)
4. Add a product to cart (`POST /carts/add`)

## Workload

Two virtual users, one iteration each, 500 ms think time. The test is
intentionally low volume to avoid impacting the public service and to keep the
baseline reproducible.

## Validation layers

- HTTP response-code assertions (200 for reads/login, 201 for cart creation).
- Response-content assertions (`accessToken`, `username`, `products`).
- A JSON extractor for the access token with a `NOT_FOUND` default.
- A JSR223 assertion that fails if the extracted token is null, blank or
  `NOT_FOUND`.
- Summary Report and Aggregate Report listeners for GUI inspection.

## Reproducibility

- Inputs are JMeter properties (`base_url`, `product_id`, `username`,
  `password`).
- The runner script deletes stale output before each run and exits non-zero if
  JMeter fails, if any sample fails, or if the dashboard is missing.
- The committed JTL and dashboard come from the same verified run.

## Out of scope

Stress testing, soak testing, scalability testing and production capacity
planning. The baseline contains only eight HTTP samples.

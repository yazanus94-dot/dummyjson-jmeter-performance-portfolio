# Performance Test Plan

- Tool: Apache JMeter 5.6.3
- API under test: https://dummyjson.com
- Thread group: 2 users, 1 loop, 1 second ramp-up
- Assertions: HTTP status codes
- Extractors: JSON extractor for access token
- Report: JMeter HTML dashboard generated from `results/dummyjson-performance.jtl`
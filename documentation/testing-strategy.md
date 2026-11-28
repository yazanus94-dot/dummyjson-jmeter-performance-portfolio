# Testing Strategy

This project uses Apache JMeter to perform low-volume API performance testing against the public DummyJSON API.

Scenarios:
1. Authentication/login
2. Retrieve authenticated user profile
3. Browse products
4. Add a product to cart

Workload: 2 virtual users, 1 iteration each, with a 500 ms think time. The test is intentionally low volume to avoid impacting the public service.
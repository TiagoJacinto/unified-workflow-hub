import { describe, expect, it } from "bun:test";
import { PrometheusMetrics } from "./prometheus-metrics";

describe("PrometheusMetrics", () => {
	let metrics: PrometheusMetrics;

	it("creates instance with registry", () => {
		metrics = new PrometheusMetrics();
		expect(metrics).toBeDefined();
	});

	it("has all required interface methods", () => {
		metrics = new PrometheusMetrics();
		expect(typeof metrics.register).toBe("function");
		expect(typeof metrics.getContentType).toBe("function");
		expect(typeof metrics.getMetrics).toBe("function");
		expect(typeof metrics.incrementHttpRequests).toBe("function");
		expect(typeof metrics.incrementErrors).toBe("function");
	});

	it("returns prometheus content type", () => {
		metrics = new PrometheusMetrics();
		const contentType = metrics.getContentType();
		expect(contentType).toContain("text/plain");
	});

	it("increments http requests counter", () => {
		metrics = new PrometheusMetrics();
		metrics.incrementHttpRequests("GET", "/api/test", 200);
		metrics.incrementHttpRequests("POST", "/api/test", 201);
	});

	it("increments errors counter", () => {
		metrics = new PrometheusMetrics();
		metrics.incrementErrors("validation");
		metrics.incrementErrors("database");
	});

	it("returns metrics string when getMetrics is called", async () => {
		metrics = new PrometheusMetrics();
		metrics.incrementHttpRequests("GET", "/api/health", 200);
		const output = await metrics.getMetrics();
		expect(typeof output).toBe("string");
		expect(output.length).toBeGreaterThan(0);
	});

	it("metrics include http_requests_total counter", async () => {
		metrics = new PrometheusMetrics();
		metrics.incrementHttpRequests("GET", "/api/health", 200);
		const output = await metrics.getMetrics();
		expect(output).toContain("http_requests_total");
	});

	it("metrics include errors_total counter", async () => {
		metrics = new PrometheusMetrics();
		metrics.incrementErrors("validation");
		const output = await metrics.getMetrics();
		expect(output).toContain("errors_total");
	});
});

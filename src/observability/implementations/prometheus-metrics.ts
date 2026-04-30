import { Counter, Registry } from "prom-client";
import type { IMetrics } from "../interfaces/metrics";

export class PrometheusMetrics implements IMetrics {
	private registry: Registry;
	private httpRequestsTotal: Counter;
	private errorsTotal: Counter;

	constructor() {
		this.registry = new Registry();
		this.httpRequestsTotal = new Counter({
			name: "http_requests_total",
			help: "Total number of HTTP requests",
			labelNames: ["method", "path", "status_code"],
			registers: [this.registry],
		});
		this.errorsTotal = new Counter({
			name: "errors_total",
			help: "Total number of errors",
			labelNames: ["type"],
			registers: [this.registry],
		});
	}

	register(): void {
		// Registry auto-registers in prom-client v15
	}

	getContentType(): string {
		return this.registry.contentType;
	}

	async getMetrics(): Promise<string> {
		return this.registry.metrics();
	}

	incrementHttpRequests(
		method: string,
		path: string,
		statusCode: number
	): void {
		this.httpRequestsTotal.inc({ method, path, status_code: statusCode });
	}

	incrementErrors(type: string): void {
		this.errorsTotal.inc({ type });
	}

	getRegistry(): Registry {
		return this.registry;
	}
}

export const metrics = new PrometheusMetrics();

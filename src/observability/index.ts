import { FileLogger } from "./implementations/file-logger";
import { PrometheusMetrics } from "./implementations/prometheus-metrics";
import { SentryMonitor } from "./implementations/sentry-monitor";
import type { ILogger } from "./interfaces/logger";
import type { IMetrics } from "./interfaces/metrics";
import type { ISentry } from "./interfaces/sentry";

export interface Observability {
	logger: ILogger;
	metrics: IMetrics;
	sentry: ISentry;
}

let observabilityInstance: Observability | null = null;

export function getObservability(): Observability {
	if (!observabilityInstance) {
		observabilityInstance = {
			logger: new FileLogger("logs/app.log"),
			metrics: new PrometheusMetrics(),
			sentry: new SentryMonitor(),
		};
	}
	return observabilityInstance;
}

export const observability = getObservability();

import { createFileRoute } from "@tanstack/react-router";
import { metrics } from "@/observability/implementations/prometheus-metrics";

async function handler() {
	const metricsOutput = await metrics.getMetrics();
	return new Response(metricsOutput, {
		headers: {
			"Content-Type": metrics.getContentType(),
		},
	});
}

export const Route = createFileRoute("/api/metrics")({
	server: {
		handlers: {
			GET: handler,
		},
	},
});

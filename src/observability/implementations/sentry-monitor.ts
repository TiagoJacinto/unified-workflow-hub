import { captureException, captureMessage, init } from "@sentry/node";
import { env } from "@/env/server";
import type {
	ISentry,
	SentryContext,
	SentryHealth,
	SentryLevel,
} from "../interfaces/sentry";

export class SentryMonitor implements ISentry {
	private readonly isInitialized: boolean = false;

	constructor() {
		if (env.SENTRY_DSN) {
			init({ dsn: env.SENTRY_DSN });
			this.isInitialized = true;
		}
	}

	captureException(error: Error, context?: SentryContext): void {
		captureException(error, { extra: context });
	}

	captureMessage(
		message: string,
		level: SentryLevel = "info",
		context?: SentryContext
	): void {
		captureMessage(message, { level, extra: context });
	}

	getHealthStatus(): SentryHealth {
		return {
			healthy: this.isInitialized,
			dsnConfigured: this.isInitialized,
		};
	}
}

export const sentry = new SentryMonitor();

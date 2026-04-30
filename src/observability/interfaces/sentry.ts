export interface ISentry {
	captureException(error: Error, context?: SentryContext): void;
	captureMessage(
		message: string,
		level?: SentryLevel,
		context?: SentryContext
	): void;
	getHealthStatus(): SentryHealth;
}

export interface SentryContext {
	[key: string]: unknown;
}

export type SentryLevel = "debug" | "info" | "warning" | "error" | "fatal";

export interface SentryHealth {
	dsnConfigured: boolean;
	healthy: boolean;
}

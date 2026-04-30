import type { Registry } from "prom-client";

export interface IMetrics {
	getContentType: () => string;
	getMetrics: () => Promise<string>;
	incrementErrors: (type: string) => void;
	incrementHttpRequests: (
		method: string,
		path: string,
		statusCode: number
	) => void;
	register: () => void;
}

export type { Registry };

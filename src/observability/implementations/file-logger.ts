import { appendFileSync, existsSync, mkdirSync } from "node:fs";
import { dirname } from "node:path";
import type { ILogger, LogLevel, LogMeta } from "../interfaces/logger";

export class FileLogger implements ILogger {
	private readonly logFilePath: string;

	constructor(logFilePath = "logs/app.log") {
		this.logFilePath = logFilePath;
		this.ensureLogDirectory();
	}

	private ensureLogDirectory(): void {
		const dir = dirname(this.logFilePath);
		if (!existsSync(dir)) {
			mkdirSync(dir, { recursive: true });
		}
	}

	log(level: LogLevel, message: string, meta?: LogMeta): void {
		this.write({ level, message, meta });
	}

	info(message: string, meta?: LogMeta): void {
		this.write({ level: "info", message, meta });
	}

	warn(message: string, meta?: LogMeta): void {
		this.write({ level: "warn", message, meta });
	}

	error(message: string, meta?: LogMeta): void {
		this.write({ level: "error", message, meta });
	}

	debug(message: string, meta?: LogMeta): void {
		this.write({ level: "debug", message, meta });
	}

	private write(entry: LogEntry): void {
		const line = `${JSON.stringify({
			...entry,
			timestamp: new Date().toISOString(),
		})}\n`;
		appendFileSync(this.logFilePath, line);
	}
}

interface LogEntry {
	level: LogLevel;
	message: string;
	meta?: LogMeta;
}

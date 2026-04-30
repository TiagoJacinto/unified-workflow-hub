import { afterEach, beforeEach, describe, expect, it } from "bun:test";
import { existsSync, rmdirSync, unlinkSync } from "node:fs";
import { join } from "node:path";
import type { LogMeta } from "../interfaces/logger";
import { FileLogger } from "./file-logger";

const TEST_DIR = "/tmp/file-logger-test";
const TIMESTAMP_REGEX = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/;

function readLogFile(path: string): string[] {
	if (!existsSync(path)) {
		return [];
	}
	return require("node:fs")
		.readFileSync(path, "utf-8")
		.split("\n")
		.filter(Boolean);
}

function getFirstLine(lines: string[]): string {
	return lines[0] ?? "";
}

describe("FileLogger", () => {
	let logger: FileLogger;
	let logPath: string;

	beforeEach(() => {
		logPath = join(TEST_DIR, `test-${Date.now()}.log`);
		logger = new FileLogger(logPath);
	});

	afterEach(() => {
		try {
			unlinkSync(logPath);
		} catch {
			// file may not exist
		}
		try {
			rmdirSync(TEST_DIR);
		} catch {
			// directory may not exist
		}
	});

	it("creates log directory if it doesn't exist", () => {
		const newPath = join(TEST_DIR, "subdir", "test.log");
		const newLogger = new FileLogger(newPath);
		newLogger.info("test");
		expect(existsSync(newPath)).toBe(true);
	});

	it("writes JSON log entry to file", () => {
		logger.info("test message");
		const lines = readLogFile(logPath);
		expect(lines.length).toBe(1);
		const entry = JSON.parse(getFirstLine(lines));
		expect(entry.message).toBe("test message");
		expect(entry.level).toBe("info");
	});

	it("includes timestamp in ISO format", () => {
		logger.info("test");
		const lines = readLogFile(logPath);
		const entry = JSON.parse(getFirstLine(lines));
		expect(entry.timestamp).toMatch(TIMESTAMP_REGEX);
	});

	it("includes optional metadata", () => {
		const meta: LogMeta = { userId: "123", action: "login" };
		logger.info("user logged in", meta);
		const lines = readLogFile(logPath);
		const entry = JSON.parse(getFirstLine(lines));
		expect(entry.meta).toEqual(meta);
	});

	it("writes debug level logs", () => {
		logger.debug("debug message");
		const lines = readLogFile(logPath);
		const entry = JSON.parse(getFirstLine(lines));
		expect(entry.level).toBe("debug");
		expect(entry.message).toBe("debug message");
	});

	it("writes warn level logs", () => {
		logger.warn("warning message");
		const lines = readLogFile(logPath);
		const entry = JSON.parse(getFirstLine(lines));
		expect(entry.level).toBe("warn");
		expect(entry.message).toBe("warning message");
	});

	it("writes error level logs", () => {
		logger.error("error message");
		const lines = readLogFile(logPath);
		const entry = JSON.parse(getFirstLine(lines));
		expect(entry.level).toBe("error");
		expect(entry.message).toBe("error message");
	});

	it("appends to existing log file", () => {
		logger.info("first");
		logger.warn("second");
		logger.error("third");
		const lines = readLogFile(logPath);
		expect(lines.length).toBe(3);
		const [first, second, third] = lines;
		expect(JSON.parse(first ?? "").message).toBe("first");
		expect(JSON.parse(second ?? "").message).toBe("second");
		expect(JSON.parse(third ?? "").message).toBe("third");
	});

	it("implements ILogger interface via log method", () => {
		logger.log("info", "test");
		const lines = readLogFile(logPath);
		const entry = JSON.parse(getFirstLine(lines));
		expect(entry.level).toBe("info");
		expect(entry.message).toBe("test");
	});
});

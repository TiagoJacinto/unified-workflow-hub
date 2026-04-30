import { beforeEach, describe, expect, it } from "bun:test";

const layerOrder = ["types", "config", "repo", "service", "runtime", "ui"];

function getLayerIndex(layer: string): number {
	return layerOrder.indexOf(layer);
}

function canDepend(from: string, to: string): boolean {
	const fromIdx = getLayerIndex(from);
	const toIdx = getLayerIndex(to);
	return fromIdx >= toIdx;
}

describe("Layer Boundary Structural Tests", () => {
	it("types layer can only depend on types (itself)", () => {
		expect(canDepend("types", "types")).toBe(true);
		for (const target of ["config", "repo", "service", "runtime", "ui"]) {
			expect(canDepend("types", target)).toBe(false);
		}
	});

	it("config layer can only depend on config and types", () => {
		expect(canDepend("config", "types")).toBe(true);
		expect(canDepend("config", "config")).toBe(true);
		for (const target of ["repo", "service", "runtime", "ui"]) {
			expect(canDepend("config", target)).toBe(false);
		}
	});

	it("repo layer can depend on types, config, and repo", () => {
		expect(canDepend("repo", "types")).toBe(true);
		expect(canDepend("repo", "config")).toBe(true);
		expect(canDepend("repo", "repo")).toBe(true);
		for (const target of ["service", "runtime", "ui"]) {
			expect(canDepend("repo", target)).toBe(false);
		}
	});

	it("service layer can depend on types, config, repo, and service", () => {
		expect(canDepend("service", "types")).toBe(true);
		expect(canDepend("service", "config")).toBe(true);
		expect(canDepend("service", "repo")).toBe(true);
		expect(canDepend("service", "service")).toBe(true);
		for (const target of ["runtime", "ui"]) {
			expect(canDepend("service", target)).toBe(false);
		}
	});

	it("runtime layer can depend on types, config, repo, service, and runtime", () => {
		expect(canDepend("runtime", "types")).toBe(true);
		expect(canDepend("runtime", "config")).toBe(true);
		expect(canDepend("runtime", "repo")).toBe(true);
		expect(canDepend("runtime", "service")).toBe(true);
		expect(canDepend("runtime", "runtime")).toBe(true);
		expect(canDepend("runtime", "ui")).toBe(false);
	});

	it("ui layer can depend on all layers including ui", () => {
		for (const target of layerOrder) {
			if (target !== undefined) {
				expect(canDepend("ui", target)).toBe(true);
			}
		}
	});

	it("same layer dependencies are allowed", () => {
		for (const layer of layerOrder) {
			if (layer !== undefined) {
				expect(canDepend(layer, layer)).toBe(true);
			}
		}
	});

	it("no skipping layers - cannot skip over a layer", () => {
		expect(canDepend("config", "repo")).toBe(false);
		expect(canDepend("repo", "service")).toBe(false);
		expect(canDepend("service", "ui")).toBe(false);
	});
});

describe("Layer Dependency Matrix", () => {
	const matrix: Record<string, Record<string, boolean>> = {};

	beforeEach(() => {
		for (const from of layerOrder) {
			if (from === undefined) {
				continue;
			}
			matrix[from] = {};
			for (const to of layerOrder) {
				if (to === undefined) {
					continue;
				}
				matrix[from][to] = canDepend(from, to);
			}
		}
	});

	it("validates the complete dependency matrix", () => {
		const expected: Record<string, string[]> = {
			types: ["types"],
			config: ["config", "types"],
			repo: ["repo", "config", "types"],
			service: ["service", "repo", "config", "types"],
			runtime: ["runtime", "service", "repo", "config", "types"],
			ui: ["ui", "runtime", "service", "repo", "config", "types"],
		};

		for (const [from, allowedTargets] of Object.entries(expected)) {
			for (const to of layerOrder) {
				if (to === undefined) {
					continue;
				}
				const expectedAllowed = allowedTargets.includes(to);
				const actualAllowed = matrix[from]?.[to] ?? false;
				expect(actualAllowed).toBe(expectedAllowed);
			}
		}
	});
});

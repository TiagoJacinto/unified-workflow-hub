import tseslint from "@typescript-eslint/eslint-plugin";
import tsparser from "@typescript-eslint/parser";
import boundaries from "eslint-plugin-boundaries";

const layers = [
	{ type: "types", pattern: "src/observability/interfaces/**/*" },
	{ type: "config", pattern: "src/env/**/*" },
	{ type: "repo", pattern: "src/db/**/*" },
	{ type: "service", pattern: "src/functions/**/*" },
	{ type: "service", pattern: "src/routers/**/*" },
	{ type: "service", pattern: "src/auth/**/*" },
	{ type: "service", pattern: "src/middleware/**/*" },
	{ type: "service", pattern: "src/observability/implementations/**/*" },
	{ type: "service", pattern: "src/observability/index.ts" },
	{ type: "runtime", pattern: "src/routes/**/*" },
	{ type: "runtime", pattern: "src/index.ts" },
	{ type: "runtime", pattern: "src/context.ts" },
	{ type: "runtime", pattern: "src/router.tsx" },
	{ type: "runtime", pattern: "src/routeTree.gen.ts" },
	{ type: "ui", pattern: "src/components/**/*" },
	{ type: "ui", pattern: "src/lib/**/*" },
];

const layerOrder = ["types", "config", "repo", "service", "runtime", "ui"];

const dependencyRules = layerOrder.map((fromLayer, i) => ({
	from: { type: fromLayer },
	allow: [{ to: { type: layerOrder.slice(0, i + 1) } }],
}));

export default [
	{
		files: ["src/**/*.ts", "src/**/*.tsx"],
		plugins: {
			"@typescript-eslint": tseslint,
			boundaries,
		},
		languageOptions: {
			parser: tsparser,
			parserOptions: {
				ecmaVersion: 2024,
				sourceType: "module",
			},
		},
		settings: {
			"boundaries/elements": layers,
			"boundaries/ignore": [
				"**/*.test.ts",
				"**/*.test.tsx",
				"**/node_modules/**",
				"**/dist/**",
			],
		},
		rules: {
			"boundaries/dependencies": [
				"error",
				{
					default: "disallow",
					message:
						"{{from.type}} ({{from.file}}) cannot depend on {{to.type}} ({{to.file}}). " +
						"Remediation: Move the import to a compatible layer. " +
						"Layer order: types < config < repo < service < runtime < ui.",
					rules: dependencyRules,
				},
			],
		},
	},
	{
		files: ["*.config.ts", "*.config.js"],
		plugins: { boundaries },
		settings: {
			"boundaries/elements": [
				{ type: "config", pattern: "*.config.ts" },
				{ type: "config", pattern: "*.config.js" },
			],
			"boundaries/ignore": ["**/node_modules/**"],
		},
		rules: {
			"boundaries/dependencies": ["error", { default: "disallow" }],
		},
	},
];

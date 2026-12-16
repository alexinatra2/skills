---
name: vue-tooling
description: "Use when setting up or fixing Vue project tooling: Vite, Volar, vue-tsc, ESLint, Vitest, and DevTools."
---

# Vue Tooling

Match the project's package manager, Node version, and existing configuration. Do not migrate a working setup as part of an unrelated task.

## Scaffold

```sh
npm create vue@latest
# or: pnpm create vue@latest
```

Select TypeScript, Router, Pinia, Vitest, ESLint, and Prettier only if the project needs them. `create-vue` produces a Vite project with `@vitejs/plugin-vue`, `@vue/tsconfig`, and a working `src/` layout.

## Vite

- `@vitejs/plugin-vue` for SFCs; add `@vitejs/plugin-vue-jsx` only for JSX.
- Keep the `@` alias to `src` if the project uses it.
- Only `VITE_`-prefixed env vars reach client code. Never put secrets in them.
- `resolve.dedupe: ['vue']` when a linked dependency brings a second Vue copy.
- Use `vite build` for production. Vite does not type-check.

## Type checking

- Install `vue-tsc` and run `vue-tsc --build` (or `--noEmit` without project references) in CI.
- Use the Vue - Official extension (Volar) in VS Code. Disable Vetur in Vue 3 projects.
- Keep `@vue/tsconfig` as the base and separate app, node, and test environments through project references.
- Do not add `vite-plugin-checker` and `vue-tsc` both unless the project wants in-dev feedback; one CI check is enough.

## Lint and format

- Use `eslint-plugin-vue` with flat config:

```js
import pluginVue from 'eslint-plugin-vue'

export default [
  ...pluginVue.configs['flat/recommended'],
]
```

- Add TypeScript rules through `@vue/eslint-config-typescript` when the project uses TS.
- Keep `vue/multi-word-component-names`, `vue/no-mutating-props`, and `vue/no-unused-vars` enabled.
- Treat `vue/no-v-html` as a warning at most; some projects need trusted HTML.
- Use Prettier (or the project's formatter) for layout, ESLint for correctness. Do not run both on the same rules.

## Tests

- Vitest with `@vue/test-utils`.
- `environment: 'jsdom'` or `'happy-dom'` for component tests; browser mode when real layout or native events matter.
- Playwright for end-to-end tests.
- Keep test setup in one file: global plugins, stubs, and `afterEach(cleanup)`.

## DevTools

- Vue DevTools browser extension for component, Pinia, and Router inspection.
- `vite-plugin-vue-devtools` adds an in-page DevTools panel during development.
- Set `app.config.performance = true` temporarily when profiling.

## Project hygiene

- Commit the lockfile. Use one package manager.
- Pin the Node version in `package.json` (`engines`) or `.nvmrc`.
- Keep scripts explicit: `dev`, `build`, `preview`, `test`, `type-check`, `lint`.
- Do not add a second bundler, test runner, or formatter alongside the existing one.

## Review checklist

- The tool runs from the project's own scripts and lockfile.
- Type-check and tests run in CI.
- Volar is used, not Vetur.
- No secret is exposed through a `VITE_` variable.
- The dependency tree has a single Vue copy.
- New tooling is justified by a need, not by preference.

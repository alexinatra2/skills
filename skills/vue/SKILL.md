---
name: vue
description: Use for Vue 3 analysis, implementation, review, debugging, testing, and design guidance. Delegate specialized tasks to the relevant Vue sub-skill.
---

# Vue

Target Vue 3.5+ and the Composition API with `<script setup lang="ts">` for new code. If the project already uses the Options API or JSX, follow it rather than migrating as a side effect.

Use the most specific applicable sub-skill.

## Sub-skills

- `vue-best-practices`: Write and review SFCs, component boundaries, props and events, templates, and styling.
- `vue-reactivity`: Choose ref, reactive, or shallow state; derive with computed; use watchers and cleanup correctly.
- `vue-composables`: Design composables, reactive inputs, return shape, and lifecycle cleanup.
- `vue-state-management`: Choose local state, shared composables, or Pinia, with SSR-safe stores.
- `vue-router`: Set up routes, lazy loading, navigation guards, params, and route lifecycle cleanup.
- `vue-typescript`: Type props, emits, slots, models, template refs, and provide/inject; run vue-tsc.
- `vue-testing`: Write unit, component, and end-to-end tests with Vitest, Vue Test Utils, and Playwright.
- `vue-performance`: Diagnose load and update performance; optimize bundles, props, lists, and reactivity overhead.
- `vue-security`: Audit template, HTML, URL, style, and SSR injection risks.
- `vue-debugging`: Diagnose runtime warnings, lost reactivity, watcher bugs, router bugs, and hydration mismatches.
- `vue-tooling`: Set up or repair Vite, Volar, vue-tsc, ESLint, Vitest, and DevTools.

If no sub-skill applies, handle the Vue task directly using normal repository context and established project conventions.

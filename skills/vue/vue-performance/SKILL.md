---
name: vue-performance
description: "Use to find and fix Vue performance problems: load time, update cost, large lists, reactivity overhead, and bundle size."
---

# Vue Performance

Measure before changing anything. Separate page-load performance (LCP, INP, bundle) from update performance (how fast the UI responds after state changes). `app.config.performance = true` adds Vue markers to the Chrome Performance panel; Vue DevTools and Lighthouse/PageSpeed cover the rest.

## Page load

- Ship a build. Precompiled templates avoid sending the compiler and its runtime compilation cost.
- Lazy-load route components and other features not needed for first paint: `() => import('./View.vue')`.
- Split large features with dynamic `import()`. Do not lazy-load everything; too many small chunks add request overhead.
- Check dependency size before adding it. Prefer tree-shakable ESM builds, for example `lodash-es` over `lodash`.
- Use SSR or SSG for content-heavy pages and marketing routes. A pure client SPA delays meaningful content.
- Keep the critical path small. Defer analytics and non-essential widgets until after interaction.

## Update cost

- Keep props stable. Instead of passing a shared `activeId` into every row, pass `:active="item.id === activeId"` so only the affected rows update.
- Use `computed` and avoid recomputing expensive derivations in templates.
- Since 3.4, computed values only notify when the result changes. When a getter returns a new object, compare with `oldValue` and return the previous object if the content is unchanged.
- Use `v-once` for a subtree that truly never changes, and `v-memo` for large lists or subtrees with a measured update cost. Do not memoize by reflex; both can hide bugs when dependencies are missed.
- Virtualize large lists. Once rendering all rows is measurable, use `vue-virtual-scroller`, `@tanstack/vue-virtual`, or a grid virtualizer.
- Use `shallowRef()`/`shallowReactive()` for large immutable structures that are replaced as a whole. Nested mutation will not be reactive by design.
- Avoid unnecessary wrapper components in long lists. Each instance costs more than a plain DOM node.
- Keep `:key` stable. Using an index as key makes reorders rebuild the wrong rows.

## Reactivity overhead

- Deep reactivity proxies every nested access. It is the right default; switch to shallow state only for large or opaque data.
- Do not add `shallowRef()` to primitives as an optimization. The gain is negligible and `ref()` is clearer.
- Avoid broad `deep: true` watchers and watchers that only copy state. Use `computed`.
- Stop watchers, observers, intervals, and listeners when their scope ends.

## Loading and runtime

- `defineAsyncComponent()` for component-level code splitting; route-level lazy loading for pages.
- Preload or prefetch chunks only when the navigation is likely, for example on link hover.
- Avoid shipping large date, chart, editor, or map libraries on first load. Load them on demand.
- Use `markRaw()` for external instances that should not be proxied.

## Review checklist

- There is a measurement or a concrete symptom, not a guess.
- The change targets load or update cost, not both blindly.
- List virtualization is considered for long lists.
- Props passed to repeated children are as stable as practical.
- No computed getter does heavy work or allocates a new object on every run without a reason.
- No watcher duplicates a computed.
- The bundle does not include a second Vue copy or an unnecessary heavy dependency.

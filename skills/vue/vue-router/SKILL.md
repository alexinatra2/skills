---
name: vue-router
description: "Use when writing or reviewing Vue Router code: route setup, lazy loading, navigation guards, params, and route lifecycle cleanup."
---

# Vue Router

Target Vue Router 4. Keep routing declarative and guard returns explicit.

## Route setup

- Lazy-load route components: `component: () => import('./views/UserView.vue')`. Vite splits each into its own chunk.
- Give routes a `name` and use it for navigation. Paths change more often than names.
- Add a catch-all `/:pathMatch(.*)*` route for the not-found page.
- Use `createWebHistory()` for normal apps and `createWebHashHistory()` only when the host cannot rewrite URLs.
- Put authorization and page metadata in `meta`, typed through module augmentation.
- Scroll behavior belongs in `scrollBehavior`, not in every component.

```ts
const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', name: 'home', component: HomeView },
    { path: '/users/:id', name: 'user', component: () => import('./views/UserView.vue') },
    { path: '/:pathMatch(.*)*', name: 'not-found', component: NotFoundView },
  ],
})
```

## Navigation guards

- Return `false` to cancel, a route location to redirect, or nothing to continue. `next()` still works but is legacy; do not mix return values and `next()`.
- Await async work before returning. A guard that starts a request without awaiting lets navigation proceed.
- Keep global guards cheap. Authenticate and load only data the route cannot render without.
- Use `beforeEnter` for route-specific checks, and in-component guards for component-owned behavior.
- Avoid redirect loops: redirect only when the target differs, and let the login route through.
- Check navigation failures with `isNavigationFailure()` instead of assuming every rejected navigation is an error.

```ts
router.beforeEach(async (to) => {
  if (to.meta.public) return true
  const session = await getSession()
  if (session) return true
  return { name: 'login', query: { redirect: to.fullPath } }
})
```

## Params and component reuse

- Navigating to the same route with different params reuses the component. The lifecycle hooks do not rerun.
- Watch the param with `{ immediate: true }`, or use `onBeforeRouteUpdate`.
- `:key="route.fullPath"` on `<RouterView>` forces a remount. It is simple but discards component state and costs more; use it only when a fresh instance is the intended behavior.
- Read params through `useRoute()` in setup. Do not capture `route.params` once and expect it to update.

```ts
const route = useRoute()
watch(() => route.params.id, loadUser, { immediate: true })
```

## Lifecycle and cleanup

- `beforeRouteEnter` runs before the component exists, so it has no `this`. Use the callback form or move the logic to `setup` with `onBeforeRouteUpdate`.
- Remove global listeners, intervals, and subscriptions in `onUnmounted`.
- Abort in-flight requests in `onBeforeRouteLeave` or a watcher cleanup.
- Use `onBeforeRouteLeave` for unsaved-changes confirmation, not a global `beforeunload` alone.
- A route guard that fetches data should tolerate a superseded navigation; abort the previous request.

## Review checklist

- Route components are lazy-loaded.
- Guards return values consistently and await async work.
- No redirect can target itself.
- Param changes trigger a reload or a watcher.
- Per-page listeners and requests are cleaned up.
- Not-found and error routes exist.
- Route `meta` is typed where the project uses TypeScript.

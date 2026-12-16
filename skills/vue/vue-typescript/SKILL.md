---
name: vue-typescript
description: "Use when typing Vue code: props, emits, slots, models, template refs, provide/inject, generic components, and vue-tsc."
---

# Vue TypeScript

Use the Vue - Official extension (Volar) in the editor and `vue-tsc` in CI. Vite transpiles TypeScript but does not type-check it.

## Macros

- `defineProps<Props>()` for type-based props. Give defaults with reactive destructuring in Vue 3.5+, or `withDefaults()` on older versions.
- `defineEmits<{ change: [id: number]; close: [] }>()` for typed payloads. The tuple form documents argument order; the call-signature form is equivalent.
- `defineSlots<{ default(props: { item: Item }): unknown }>()` to type slot props.
- `defineModel<T>()` returns a writable ref. Pass `{ default, required }` when the model is required or has a default.
- `defineExpose({ focus })` when a parent must call a method through a template ref.
- Keep macro type arguments local or imported types; avoid inline types that cannot be named when other files need them.

```vue
<script setup lang="ts">
interface Props {
  user: User
  compact?: boolean
}

const { user, compact = false } = defineProps<Props>()

const emit = defineEmits<{
  select: [id: string]
  close: []
}>()

const open = defineModel<boolean>('open', { default: false })
</script>
```

## Template refs

- Vue 3.5+: `const input = useTemplateRef<HTMLInputElement>('input')`.
- Older: `const input = ref<HTMLInputElement | null>(null)`.
- Child component: `useTemplateRef<InstanceType<typeof Child>>('child')`; the child must `defineExpose` what the parent calls.
- The ref is null before mount and after unmount. Guard before using it.
- Use `ComponentPublicInstance` when a generic component instance type is enough.

## Provide and inject

```ts
import type { InjectionKey } from 'vue'

export const cartKey: InjectionKey<CartApi> = Symbol('cart')
```

- Type the key, not the call site. `inject(cartKey)` then returns `CartApi | undefined`.
- Provide a default only when absence is valid; otherwise fail loudly.
- Type `app.provide` keys the same way.

## Generic components

```vue
<script setup lang="ts" generic="T extends { id: string }">
defineProps<{ items: T[]; selected: T | null }>()
defineEmits<{ select: [item: T] }>()
</script>
```

Use generics when the component truly works for any item type. Otherwise a concrete type is simpler.

## Options API and JSX

- Options API: `defineComponent()` for inference; `PropType<T>` for complex prop types; `ExtractPropTypes`/`ExtractPublicPropTypes` to export prop types.
- JSX: type props and emits through the component's `$props` and `$emit`; use `JSX.Element` from Vue's namespace. This is not React JSX; attributes such as `class` and events such as `onClick` follow Vue conventions.

## Project configuration

- Extend `@vue/tsconfig` and keep separate project references for app, node, and test code.
- Enable `strict`. Do not silence errors with `any` at component boundaries.
- Run `vue-tsc --build` (or `vue-tsc --noEmit`) in CI and before release.
- Augment global component and route meta types in a `.d.ts` file when the project registers them globally.

```ts
declare module 'vue' {
  interface GlobalComponents {
    BaseButton: typeof import('./components/BaseButton.vue')['default']
  }
}

declare module 'vue-router' {
  interface RouteMeta {
    requiresAuth?: boolean
  }
}
```

## Review checklist

- Props, emits, slots, and models are typed.
- Event payload order matches the handler signature.
- Template refs are typed and null-checked.
- Injection keys are typed; missing providers are handled.
- No `any` at the component boundary.
- `vue-tsc` passes in CI.

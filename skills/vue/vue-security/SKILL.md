---
name: vue-security
description: Use to audit Vue apps for template, HTML, URL, style, and SSR injection risks.
---

# Vue Security

Vue escapes text interpolation and attribute bindings. Every remaining risk comes from explicitly opting out or from compiling untrusted input. Audit those opt-outs.

## Templates

- Never compile untrusted content as a template, and never mount Vue on a node that may contain server-rendered user content. Template expressions execute JavaScript and, under SSR, can run on the server.
- Templates are source code. User-provided HTML is data, not a template.
- A strict CSP conflicts with the runtime compiler because it uses `new Function`. Use a build step so templates compile at build time.

## HTML

- `v-html` and `innerHTML` disable escaping. Use them only with trusted, sanitized HTML.
- Sanitize with a maintained library such as DOMPurify on the same side that will render the content. Do not treat a client-side sanitizer as a substitute for server-side validation.
- Prefer text interpolation, or render a restricted Markdown subset to Vue nodes, over raw HTML.

## URLs and links

- Treat every user-provided URL as unsafe. Allow only expected protocols (`https:`, `mailto:`), and reject `javascript:` and unexpected `data:` URLs.
- Sanitize and validate user URLs on the backend before storing them. Frontend checks protect one client, not every client.
- For links that open a new tab, add `rel="noopener noreferrer"`.
- Do not interpolate user input into `window.location`, `router.push`, or redirect targets without an allowlist. Open redirects are still phishing.

```ts
const safeProtocols = new Set(['https:', 'mailto:'])
function safeHref(value: string): string | undefined {
  try {
    const url = new URL(value, window.location.origin)
    return safeProtocols.has(url.protocol) ? url.href : undefined
  } catch {
    return undefined
  }
}
```

## Styles and event handlers

- Do not accept a full user-provided style object or `<style>` content. CSS can overlay the page and enable clickjacking.
- If users may control styling, bind an object with an allowlist of individual properties and values.
- Never bind user input to `onclick`, `onerror`, or other attributes that accept JavaScript.
- Do not render a `<script>` element with Vue. Templates and render functions should have no side effects.

## SSR

- Serialize only the state the client needs. Escape `<` and line separators, or use a serializer designed for embedding JSON in HTML.
- Never put secrets, tokens, or request-scoped objects into serialized state.
- Follow the SSR guidance for per-request app, router, and store instances. Shared module state can leak data between users.
- Validate redirects and URLs on the server; do not trust a client-supplied path.

## Dependencies and operations

- Use current Vue and official companion libraries. Security fixes ship in patch releases.
- Audit third-party components that render user content or inject HTML.
- Handle CSRF and authentication on the backend. Vue cannot protect an API that trusts any request.
- Add security headers (CSP, `X-Content-Type-Options`, frame ancestors) at the server or reverse proxy.

## Review checklist

- No untrusted template compilation and no mounting over server-rendered user content.
- Every `v-html` has a trusted source and a sanitizer.
- Every user URL is protocol-checked and validated server-side.
- No user-controlled style objects, event handler attributes, or script elements.
- SSR state is request-scoped, minimal, and safely serialized.
- External links use `noopener noreferrer`.

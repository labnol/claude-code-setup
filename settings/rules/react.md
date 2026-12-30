---
paths:
  - "**/*.{jsx,tsx}"
---

# React

- Function components: `export const Name = () => { ... }`. One component per file. A tiny private sub-component in the same file is fine.
- Get state through context hooks (`const { contact, setContact } = useContact();`). Don't drill props through many layers.
- Style with Tailwind classes inline, plus Headless UI and Heroicons. No CSS files or CSS-in-JS.
- Name handlers `onChangeX` / `onClickX` and define them inside the component.
- Import through the path aliases (`@components/...`, `@constants/...`, `@context/...`), not deep relative paths.

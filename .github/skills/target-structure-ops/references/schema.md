# target_structure Schema Reference

## target_structure (inside DNA.json)

### Folder Node

```json
"src": {
  "description": "Main application source organized by domain layer — controllers, services, and data access.",
  "children": {
    "controllers": {
      "description": "HTTP request handlers for the payments API, one file per resource.",
      "children": {
        "payment.controller.ts": {
          "description": "Handles incoming payment requests, validates input, and delegates to PaymentService."
        }
      }
    }
  }
}
```

### File Node

```json
"payment.controller.ts": {
  "description": "Handles incoming payment requests, validates input, and delegates to PaymentService."
}
```

### Rules

| Rule | Detail |
|------|--------|
| One paragraph max | Every node description must fit in one paragraph; split if not |
| Folder = children | A node with a `children` key is a folder |
| File = no children | A node without `children` is a file |
| Excluded paths | `.`-prefixed, `Repositories/`, `Parent/`, `.github/` |
| plan.md / tasklist.md | Always include unless user explicitly excludes |
| Immutability | Written once by morphogen; never modified; enforced by pre-commit hook |

### Path Derivation

To derive a full path from the tree: concatenate all ancestor keys with `/`.

Example: the `payment.controller.ts` node at `src.children.controllers.children.payment.controller.ts` → path is `src/controllers/payment.controller.ts`.


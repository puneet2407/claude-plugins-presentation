#!/usr/bin/env bash
# build-repo.sh — create repo/orders-demo from scratch, deterministically.
#
# Builds a tiny TypeScript + React "orders" service with four branches:
#   main                clean, all tests pass
#   feature/discounts   adds discount calc with one logic bug + one style violation
#   solution/discounts  fixed version of feature/discounts (facilitator only)
#   history/release     9 PR-style merge commits for the release-notes demo
#
# Usage:
#   scripts/build-repo.sh           build the repo (fails if it already exists)
#   FORCE=1 scripts/build-repo.sh   delete and rebuild an existing repo
#
# Requires: bash, git, node, npm.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO="$KIT_ROOT/repo/orders-demo"

usage() {
  sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
}

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  usage
  exit 0
fi

if [ -e "$REPO" ]; then
  if [ "${FORCE:-0}" = "1" ]; then
    rm -rf "$REPO"
  else
    echo "error: $REPO already exists. Set FORCE=1 to rebuild." >&2
    exit 1
  fi
fi

command -v git >/dev/null || { echo "error: git not found" >&2; exit 1; }
command -v node >/dev/null || { echo "error: node not found" >&2; exit 1; }
command -v npm >/dev/null || { echo "error: npm not found" >&2; exit 1; }

mkdir -p "$REPO"
cd "$REPO"

# Deterministic git identity and timestamps.
export GIT_AUTHOR_NAME="Demo Team"
export GIT_AUTHOR_EMAIL="demo@example.com"
export GIT_COMMITTER_NAME="Demo Team"
export GIT_COMMITTER_EMAIL="demo@example.com"
TICK=1730000000

w() { # w <path> — write stdin to file, creating parent dirs
  mkdir -p "$(dirname "$1")"
  cat > "$1"
}

commit() { # commit <message>
  git add -A
  TICK=$((TICK + 60))
  GIT_AUTHOR_DATE="@$TICK +0000" GIT_COMMITTER_DATE="@$TICK +0000" \
    git commit -q -m "$1"
}

git init -q -b main

###############################################################################
# Shared files (identical on every branch)
###############################################################################

w package.json <<'EOF'
{
  "name": "orders-demo",
  "version": "1.0.0",
  "private": true,
  "description": "Tiny orders service used in the Claude plugins demo kit",
  "type": "module",
  "scripts": {
    "test": "vitest run",
    "lint": "eslint .",
    "lint:fix": "eslint . --fix",
    "typecheck": "tsc --noEmit"
  },
  "dependencies": {
    "react": "18.3.1"
  },
  "devDependencies": {
    "@eslint/js": "9.17.0",
    "@types/react": "18.3.12",
    "@types/react-dom": "18.3.1",
    "eslint": "9.17.0",
    "typescript": "5.6.3",
    "typescript-eslint": "8.18.0",
    "vitest": "2.1.8"
  }
}
EOF

w tsconfig.json <<'EOF'
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "jsx": "react-jsx",
    "strict": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "skipLibCheck": true,
    "types": ["vitest/globals"]
  },
  "include": ["src", "test"]
}
EOF

w eslint.config.js <<'EOF'
import js from '@eslint/js';
import tseslint from 'typescript-eslint';

export default tseslint.config(
  { ignores: ['node_modules', 'dist'] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
);
EOF

w .gitignore <<'EOF'
node_modules/
dist/
*.log
EOF

w CLAUDE.md <<'EOF'
# Team conventions for orders-demo

Reviewers and the `/team-dev-toolkit:review` skill check changes against these rules.

## Style

- TypeScript strict mode. No `any`.
- camelCase for functions and variables, PascalCase for types and components.
- Keep functions small and single-purpose.

## Errors

- Throw `Error` with a clear message for invalid input.
- Never swallow errors silently (no empty `catch` blocks).

## Tests

- Vitest. Use `describe` / `it` / `expect`.
- One behavior per test. Test files live in `test/`.

## Hard rules

- No unused variables.
- No `console.log` in committed code.
- No secrets or real customer data — sample data only.

## Commands

- `npm test` — run the test suite
- `npm run lint` — lint with ESLint
- `npm run typecheck` — type-check with `tsc --noEmit`
EOF

w README.md <<'EOF'
# orders-demo

A tiny TypeScript + React "orders" service used for the Claude plugins demo.

## Setup

```bash
npm install
npm test
```

## Branches

| Branch | Purpose |
| --- | --- |
| `main` | Clean baseline. All tests pass. |
| `feature/discounts` | Adds discount calculation. Has one planted bug and one style violation — use for the review and debug demos. |
| `solution/discounts` | Fixed version of `feature/discounts`. Facilitator only. |
| `history/release` | Nine PR-style merge commits — use for the release-notes demo. |

## Layout

- `src/orders.ts` — create, total, list
- `src/components/OrderSummary.tsx` — small React component
- `test/` — Vitest tests
EOF

w src/orders.ts <<'EOF'
export interface OrderItem {
  sku: string;
  name: string;
  unitPrice: number;
  quantity: number;
}

export type OrderStatus = 'pending' | 'paid' | 'shipped' | 'cancelled';

export interface Order {
  id: string;
  customer: string;
  items: OrderItem[];
  status: OrderStatus;
  createdAt: string;
}

let nextId = 1;

export function createOrder(customer: string, items: OrderItem[]): Order {
  if (!customer.trim()) {
    throw new Error('customer name is required');
  }
  if (items.length === 0) {
    throw new Error('order must have at least one item');
  }
  return {
    id: `ORD-${String(nextId++).padStart(4, '0')}`,
    customer: customer.trim(),
    items,
    status: 'pending',
    createdAt: new Date().toISOString(),
  };
}

export function calculateTotal(order: Order): number {
  return order.items.reduce(
    (sum, item) => sum + item.unitPrice * item.quantity,
    0,
  );
}

export function listOrders(orders: Order[], status?: OrderStatus): Order[] {
  if (!status) {
    return orders;
  }
  return orders.filter((order) => order.status === status);
}
EOF

w src/components/OrderSummary.tsx <<'EOF'
import type { Order } from '../orders';
import { calculateTotal } from '../orders';

export function OrderSummary({ order }: { order: Order }) {
  const total = calculateTotal(order);
  return (
    <section className="order-summary">
      <h2>Order {order.id}</h2>
      <p>Customer: {order.customer}</p>
      <p>Status: {order.status}</p>
      <p>Items: {order.items.length}</p>
      <p className="total">Total: ${total.toFixed(2)}</p>
    </section>
  );
}
EOF

w src/index.ts <<'EOF'
export { createOrder, calculateTotal, listOrders } from './orders';
export type { Order, OrderItem, OrderStatus } from './orders';
export { OrderSummary } from './components/OrderSummary';
EOF

w test/orders.test.ts <<'EOF'
import { describe, expect, it } from 'vitest';
import { calculateTotal, createOrder, listOrders } from '../src/orders';
import type { OrderItem } from '../src/orders';

const items: OrderItem[] = [
  { sku: 'MUG-1', name: 'Coffee Mug', unitPrice: 12.5, quantity: 2 },
  { sku: 'TSH-2', name: 'T-Shirt', unitPrice: 20, quantity: 1 },
];

describe('createOrder', () => {
  it('creates a pending order with generated id', () => {
    const order = createOrder('Ada Lovelace', items);
    expect(order.id).toMatch(/^ORD-\d{4}$/);
    expect(order.status).toBe('pending');
    expect(order.items).toHaveLength(2);
  });

  it('rejects an empty customer name', () => {
    expect(() => createOrder('  ', items)).toThrow('customer name is required');
  });

  it('rejects an order with no items', () => {
    expect(() => createOrder('Ada', [])).toThrow('at least one item');
  });
});

describe('calculateTotal', () => {
  it('sums unit price times quantity', () => {
    const order = createOrder('Grace Hopper', items);
    expect(calculateTotal(order)).toBeCloseTo(45);
  });
});

describe('listOrders', () => {
  it('filters by status when given', () => {
    const a = createOrder('A', items);
    const b = createOrder('B', items);
    b.status = 'paid';
    expect(listOrders([a, b], 'paid')).toEqual([b]);
    expect(listOrders([a, b])).toHaveLength(2);
  });
});
EOF

###############################################################################
# Install dependencies once (same package.json on every branch)
###############################################################################

npm install --no-audit --no-fund

# First commit on main.
commit "chore: scaffold orders-demo service"

###############################################################################
# feature/discounts — planted bug + style violation
###############################################################################

git checkout -q -b feature/discounts

w src/discount.ts <<'EOF'
export interface DiscountResult {
  originalTotal: number;
  discountAmount: number;
  finalTotal: number;
}

export function applyDiscount(total: number, percent: number): number {
  if (percent < 0 || percent > 100) {
    throw new Error('discount percent must be between 0 and 100');
  }
  const discountedOnce = total - (total * percent) / 100;
  const discountedTwice = discountedOnce - (discountedOnce * percent) / 100;
  console.log(`Applying ${percent}% discount to total ${total}`);
  return discountedTwice;
}

export function discountOrderTotal(orderTotal: number, percent: number): DiscountResult {
  const finalTotal = applyDiscount(orderTotal, percent);
  return {
    originalTotal: orderTotal,
    discountAmount: orderTotal - finalTotal,
    finalTotal,
  };
}
EOF

w test/discount.test.ts <<'EOF'
import { describe, expect, it } from 'vitest';
import { applyDiscount, discountOrderTotal } from '../src/discount';

describe('applyDiscount', () => {
  it('applies a 10% discount to a 100 total', () => {
    expect(applyDiscount(100, 10)).toBe(90);
  });

  it('returns the total unchanged at 0%', () => {
    expect(applyDiscount(50, 0)).toBe(50);
  });

  it('rejects percentages above 100', () => {
    expect(() => applyDiscount(100, 150)).toThrow();
  });

  it('rejects negative percentages', () => {
    expect(() => applyDiscount(100, -5)).toThrow();
  });
});

describe('discountOrderTotal', () => {
  it('reports original, discount, and final totals', () => {
    const result = discountOrderTotal(200, 0);
    expect(result.originalTotal).toBe(200);
    expect(result.discountAmount).toBe(0);
    expect(result.finalTotal).toBe(200);
  });
});
EOF

# Wire the discount into orders.ts and index.ts.
w src/orders.ts <<'EOF'
import { applyDiscount } from './discount';

export interface OrderItem {
  sku: string;
  name: string;
  unitPrice: number;
  quantity: number;
}

export type OrderStatus = 'pending' | 'paid' | 'shipped' | 'cancelled';

export interface Order {
  id: string;
  customer: string;
  items: OrderItem[];
  status: OrderStatus;
  createdAt: string;
}

let nextId = 1;

export function createOrder(customer: string, items: OrderItem[]): Order {
  if (!customer.trim()) {
    throw new Error('customer name is required');
  }
  if (items.length === 0) {
    throw new Error('order must have at least one item');
  }
  return {
    id: `ORD-${String(nextId++).padStart(4, '0')}`,
    customer: customer.trim(),
    items,
    status: 'pending',
    createdAt: new Date().toISOString(),
  };
}

export function calculateTotal(order: Order): number {
  return order.items.reduce(
    (sum, item) => sum + item.unitPrice * item.quantity,
    0,
  );
}

export function totalWithDiscount(order: Order, percent: number): number {
  return applyDiscount(calculateTotal(order), percent);
}

export function listOrders(orders: Order[], status?: OrderStatus): Order[] {
  if (!status) {
    return orders;
  }
  return orders.filter((order) => order.status === status);
}
EOF

w src/index.ts <<'EOF'
export { createOrder, calculateTotal, listOrders, totalWithDiscount } from './orders';
export type { Order, OrderItem, OrderStatus } from './orders';
export { applyDiscount, discountOrderTotal } from './discount';
export type { DiscountResult } from './discount';
export { OrderSummary } from './components/OrderSummary';
EOF

commit "feat: add percentage discount calculation"

# solution/discounts — same feature, bug and style violation fixed.
git checkout -q -b solution/discounts

w src/discount.ts <<'EOF'
export interface DiscountResult {
  originalTotal: number;
  discountAmount: number;
  finalTotal: number;
}

export function applyDiscount(total: number, percent: number): number {
  if (percent < 0 || percent > 100) {
    throw new Error('discount percent must be between 0 and 100');
  }
  return total - (total * percent) / 100;
}

export function discountOrderTotal(orderTotal: number, percent: number): DiscountResult {
  const finalTotal = applyDiscount(orderTotal, percent);
  return {
    originalTotal: orderTotal,
    discountAmount: orderTotal - finalTotal,
    finalTotal,
  };
}
EOF

commit "fix: apply discount once and drop console.log"

# Back to main for the release-history branch.
git checkout -q main

###############################################################################
# history/release — PR-style merge commits for the release-notes demo
###############################################################################

git checkout -q -b history/release
new_pr() { git checkout -q -b "pr/$1" main; }

merge_pr() { # merge_pr <number> <title>
  git checkout -q history/release
  TICK=$((TICK + 60))
  GIT_AUTHOR_DATE="@$TICK +0000" GIT_COMMITTER_DATE="@$TICK +0000" \
    git merge -q --no-ff -m "Merge pull request #$1 from team/$2: $3" "pr/$2"
  git branch -q -D "pr/$2"
}

# PR #21 — CSV export
new_pr csv-export
w src/export.ts <<'EOF'
export interface CsvRow {
  id: string;
  customer: string;
  total: number;
}

export function toCsvRow(
  order: { id: string; customer: string },
  total: number,
): CsvRow {
  return { id: order.id, customer: order.customer, total };
}
EOF
w test/export.test.ts <<'EOF'
import { describe, expect, it } from 'vitest';
import { toCsvRow } from '../src/export';

describe('toCsvRow', () => {
  it('maps an order to a csv row', () => {
    expect(toCsvRow({ id: 'ORD-0001', customer: 'Ada' }, 45)).toEqual({
      id: 'ORD-0001',
      customer: 'Ada',
      total: 45,
    });
  });
});
EOF
commit "feat: add CSV row mapping for orders"
merge_pr 21 csv-export "feat: add CSV row mapping for orders"

# PR #22 — quantity validation
new_pr order-validation
w src/validate.ts <<'EOF'
export function isValidQuantity(quantity: number): boolean {
  return Number.isInteger(quantity) && quantity > 0;
}
EOF
w test/validate.test.ts <<'EOF'
import { describe, expect, it } from 'vitest';
import { isValidQuantity } from '../src/validate';

describe('isValidQuantity', () => {
  it('accepts positive integers', () => {
    expect(isValidQuantity(3)).toBe(true);
  });
  it('rejects zero, negatives, and fractions', () => {
    expect(isValidQuantity(0)).toBe(false);
    expect(isValidQuantity(-1)).toBe(false);
    expect(isValidQuantity(1.5)).toBe(false);
  });
});
EOF
commit "feat: add quantity validation helper"
merge_pr 22 order-validation "feat: add quantity validation helper"

# PR #23 — money formatting
new_pr money-format
w src/money.ts <<'EOF'
export function formatMoney(amount: number): string {
  return `$${amount.toFixed(2)}`;
}
EOF
w test/money.test.ts <<'EOF'
import { describe, expect, it } from 'vitest';
import { formatMoney } from '../src/money';

describe('formatMoney', () => {
  it('formats with two decimals and a dollar sign', () => {
    expect(formatMoney(12.5)).toBe('$12.50');
  });
});
EOF
commit "feat: add money formatting helper"
merge_pr 23 money-format "feat: add money formatting helper"

# PR #24 — editorconfig
new_pr editorconfig
cat > .editorconfig <<'EOF'
root = true

[*]
indent_style = space
indent_size = 2
end_of_line = lf
EOF
commit "chore: add editorconfig"
merge_pr 24 editorconfig "chore: add editorconfig"

# PR #25 — customer search
new_pr customer-search
w src/search.ts <<'EOF'
export function findByCustomer<T extends { customer: string }>(
  items: T[],
  customer: string,
): T[] {
  const needle = customer.trim().toLowerCase();
  return items.filter((item) => item.customer.toLowerCase().includes(needle));
}
EOF
w test/search.test.ts <<'EOF'
import { describe, expect, it } from 'vitest';
import { findByCustomer } from '../src/search';

const rows = [
  { customer: 'Ada Lovelace', id: 1 },
  { customer: 'Grace Hopper', id: 2 },
];

describe('findByCustomer', () => {
  it('matches case-insensitively', () => {
    expect(findByCustomer(rows, 'ada')).toHaveLength(1);
    expect(findByCustomer(rows, 'GRACE')).toHaveLength(1);
  });
});
EOF
commit "feat: add customer search helper"
merge_pr 25 customer-search "feat: add customer search helper"

# PR #26 — license
new_pr license
cat > LICENSE <<'EOF'
MIT License

Copyright (c) 2026 Demo Team

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction.
EOF
commit "chore: add MIT license"
merge_pr 26 license "chore: add MIT license"

# PR #27 — README quickstart
new_pr readme-quickstart
w README.md <<'EOF'
# orders-demo

A tiny TypeScript + React "orders" service used for the Claude plugins demo.

## Setup

```bash
npm install
npm test
```

## Quick start

```ts
import { createOrder, calculateTotal } from './src/index';

const order = createOrder('Ada Lovelace', [
  { sku: 'MUG-1', name: 'Coffee Mug', unitPrice: 12.5, quantity: 2 },
]);
console.log(calculateTotal(order)); // 25
```

## Branches

| Branch | Purpose |
| --- | --- |
| `main` | Clean baseline. All tests pass. |
| `feature/discounts` | Adds discount calculation. Has one planted bug and one style violation — use for the review and debug demos. |
| `solution/discounts` | Fixed version of `feature/discounts`. Facilitator only. |
| `history/release` | Nine PR-style merge commits — use for the release-notes demo. |
EOF
commit "docs: add quickstart example to readme"
merge_pr 27 readme-quickstart "docs: add quickstart example to readme"

# PR #28 — status labels
new_pr status-labels
w src/status.ts <<'EOF'
import type { OrderStatus } from './orders';

export const STATUS_LABELS: Record<OrderStatus, string> = {
  pending: 'Pending',
  paid: 'Paid',
  shipped: 'Shipped',
  cancelled: 'Cancelled',
};

export function labelFor(status: OrderStatus): string {
  return STATUS_LABELS[status];
}
EOF
w test/status.test.ts <<'EOF'
import { describe, expect, it } from 'vitest';
import { labelFor } from '../src/status';

describe('labelFor', () => {
  it('returns a display label', () => {
    expect(labelFor('paid')).toBe('Paid');
  });
});
EOF
commit "feat: add order status labels"
merge_pr 28 status-labels "feat: add order status labels"

# PR #29 — createdAt as plain date
new_pr created-at-date
python3 - <<'PYEOF'
p = 'src/orders.ts'
s = open(p).read()
s = s.replace(
    '    createdAt: new Date().toISOString(),',
    '    createdAt: new Date().toISOString().slice(0, 10),',
)
open(p, 'w').write(s)
PYEOF
commit "fix: store createdAt as a plain date"
merge_pr 29 created-at-date "fix: store createdAt as a plain date"
# Finish on main.
git checkout -q main

###############################################################################
# Summary
###############################################################################

echo
echo "Built $REPO"
git -C "$REPO" branch -a
echo
echo "Next: cd $REPO && npm test"

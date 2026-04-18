# Monorepo Tool Commands

> **Note**: Always check the project's actual config files before using these commands. Projects customize their scripts.

---

## pnpm Workspaces

### Detection
- `pnpm-workspace.yaml` at root

### List packages
```bash
pnpm ls --depth 0 --json
ls -d packages/* apps/*
```

### Install dependencies
```bash
pnpm install                    # all packages
pnpm install --filter <pkg>     # single package
```

### Build
```bash
pnpm --filter <pkg> build       # single package
pnpm -r build                   # all packages
```

### Test
```bash
pnpm --filter <pkg> test        # single package
pnpm -r test                    # all packages
```

### Dependency graph
```bash
pnpm ls --graph                 # show dependency graph
pnpm why <dep>                  # why is a dependency installed
```

### Workspace protocol
Packages reference each other using `"@scope/pkg": "workspace:*"` in package.json.

---

## Turborepo

### Detection
- `turbo.json` at root
- Usually paired with pnpm workspaces

### Build
```bash
turbo build                     # build all (respects dependency order)
turbo build --filter=<pkg>      # build single package + its dependencies
turbo build --filter=<pkg>...   # build package + its dependents
```

### Test
```bash
turbo test                      # test all
turbo test --filter=<pkg>       # test single package
turbo test --filter=<pkg>...    # test package + dependents
```

### Dry run (see what would execute)
```bash
turbo build --dry-run
turbo build --filter=<pkg> --dry-run
```

### Key config
`turbo.json` defines the pipeline — which tasks depend on which, caching behavior.

---

## Nx

### Detection
- `nx.json` at root
- `workspace.json` or `project.json` files

### List projects
```bash
npx nx list                     # list all projects
npx nx show projects            # show project names
npx nx graph                    # open dependency graph in browser
```

### Build
```bash
npx nx build <project>          # single project
npx nx run-many --target=build --all  # all projects
npx nx run-many --target=build --projects=<a>,<b>  # specific projects
```

### Test
```bash
npx nx test <project>           # single project
npx nx run-many --target=test --all    # all projects
```

### Affected commands (git-aware)
```bash
npx nx affected --target=build  # build only affected projects
npx nx affected --target=test   # test only affected projects
npx nx affected --graph         # show affected project graph
```

### Dependency inspection
```bash
npx nx show project <name>      # show project details
npx nx graph --focus=<name>     # graph centered on a project
```

---

## Lerna

### Detection
- `lerna.json` at root

### List packages
```bash
npx lerna ls                    # list all packages
npx lerna ls --all              # include private packages
```

### Build
```bash
npx lerna run build             # build all packages
npx lerna run build --scope=<pkg>  # single package
npx lerna run build --since main   # only changed since main
```

### Test
```bash
npx lerna run test              # test all
npx lerna run test --scope=<pkg>   # single package
```

### Dependency management
```bash
npx lerna add <dep> --scope=<pkg>  # add dependency to package
```

---

## Go Workspaces

### Detection
- `go.work` at root

### Commands
```bash
go work sync                    # sync workspace modules
go work use ./services/auth    # add module to workspace
go work use -r ./...           # add all modules recursively
```

### Build
```bash
go build ./...                  # build all modules
go build ./services/auth       # build single module
```

### Test
```bash
go test ./...                   # test all modules
go test ./services/auth/...    # test single module and subpackages
go test ./services/auth/... -v # verbose output
```

### Dependencies
```bash
go mod graph                    # show dependency graph
go list ./...                   # list all packages
```

---

## Cargo Workspace (Rust)

### Detection
- Root `Cargo.toml` with `[workspace]` section

### Commands
```bash
cargo build                     # build all crates
cargo build -p <crate>          # build single crate
cargo test                      # test all crates
cargo test -p <crate>           # test single crate
cargo check --workspace         # check all crates without building
```

### Dependency inspection
```bash
cargo tree                      # show dependency tree
cargo tree -p <crate>           # tree for specific crate
cargo metadata --format-version 1  # full workspace metadata (JSON)
```

---

## General Patterns

### Finding package boundaries

| Pattern | Meaning |
|---------|---------|
| `apps/` | Deployable applications (web, mobile, API) |
| `packages/` | Shared libraries and utilities |
| `libs/` | Shared code (Nx convention) |
| `services/` | Microservices |
| `shared/` or `common/` | Code shared across packages |

### Quick workspace scan

When entering an unfamiliar monorepo:

```bash
# List top-level directories
ls -d */

# Count packages
ls -d packages/*/ 2>/dev/null | wc -l

# Find workspace config
cat pnpm-workspace.yaml 2>/dev/null || cat go.work 2>/dev/null || head -20 Cargo.toml 2>/dev/null

# Find inter-package dependencies
grep -r "workspace:\*" packages/*/package.json 2>/dev/null    # pnpm workspace refs
grep -r "from '@" packages/*/src/ --include="*.ts" | sort -u   # JS imports
```

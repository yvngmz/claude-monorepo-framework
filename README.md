# LakumIA — Framework Claude Code

Framework personnel pour Claude Code optimisé pour les projets monorepo (Frontend + Backend + Database). Workflow structuré : Research > Plan > Build > Review > Ship.

## 🎯 Objectif

LakumIA transforme Claude Code en un véritable assistant de développement avec :
- **Workflow discipliné** — Plus d'improvisation, chaque étape est structurée
- **Skills intelligents** — Protocoles RIGID/FLEXIBLE avec heuristiques concrètes
- **Agents spécialisés** - Chaque phase est déléguée à l'agent adapté
- **Iron Laws** — Règles non-négociables pour garantir la qualité
- **Debugging structuré** — Protocole RIGID 4-phase pour résoudre les bugs systématiquement

---

## ⚖️ Les 6 Iron Laws (Non-Négociables)

Ces règles NE PEUVENT être contournées que par instruction explicite de l'utilisateur.

### Law 1: No Code Without a Plan
Jamais de code d'implémentation sans plan préalable.
**Exception** : Corrections triviales marquées "quick fix" par l'utilisateur.

### Law 2: No Commit Without Review
Jamais de commit sans review préalable.
La review peut être une auto-review pour les changements triviaux, mais elle DOIT avoir lieu.

### Law 3: No Scope Creep
Jamais de modification de fichiers en dehors du scope défini sans demander l'utilisateur.
Si vous découvrez des problèmes liés, notez-les mais ne les corrigez pas.

### Law 4: Mandatory Skill Invocation (Règle du 1%)
S'il y a même 1% de chance qu'un skill s'applique à la tâche actuelle, il doit être invoqué.
Le check n'est jamais optionnel. Le skill peut être ignoré après lecture s'il ne s'applique vraiment pas.

### Law 5: Tests Before Done
Jamais de phase ou tâche marquée comme complète si les tests échouent ou sont absents.
"Ça marche sur ma machine" n'est pas suffisant. Exécutez les tests.

### Law 6: Proactive Context Management
Jamais de contexte qui dépasse 50% sans compaction.
Si vous approchez 50%, pausez et suggérez `/compact` à l'utilisateur.

---

## 🔄 Workflow Pipeline

Chaque feature suit le pipeline complet :

```
/lk-plan > /lk-build > /lk-review > /lk-ship
               ↕
          /lk-debug (any phase)
```

### Research > Plan > Build > Review > Ship

| Phase | Commande | Agent | Description |
|-------|----------|-------|-------------|
| **Research** | `/lk-plan` | lk-researcher → lk-architect | Exploration du codebase → Plan d'implémentation |
| **Build** | `/lk-build` | lk-researcher → lk-implementer → lk-reviewer | Découverte → Implémentation → Review par phase |
| **Review** | `/lk-review` | lk-reviewer | Review des changements contre Iron Laws |
| **Ship** | `/lk-ship` | lk-shipper | Commit, branch, PR, vérifications deploy |
| **Debug** | `/lk-debug` | lk-debugger | Protocole RIGID 4-phase pour les bugs |

---

## 🚀 Commandes Disponibles

### `/lk-plan <description>`
**Orchestre Research > Architecture**

1. **Research phase** — lk-researcher explore le codebase
   - Identification du scope (fichiers, packages, modules)
   - Mapping des dépendances (internes et externes)
   - Découverte des patterns et conventions
   - Assessment des risques

2. **Architecture phase** — lk-architect crée le plan
   - Découpage en phases logiques
   - Tâches avec fichiers et étapes spécifiques
   - Critères de vérification
   - Validation gate avec l'utilisateur

**Sortie** : Plan sauvegardé dans `docs/plans/YYYY-MM-DD-<slug>.md`

### `/lk-build [plan-path] [--phase N]`
**Exécute les phases du plan avec gates de validation**

Pour chaque phase :
1. **Discovery** — lk-researcher analyse la zone de changement
2. **Implementation** — lk-implementer exécute la phase
3. **Review** — lk-reviewer valide les changements
4. **User Gate** — Validation utilisateur avant de continuer

**Flags** :
- `--phase N` — Exécute uniquement la phase N
- Sans argument — Recherche le plan le plus récent

### `/lk-review`
**Review tous les changements non-commités**

lk-reviewer analyse sur 7 dimensions :
- Iron Law compliance (les 6 lois)
- Correctness
- Test coverage
- Security
- Architecture
- Maintainability
- Plan adherence (si plan existe)

**Sortie** : Verdict structuré (APPROVED / APPROVED WITH SUGGESTIONS / NEEDS REVISION)

### `/lk-ship`
**Gère le workflow git de bout en bout**

1. **Pre-flight checks**
   - Changements existants ?
   - Review passée ?
   - Tests OK ?
   - Pas de scope creep ?

2. **Commit** — lk-shipper crée des commits atomiques
3. **Branch** — Crée une branch avec naming convention
4. **PR** — Crée une PR avec template complet
5. **Deploy verification** — Vérifie la readiness

**Sortie** : Hash de commit, nom de branch, URL de PR, checklist deploy

### `/lk-debug <description> [--fix]`
**Debug structuré avec protocole RIGID 4-phase**

0. **Context Collection** — Erreur, stack trace, commande qui échoue
1. **Reproduce** — Exécute la commande qui échoue, capture l'erreur complète
2. **Isolate** — Localise le point de défaillance (code/config/env)
3. **Hypothesize** — Forme UNE hypothèse testable avec evidence
4. **Verify** — Applique le fix minimal, vérifie, teste les regressions

**Flag `--fix`** : Autorise lk-debugger à appliquer les fixes. Sans flag, diagnostic seulement.

**Sortie** : Rapport de diagnostic avec root cause, fix appliqué (si --fix), statut vérification

---

## 🤖 Agents Spécialisés

| Agent | Modèle | Rôle | Capacités |
|-------|--------|------|-----------|
| **lk-researcher** | sonnet | Deep codebase research | Lecture/exploration fichiers, recherche, bash non-destructif |
| **lk-architect** | sonnet | Design & plan creation | Lecture fichiers, écriture plans, recherche codebase |
| **lk-implementer** | inherit | Exécute les phases du plan | Lecture/écriture/modification fichiers, bash, spawn sub-agents |
| **lk-reviewer** | opus | Review méticuleux | Lecture fichiers, bash (tests, git diff), recherche codebase |
| **lk-shipper** | haiku | Git & déploiement | Lecture/écriture/modification, commandes git, PR avec gh CLI |
| **lk-debugger** | sonnet | Debug structuré | Lecture/exploration, bash (tests, logs), protocole RIGID |

**Pourquoi des agents ?**
- **Contexte frais** — Chaque agent reçoit un nouveau contexte window (pas d'héritage du bloat conversationnel)
- **Spécialisation** — Chaque agent est optimisé pour sa tâche avec skills pré-chargés
- **Isolation** — Les agents ne se voient pas entre eux, pas de contamination

---

## 📚 Skills Intelligents

Les skills sont regroupés en 3 catégories :

### 🔒 RIGID (Non-négociables)
- **debugging-method** — Protocole 4-phase : Reproduce → Isolate → Hypothesize → Verify
- **git-discipline** — Conventions git RIGID : commits conventionnels, atomic commits, branch naming
- **test-strategy** — Standards de testing RIGID : quoi tester, quand, structure A-A-A

### 🌿 FLEXIBLE (Guidelines)
- **framework-protocol** — **TOUJOURS ACTIF** — Göuvre l'invocation des skills (règle du 1%), anti-rationalisation, ordre de priorité
- **context-management** — Gestion du contexte window : hiérarchie, pré-compact save protocol, agent delegation
- **monorepo-navigation** — Navigation monorepo : détection heuristics, dépendances, build/test ordering
- **code-quality** — Guidelines code clean : DRY, YAGNI, error handling, naming conventions
- **planning-discipline** — Standards d'écriture de plans : anatomy, feature breakdown, qualité
- **research-method** — Exploration systématique : modes Quick/Deep, scope identification, dependency mapping
- **review-checklist** — Standards de review : dimensions par type de changement, severity framework
- **deploy-checklist** — Vérifications pré/post deploy : blast radius, rollback planning

### 🎯 Process (Flux de travail)
- **1% rule** — Si 1% de chance qu'un skill s'applique → invocation obligatoire
- **Anti-rationalisation** — Pas d'excuses pour ne pas invoquer un skill
- **Ordre de priorité** — RIGID > FLEXIBLE > Process

---

## 💡 Comment Utiliser

### Démarrer une nouvelle feature

```bash
# 1. Créer un plan
/lk-plan "Ajouter l'authentification OAuth avec Google"

# 2. L'agent lk-researcher explore, puis lk-architect crée le plan
# → Plan sauvegardé dans docs/plans/2026-04-18-oauth-auth.md

# 3. Valider le plan → "APPROVED"

# 4. Exécuter le plan
/lk-build

# 5. Pour chaque phase : discovery → implementation → review → user gate
# → "APPROVED" pour passer à la phase suivante
```

### Quand un test échoue ou un bug apparaît

```bash
# Debug immédiat avec protocole RIGID
/lk-debug "Le test login.test.ts échoue avec 'TypeError: Cannot read property token'"

# Diagnostic seulement (pas de fix)
/lk-debug "CI échoue mais local passe"

# Autorise le fix
/lk-debug "Tests d'intégration échouent après refactor" --fix
```

### Review avant de committer

```bash
# Review de tous les changements
/lk-review

# lk-reviewer analyse : Iron Laws, correctness, tests, security, architecture...
# → Verdict avec blockers/high/medium issues
```

### Préparer le shipping

```bash
# Commit, branch, PR, deploy checks
/lk-ship

# lk-shipper gère tout : commits atomiques, branch feat/fix/chore, PR template
```

---

## 📁 Convention de Fichiers

### Plans
```
docs/plans/YYYY-MM-DD-<slug>.md
# Exemple : docs/plans/2026-04-18-oauth-auth.md
```

### Branch naming
```
feat/<slug>     # Nouvelle feature
fix/<slug>      # Bug fix
chore/<slug>    # Maintenance
```

### Commit messages (conventional commits)
```
type(scope): imperative description

[optional body explaining why]

[optional footer for breaking changes, issues, etc.]
```

Types : `feat`, `fix`, `chore`, `docs`, `refactor`, `test`, `style`

---

## 🎓 Concepts Clés

### Gestion du Contexte

Le contexte window est la mémoire de travail de Claude. Quand il se remplit, l'information est perdue.

**Règle d'or** : Compacter à 50% contexte (Iron Law 6)

**Stratégies** :
- Décomposer le travail en chunks <50%
- Utiliser les agents pour du travail isolé (contexte frais)
- Sauvegarder l'essentiel dans des fichiers avant compaction
- Après compaction : relire le plan, les fichiers actifs, invoquer les skills critiques

### RIGID vs FLEXIBLE

**RIGID** — Protocoles à suivre scrupuleusement :
- Debugging-method : Jamais de fix sans root cause
- Git-discipline : Commits atomiques, messages conventionnels
- Test-strategy : Tests avant de déclarer "done"

**FLEXIBLE** — Guidelines et heuristiques :
- Code-quality : Patterns à suivre, pas des lois absolues
- Planning-discipline : Standards de plan, adaptable au projet
- Research-method : Approche systématique, mode Quick vs Deep

### Agent Delegation

Les agents reçoivent un contexte window frais — ils n'héritent pas du bloat conversationnel.

**Quand déléguer** :
- Tâche isolée qui nécessite lecture de 10+ fichiers
- Tâche qui demande deep focus (research, review)
- Conversation principale déjà à 40%+ contexte
- La sortie est un report ou artifact

**Quand garder dans la conversation principale** :
- Tâche qui nécessite décisions utilisateur mid-execution
- Tâche d'orchestration (décider quoi faire ensuite)
- Tâche qui spanne plusieurs phases
- Quick action 1-2 steps

---

## 🚨 Anti-Patterns à Éviter

| Anti-Pattern | Problème | Solution |
|-------------|---------|----------|
| "Let me just try this fix" | Fix sans root cause = guessing | Suivre debugging-method RIGID |
| Storing large file contents in memory | Gaspille contexte sur données statiques | Relire les fichiers quand nécessaire |
| Doing everything in one session | Contexte se remplit, qualité drop | Break en phases, compact entre |
| Not using agents for isolated subtasks | Conversation principale bloat | Déléguer aux agents spécialisés |
| Keeping debug context after fix | Dead weight dans contexte | Compact après bug résolu |
| Not saving before compact | Information perdue permanent | Use pré-compact save protocol |

---

## 🔧 Personnalisation

Le framework est **stack-agnostic** et **générique** pour être distribuable à la communauté.

### Pour un projet spécifique

Créer un `CLAUDE.md` à la racine du projet pour ajouter :
- Conventions spécifiques au projet
- Patterns de code propres au projet
- Scripts de test/build
- Structure du monorepo
- Outils spécifiques (pnpm, turborepo, nx, etc.)

Exemple :
```markdown
# Mon Projet

## Stack
- Frontend: React + TypeScript + Vite
- Backend: Node.js + Express + TypeScript
- Database: PostgreSQL + Prisma

## Commandes
- `pnpm test` — Lance tous les tests
- `pnpm test:watch` — Watch mode
- `pnpm lint` — ESLint + Prettier
- `pnpm build` — Build frontend + backend

## Conventions
- Les tests se trouvent dans `__tests__/` à côté du fichier testé
- Naming: `*.test.ts` pour les tests unitaires, `*.spec.ts` pour les tests d'intégration
```

---

## 📊 État du Framework

### ✅ Composants Actifs

**Commands (5)** : `/lk-plan`, `/lk-build`, `/lk-review`, `/lk-ship`, `/lk-debug`

**Agents (6)** : lk-researcher, lk-architect, lk-implementer, lk-reviewer, lk-shipper, lk-debugger

**Skills (12)** :
- RIGID (3) : debugging-method, git-discipline, test-strategy
- FLEXIBLE (6) : framework-protocol, context-management, monorepo-navigation, code-quality, planning-discipline, research-method, review-checklist, deploy-checklist
- TOUJOURS ACTIF : framework-protocol

**References** : Chaque skill a un dossier `references/` avec templates et exemples

---

## 🤝 Contribution

Ce framework est conçu pour être **générique et community-friendly**.

**Stack-agnostic** : Fonctionne avec n'importe quelle stack (React, Vue, Angular, Node, Go, Python...)

**Monorepo-ready** : Support natif pour les monorepos avec conventions de navigation

**Iron Laws** : Garantissent la qualité quel que soit le projet

**Améliorations possibles** :
- Ajouter plus de references templates
- Affiner les skills pour des stacks spécifiques
- Ajouter plus de commands pour des cas d'usage spécifiques

---

## 📝 Licence

Framework personnel créé pour optimiser l'utilisation de Claude Code.

**Inspiration** :
- Iron Laws — Principes de qualité non-négociables
- RIGID/FLEXIBLE tiers — Discipline vs adaptabilité
- Agent specialization — Fresh context pour chaque tâche
- Skill system — Connaissances profondes et actionnables


---

**Version** : 1.0  
**Dernière mise à jour** : 2026-04-18  
**Auteur** : Zakaria Farach

---

## 🎯 Quick Start

1. **Première utilisation** — Lire ce README complet
2. **Nouvelle feature** — `/lk-plan "ma description"`
3. **Bug qui apparaît** — `/lk-debug "description du bug"`
4. **Review avant commit** — `/lk-review`
5. **Prêt à ship** — `/lk-ship`

**Règle d'or** : Faire confiance au framework. Il est conçu pour produire du code de qualité systématiquement.

🚀 **Happy coding avec LakumIA !**

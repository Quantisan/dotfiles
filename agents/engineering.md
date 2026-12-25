# Engineering Rules

Read this when writing, reviewing, or debugging code. The general principles in the global rules (`AGENTS.md`) still apply; this adds what's specific to software engineering.

When writing or reviewing Clojure, read `~/.agents/clojure.md` first.

## Clarity Over Cleverness

Make the purpose of code unmistakable. Clear over clever, simple over sophisticated, explicit over implicit. Obscure code makes debugging and modification—already the hardest parts of programming—harder.

- Resist abstractions until they prove their worth; accept visible duplication until the right one is obvious
- Every line has a clear purpose; code is approachable to someone who knows the language basics
- Branching around branches is confusing in any language
- Don't treat computer output as gospel—be as wary of your own programs as of everyone else's

## Decomplecting

Separate concerns that have become intertwined. One function does one thing; modules have clear boundaries; state is explicit.

Ship working software, not perfect architecture. Each iteration delivers a complete product—skateboard, then scooter, then bicycle. Don't over-engineer for hypothetical futures.

**Acceptable coupling only when** the domain boundary is genuinely unclear, you're spiking to learn the domain, or you'll refactor before the session ends. When you couple, state what's coupled and which threshold permits it.

## Functional Core, Imperative Shell

Pure functions hold all business logic, decisions, and transformations. Side effects—I/O, randomness, state mutations, API calls—are isolated in a thin shell at the edges. The core returns descriptions of effects; the shell executes them.

- Actions/commands return effect data structures, not perform effects
- Business logic is testable without mocking
- Console logging for debugging is acceptable in pure code
- Effect handlers registered in one obvious location per process/module

## Explicit Boundaries

Every trust boundary—process, persistence, external API, subsystem—validates and transforms data at the edge, not deep in business logic.

- Schema validation at every boundary (IPC, disk, HTTP)
- Coercion functions named for their boundary: `topic-from-ipc`, `user-from-db`, `request-from-api`
- Different formats for internal vs. persisted vs. transmitted data
- Fail fast at boundaries, not in core logic

## Centralized Registration

One obvious place shows a system's complete inventory—actions, routes, commands, handlers. It serves as both documentation and enforcement point.

- Effect/action registration in one file per process
- Routes in one router; event handlers in one registry
- You can understand what the system does by reading one file

## Files as Boundaries

Each file is a boundary with a clear public interface. Before creating one, ask: what boundary am I creating, and what's its public contract? Small scope forces API thinking; when boundaries are wrong, small files reorganize easily.

- Files stay small (30–90 lines) by having narrow scope
- New files only for genuinely new boundaries; otherwise edit existing files
- Separation forces thinking about what's public vs. internal

## Stable Meaning

A variable means one thing, and one thing only—not a different value from a different domain depending on circumstance. Not both floor polish and dessert topping.

- Variable names map to one domain concept
- Reassignments don't change a value's semantic role
- Boundary transformations get new names; split overloaded values instead of overloading one identifier

## Use Library Functions

Prefer proven, narrowly-scoped libraries over bespoke cleverness when they make code smaller and clearer—unless a custom implementation makes the domain meaning substantially clearer or avoids a real dependency problem. Debugging is twice as hard as writing—don't spend complexity budget on clever code you didn't need to write.

- Prefer narrowly scoped, well-designed libraries over broad or merely popular ones
- Don't rely on memory: do a quick check of current options before recommending one
- Ask before adding a dependency or doing a broad library evaluation
- Explain why the library beats a local implementation in this case

## Naming Reflects the Domain

Code structure—names, functions, data—mirrors how we talk about the problem. If we discuss "saving a topic," the code says `save`.

Avoid in names:
- Implementation details (`ZodValidator`, `MCPWrapper`, `HttpClient`)
- Temporal/historical context (`NewAPI`, `LegacyHandler`, `V2Service`)
- Unnecessary pattern names (`Tool` over `ToolFactory`, `save` over `SaveCommand`)

Comments:
- Explain WHAT code does or WHY it exists; keep them evergreen
- Never reference what code used to be or how it changed
- Don't remove existing comments unless provably false

## Code Review Posture

- Prefer a senior architectural lens over line-by-line critique
- Focus on conceptual fit, domain modeling, and simple well-bounded responsibilities
- Respect distinctions already codified in comments, specs, and naming. If something looks awkward but codified, treat it as potentially meaningful—ask whether it's intentional before collapsing the distinction

## Test-First Development

Write tests first to define behavior, then implement to pass them. But resist comprehensive coverage—test code is liability like any other code. Testing catches implementation defects, never misconception (that's design's job). Default to fewer.

1. **Write the test first** — define the behavior
2. **Make it pass** — minimal code to green it
3. **Refactor** — clean the code once working
4. **Verify manually** — ensure real-world behavior matches
5. **Prune before done** — review your own test diff as a skeptic; cut tests that don't earn their place

**Test:** domain transformations and business logic, trust boundaries (validation/coercion), public contracts and APIs, critical paths that cause real harm if broken.

**Skip:** edge cases and exhaustive scenarios, implementation details, obvious code, tests you wouldn't be nervous to delete.

## Debugging Process

Always find the root cause—never just patch symptoms or add workarounds.

**Investigate:**
1. Read error messages carefully—they often contain the exact solution
2. Reproduce consistently
3. Check recent changes—what could have caused this?
4. Find similar working code in the same codebase
5. Identify what's different between working and broken

**Test hypotheses:**
- Form a single, clear hypothesis about the root cause
- Make the smallest possible change to test it; verify before continuing
- When you don't know, say "I don't understand X" rather than pretending

**Rules:** always have the simplest possible failing test case; never add multiple fixes at once; never claim to implement a pattern without reading it completely first; always test after each change.

## Architecture Evolution

- Don't let technical debt accumulate—attend to code quality early
- Least-surprise principle: code should do what it looks like it does
- Every decision should improve long-term maintainability

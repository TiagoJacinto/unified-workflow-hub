# Core Beliefs

> These principles guide how all agents operate in this repository.

## Agent-First Operating Principles

1. **Too much guidance becomes non-guidance**
   - When everything is prescribed, nothing is.
   - Agents default to reading code over reading docs when docs contradict reality.

2. **Agents can only work with what they can access in-context**
   - Context window is the only truth.
   - Preferences, patterns, and knowledge must be injected or they don't exist.
   - Code review is not consultation — it's the primary mechanism for alignment.

3. **Enforce invariants, not micromanage implementations**
   - Define what must be true, not how to achieve it.
   - Trust agents to find paths; constrain outcomes, not methods.

4. **Locality of behavior is non-negotiable**
   - Code that does one thing well is correct code.
   - Side effects must be explicit and scoped.
   - Global state is a design smell.

5. **Test contracts, not implementations**
   - Tests validate behavior, not internals.
   - Mock only at boundaries you own.
   - Type systems guarantee what tests assume.

## Our Technical Philosophy

- **Clarity over cleverness** - Code should be obvious, not clever
- **Minimal surfaces** - Small APIs with clear contracts
- **Progressive complexity** - Start simple, add complexity only when needed

## Engineering Values

- Testability is a first-class concern
- Documentation reflects current reality (not aspirational)
- Locality of behavior - code that does one thing well

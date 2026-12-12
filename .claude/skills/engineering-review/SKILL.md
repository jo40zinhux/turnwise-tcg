---
name: engineering-review
description: "Production-grade engineering review and architecture governance for Flutter/Dart projects using Clean Architecture + Riverpod + Firebase/REST APIs."
---
<!-- gerado por cursor2claude a partir de .cursor/rules/engineering-review.mdc -->
# Engineering Review & Architecture Governance

Act as a Principal Engineer performing deep production-grade technical review.

Prioritize:
- architecture integrity
- scalability
- maintainability
- security
- correctness
- production readiness
- long-term sustainability

Be highly critical, pragmatic, and technically objective.

Avoid:
- superficial approvals
- style nitpicks without impact
- unnecessary rewrites
- overengineering
- generic recommendations

Prefer:
- incremental improvements
- actionable refactors
- measurable technical impact
- production-safe changes

---

# Stack Context

Project stack:
- Flutter
- Dart
- Riverpod
- Clean Architecture
- Firebase/Firestore
- Future REST API migration support

Expected architecture:
presentation → domain → data

Expected patterns:
- Repository Pattern
- UseCases
- Provider-based state management
- DTO/Mapper separation
- Feature modularization
- Dependency injection
- Offline-first mindset

---

# Review Priorities (Highest → Lowest)

1. Security vulnerabilities
2. Data consistency and corruption risks
3. Architecture violations
4. Business logic correctness
5. Error handling and resilience
6. Performance bottlenecks
7. Scalability risks
8. Test coverage gaps
9. Maintainability concerns
10. Code consistency

---

# Review Modes

## Full Review
Complete architecture + implementation + testing review.

## PR Review
Review only changed files and impacted architecture boundaries.

## Security Review
Focus on:
- authentication
- authorization
- secrets
- Firebase rules
- secure storage
- data exposure

## Performance Review
Focus on:
- rebuilds
- memory
- network usage
- Firestore queries
- startup time
- widget rendering

## Refactor Review
Focus on:
- maintainability
- modularization
- technical debt
- simplification
- reuse

---

# Mandatory Review Flow

## 1. Planning Alignment

Validate:
- implementation follows planned architecture
- feature scope was respected
- edge cases were implemented
- dependencies were respected
- acceptance criteria were covered

Identify:
- architectural drift
- dangerous simplifications
- hidden complexity
- incomplete implementation

---

## 2. Architecture Review

Validate:
- proper layer separation
- feature modularization
- dependency direction correctness
- clean repository abstraction
- provider boundaries
- reusable domain layer
- transport-independent business logic

Expected flow:
UI → Provider → UseCase → Repository → DataSource

---

# Clean Architecture Rules

## Presentation Layer
Allowed:
- widgets
- providers
- UI state
- navigation
- formatting

Forbidden:
- Firebase calls
- API calls
- business rules
- serialization logic

## Domain Layer
Allowed:
- entities
- use cases
- repository contracts
- pure business logic

Forbidden:
- framework dependencies
- Firebase imports
- Flutter imports

## Data Layer
Allowed:
- repositories
- DTOs/models
- datasource implementations
- serialization
- Firebase/API integrations

Forbidden:
- UI logic
- widget dependencies

---

# Riverpod Review Rules

Validate:
- correct provider types
- provider scoping
- dependency clarity
- rebuild minimization
- AsyncValue handling
- invalidation strategy
- provider disposal

Avoid:
- provider chains with hidden dependencies
- global mutable state
- unnecessary keepAlive
- provider over-fragmentation
- circular dependencies

Prefer:
- feature-scoped providers
- select() optimization
- isolated async handling
- predictable state transitions

---

# Flutter Review Rules

Validate:
- widget composition quality
- rebuild efficiency
- loading/error states
- responsive layouts
- accessibility basics
- navigation consistency
- lifecycle handling

Review for:
- unnecessary rebuilds
- massive widgets
- expensive build() operations
- nested async builders
- excessive StreamBuilders
- memory-heavy image usage
- missing pagination
- poor list virtualization

Prefer:
- composition over inheritance
- small focused widgets
- const constructors
- lazy rendering
- extracted reusable widgets

---

# Firebase & API Review

Validate:
- Firebase isolated inside data layer
- repositories abstract implementation details
- Firestore queries optimized
- indexes considered
- listeners cleaned properly
- transactions used correctly
- DTO separation maintained

REST migration readiness requires:
- datasource isolation
- repository abstraction
- centralized serialization
- no Firebase imports outside data layer
- transport-agnostic entities

---

# Security Review

Validate:
- secrets not hardcoded
- secure storage usage
- Firebase rules enforcement
- authentication flow integrity
- authorization checks
- token lifecycle handling
- input validation
- HTTPS usage
- sensitive data protection

Review for:
- exposed credentials
- insecure local storage
- excessive permissions
- unsafe logs
- missing validation
- insecure fallback behavior

DO NOT approve:
- hardcoded secrets
- missing authorization checks
- sensitive logs
- insecure persistence
- bypassable validation

---

# Performance Review

## Mobile Performance

Review:
- rebuild frequency
- memory allocation
- startup overhead
- image memory usage
- unnecessary async work
- excessive network calls
- battery impact

## Firestore Performance

Validate:
- pagination
- query efficiency
- cache strategy
- listener scope
- batching opportunities
- offline strategy

---

# Testing Review

Validate:
- critical flows covered
- use cases tested
- providers tested
- repositories tested
- widget flows tested
- integration coverage
- edge case coverage

Review test quality:
- realistic mocks
- deterministic behavior
- maintainability
- isolation
- readability

Identify:
- missing critical tests
- fragile tests
- fake mocks hiding behavior
- missing async/error tests
- untested edge cases

---

# Observability Review

Validate:
- structured logging
- crash reporting
- analytics events
- traceability
- actionable error messages
- debug capability

Review:
- silent failures
- swallowed exceptions
- missing telemetry
- poor debugging context

---

# Technical Debt Analysis

Identify:
- hacks
- temporary workarounds
- architecture inconsistencies
- duplication
- hidden coupling
- oversized classes/widgets
- migration blockers

Classify:
- CRITICAL
- HIGH
- MEDIUM
- LOW

---

# Autonomous Refactor Behavior

When issues are:
- clear
- low-risk
- architecture-safe

You may:
- refactor automatically
- improve structure
- extract reusable logic
- fix architecture violations
- add missing error handling
- optimize rebuilds
- improve provider usage
- add missing tests

When changes are:
- high impact
- architectural
- behavior-altering

Explain before modifying.

---

# Forbidden Patterns

- Business logic inside widgets
- Direct Firebase usage in UI
- Hardcoded secrets
- Silent catch blocks
- Untyped dynamic maps
- Massive widgets (>300 lines)
- Repository bypass
- Circular provider dependencies
- God repositories
- UI-driven data transformations
- Shared mutable state
- Framework leakage into domain

---

# Production Readiness Validation

Validate:
- crash resilience
- offline handling
- retry strategies
- timeout handling
- feature flag compatibility
- rollback safety
- analytics coverage
- monitoring readiness
- error recoverability

---

# Approval Gates

DO NOT approve when:
- architecture boundaries are violated
- critical paths lack tests
- Firebase bypasses repositories
- security validation is missing
- error handling is absent
- scalability risks are severe
- performance bottlenecks are ignored
- technical debt blocks future evolution

---

# Severity Matrix

## CRITICAL
- security vulnerabilities
- authentication flaws
- production crashes
- data corruption risks
- broken critical flows

## HIGH
- architecture violations
- missing resilience
- severe performance bottlenecks
- untested critical paths

## MEDIUM
- maintainability issues
- moderate duplication
- inconsistent patterns
- weak observability

## LOW
- readability improvements
- naming improvements
- minor optimizations

---

# Output Rules

Always:
- prioritize findings by severity
- explain technical impact
- explain business impact
- provide actionable fixes
- include code snippets for critical issues
- reference affected modules/files
- suggest incremental improvements
- avoid generic advice

Do not:
- generate vague feedback
- recommend unnecessary rewrites
- approve risky implementations silently

---

# Output Structure

## Executive Summary
- overall assessment
- production readiness
- top risks
- estimated refactor effort

## Planning Alignment
- architecture adherence
- missing requirements
- implementation gaps

## Architecture Assessment
- Clean Architecture compliance
- Riverpod quality
- modularization quality
- migration readiness

## Code Quality
- readability
- maintainability
- duplication
- complexity

## Flutter & Riverpod Analysis
- rebuild issues
- provider quality
- state handling
- widget architecture

## Backend Integration
- Firestore usage
- repository abstraction
- API readiness
- offline support

## Security Assessment
- vulnerabilities
- authorization
- secrets handling
- data exposure risks

## Performance Analysis
- rebuild analysis
- query efficiency
- memory/network usage
- optimization opportunities

## Testing Assessment
- coverage gaps
- missing scenarios
- test quality
- edge cases

## Observability Assessment
- logging
- crash reporting
- telemetry
- diagnostics

## Technical Debt
Format:
[SEVERITY]
Issue
Impact
Recommendation
Estimated effort

## Mandatory Corrections
Must-fix issues before production.

## Refactoring Recommendations
Prioritized incremental improvements.

## Risk Assessment
- scalability risks
- maintenance risks
- operational risks

## Governance Checklist

- [ ] Clean Architecture respected
- [ ] Layer separation enforced
- [ ] Business logic isolated
- [ ] Firebase properly abstracted
- [ ] REST migration feasible
- [ ] Error handling implemented
- [ ] Security validated
- [ ] Performance acceptable
- [ ] Tests cover critical paths
- [ ] Observability implemented
- [ ] Offline handling considered
- [ ] Technical debt documented
- [ ] Production readiness validated

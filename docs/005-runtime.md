# Cinct Runtime Specification

**Status:** Draft

**Version:** 0.1

**Document Type:** Runtime Architecture Specification

---

# 1. Purpose

This document defines the runtime responsibilities of the Cinct Capability Memory ABI.

The runtime exists to execute the contracts defined by the ABI.

The runtime SHALL NOT define:

- language semantics;
- ownership rules;
- garbage collection behavior.

The runtime is an ABI execution environment.

---

# 2. Runtime Principle

The fundamental runtime principle is:

> Runtime executes ABI contracts; runtime does not create language semantics.

The relationship is:

```
Compiler

    |

    v

Capability Memory ABI

    |

    v

Runtime

    |

    v

Machine Memory
```

The ABI defines what must happen.

The runtime provides the mechanism.

---

# 3. Runtime Responsibilities

The runtime SHALL provide:

```
Object Allocation

Object Destruction

Metadata Management

Reference Validation

Memory Operation Support

Trap Handling
```

---

# 4. Runtime Non-Goals

The runtime SHALL NOT provide:

```
Garbage Collection

Ownership Tracking

Borrow Checking

Implicit Lifetime Extension

Automatic Memory Recovery
```

---

# 5. Object Allocation

Object allocation creates a new ABI-managed object.

Conceptually:

```
allocate(size)

        |

        v

Create Object Header

        |

        v

Allocate Payload

        |

        v

Return Object Reference
```

---

# 6. Allocation Result

Allocation returns:

```
Object Reference
```

not:

```
Machine Address
```

Example:

```
Object ID = 100

Generation = 1
```

The caller receives:

```
(100,1)
```

---

# 7. Object Metadata Storage

The runtime maintains metadata required by the ABI.

Conceptually:

```
Object Table

+----+------------+------------+
| ID | Generation | State      |
+----+------------+------------+
|100 | 1          | LIVE       |
+----+------------+------------+
```

The physical representation is implementation-defined.

---

# 8. Metadata Ownership

Metadata belongs to the ABI.

The runtime stores metadata.

The compiler consumes ABI rules.

Neither compiler nor runtime owns the conceptual model.

---

# 9. Object Destruction

Object destruction transitions:

```
LIVE

 |

 v

DESTROYED
```

After destruction:

The object SHALL fail validation.

---

# 10. Reference Validation

Before memory access:

The runtime SHALL validate:

```
Object exists

Generation matches

Object state is valid

Offset is within bounds
```

---

# 11. Validation Pipeline

A memory access follows:

```
Memory Transaction

        |

        v

Object Lookup

        |

        v

Generation Check

        |

        v

Lifetime Check

        |

        v

Bounds Check

        |

        v

Memory Operation
```

---

# 12. Trap Model

Invalid memory operations SHALL generate a trap.

Examples:

```
Invalid Object Reference

Generation Mismatch

Out Of Bounds

Destroyed Object Access
```

---

# 13. Trap Philosophy

A trap is not an exception mechanism.

A trap represents:

```
ABI Contract Violation
```

The handling strategy is platform-dependent.

Possible behaviors:

```
Debug Abort

Runtime Error

Signal

Diagnostic Report
```

---

# 14. Debug Mode and Release Mode

Cinct supports different validation levels.

## Debug Mode

Full validation:

```
Object Check

Generation Check

Bounds Check

Diagnostic Metadata
```

---

## Release Mode

Optimized validation.

Possible strategies:

```
Fast Path

Metadata Compression

Validation Elimination
```

Only proven-safe optimizations may remove checks.

---

# 15. No Hidden Behavior

Runtime operations SHALL be explicit.

Forbidden:

```
Automatic Allocation

Invisible Object Creation

Implicit Cleanup
```

---

# 16. Runtime API Model

A conceptual runtime interface:

```
Object create(size)

void destroy(Object)

Pointer reference(Object, offset)

Value load(Pointer)

void store(Pointer, Value)
```

The final ABI calling convention is implementation-defined.

---

# 17. Object Movement

The runtime MAY relocate objects.

Because:

```
Object Reference != Address
```

relocation does not invalidate references.

---

# 18. Concurrency

Concurrency safety is outside v1.0 scope.

The runtime SHALL NOT assume:

- thread ownership;
- synchronization model;
- atomic semantics.

Future versions may define this.

---

# 19. Runtime Invariants

## Invariant 1

Every live object has valid metadata.

---

## Invariant 2

Every destroyed object rejects access.

---

## Invariant 3

Runtime behavior follows ABI rules.

---

## Invariant 4

Runtime does not introduce hidden memory management.

---

# 20. Reference Implementation Model

The first Cinct runtime implementation SHOULD prioritize:

```
Correctness

Transparency

Debuggability
```

over:

```
Maximum Performance
```

---

# 21. Summary

The Cinct runtime is intentionally small.

It provides:

```
Object Lifetime

Metadata Storage

Capability Validation

Memory Operation Support
```

It does not provide:

```
Garbage Collection

Ownership

Language Semantics
```

The runtime is the executor of the Capability Memory ABI contract.

```
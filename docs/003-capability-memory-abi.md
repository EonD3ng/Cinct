# Capability Memory ABI Specification

**Status:** Draft

**Version:** 0.1

**Document Type:** Core Specification

---

# 1. Abstract

This document defines the Capability Memory ABI used by the Cinct project.

The Capability Memory ABI defines a binary-level contract between:

```
Compiler

and

Runtime Memory System
```

The purpose of this ABI is to provide memory safety guarantees without requiring:

- language-level ownership;
- garbage collection;
- implicit runtime behavior.

The ABI introduces capability-aware memory operations through explicit object references.

---

# 2. First Principle

## ABI is the Contract Between Compiler and Runtime

The ABI exists as the boundary between program generation and program execution.

The compiler produces operations according to the ABI contract.

The runtime executes those operations according to the same contract.

Therefore:

```
Compiler
    |
    |
    v
   ABI
    |
    |
    v
Runtime
```

The ABI is the only layer that simultaneously defines:

- compiler expectations;
- runtime responsibilities.

Memory safety metadata therefore belongs to the ABI layer.

---

# 3. Design Goals

The Capability Memory ABI SHALL provide:

## 3.1 Spatial Safety

Invalid memory ranges SHALL be detected.

Examples:

```
buffer overflow

out-of-range access

invalid offset
```

---

## 3.2 Temporal Safety

Invalid object lifetime usage SHALL be detected.

Examples:

```
use-after-free

stale reference

expired object
```

---

## 3.3 Explicit Behavior

Memory safety operations SHALL be explicit.

The ABI SHALL NOT introduce:

- hidden allocation;
- automatic collection;
- invisible ownership transfer.

---

# 4. Non-Goals

The ABI SHALL NOT provide:

- garbage collection;
- ownership inference;
- automatic lifetime extension;
- language-specific semantics.

---

# 5. Core Concepts

The Capability Memory ABI defines five primary concepts.

```
Object

Object Reference

Capability

Offset

Memory Transaction
```

---

# 6. Object

An Object is the fundamental unit of managed memory.

An Object consists of:

```
+----------------------+
| Object Header        |
+----------------------+
| Payload              |
+----------------------+
```

The Object Header belongs to the ABI.

The Payload belongs to the program.

---

# 7. Object Header

The Object Header contains metadata required for capability validation.

Conceptually:

```
Object Header

{
    object_id;
    size;
    generation;
    state;
}
```

The exact binary layout is implementation-defined.

The semantic fields are ABI-defined.

---

# 8. Capability

A Capability represents permission to access an Object.

A Capability is associated with an Object.

A Capability does not represent a machine address.

---

# 9. Capability Ownership Rule

The following rule is fundamental:

> Objects own capabilities. Pointers reference capabilities.

Therefore:

```
Object

owns

Capability Metadata

```

A pointer does not own capability information.

---

# 10. Capability Pointer

A Capability Pointer is defined as:

```
Capability Pointer

=

(Object Reference, Offset)
```

It is not:

```
Machine Address
```

---

# 11. Object Reference

An Object Reference uniquely identifies an Object.

The Object Reference MAY contain:

```
Object Identifier

Generation Identifier
```

The exact representation is implementation-defined.

---

# 12. Offset

Offset represents a byte position inside an Object payload.

Offset SHALL be:

- explicit;
- deterministic;
- architecture-independent.

Example:

```
Object

+----------------+
| Payload        |
+----------------+

Offset = 32

points to:

Payload + 32 bytes
```

---

# 13. Memory Transaction

All memory access SHALL be represented as a Memory Transaction.

Examples:

```
Read

Write

Copy

Move

Fill
```

A transaction consists of:

```
Operation

Object Reference

Offset

Size

Value
```

---

# 14. Memory Access Flow

A valid memory operation follows:

```
Capability Pointer

        |

        v

Resolve Object Reference

        |

        v

Validate Capability

        |

        v

Validate Offset

        |

        v

Calculate Address

        |

        v

Execute Operation
```

---

# 15. Spatial Validation

Before accessing memory:

The ABI SHALL verify:

```
0 <= offset

offset + access_size <= object_size
```

Failure SHALL produce a memory safety trap.

---

# 16. Temporal Validation

Every object SHALL have a lifetime state.

Example:

```
LIVE

DESTROYED
```

A Capability Pointer referencing a destroyed object SHALL fail validation.

---

# 17. Generation Model

Objects MAY contain a generation identifier.

Example:

```
Object A

generation = 5
```

After destruction:

```
generation = 6
```

Old references:

```
generation = 5
```

become invalid.

---

# 18. Memory Safety Guarantee

The ABI guarantees:

## If validation succeeds:

The memory operation is valid.

## If validation fails:

The operation cannot access invalid memory.

---

# 19. Runtime Responsibility

The runtime SHALL:

- store metadata;
- validate references;
- manage object state.

The runtime SHALL NOT:

- infer ownership;
- collect memory automatically;
- modify program semantics.

---

# 20. Compiler Responsibility

The compiler SHALL:

- generate valid ABI operations;
- preserve program semantics;
- perform lowering.

The compiler SHALL NOT:

- expose metadata as language features;
- require source changes.

---

# 21. ABI Invariants

The following SHALL always hold.

## Invariant 1

A pointer does not equal an address.

---

## Invariant 2

Every capability refers to exactly one object.

---

## Invariant 3

Every object has exactly one metadata owner.

---

## Invariant 4

Capability validation occurs before memory access.

---

## Invariant 5

Memory safety does not depend on garbage collection.

---

# 22. Summary

The Capability Memory ABI introduces a new memory model:

```
Address-based Memory

        becomes

Object-based Memory
```

The fundamental relationship is:

```
Object

↓

Capability

↓

Object Reference + Offset

↓

Memory Transaction

↓

Machine Memory
```

Memory safety is therefore expressed as an ABI contract rather than a language feature.

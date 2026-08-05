# Cinct Architecture

**Status:** Draft

**Version:** 0.1

**Document Type:** Architecture Specification

---

# 1. Purpose

This document defines the high-level architecture of Cinct.

The purpose of this document is to establish strict boundaries between:

- language semantics;
- compiler infrastructure;
- ABI;
- runtime support.

The architecture is designed around one central principle:

> Memory safety is enforced at the ABI boundary.

---

# 2. Architectural Overview

Cinct is organized into independent layers.

```
+------------------------------------------------+
|              Source Language                   |
|                  (C, Zig, ...)                 |
+------------------------------------------------+
                       |
                       v
+------------------------------------------------+
|            Frontend / Semantics                |
|                                                |
| AST                                              |
| Type Checking                                   |
| Language Rules                                 |
+------------------------------------------------+
                       |
                       v
+------------------------------------------------+
|                    MIR                         |
|                                                |
| Control Flow                                    |
| Data Flow                                       |
| Memory Effects                                  |
+------------------------------------------------+
                       |
                       v
+------------------------------------------------+
|            ABI Lowering Layer                  |
|                                                |
| Capability Transformation                       |
| Memory Transaction Expansion                   |
+------------------------------------------------+
                       |
                       v
+------------------------------------------------+
|       Capability Memory ABI                    |
|                                                |
| Object Reference                                |
| Validation                                     |
| Metadata Contract                              |
+------------------------------------------------+
                       |
                       v
+------------------------------------------------+
|          Machine Code Backend                  |
|                                                |
| x86-64 / ARM64 / RISC-V                         |
+------------------------------------------------+
                       |
                       v
+------------------------------------------------+
|          Memory Manager                        |
|                                                |
| Object Metadata                                |
| Allocation                                     |
| Validation Support                             |
+------------------------------------------------+
```

---

# 3. Layer Responsibilities

## 3.1 Source Language Layer

Responsibilities:

- syntax;
- language rules;
- type semantics;
- program meaning.

The source language SHALL define what a program means.

The source language SHALL NOT define memory safety implementation details.

---

## 3.2 Frontend Layer

Responsibilities:

- parsing;
- semantic analysis;
- type checking;
- AST construction.

The frontend SHALL be capability-independent.

The frontend SHALL compile the same source semantics regardless of selected memory ABI.

---

# 3.3 MIR Layer

MIR is the internal representation between language semantics and ABI lowering.

MIR SHALL represent:

- computation;
- control flow;
- values;
- memory effects.

MIR SHALL NOT represent:

- object metadata;
- capability checks;
- runtime lookup.

---

# 4. Memory Effects

Cinct introduces the concept of Memory Effects.

A memory operation is represented semantically as an effect.

Examples:

```
Read

Write

Copy

Move

Fill
```

The MIR describes:

```
what memory operation occurs
```

The ABI determines:

```
how the operation is executed safely
```

---

# 5. ABI Boundary

The ABI boundary is the only layer allowed to introduce capability behavior.

Before lowering:

```
load(pointer)
```

After lowering:

```
resolve object

validate capability

calculate address

perform load
```

The semantic operation remains unchanged.

Only the execution contract changes.

---

# 6. Backend Independence

The Capability Memory ABI SHALL be independent from machine architecture.

The following architectures are considered:

```
x86-64

ARM64

RISC-V
```

The ABI defines a memory contract.

The backend implements that contract.

---

# 7. Memory Manager

The Memory Manager provides runtime support for the ABI.

Responsibilities:

```
Object creation

Object destruction

Metadata storage

Capability validation

Trap generation
```

The Memory Manager SHALL NOT:

- perform garbage collection;
- change language semantics;
- infer ownership.

---

# 8. Object Model Overview

Cinct memory is organized around Objects.

An Object contains:

```
Object Header

Payload Memory
```

Conceptually:

```
+----------------+
| Object Header  |
+----------------+
|                |
| Payload        |
|                |
+----------------+
```

The Object Header contains ABI metadata.

The payload contains program data.

---

# 9. Pointer Model Overview

A Cinct pointer is not a raw machine address.

Conceptually:

```
Capability Pointer

=
(Object Reference, Offset)
```

The ABI resolves this reference into a machine address.

---

# 10. Compilation Pipeline

A complete compilation flow:

```
Source

↓

AST

↓

Typed Representation

↓

MIR

↓

Memory Effect Analysis

↓

ABI Lowering

↓

Native Code
```

Capability handling begins only after MIR.

---

# 11. Design Invariants

The following invariants SHALL always hold.

## Invariant 1

The frontend is capability-independent.

---

## Invariant 2

MIR is capability-independent.

---

## Invariant 3

Only ABI lowering may introduce capability operations.

---

## Invariant 4

Object metadata belongs to the ABI model.

---

## Invariant 5

Runtime executes ABI contracts.

---

# 12. Future Extensions

The architecture allows future extensions:

```
Virtual Objects

Hardware Capabilities

Persistent Memory

GPU Memory Models
```

These extensions SHALL not violate existing layer boundaries.

---

# 13. Summary

Cinct separates:

```
Language Meaning

Compiler Representation

Memory Safety Contract

Machine Execution
```

The architecture enables memory safety without embedding it into language semantics.

The central abstraction is:

```
Memory Effect

        ↓

Capability Memory ABI

        ↓

Safe Execution
```

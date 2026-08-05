# Cinct Roadmap

**Status:** Draft

**Version:** 0.1

**Document Type:** Project Specification

---

# 1. Purpose

This document defines the development roadmap of the Cinct project.

The purpose of this roadmap is to establish:

- project boundaries;
- implementation phases;
- research milestones;
- delivery criteria.

The roadmap SHALL prevent uncontrolled expansion of project scope.

Cinct is a research project.

Progress is measured by validated architectural milestones, not by the amount of source code produced.

---

# 2. Project Objective

The primary objective of Cinct is:

> Demonstrate that memory safety can be provided as an ABI property without requiring changes to source language semantics.

The reference implementation SHALL demonstrate:

- capability-aware memory access;
- object-based memory model;
- temporal safety;
- spatial safety;
- compatibility with systems programming principles.

---

# 3. Version 1.0 Definition

Cinct v1.0 SHALL provide a complete reference implementation of:

```
Capability Memory ABI
```

The implementation SHALL include:

```
Object Model

Capability Pointer Model

Memory Transaction Model

Runtime Contract

Compiler Lowering

Native Execution
```

---

# 4. Version 1.0 Non-Goals

The following features are explicitly outside the scope of Cinct v1.0.

## 4.1 Garbage Collection

Cinct SHALL NOT implement automatic garbage collection.

Object lifetime remains explicit.

---

## 4.2 Ownership System

Cinct SHALL NOT introduce:

- borrow checking;
- ownership inference;
- lifetime annotations.

Memory safety SHALL NOT depend on source language ownership rules.

---

## 4.3 New Programming Language

Cinct SHALL NOT create a new programming language.

The initial frontend target is C compatibility.

The ABI SHALL remain language-independent.

---

## 4.4 Hardware Capability Dependency

Cinct SHALL NOT require:

- CHERI hardware;
- modified CPUs;
- special instruction sets.

The initial implementation SHALL run on conventional hardware.

---

# 5. Development Phases

---

# Phase 0 — Specification Freeze

## Objective

Define the complete architecture before implementation.

## Deliverables

```
docs/

000-introduction.md

001-philosophy.md

002-architecture.md

003-capability-memory-abi.md

004-object-reference.md

005-runtime.md

006-mir.md

007-lowering.md

008-roadmap.md
```

## Completion Criteria

Phase 0 is complete when:

- terminology is frozen;
- architecture boundaries are defined;
- ABI contracts are documented.

No compiler implementation is required.

---

# Phase 1 — Capability Runtime Prototype

## Objective

Validate the object and capability model.

## Scope

Implementation of:

```
Object Header

Object Allocation

Object Destruction

Capability Pointer

Bounds Validation

Generation Validation
```

## Deliverable

A standalone Zig prototype.

Example:

```zig
object = createObject(size);

pointer = object.reference(offset);

store(pointer, value);

value = load(pointer);
```

---

## Completion Criteria

The prototype SHALL demonstrate:

- valid access succeeds;
- out-of-bounds access traps;
- use-after-free access traps.

---

# Phase 2 — Memory ABI Prototype

## Objective

Validate that capability behavior can be expressed at the ABI boundary.

## Scope

Implement:

```
Memory Transaction

Read

Write

Copy

Fill

Move
```

## Completion Criteria

The same semantic operation SHALL produce:

Native Memory ABI:

```
load
store
```

Capability Memory ABI:

```
resolve

validate

execute
```

---

# Phase 3 — Compiler Infrastructure

## Objective

Build the reference compiler.

## Components

```
Frontend

Semantic Analysis

MIR

Lowering

Backend
```

---

## Design Constraint

The compiler frontend SHALL NOT contain capability logic.

Capability handling SHALL begin only during lowering.

---

# Phase 4 — C Frontend

## Objective

Provide a practical validation target.

## Scope

Implement:

- lexer;
- parser;
- type system;
- C semantics.

---

## Completion Criteria

C programs SHALL compile without requiring source modifications.

---

# Phase 5 — Optimization

## Objective

Evaluate practical performance.

Optimization targets:

```
Metadata Access

Object Resolution

Bounds Checking

Inlining

Fast Paths
```

---

Optimization SHALL NOT modify the ABI contract.

---

# Phase 6 — Research Extensions

The following topics are reserved for future research.

---

## Virtual Objects

Investigate semantic-level object identity.

Example:

```
struct Object

    field Object

    array Object
```

---

## Compressed Capability Representation

Investigate:

- Object ID compression;
- metadata locality;
- pointer encoding.

---

## Hardware Integration

Investigate:

- CHERI;
- tagged memory;
- future CPU support.

---

# 7. Project Completion Criteria

Cinct v1.0 is considered successful when:

## Specification

A complete Capability Memory ABI specification exists.

---

## Implementation

A reference compiler implements the specification.

---

## Validation

Benchmarks demonstrate:

- safety correctness;
- acceptable overhead;
- predictable behavior.

---

# 8. Long-Term Vision

Cinct SHALL remain independent of any single programming language.

Possible future frontends:

```
C

Zig

Other Systems Languages
```

Possible future backends:

```
x86-64

ARM64

RISC-V
```

The long-term goal is a reusable capability memory contract.

---

# 9. Final Principle

The project follows this rule:

> Build the specification that survives implementation changes.

Code will evolve.

Architecture must remain clear.

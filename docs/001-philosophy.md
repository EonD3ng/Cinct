# Cinct Philosophy

**Status:** Draft

**Version:** 0.1

---

# Purpose

This document defines the architectural philosophy of the Cinct project.

Unlike implementation documents, this specification is expected to remain stable throughout the lifetime of the project.

Every architectural decision SHALL be consistent with the principles defined here.

---

# Principle 1 — Memory Safety is an ABI Property

Memory safety SHALL be introduced at the ABI boundary.

Memory safety SHALL NOT require modifications to language semantics.

Memory safety SHALL NOT require compiler-visible ownership systems.

Memory safety SHALL NOT require garbage collection.

Memory safety SHALL NOT require implicit runtime behavior.

The ABI is responsible for enforcing capability-aware memory access.

---

# Principle 2 — Objects Own Capability

Capability metadata belongs to objects.

Pointers do not own capabilities.

Pointers only reference objects.

Therefore,

Object
    ↓
Capability
    ↓
Pointer

rather than

Pointer
    ↓
Capability

The lifetime of capability metadata is identical to the lifetime of its owning object.

---

# Principle 3 — Pointer is not Address

A pointer SHALL NOT be defined as a machine address.

Instead, a pointer is an object reference together with a byte offset.

The translation from object reference to machine address belongs to the ABI layer.

Higher compiler stages SHALL remain unaware of this translation.

---

# Principle 4 — Semantics are ABI-independent

Language semantics SHALL remain identical regardless of the selected Memory ABI.

The semantic meaning of

    *p

does not change.

Only the lowering strategy changes.

Compiler frontends SHALL NOT encode Capability-specific semantics.

---

# Principle 5 — Lowering Owns Capability

Capability SHALL first appear during lowering.

Parser SHALL NOT understand capability.

Semantic analysis SHALL NOT understand capability.

MIR SHALL NOT understand capability.

Optimization SHALL NOT depend on capability.

Capability awareness begins only at the ABI lowering stage.

---

# Principle 6 — Explicit over Implicit

Every memory operation shall be explicit.

Every capability validation shall be explicit.

Every object shall have one owner.

Hidden runtime behavior is prohibited.

Implicit allocation is prohibited.

Implicit garbage collection is prohibited.

Implicit ownership inference is prohibited.

---

# Principle 7 — Runtime Executes Contracts

The runtime does not define semantics.

The runtime executes contracts defined by the ABI specification.

Responsibilities of the runtime include:

* object lifetime tracking
* metadata storage
* capability validation
* trap generation

The runtime SHALL NOT redefine compiler semantics.

---

# Principle 8 — Architecture before Optimization

Architectural correctness has higher priority than performance.

The first implementation SHALL optimize for correctness and transparency.

Optimization is permitted only after architectural correctness has been validated.

---

# Principle 9 — Specification is the Source of Truth

The specification is authoritative.

RFCs modify the specification.

Implementations validate the specification.

Implementations SHALL NOT silently redefine architectural behavior.

---

# Principle 10 — Evidence over Assumption

Architectural decisions shall be supported by experiments whenever practical.

Performance claims require benchmarks.

Complexity claims require measurements.

Speculation SHALL NOT become architecture.

---

# Summary

The Cinct architecture is founded upon three core ideas.

1. Memory Safety belongs to the ABI.

2. Objects own capabilities.

3. Capability begins at ABI lowering.

Everything else follows from these principles.

---

# Project Motto

> Elegant architecture outlives elegant code.
# Cinct

**Status:** Draft

**Version:** 0.1

**Authors:** Cinct Project

---

# Abstract

Cinct is a long-term research project exploring whether memory safety can be expressed as an ABI property rather than a language feature, garbage collector, ownership system, or compiler optimization.

Unlike existing approaches that embed memory safety into language semantics or runtime behavior, Cinct investigates a different hypothesis:

> Memory safety belongs to the Application Binary Interface.

The compiler exists as a reference implementation used to validate this hypothesis.

The specification is the primary artifact of the project.

---

# Vision

Modern memory-safe systems generally choose one of the following approaches:

* Ownership (Rust)
* Garbage Collection (Go, Java)
* Instrumentation (AddressSanitizer)
* Hardware Capabilities (CHERI)

Each approach introduces safety at a different layer of the software stack.

Cinct explores a fifth possibility:

Introduce memory safety exclusively at the ABI boundary.

In this model,

* the language remains unchanged,
* the semantic model remains unchanged,
* optimization remains unchanged,

while memory accesses follow a capability-aware ABI contract.

---

# Project Goal

The goal of Cinct is **not** to design a new programming language.

The goal is **not** to replace C.

The goal is **not** to redesign Zig.

Instead, the project attempts to answer a single research question.

> Can memory safety be implemented entirely as an ABI property?

If the answer is yes, then multiple programming languages may eventually share the same Capability Memory ABI.

---

# Design Philosophy

Cinct follows several fundamental principles.

## Specification First

Every implementation must originate from a written specification.

No implementation detail may become part of the architecture without first being specified.

---

## ABI Before Runtime

Capability metadata belongs to the ABI.

The runtime only executes ABI contracts.

The runtime does not define language semantics.

---

## No Hidden Language Semantics

The language shall not gain new ownership rules.

The language shall not require garbage collection.

The language shall not introduce implicit memory management.

Memory safety must remain external to the language itself.

---

## Explicit Architecture

Every abstraction must have a single owner.

Every concept must have a precise definition.

Every component must have clearly defined responsibilities.

---

# Scope

The first milestone focuses only on validating the Capability Memory ABI.

The following components are intentionally excluded.

* C language extensions
* Garbage collection
* Reference counting
* Escape analysis
* Ownership systems
* Concurrency safety
* Distributed memory
* Hardware capability extensions

These topics may become future research directions.

They are not required to validate the core hypothesis.

---

# Reference Architecture

The Cinct architecture is intentionally layered.

```
                Source Language
                       │
                       ▼
                 Semantic Analysis
                       │
                       ▼
                      MIR
                       │
                       ▼
             Memory Effect Lowering
                       │
                       ▼
         Capability Memory ABI Layer
                       │
                       ▼
               Native Machine Code
```

Only the ABI layer understands capability metadata.

All higher compiler stages remain ABI-independent.

---

# Research Methodology

Cinct follows a specification-driven development process.

```
Research

↓

RFC

↓

Specification

↓

Prototype

↓

Experiment

↓

Evaluation

↓

Revision
```

Experimental results may invalidate previous specifications.

The architecture evolves through evidence rather than assumptions.

---

# Deliverables

The project produces two independent artifacts.

## 1. Specification

A complete Capability Memory ABI specification.

The specification defines:

* object model
* pointer model
* memory effects
* runtime contracts
* lowering rules

The specification is the project's primary deliverable.

---

## 2. Reference Implementation

A compiler used to validate the specification.

The implementation is expected to evolve.

The specification remains the authoritative source.

---

# Non-Goals

Cinct is not intended to become:

* another C dialect
* another memory-safe language
* another garbage-collected runtime
* another ownership system
* another sanitizer

Those approaches solve different problems.

---

# Success Criteria

The project succeeds if it demonstrates that:

* capability metadata can remain outside language semantics;
* memory safety can be enforced through ABI contracts;
* existing compiler architectures require only localized modifications;
* the resulting system remains compatible with explicit systems programming principles.

---

# Project Motto

> Memory Safety belongs to the ABI, not the Language.

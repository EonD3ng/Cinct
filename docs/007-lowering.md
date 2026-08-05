# Cinct ABI Lowering Specification

**Status:** Draft

**Version:** 0.1

**Document Type:** Compiler Lowering Specification


---

# 1. Purpose

This document defines the ABI Lowering layer of the Cinct compiler architecture.

The purpose of lowering is to transform:

```
Semantic Memory Operations

into

Capability Memory ABI Operations
```

without changing program meaning.

---

# 2. Fundamental Principle

The lowering layer is the first compiler component that understands the Capability Memory ABI.

The compiler pipeline is:

```
Frontend

    |

    v

MIR

    |

    v

ABI Lowering

    |

    v

Backend

```

Capability awareness begins only at this boundary.

---

# 3. Responsibilities

The lowering layer SHALL:

- translate MIR memory operations;
- introduce capability validation;
- generate ABI transactions;
- connect compiler operations with runtime contracts.

---

The lowering layer SHALL NOT:

- modify language semantics;
- introduce ownership rules;
- perform garbage collection;
- change program behavior.

---

# 4. Input and Output

Input:

```
MIR
```

Output:

```
Capability-aware Machine Representation
```

Example:

Input:

```
load(ptr)
```

Output:

```
resolve(ptr)

validate(ptr)

memory_load(address)
```

---

# 5. Memory Operation Lowering

Every MIR memory operation SHALL be transformed into a Capability Memory Transaction.

---

## 5.1 Load

MIR:

```
value = load(pointer)
```

Lowered:

```
object = resolve(pointer.object_reference)

validate(object)

address =
    object.base + pointer.offset

value =
    memory_load(address)
```

---

## 5.2 Store

MIR:

```
store(pointer,value)
```

Lowered:

```
object = resolve(pointer.object_reference)

validate(object)

address =
    object.base + pointer.offset

memory_store(address,value)
```

---

# 6. Capability Introduction Point

Capability information SHALL first appear during lowering.

Before lowering:

```
Pointer
```

After lowering:

```
Object Reference

Generation

Bounds

Validation Rules
```

---

# 7. Object Resolution

Object resolution converts:

```
Object Reference
```

into:

```
Object Metadata
```

Example:

```
Object ID

        |

        v

Object Header
```

---

# 8. Validation Sequence

The default validation sequence is:

```
1. Resolve Object

2. Validate Generation

3. Validate Lifetime

4. Validate Offset

5. Perform Memory Operation
```

Implementations MAY optimize this sequence while preserving semantics.

---

# 9. Fast Path

Optimized implementations MAY introduce fast paths.

Example:

```
Known Valid Object

        |

skip redundant validation

        |

memory operation
```

However:

Any removed validation SHALL be proven unnecessary.

---

# 10. Trap Generation

Lowering SHALL define failure paths.

Example:

```
invalid reference

        |

        v

ABI Trap
```

The exact trap mechanism is runtime-specific.

---

# 11. Function Calls

Function calls crossing ABI boundaries SHALL preserve capability semantics.

Example:

Before:

```
call function(pointer)
```

After:

```
call function(capability_pointer)
```

The ABI defines representation.

---

# 12. Stack Objects

Stack objects SHALL follow the same object model.

Example:

```
function stack frame

        |

        v

temporary objects
```

Stack allocation is not exempt from capability validation.

---

# 13. Global Objects

Global objects SHALL have stable object identity.

Example:

```
global variable

        |

        v

ABI Object
```

---

# 14. Foreign Function Interface

FFI behavior is implementation-defined.

Possible strategies:

```
Capability Wrapper

Raw Pointer Conversion

Copy Boundary
```

Unsafe conversions SHALL be explicit.

---

# 15. Debug and Release Modes

The lowering layer may generate different code depending on build mode.

Debug:

```
full validation
```

Release:

```
optimized validation
```

The ABI contract remains unchanged.

---

# 16. Lowering Invariants

## Invariant 1

All memory operations preserve source semantics.

---

## Invariant 2

Capability handling begins only after MIR.

---

## Invariant 3

Every memory access follows ABI rules.

---

## Invariant 4

Runtime interaction occurs through ABI contracts.

---

# 17. Example Transformation

Source:

```c
*p = value;
```

Frontend:

```
store(pointer,value)
```

MIR:

```
store(pointer,value)
```

Lowering:

```
object =
    resolve(pointer.reference)

validate_generation(object)

validate_bounds(object,pointer.offset)

store(object.address + offset,value)
```

Backend:

```
machine instructions
```

---

# 18. Design Benefits

This architecture provides:

## Language Independence

The same ABI may support:

```
C

Zig

Other languages
```

---

## Compiler Simplicity

Frontends remain unchanged.

---

## Runtime Simplicity

Runtime follows explicit contracts.

---

## Safety Isolation

Memory safety logic exists in one defined layer.

---

# 19. Summary

The ABI Lowering layer is the bridge between:

```
Program Meaning

and

Safe Memory Execution
```

The complete Cinct architecture is:

```
Source Language

        |

        v

Frontend

        |

        v

MIR

        |

        v

ABI Lowering

        |

        v

Capability Memory ABI

        |

        v

Runtime

        |

        v

Hardware
```

The lowering layer is where memory safety becomes real.

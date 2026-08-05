# Object Reference Specification

**Status:** Draft

**Version:** 0.1

**Document Type:** Core Memory Model Specification

---

# 1. Purpose

This document defines the Object Reference model used by the Cinct Capability Memory ABI.

The Object Reference model defines:

- how objects are identified;
- how memory references are represented;
- how pointer operations are interpreted;
- how lifetime validity is maintained.

The Object Reference model is the foundation of capability-based memory safety.

---

# 2. Design Principle

The fundamental design principle is:

> A pointer references an object. A pointer does not represent an address.

Traditional memory models:

```
Pointer

=

Machine Address
```

Cinct memory model:

```
Pointer

=

Object Reference + Offset
```

---

# 3. Object Model

All capability-managed memory is organized as Objects.

An Object consists of:

```
+-----------------------+
| Object Header         |
+-----------------------+
|                       |
| Payload               |
|                       |
+-----------------------+
```

The Object Header is owned by the ABI.

The Payload is owned by the program.

---

# 4. Object Identity

Every Object SHALL have a unique identity during its lifetime.

The identity is represented by:

```
Object Identifier
```

An Object Identifier SHALL be unique among all currently valid objects.

---

# 5. Object Reference

An Object Reference identifies a specific Object.

Conceptually:

```
Object Reference

{
    Object ID
    Generation
}
```

The exact representation is implementation-defined.

The semantic meaning is fixed by this specification.

---

# 6. Generation Identifier

Generation provides temporal safety.

When an object is created:

```
generation = N
```

When the object is destroyed:

```
generation changes
```

Any reference containing the previous generation becomes invalid.

---

# 7. Pointer Representation

A Cinct pointer SHALL conceptually contain:

```
+----------------+
| Object Ref     |
+----------------+
| Offset         |
+----------------+
```

The pointer does not contain:

- machine address;
- allocation location;
- raw memory ownership.

---

# 8. Pointer Resolution

Pointer resolution occurs only inside the ABI layer.

The process is:

```
Pointer

   |

   v

Object Reference Lookup

   |

   v

Generation Validation

   |

   v

Object Location Resolution

   |

   v

Offset Calculation

   |

   v

Machine Address
```

---

# 9. Pointer Arithmetic

Pointer arithmetic operates on Offset.

Example:

Initial pointer:

```
(Object A, Offset 16)
```

Adding 8 bytes:

```
(Object A, Offset 24)
```

The Object Reference remains unchanged.

---

# 10. Arithmetic Restrictions

Pointer arithmetic SHALL NOT:

- change Object Reference;
- create arbitrary Objects;
- bypass validation.

Example:

Invalid:

```
(Object A, Offset 16)

+

different Object ID
```

---

# 11. Object Boundary Rules

An Object defines its own memory boundary.

A pointer SHALL NOT access memory outside its Object.

Example:

```
Object A

+----------------+
| Payload        |
+----------------+

valid:

offset 0..size-1


invalid:

offset >= size
```

---

# 12. Subobjects

Cinct supports logical subobjects.

Example:

```
struct Point
{
    x;
    y;
}
```

may be represented as:

```
Object

+----------------+
| x              |
| y              |
+----------------+
```

The ABI treats field access as offset calculation.

---

# 13. Why Not Fat Pointer?

Traditional fat pointer:

```
+-----------+
| Address   |
+-----------+
| Length    |
+-----------+
```

Cinct does not use this model.

Reasons:

1. Metadata duplication.

2. Difficult sharing.

3. Pointer size inflation.

4. Capability ownership ambiguity.

Instead:

```
Pointer

=

Reference + Offset
```

and metadata remains with the Object.

---

# 14. Why Not Garbage Collection?

The Object Reference model does not require GC.

Object lifetime remains explicit.

The ABI only validates:

```
Is this reference valid?
```

It does not answer:

```
When should this object be destroyed?
```

---

# 15. Object Lifetime

An Object follows this state model:

```
ALLOCATED

     |

     v

LIVE

     |

     v

DESTROYED
```

Only LIVE objects may be accessed.

---

# 16. Destroy Operation

Destroying an Object SHALL:

1. mark the object invalid;
2. invalidate existing references;
3. release associated resources.

---

# 17. Use After Free Detection

Example:

Object:

```
ID = 100
Generation = 5
```

Pointer:

```
(100,5)
```

After destruction:

```
ID = 100
Generation = 6
```

Old pointer:

```
(100,5)
```

fails validation.

---

# 18. Object Movement

The Object Reference model allows object relocation.

Example:

Before:

```
Object ID 10

Address:
0x1000
```

After movement:

```
Object ID 10

Address:
0x9000
```

The reference remains:

```
Object ID 10
```

Therefore:

Pointers remain valid.

---

# 19. Benefits

The Object Reference model provides:

## Spatial Safety

Because:

```
Object boundary + Offset validation
```

defines valid memory range.

---

## Temporal Safety

Because:

```
Object Identity + Generation
```

defines lifetime validity.

---

## Relocation Freedom

Because:

```
Reference != Address
```

objects may move.

---

# 20. Implementation Independence

The following details remain implementation-defined:

- Object ID size;
- Generation size;
- Metadata layout;
- Lookup strategy.

Possible implementations:

```
Hash Table

Array Table

Memory Arena

Compressed Metadata
```

---

# 21. Fundamental Invariants

## Invariant 1

A pointer always references exactly one Object.

---

## Invariant 2

An Object owns its capability metadata.

---

## Invariant 3

A pointer cannot outlive object validity.

---

## Invariant 4

Pointer arithmetic modifies only Offset.

---

## Invariant 5

Address resolution happens only inside ABI implementation.

---

# 22. Summary

The Cinct Object Reference model replaces:

```
Address-based memory
```

with:

```
Object-based memory
```

The central abstraction is:

```
Capability Pointer

=

Object Reference

+

Offset
```

This design allows memory safety to exist at the ABI layer while preserving explicit systems programming semantics.

const std = @import("std");

// docs 005 §12 — ABI contract violations surfaced as Traps
pub const Trap = error{
    InvalidRef, // Object Reference not found in table (docs 003 §11)
    GenerationMismatch, // stale reference after destroy (docs 004 §17)
    OutOfBounds, // offset + access_size exceeds object size (docs 003 §15)
    AlreadyDead, // object state == Destroyed (docs 004 §15)
    Misaligned, // offset not aligned to the accessed type (docs 003 §15)
    ZeroSized, // object payload size is zero (docs 005 §5)
};

const std = @import("std");

// docs 003 §11 — Object Reference: { Object ID, Generation }, no machine address
pub const CapObjRef = struct {
    id: usize,
    generation: u32,
};

// docs 003 §10 — Capability Pointer = (Object Reference, Offset)
pub const CapPtr = struct {
    obj_ref: CapObjRef,
    offset: usize,

    // docs 004 §9 — pointer arithmetic: only Offset changes, Object Reference stays fixed
    pub fn add(self: CapPtr, bytes: usize) CapPtr {
        return .{ .obj_ref = self.obj_ref, .offset = self.offset + bytes };
    }
};

const std = @import("std");
const obj = @import("object.zig");
const ref = @import("reference.zig");
const Trap = @import("trap.zig").Trap;

// Capability Memory ABI — execution layer (docs 003 §14, 005 §11)
// A memory transaction: resolve -> gen -> life -> bounds -> address -> execute.
// Free functions: the ABI is a set of operations, not an object.

// docs 003 §14 — Resolve + Validate, returns the calculated address or a Trap
fn resolve(table: *obj.CapObjTable, ptr: ref.CapPtr, comptime T: type) Trap![*]u8 {
    const cap_obj = table.getCapObj(ptr.obj_ref.id) orelse return Trap.InvalidRef;

    if (cap_obj.generation != ptr.obj_ref.generation) return Trap.GenerationMismatch;
    if (cap_obj.state != .Live) return Trap.AlreadyDead;
    if (ptr.offset + @sizeOf(T) > cap_obj.size) return Trap.OutOfBounds;
    if (ptr.offset % @alignOf(T) != 0) return Trap.Misaligned;

    return cap_obj.base + ptr.offset;
}

// docs 005 §11 — load
pub fn read(table: *obj.CapObjTable, ptr: ref.CapPtr, comptime T: type) Trap!T {
    const p = try resolve(table, ptr, T);
    return @as(*T, @ptrCast(@alignCast(p))).*;
}

// docs 005 §11 — store
pub fn write(table: *obj.CapObjTable, ptr: ref.CapPtr, comptime T: type, value: T) Trap!void {
    const p = try resolve(table, ptr, T);
    @as(*T, @ptrCast(@alignCast(p))).* = value;
}

const std = @import("std");
const ref = @import("reference.zig");
const Trap = @import("trap.zig").Trap;
const Allocator = std.mem.Allocator;

// docs 004 §15 — Object lifetime states
pub const ObjectState = enum { Live, Destroyed };

// docs 003 §6/§7 — Object = Header (capability metadata) + Payload (base)
pub const CapObj = struct {
    id: usize,
    size: usize,
    generation: u32,
    state: ObjectState,
    base: [*]u8,
};

// docs 005 §7 — Object Table (runtime-managed metadata)
pub const CapObjTable = struct {
    const Self = @This();

    allocator: Allocator,
    map: std.hash_map.AutoHashMap(usize, CapObj),
    next_id: usize,

    pub fn init(allocator: Allocator) Self {
        return .{
            .allocator = allocator,
            .map = std.hash_map.AutoHashMap(usize, CapObj).init(allocator),
            .next_id = 0,
        };
    }

    pub fn deinit(self: *Self) void {
        self.map.deinit();
    }

    // docs 005 §5 — allocate: create object, register in table, return Object Reference
    pub fn createCapObjRef(self: *Self, base: [*]u8, size: usize) !ref.CapObjRef {
        if (size == 0) return Trap.ZeroSized;
        const id = self.next_id;
        self.next_id += 1;

        const obj: CapObj = .{
            .id = id,
            .size = size,
            .generation = 0,
            .state = .Live,
            .base = base,
        };

        try self.map.put(id, obj);

        return .{ .id = id, .generation = 0 };
    }

    // docs 004 §16 — destroy: mark Dead, bump generation so old refs fail
    // Memory deallocation is the caller's responsibility (defer free), not the ABI's.
    pub fn destroyCapObjRef(self: *Self, obj_ref: ref.CapObjRef) Trap!void {
        const obj = self.map.getPtr(obj_ref.id) orelse return Trap.InvalidRef;
        if (obj.state != .Live) return Trap.AlreadyDead;

        obj.state = .Destroyed;
        obj.generation += 1;
    }

    // docs 003 §11 — resolve Object Reference (by id) to its Object
    pub fn getCapObj(self: *Self, id: usize) ?*CapObj {
        return self.map.getPtr(id);
    }
};

const std = @import("std");
const obj = @import("object.zig");
const ref = @import("reference.zig");
const mem = @import("memory.zig");
const Trap = @import("trap.zig").Trap;

pub fn main(init: std.process.Init) !void {
    _ = init;

    const allocator = std.heap.page_allocator;

    var table = obj.CapObjTable.init(allocator);
    defer table.deinit();

    const size: usize = 128;
    const raw_ptr = try allocator.alloc(u8, size);
    defer allocator.free(raw_ptr);

    const obj_ref = try table.createCapObjRef(raw_ptr.ptr, size);
    const cap_ptr: ref.CapPtr = .{ .obj_ref = obj_ref, .offset = 0 };

    try mem.write(&table, cap_ptr, u128, ~@as(u128, 0));
    const value = try mem.read(&table, cap_ptr, u128);

    std.debug.print("Value read from memory: {}\n", .{value});
}

test "OutOfBounds" {
    var table = obj.CapObjTable.init(std.testing.allocator);
    defer table.deinit();

    const size: usize = 4;
    const raw_ptr = try std.testing.allocator.alloc(u8, size);
    defer std.testing.allocator.free(raw_ptr);

    const obj_ref = try table.createCapObjRef(raw_ptr.ptr, size);
    const cap_ptr: ref.CapPtr = .{ .obj_ref = obj_ref, .offset = 0 };

    // offset=1, u32 covers [1..5), exceeds size 4 -> OutOfBounds
    const bad_ptr = cap_ptr.add(1);
    const err1 = mem.write(&table, bad_ptr, u32, @as(u32, 0x1234)) catch |e| e;
    try std.testing.expect(err1 == Trap.OutOfBounds);

    const err2 = mem.read(&table, cap_ptr, u64) catch |e| e;
    try std.testing.expect(err2 == Trap.OutOfBounds);
}

test "GenerationMismatch" {
    var table = obj.CapObjTable.init(std.testing.allocator);
    defer table.deinit();

    const size: usize = 8;
    const raw_ptr = try std.testing.allocator.alloc(u8, size);
    defer std.testing.allocator.free(raw_ptr);

    const obj_ref = try table.createCapObjRef(raw_ptr.ptr, size);
    const cap_ptr: ref.CapPtr = .{ .obj_ref = obj_ref, .offset = 0 };

    try mem.write(&table, cap_ptr, u64, 999);

    try table.destroyCapObjRef(obj_ref);

    const err = mem.read(&table, cap_ptr, u64) catch |e| e;
    try std.testing.expect(err == Trap.GenerationMismatch);
}

test "AlreadyDead" {
    var table = obj.CapObjTable.init(std.testing.allocator);
    defer table.deinit();

    const raw_ptr = try std.testing.allocator.alloc(u8, 8);
    defer std.testing.allocator.free(raw_ptr);

    const obj_ref = try table.createCapObjRef(raw_ptr.ptr, 8);

    try table.destroyCapObjRef(obj_ref);
    const err = table.destroyCapObjRef(obj_ref) catch |e| e;
    try std.testing.expect(err == Trap.AlreadyDead);
}

test "InvalidRef" {
    var table = obj.CapObjTable.init(std.testing.allocator);
    defer table.deinit();

    const fake_cap: ref.CapPtr = .{
        .obj_ref = .{ .id = 9999, .generation = 0 },
        .offset = 0,
    };

    const err = mem.read(&table, fake_cap, u32) catch |e| e;
    try std.testing.expect(err == Trap.InvalidRef);
}

test "Misaligned" {
    var table = obj.CapObjTable.init(std.testing.allocator);
    defer table.deinit();

    const raw_ptr = try std.testing.allocator.alloc(u8, 8);
    defer std.testing.allocator.free(raw_ptr);

    const obj_ref = try table.createCapObjRef(raw_ptr.ptr, 8);
    const cap_ptr: ref.CapPtr = .{ .obj_ref = obj_ref, .offset = 1 };

    const err = mem.read(&table, cap_ptr, u32) catch |e| e;
    try std.testing.expect(err == Trap.Misaligned);
}

test "ZeroSized" {
    var table = obj.CapObjTable.init(std.testing.allocator);
    defer table.deinit();

    const raw_ptr = try std.testing.allocator.alloc(u8, 1);
    defer std.testing.allocator.free(raw_ptr);

    const err = table.createCapObjRef(raw_ptr.ptr, 0) catch |e| e;
    try std.testing.expect(err == Trap.ZeroSized);
}

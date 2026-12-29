pub const main = util.dayMain;
pub const name = "day2";

fn getOffset(char: u8) usize {
    inline for ("roygbv", 0..) |c, i| {
        if (char == c) return i;
    } else unreachable;
}

pub fn part1(input: []const u8, ctx: PuzzleContext) u128 {
    _ = ctx;

    var curr_char: u8 = 'r';
    var total: u128 = 0;
    for (input) |c| {
        // std.debug.print("{c}->{c}: ", .{curr_char, c});
        const start = getOffset(curr_char);
        const end = getOffset(c);
        curr_char = c;

        if (end > start) {
            total += end - start;
        } else {
            total += (end + 6) - start;
        }
        // std.debug.print("{}\n", .{total});
    }
    return total;
}

test part1 {
    try expectEqual(16, part1("obbvb", .{}));
    try expectEqual(11, part1("roygbv", .{}));
    try expectEqual(30, part1("vbgyor", .{}));
    try expectEqual(35, part1("vvvvvv", .{}));
}

pub fn part2(input: []const u8, ctx: PuzzleContext) u128 {
    // presorted to "optimal" order
    const pattern = "rvbgyo";

    var counter: std.AutoHashMapUnmanaged(u8, u32) = .empty;
    defer counter.deinit(ctx.gpa);
    counter.ensureTotalCapacity(ctx.gpa, pattern.len) catch @panic("OOM");

    for (pattern) |c| counter.putAssumeCapacityNoClobber(c, 0);
    for (input) |c| counter.getPtr(c).?.* += 1;

    // could calculate it from this, but choosing to be lazy

    var sorted_input = std.ArrayList(u8).initCapacity(ctx.gpa, input.len) catch @panic("OOM");
    defer sorted_input.deinit(ctx.gpa);
    for (pattern) |c| sorted_input.appendNTimesAssumeCapacity(c, counter.get(c).?);

    return part1(sorted_input.items, ctx);
}

test part2 {
    const ctx: PuzzleContext = .{ .gpa = std.testing.allocator };
    try expectEqual(32, part2("rybryb", ctx));
    try expectEqual(33, part2("vrvbvg", ctx));
    try expectEqual(55, part2("groovyyoyo", ctx));
    try expectEqual(103, part2("roygbvroygbvroygbv", ctx));
}

const std = @import("std");
const util = @import("util.zig");

const PuzzleContext = util.PuzzleContext;
const expectEqual = std.testing.expectEqual;

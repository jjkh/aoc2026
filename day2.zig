pub const main = util.day_main;
pub const name = "day2";

fn getOffset(char: u8) usize {
    inline for ("roygbv", 0..) |c, i| {
        if (char == c) return i;
    } else unreachable;
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) u128 {
    _ = gpa;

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
    const gpa = std.testing.allocator;
    try expectEqual(16, part1(gpa, "obbvb"));
    try expectEqual(11, part1(gpa, "roygbv"));
    try expectEqual(30, part1(gpa, "vbgyor"));
    try expectEqual(35, part1(gpa, "vvvvvv"));
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) u128 {
    // presorted to "optimal" order
    const pattern = "rvbgyo";

    var counter: std.AutoHashMapUnmanaged(u8, u32) = .empty;
    defer counter.deinit(gpa);
    counter.ensureTotalCapacity(gpa, pattern.len) catch @panic("OOM");

    for (pattern) |c| counter.putAssumeCapacityNoClobber(c, 0);
    for (input) |c| counter.getPtr(c).?.* += 1;

    // could calculate it from this, but choosing to be lazy

    var sorted_input = std.ArrayList(u8).initCapacity(gpa, input.len) catch @panic("OOM");
    defer sorted_input.deinit(gpa);
    for (pattern) |c| sorted_input.appendNTimesAssumeCapacity(c, counter.get(c).?);

    return part1(gpa, sorted_input.items);
}

test part2 {
    const gpa = std.testing.allocator;
    try expectEqual(32, part2(gpa, "rybryb"));
    try expectEqual(33, part2(gpa, "vrvbvg"));
    try expectEqual(55, part2(gpa, "groovyyoyo"));
    try expectEqual(103, part2(gpa, "roygbvroygbvroygbv"));
}

const std = @import("std");
const util = @import("util.zig");

const expectEqual = std.testing.expectEqual;

pub const main = @import("util.zig").day_main;
pub const name = "day1";

const sample_input =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

const Map = std.array_hash_map.Auto(u16, u16);

fn countItems(gpa: std.mem.Allocator, input: []const u8) Map {
    var map: std.array_hash_map.Auto(u16, u16) = .empty;
    var it = std.mem.tokenizeAny(u8, input, "\r\n");
    while (it.next()) |id_str| {
        const id = std.fmt.parseInt(u16, id_str, 10) catch unreachable;
        const gop = map.getOrPut(gpa, id) catch @panic("OOM");
        if (gop.found_existing)
            gop.value_ptr.* += 1
        else
            gop.value_ptr.* = 1;
    }

    map.sortUnstable(struct {
        vals: []const u16,
        pub fn lessThan(ctx: @This(), a_idx: usize, b_idx: usize) bool {
            return ctx.vals[a_idx] < ctx.vals[b_idx];
        }
    }{ .vals = map.values() });

    return map;
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) u128 {
    var map = countItems(gpa, input);
    defer map.deinit(gpa);

    const keys = map.keys();
    const max = keys.len - 1;
    return @as(u128, keys[max]) * keys[max - 1] * keys[max - 2];
}

test part1 {
    try std.testing.expectEqual(186276, part1(std.testing.allocator, sample_input));
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) u128 {
    var map = countItems(gpa, input);
    defer map.deinit(gpa);

    const keys = map.keys();
    return @as(u128, keys[0]) * keys[1] * keys[2];
}

test part2 {
    try std.testing.expectEqual(193050, part2(std.testing.allocator, sample_input));
}

const std = @import("std");

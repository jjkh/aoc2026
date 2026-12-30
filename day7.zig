pub const main = util.dayMain;
pub const name = "day7";

const sample_input =
    \\A is at 10606,13707
    \\B is +17,-161 from A
    \\C is -91,+60 from D
    \\E is at 10379,13888
    \\G is +0,-0 from H
    \\SHOVEL is between F and C
    \\F is at 9960,13817
    \\D is between E and B
;

const LocationInstruction = union(enum) {
    at: Point,
    from: struct { location: []const u8, offset: Point },
    between: struct { loc_a: []const u8, loc_b: []const u8 },
};

const InstructionMap = std.array_hash_map.String(LocationInstruction);

fn parseInstruction(instr: []const u8) LocationInstruction {
    var it = std.mem.splitScalar(u8, instr, ' ');
    defer std.debug.assert(it.next() == null);

    const cmd_or_pt = it.next().?;
    if (std.mem.eql(u8, "at", cmd_or_pt)) {
        return .{ .at = Point.parse(it.next().?) };
    } else if (std.mem.eql(u8, "between", cmd_or_pt)) {
        const loc_a = it.next().?;
        std.debug.assert(std.mem.eql(u8, "and", it.next().?));
        return .{ .between = .{ .loc_a = loc_a, .loc_b = it.next().? } };
    } else {
        const offset = Point.parse(cmd_or_pt);
        std.debug.assert(std.mem.eql(u8, "from", it.next().?));
        return .{ .from = .{ .location = it.next().?, .offset = offset } };
    }
}

fn parseInstructions(gpa: std.mem.Allocator, input: []const u8) error{OutOfMemory}!InstructionMap {
    var map: InstructionMap = .empty;
    errdefer map.deinit(gpa);

    var line_it = std.mem.tokenizeAny(u8, input, "\r\n");
    while (line_it.next()) |line| {
        const location, const instr = std.mem.cut(u8, line, " is ").?;
        try map.put(gpa, location, parseInstruction(instr));
    }

    return map;
}

test parseInstructions {
    const gpa = std.testing.allocator;
    var map = try parseInstructions(gpa, sample_input);
    defer map.deinit(gpa);

    try expectEqualDeep(LocationInstruction{ .at = .{ .x = 10606, .y = 13707 } }, map.get("A"));
    try expectEqualDeep(LocationInstruction{ .between = .{ .loc_a = "E", .loc_b = "B" } }, map.get("D"));
    try expectEqualDeep(LocationInstruction{
        .from = .{ .location = "A", .offset = .{ .x = 17, .y = -161 } },
    }, map.get("B"));
}

fn resolveLocation(location: []const u8, map: InstructionMap) Point {
    const instr = map.getPtr(location).?;
    const point = switch (instr.*) {
        .at => |x| return x, // no need to update map
        .from => |x| resolveLocation(x.location, map).add(x.offset),
        .between => |x| Point.bisect(resolveLocation(x.loc_a, map), resolveLocation(x.loc_b, map)),
    };
    instr.* = .{ .at = point };
    return point;
}

test resolveLocation {
    const gpa = std.testing.allocator;
    var map: InstructionMap = try .init(
        gpa,
        &.{
            "ABC",
            "DEF",
            "GHI",
        },
        &.{
            .{ .at = .{ .x = 10, .y = 20 } },
            .{ .from = .{ .location = "ABC", .offset = .{ .x = 6, .y = -2 } } },
            .{ .between = .{ .loc_a = "ABC", .loc_b = "DEF" } },
        },
    );
    defer map.deinit(gpa);

    try expectEqual(Point{ .x = 13, .y = 19 }, resolveLocation("GHI", map));
    try expectEqual(LocationInstruction{ .at = .{ .x = 16, .y = 18 } }, map.get("DEF"));
    try expectEqual(LocationInstruction{ .at = .{ .x = 13, .y = 19 } }, map.get("GHI"));
}

pub fn part1(input: []const u8, ctx: PuzzleContext) void {
    var map = parseInstructions(ctx.gpa, input) catch @panic("OOM");
    defer map.deinit(ctx.gpa);

    ctx.print("{f}", .{resolveLocation("SHOVEL", map)});
}

test part1 {
    var ctx: PuzzleContext = .{ .gpa = std.testing.allocator };
    try expectOutput("10185,13797", part1, sample_input, &ctx);
}

const std = @import("std");
const util = @import("util.zig");

const PuzzleContext = util.PuzzleContext;
const Point = util.Point;
const expectEqual = std.testing.expectEqual;
const expectEqualDeep = std.testing.expectEqualDeep;
const expectOutput = util.testing.expectOutput;

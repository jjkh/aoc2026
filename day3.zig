pub const main = util.dayMain;
pub const name = "day3";

fn parseInput(gpa: std.mem.Allocator, input: []const u8) ![]const []const u8 {
    var it = std.mem.tokenizeAny(u8, input, "\r\n");

    var map: std.ArrayList([]const u8) = try .initCapacity(gpa, (input.len + 1) / (it.peek().?.len + 1));
    defer map.deinit(gpa);

    while (it.next()) |line|
        map.appendAssumeCapacity(line);
    return try map.toOwnedSlice(gpa);
}

fn countSquares(map: []const []const u8, allow_rotation: enum { no_rotate, rotate }) u128 {
    const width = map[0].len;
    const height = map.len;

    var squares: u128 = 0;
    for (0..width * (height - 1)) |i| {
        const x = i % height;
        const y = i / height;

        if (map[y][x] == '#') {
            for (1..@min(height - y, width - x)) |size| {
                const max_rot = if (allow_rotation == .no_rotate) 1 else height - size - y;
                for (0..@min(max_rot, x + 1)) |rot| {
                    if (map[y + rot][x + size] == '#' and
                        map[y + size + rot][x + size - rot] == '#' and
                        map[y + size][x - rot] == '#')
                    {
                        squares += 1;
                    }
                }
            }
        }
    }
    return squares;
}

pub fn part1(input: []const u8, ctx: PuzzleContext) u128 {
    const map = parseInput(ctx.gpa, input) catch @panic("OOM");
    defer ctx.gpa.free(map);

    return countSquares(map, .no_rotate);
}

pub fn part2(input: []const u8, ctx: PuzzleContext) u128 {
    const map = parseInput(ctx.gpa, input) catch @panic("OOM");
    defer ctx.gpa.free(map);

    return countSquares(map, .rotate);
}

test part1 {
    const ctx: PuzzleContext = .{ .gpa = std.testing.allocator };

    // one square
    try expectEqual(1, part1(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    , ctx));
    try expectEqual(1, part1(
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    , ctx));
    try expectEqual(1, part1(
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    , ctx));
    try expectEqual(1, part1(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    , ctx));

    // two squares
    try expectEqual(2, part1(
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    , ctx));
    try expectEqual(2, part1(
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    , ctx));
    try expectEqual(2, part1(
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    , ctx));
    try expectEqual(2, part1(
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    , ctx));
    try expectEqual(2, part1(
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    , ctx));

    // others
    try expectEqual(5, part1(
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    , ctx));

    try expectEqual(30, part1(
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    , ctx));
}

test part2 {
    const ctx: PuzzleContext = .{ .gpa = std.testing.allocator };

    try expectEqual(1, part2(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    , ctx));
    try expectEqual(1, part2(
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    , ctx));
    try expectEqual(1, part2(
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    , ctx));
    try expectEqual(1, part2(
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    , ctx));
    try expectEqual(6, part2(
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    , ctx));
    try expectEqual(6, part2(
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    , ctx));
    try expectEqual(5, part2(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    , ctx));
    try expectEqual(196, part2(
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    , ctx));
}

const std = @import("std");
const util = @import("util.zig");

const PuzzleContext = util.PuzzleContext;
const expectEqual = std.testing.expectEqual;

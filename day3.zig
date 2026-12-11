pub const main = util.day_main;
pub const name = "day3";

fn parseInput(gpa: std.mem.Allocator, input: []const u8) ![]const []const u8 {
    var it = std.mem.tokenizeAny(u8, input, "\r\n");

    var map: std.ArrayList([]const u8) = try .initCapacity(gpa, (input.len + 1) / (it.peek().?.len + 1));
    defer map.deinit(gpa);

    while (it.next()) |line|
        map.appendAssumeCapacity(line);
    return try map.toOwnedSlice(gpa);
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) u128 {
    const map = parseInput(gpa, input) catch @panic("OOM");
    defer gpa.free(map);

    const width = map[0].len;
    const height = map.len;

    var squares: u128 = 0;
    for (0..width * (height - 1)) |i| {
        const x = i % height;
        const y = i / height;

        if (map[y][x] == '#') {
            for (1..@min(height - y, width - x)) |j| {
                if (map[y][x + j] == '#' and map[y + j][x + j] == '#' and map[y + j][x] == '#') {
                    squares += 1;
                }
            }
        }
    }
    return squares;
}

test part1 {
    const gpa = std.testing.allocator;

    // one square
    try expectEqual(1, part1(gpa,
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));
    try expectEqual(1, part1(gpa,
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    ));
    try expectEqual(1, part1(gpa,
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    ));
    try expectEqual(1, part1(gpa,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));

    // two squares
    try expectEqual(2, part1(gpa,
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ));
    try expectEqual(2, part1(gpa,
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ));
    try expectEqual(2, part1(gpa,
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    ));
    try expectEqual(2, part1(gpa,
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ));
    try expectEqual(2, part1(gpa,
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    ));

    // others
    try expectEqual(5, part1(gpa,
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ));

    try expectEqual(30, part1(gpa,
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ));
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) u128 {
    const map = parseInput(gpa, input) catch @panic("OOM");
    defer gpa.free(map);

    const width = map[0].len;
    const height = map.len;

    // i'm sure there's a smarter way to do this, but i'm too tired to think of it
    const Point = struct {
        x: u32,
        y: u32,
        pub fn init(x: usize, y: usize) @This() {
            return .{ .x = @intCast(x), .y = @intCast(y) };
        }
        pub fn lessThan(ctx: void, a: @This(), b: @This()) bool {
            _ = ctx;
            if (a.x < b.x) return true;
            if (a.x > b.x) return false;
            if (a.y < b.y) return true;
            return false;
        }
    };
    const Square = struct {
        pts: [4]Point,

        pub fn init(p1: Point, p2: Point, p3: Point, p4: Point) @This() {
            var sq: @This() = .{ .pts = .{ p1, p2, p3, p4 } };
            std.mem.sortUnstable(Point, &sq.pts, {}, Point.lessThan);
            return sq;
        }
    };

    var squares: std.array_hash_map.Auto(Square, void) = .empty;
    defer squares.deinit(gpa);

    for (0..width * (height - 1)) |i| {
        const x = i % height;
        const y = i / height;

        if (map[y][x] == '#') {
            for (0..height - y) |o1| {
                if (o1 > x) break;

                for (0..height - o1 - y) |o2| {
                    if (width <= x + o2) break;
                    if (x + o2 < o1) continue;
                    if (o1 == 0 and o2 == 0) continue;

                    if (map[y + o1][x + o2] == '#' and
                        map[y + o2][x - o1] == '#' and
                        map[y + o1 + o2][x + o2 - o1] == '#')
                    {
                        squares.put(gpa, .init(
                            .init(x, y),
                            .init(x + o2, y + o1),
                            .init(x - o1, y + o2),
                            .init(x + o2 - o1, y + o1 + o2),
                        ), {}) catch @panic("OOM");
                    }
                }
            }
        }
    }
    return squares.count();
}

test part2 {
    const gpa = std.testing.allocator;

    try expectEqual(1, part2(gpa,
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));

    // o1 = 3, o2 = 1
    // 1, 0 (origin)
    // 4, 1 (x+o1, y+o2)
    // 0, 3 (x-o2, y+o1)
    // 3, 4 (x+o1-o2, y+o1+o2)
    try expectEqual(1, part2(gpa,
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ));

    // o1 = o2 = 2
    // 2, 0 (origin)
    // 4, 2 (x+o, y+o)
    // 0, 2 (x-o, y+o)
    // 2, 4 (x+o-o, y+o+o)
    try expectEqual(1, part2(gpa,
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    ));

    // o1 = 2, o2 = 4
    // 4, 0 (origin)
    // 6, 4 (x+o1, y+o2)
    // 0, 2 (x-o2, y+o1)
    // 2, 6 (x+o1-o2, y+o1+o2)
    try expectEqual(1, part2(gpa,
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    ));
    try expectEqual(6, part2(gpa,
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ));
    try expectEqual(6, part2(gpa,
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    ));
    try expectEqual(5, part2(gpa,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));
    try expectEqual(196, part2(gpa,
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ));
}

const std = @import("std");
const util = @import("util.zig");

const expectEqual = std.testing.expectEqual;

pub const main = util.day_main;
pub const name = "day3";

pub fn part1(gpa: std.mem.Allocator, input: []const u8) u128 {
    var it = std.mem.tokenizeAny(u8, input, "\r\n");
    const width = it.peek().?.len;

    var map_list = std.ArrayList([]const u8).initCapacity(gpa, input.len / (width + 1)) catch @panic("OOM");
    defer map_list.deinit(gpa);

    while (it.next()) |line| map_list.appendAssumeCapacity(line);
    const map = map_list.items;
    const height = map.len;

    var squares: u128 = 0;
    for (0..width * (height - 1)) |i| {
        const x = i % height;
        const y = i / height;

        if (map[y][x] == '#') {
            for (1..@min(height - y, width - x)) |j| {
                if (map[y + j][x] == '#' and map[y][x + j] == '#' and map[y + j][x + j] == '#') {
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

// pub fn part2(gpa: std.mem.Allocator, input: []const u8) u128 {
//     _ = input; // autofix
//     return 0;
// }

// test part2 {
//    const gpa = std.testing.allocator;
//    try expectEqual(0, part2(gpa, sample_input));
// }

const std = @import("std");
const util = @import("util.zig");

const expectEqual = std.testing.expectEqual;

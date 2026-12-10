//! Collection of common utilities across days.
//! Hopefully this grows.

pub fn day_main(init: std.process.Init) !void {
    const arena = init.arena;
    _ = arena; // autofix
    const root = @import("root");
    const input = @embedFile("inputs/" ++ root.name ++ ".inp");

    std.debug.print("part1: {}\n", .{root.part1(init.gpa, input)});
    if (@hasDecl(root, "part2")) {
        std.debug.print("part2: {}\n", .{root.part2(init.gpa, input)});
    } else {
        std.log.warn("part2() missing", .{});
    }
}

const std = @import("std");

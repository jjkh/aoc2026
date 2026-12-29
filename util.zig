//! Collection of common utilities across days.
//! Hopefully this grows.

// any field can be left undefined if not required by the specific day/part
pub const PuzzleContext = struct {
    gpa: std.mem.Allocator = undefined,
    out_writer: *std.Io.Writer = undefined,
    sample: bool = true,
};

pub const testing = struct {
    var alloc = std.testing.allocator;
    var alloc_writer: std.Io.Writer.Allocating = .init(std.testing.allocator);

    pub fn writer() std.Io.Writer.Allocating {
        alloc_writer.clearRetainingCapacity();
        return alloc_writer;
    }
};

pub fn dayMain(init: std.process.Init) !void {
    const root = @import("root");
    const input = @embedFile("inputs/" ++ root.name ++ ".inp");

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    const ctx: PuzzleContext = .{
        .gpa = init.gpa,
        .sample = false,
        .out_writer = stdout,
    };

    try stdout.writeAll("part1: ");
    printResult(root.part1(input, ctx), stdout);

    // ctx.out_writer.writeAll(bytes: []const u8)
    if (@hasDecl(root, "part2")) {
        try stdout.writeAll("part2: ");
        printResult(root.part2(input, ctx), stdout);
    } else {
        std.log.warn("part2() missing", .{});
    }
}

fn printResult(func_result: anytype, writer: *std.Io.Writer) void {
    switch (@TypeOf(func_result)) {
        void => writer.writeByte('\n') catch unreachable, // already printed via puzzle context
        else => writer.print("{}\n", .{func_result}) catch unreachable,
    }
    writer.flush() catch unreachable;
}

const std = @import("std");

//! Collection of common utilities across days.
//! Hopefully this grows.

// any field can be left undefined if not required by the specific day/part
pub const PuzzleContext = struct {
    gpa: std.mem.Allocator = undefined,
    out_writer: *std.Io.Writer = undefined,
    sample: bool = true,

    pub fn print(self: PuzzleContext, comptime fmt: []const u8, args: anytype) void {
        self.out_writer.print(fmt, args) catch |err| std.debug.panic("failed to print with err {t}", .{err});
    }
};

pub const testing = struct {
    pub fn expectOutput(expected: []const u8, func: fn ([]const u8, PuzzleContext) void, input: []const u8, ctx: *PuzzleContext) !void {
        var writer: std.Io.Writer.Allocating = .init(std.testing.allocator);
        defer writer.deinit();

        ctx.out_writer = &writer.writer;
        func(input, ctx.*);
        try std.testing.expectEqualStrings(expected, writer.written());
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

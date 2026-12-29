pub const main = util.dayMain;
pub const name = "day5";

const sample_input = "[9] [*9] [/2] [1->9] [oct] [bksp]";

const Button = union(enum) {
    append: u8,
    multiply: u8,
    divide: u8,
    replace: struct { from: u8, to: u8 },
    octal,
    backspace,
};

fn fmt(buffer: []u8, comptime format: []const u8, args: anytype) []u8 {
    return std.mem.print(buffer, format, args) catch unreachable;
}

fn parse(buf: []const u8) u32 {
    return std.fmt.parseInt(u32, buf, 10) catch unreachable;
}

fn compute(initial_state: u32, button: Button) u32 {
    var buf: [10]u8 = undefined;

    const output = switch (button) {
        .append => |x| switch (initial_state) {
            0 => x,
            else => parse(fmt(&buf, "{d}{d}", .{ initial_state, x })),
        },
        .multiply => |x| initial_state * x,
        .divide => |x| initial_state / x,
        .replace => |r| b: {
            const num = fmt(&buf, "{d}", .{initial_state});
            for (num) |*c| {
                if (c.* == r.from)
                    c.* = r.to;
            }
            break :b parse(num);
        },
        .octal => parse(fmt(&buf, "{o}", .{initial_state})),
        .backspace => initial_state / 10,
    };

    return if (output > 9999) initial_state else output;
}

test compute {
    try expectEqual(3, compute(0, .{ .append = 3 }));
    try expectEqual(33, compute(3, .{ .append = 3 }));

    try expectEqual(0, compute(0, .{ .multiply = 11 }));
    try expectEqual(1353, compute(123, .{ .multiply = 11 }));

    try expectEqual(16, compute(118, .{ .divide = 7 }));
    try expectEqual(2, compute(16, .{ .divide = 7 }));

    try expectEqual(808, compute(101, .{ .replace = .{ .from = '1', .to = '8' } }));
    try expectEqual(8, compute(0, .{ .replace = .{ .from = '0', .to = '8' } }));

    try expectEqual(173, compute(123, .octal));
    try expectEqual(255, compute(173, .octal));

    try expectEqual(2, compute(26, .backspace));
    try expectEqual(0, compute(2, .backspace));
}

fn parseButtons(gpa: std.mem.Allocator, input: []const u8) ![]const Button {
    var buttons: std.ArrayList(Button) = try .initCapacity(gpa, input.len / 4);
    defer buttons.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, "[] ");
    while (it.next()) |btn| {
        buttons.appendAssumeCapacity(switch (btn[0]) {
            '*' => .{ .multiply = @intCast(parse(btn[1..])) },
            '/' => .{ .divide = @intCast(parse(btn[1..])) },
            'o' => .octal,
            'b' => .backspace,
            else => if (btn.len == 4)
                .{ .replace = .{ .from = btn[0], .to = btn[3] } }
            else
                .{ .append = btn[0] - '0' },
        });
    }

    return try buttons.toOwnedSlice(gpa);
}
test parseButtons {
    const gpa = std.testing.allocator;
    const buttons = try parseButtons(gpa, sample_input);
    defer gpa.free(buttons);

    try std.testing.expectEqualDeep(&[_]Button{
        .{ .append = 9 },
        .{ .multiply = 9 },
        .{ .divide = 2 },
        .{ .replace = .{ .from = '1', .to = '9' } },
        .octal,
        .backspace,
    }, buttons);
}

pub fn part1(input: []const u8, ctx: PuzzleContext) u128 {
    const gpa = ctx.gpa;

    const buttons = parseButtons(gpa, input) catch @panic("OOM");
    defer gpa.free(buttons);

    var state_space = std.array_hash_map.Auto(u32, void).init(gpa, &.{0}, &.{{}}) catch @panic("OOM");
    defer state_space.deinit(gpa);

    for (0..3) |_| {
        const states = gpa.dupe(u32, state_space.keys()) catch @panic("OOM");
        defer gpa.free(states);
        for (states) |state| {
            for (buttons) |button| {
                state_space.put(gpa, compute(state, button), {}) catch @panic("OOM");
            }
        }
    }

    var total: u128 = 0;
    for (state_space.keys()) |val|
        total += val;
    return total;
}

test part1 {
    try expectEqual(4268, part1(sample_input, .{ .gpa = std.testing.allocator }));
}

pub fn part2(input: []const u8, ctx: PuzzleContext) u128 {
    const gpa = ctx.gpa;

    const buttons = parseButtons(gpa, input) catch @panic("OOM");
    defer gpa.free(buttons);

    var state_space = std.array_hash_map.Auto(u32, void).init(gpa, &.{0}, &.{{}}) catch @panic("OOM");
    defer state_space.deinit(gpa);

    while (true) {
        const states = gpa.dupe(u32, state_space.keys()) catch @panic("OOM");
        defer gpa.free(states);
        for (states) |state| {
            for (buttons) |button| {
                state_space.put(gpa, compute(state, button), {}) catch @panic("OOM");
            }
        }
        if (state_space.entries.len == states.len) break;
    }

    var total: u128 = 0;
    for (state_space.keys()) |val|
        total += val;
    return total;
}

test part2 {
    try expectEqual(35332647, part2(sample_input, .{ .gpa = std.testing.allocator }));
}

const std = @import("std");
const util = @import("util.zig");

const PuzzleContext = util.PuzzleContext;
const expectEqual = std.testing.expectEqual;

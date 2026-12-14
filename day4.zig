pub const main = util.day_main;
pub const name = "day4";

pub fn barcodeInstrCount(barcode: []const u8) usize {
    const trimmed_barcode = std.mem.trim(u8, barcode, "?");
    if (trimmed_barcode.len == 0)
        return 1;

    var pattern_buf: [2048]u8 = undefined;
    pattern: for (1..trimmed_barcode.len) |i| {
        @memcpy(pattern_buf[0..i], trimmed_barcode[0..i]);
        const pattern = pattern_buf[0..i];

        var win_it = std.mem.window(u8, trimmed_barcode, i, i);
        while (win_it.next()) |win| {
            for (0..@min(i, win.len)) |j| {
                if (pattern[j] != '?' and win[j] != '?' and win[j] != pattern[j])
                    continue :pattern;

                if (win[j] != '?' and win[j] != pattern[j]) {
                    pattern[j] = win[j];
                }
            }
        }
        return pattern.len;
    } else return trimmed_barcode.len;
}

test barcodeInstrCount {
    try expectEqual(3, barcodeInstrCount("rgbrgbrgbr"));
    try expectEqual(2, barcodeInstrCount("?rv"));
    try expectEqual(5, barcodeInstrCount("o??v???y"));
    try expectEqual(4, barcodeInstrCount("??bg?v??"));
    try expectEqual(1, barcodeInstrCount("??b?????"));
    try expectEqual(1, barcodeInstrCount("???"));
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) u128 {
    _ = gpa;
    var it = std.mem.tokenizeAny(u8, input, "\r\n");
    var total: u128 = 0;
    while (it.next()) |corrupted_barcode| {
        total += barcodeInstrCount(corrupted_barcode);
    }
    return total;
}

test part1 {
    const gpa = std.testing.allocator;
    try expectEqual(16, part1(gpa,
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    ));
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) u128 {
    var collapsed_input = std.ArrayList(u8).initCapacity(gpa, input.len) catch @panic("OOM");
    defer collapsed_input.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, "\r\n");
    while (it.next()) |line| {
        collapsed_input.appendSliceAssumeCapacity(line);
    }

    return barcodeInstrCount(collapsed_input.items);
}

test part2 {
    const gpa = std.testing.allocator;
    try expectEqual(16, part2(gpa,
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
    ));
}

const std = @import("std");
const util = @import("util.zig");

const expectEqual = std.testing.expectEqual;

# Advent of Code 2026

Let's try this again. Maybe 2026 is my year.

## Usage

> [!WARNING]
> The `build.zig[.zon]` are only here to support `anyzig` -- don't expect `zig build` to do anything useful (or anything at all).

> [!NOTE]
> Subject to change once I actully start solving days.


1. To add a new day, create a new `dayX.zig` with something like this:

```zig
pub const main = util.dayMain;
pub const name = "dayX";

const sample_input =
    \\1
    \\2
    \\3
;
pub fn part1(input: []const u8, ctx: PuzzleContext) u128 {
    _ = ctx; // autofix
    return input.len;
}

test part1 {
    try expectEqual(0, part1(sample_input, .{}));
}

// pub fn part2(input: []const u8, ctx: PuzzleContext) void {
//     _ = input; // autofix
//     ctx.print("{d},{d}", .{1, 2});
// }

// test part2 {
//     var ctx: PuzzleContext = .{};
//     try expectOutput("0,0", part2, sample_input, &ctx);
// }

const std = @import("std");
const util = @import("util.zig");

const PuzzleContext = util.PuzzleContext;
const expectEqual = std.testing.expectEqual;
const expectOutput = util.testing.expectOutput;
```

2. Once the samples inputs are passing `zig test dayX.zig`, add an input file to `inputs/dayX.inp`
3. Run the day with `zig run dayX.zig`
4. Once the full input is passing, uncomment `part2()` and repeat steps 2-3 above
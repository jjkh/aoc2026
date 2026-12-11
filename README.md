# Advent of Code 2026

Let's try this again. Maybe 2026 is my year.

## Usage

> [!WARNING]
> The `build.zig[.zon]` are only here to support `anyzig` -- don't expect `zig build` to do anything useful (or anything at all).

> [!NOTE]
> Subject to change once I actully start solving days.


1. To add a new day, create a new `dayX.zig` with something like this:

```zig
pub const main = util.day_main;
pub const name = "dayX";

const sample_input =
    \\1
    \\2
    \\3
;
pub fn part1(gpa: std.mem.Allocator, input: []const u8) u128 {
    _ = gpa; // autofix
    _ = input; // autofix
    return 0;
}

test part1 {
    const gpa = std.testing.allocator;
    try expectEqual(0, part1(gpa, sample_input));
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
```

2. Once the samples inputs are passing `zig test dayX.zig`, add an input file to `inputs/dayX.inp`
3. Run the day with `zig run dayX.zig`
4. Once the full input is passing, uncomment `part2()` and repeat steps 2-3 above
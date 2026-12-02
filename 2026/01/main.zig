//! https://adventofcode.com/2026/day/1
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    _ = init;
    // 1000 seems a valid upper bound based on three-digit inputs?
    const MAX_ID: usize = 1000;
    const COUNT: usize = 3;
    const input = @embedFile("input.txt");
    {
        const result = try part_1(MAX_ID, COUNT, input);
        std.debug.print("part 1 result: {}\n", .{result});
    }
    {
        const result = try part_2(MAX_ID, COUNT, input);
        std.debug.print("part 2 result: {}\n", .{result});
    }
}

fn cmp_part_1(a: usize, b: usize) bool {
    return a > b;
}

pub fn part_1(comptime MAX: usize, comptime TOP: usize, input: []const u8) !usize {
    return solve(MAX, TOP, input, cmp_part_1);
}

fn cmp_part_2(a: usize, b: usize) bool {
    return b == 0 or a < b;
}

pub fn part_2(comptime MAX: usize, comptime BOTTOM: usize, input: []const u8) !usize {
    return solve(MAX, BOTTOM, input, cmp_part_2);
}

const CompareFn = *const fn (a: usize, b: usize) bool;

fn solve(comptime MAX: usize, comptime TOP: usize, input: []const u8, cmp_fn: CompareFn) !usize {
    var id_counts = [_]usize{0} ** MAX;
    var id_iter = std.mem.tokenizeSequence(u8, input, "\n");
    while (id_iter.next()) |id_str| {
        const id = try std.fmt.parseInt(usize, id_str, 10);
        if (id > id_counts.len) return error.Unexpected;
        id_counts[id] += 1;
    }

    var top = [_]usize{0} ** TOP;
    for (0..id_counts.len) |id| {
        const id_count = id_counts[id];
        if (id_count == 0) continue; // ignore zeros
        for (0..top.len) |idx| {
            if (cmp_fn(id_count, id_counts[top[idx]])) {
                for (0..top.len) |jdx| {
                    const to = top.len - jdx - 1;
                    if (to == idx) break;
                    const from = to - 1;
                    top[to] = top[from];
                }
                top[idx] = id;
                break;
            }
        }
    }

    var result = top[0];
    for (1..top.len) |idx| {
        result *= top[idx];
    }

    return result;
}

const testing = std.testing;

const EXAMPLE_INPUT =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "part 1 example input" {
    try testing.expectEqual(part_1(100, 3, EXAMPLE_INPUT), 186276);
}

test "part 2 example input" {
    try testing.expectEqual(part_2(100, 3, EXAMPLE_INPUT), 193050);
}

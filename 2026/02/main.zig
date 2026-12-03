//! https://adventofcode.com/2026/day/2
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    _ = init;
    const input = @embedFile("input.txt");
    {
        const result = try part_1(input);
        std.debug.print("part 1 result: {}\n", .{result});
    }
    {
        const result = try part_2(input);
        std.debug.print("part 2 result: {}\n", .{result});
    }
}

pub fn part_1(input: []const u8) !usize {
    var current: u8 = 'r';
    var total_distance: usize = 0;
    for (input) |next| {
        if (!std.ascii.isAlphabetic(next)) break;
        const current_from_r = try distance_from_r(current);
        const next_from_r = try distance_from_r(next);
        const distance =
            if (current_from_r > next_from_r) next_from_r + (6 - current_from_r) //
            else if (current_from_r < next_from_r) next_from_r - current_from_r //
            else 6;

        total_distance += distance;
        current = next;
    }
    return total_distance;
}

fn distance_from_r(ch: u8) !u8 {
    return switch (ch) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => error.Unexpected,
    };
}

pub fn part_2(input: []const u8) !usize {
    var counts = [_]usize{0} ** 6;
    for (input) |next| {
        if (!std.ascii.isAlphabetic(next)) break;
        const pos: usize = switch (next) {
            'r' => 0,
            'v' => 1,
            'b' => 2,
            'g' => 3,
            'y' => 4,
            'o' => 5,
            else => return error.Unexpected,
        };
        counts[pos] += 1;
    }

    var total: usize = 1;
    var delta: usize = 1;
    for (0..counts.len) |idx| {
        if (counts[idx] == 0) {
            delta += 1;
            continue;
        }
        total += (counts[idx] * 6) - delta;
        delta = 1;
    }

    return total;
}

const testing = std.testing;

test "part 1 example input" {
    try testing.expectEqual(part_1("obbvb"), 16);
    try testing.expectEqual(part_1("roygbv"), 11);
    try testing.expectEqual(part_1("vbgyor"), 30);
    try testing.expectEqual(part_1("vvvvvv"), 35);
}

test "part 2 example input" {
    try testing.expectEqual(part_2("rybryb"), 32);
    try testing.expectEqual(part_2("vrvbvg"), 33);
    try testing.expectEqual(part_2("groovyyoyo"), 55);
    try testing.expectEqual(part_2("roygbvroygbvroygbv"), 103);
}

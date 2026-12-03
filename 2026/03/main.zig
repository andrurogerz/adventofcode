//! https://adventofcode.com/2026/day/1
const std = @import("std");
const Grid = @import("grid.zig");

pub fn main(init: std.process.Init) !void {
    _ = init;
    const input = @embedFile("input.txt");
    {
        const result = try part_1(input);
        std.debug.print("part 1 result: {}\n", .{result});
    }
}

pub fn part_1(comptime input: []const u8) !usize {
    var rectangle_count: usize = 0;
    const trees = Grid.init(input);
    for (0..(trees.rows)) |y| {
        for (0..(trees.cols)) |x| {
            const ch = trees.get(.{ .col = x, .row = y });
            if (ch == '.') continue;
            if (ch != '#') return error.Unexpected;

            // check all possible squares in the grid with origin (x,y)
            for (1..@min(trees.rows, trees.cols)) |d| {
                if (x + d >= trees.cols) break;
                if (y + d >= trees.rows) break;
                if (trees.get(.{ .col = x + d, .row = y + 0 }) == '#' and //
                    trees.get(.{ .col = x + d, .row = y + d }) == '#' and //
                    trees.get(.{ .col = x + 0, .row = y + d }) == '#')
                { //
                    rectangle_count += 1;
                }
            }
        }
    }
    return rectangle_count;
}

const testing = std.testing;

test "part 1 example input" {
    const EXAMPLE_INPUT = [_][]const u8{
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
        ,
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
        ,
        \\.....
        \\.....
        \\.##..
        \\.##..
        ,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
        ,
        \\#..#
        \\.##.
        \\.##.
        \\#..#
        ,
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
        ,
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
        ,
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
        ,
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
        ,
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
        ,
    };

    try testing.expectEqual(part_1(EXAMPLE_INPUT[0]), 1);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[1]), 1);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[2]), 1);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[3]), 1);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[4]), 2);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[5]), 2);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[5]), 2);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[7]), 2);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[8]), 5);
    try testing.expectEqual(part_1(EXAMPLE_INPUT[9]), 30);
}

test "part 2 example input" {}

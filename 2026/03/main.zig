//! https://adventofcode.com/2026/day/1
const std = @import("std");
const Grid = @import("grid.zig");

pub fn main(init: std.process.Init) !void {
    _ = init;
    const input = @embedFile("input.txt");
    {
        const result = part_1(input);
        std.debug.print("part 1 result: {}\n", .{result});
    }
    {
        const result = part_2(input);
        std.debug.print("part 2 result: {}\n", .{result});
    }
}

pub fn part_1(comptime input: []const u8) usize {
    var square_count: usize = 0;
    const trees = Grid.init(input);
    for (0..(trees.rows)) |y| {
        for (0..(trees.cols)) |x| {
            if (trees.get(.{ .col = x, .row = y }) != '#') continue;

            // check all possible squares in the grid with origin (x,y)
            for (1..@min(trees.rows, trees.cols)) |d| {
                if (x + d >= trees.cols) break;
                if (y + d >= trees.rows) break;

                if (trees.get(.{ .col = x + d, .row = y + 0 }) != '#') continue;
                if (trees.get(.{ .col = x + d, .row = y + d }) != '#') continue;
                if (trees.get(.{ .col = x + 0, .row = y + d }) != '#') continue;

                square_count += 1;
            }
        }
    }
    return square_count;
}

pub fn part_2(comptime input: []const u8) usize {
    var square_count: usize = 0;
    const trees = Grid.init(input);
    for (0..(trees.rows)) |y| {
        for (0..(trees.cols)) |x| {
            const corner_1 = Grid.Position{ .col = x, .row = y };
            if (trees.get(corner_1) != '#') continue;

            for (1..@min(trees.rows, trees.cols)) |d1| {
                if (corner_1.col + d1 >= trees.cols) break;
                for (0..(@min(trees.rows, trees.cols) - d1)) |d2| {
                    if (corner_1.row + d2 >= trees.rows) break;
                    if (corner_1.row + d1 + d2 >= trees.rows) break;

                    // The values of d1 and d2 describe a transformation. Starting with the origin
                    // corner, apply the transformation to each corner to determine the next. If all
                    // four corners are in-bounds and contain a tree, then we matched a square.
                    //

                    // right d1, down d2
                    const corner_2 = Grid.Position{
                        .col = if (corner_1.col + d1 < trees.cols) corner_1.col + d1 else continue,
                        .row = if (corner_1.row + d2 < trees.rows) corner_1.row + d2 else continue,
                    };
                    if (trees.get(corner_2) != '#') continue;

                    // left d2, down d1
                    const corner_3 = Grid.Position{
                        .col = if (corner_2.col >= d2) corner_2.col - d2 else continue,
                        .row = if (corner_2.row + d1 < trees.rows) corner_2.row + d1 else continue,
                    };
                    if (trees.get(corner_3) != '#') continue;

                    // left d1, up d2
                    const corner_4 = Grid.Position{
                        .col = if (corner_3.col >= d1) corner_3.col - d1 else continue,
                        .row = if (corner_3.row >= d2) corner_3.row - d2 else continue,
                    };
                    if (trees.get(corner_4) != '#') continue;

                    square_count += 1;
                }
            }
        }
    }
    return square_count;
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

test "part 2 example input" {
    const EXAMPLE_INPUT = [_][]const u8{
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
        ,
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
        ,
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
        ,
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
        ,
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        ,
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
        ,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
        ,
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        ,
    };
    try testing.expectEqual(part_2(EXAMPLE_INPUT[0]), 1);
    try testing.expectEqual(part_2(EXAMPLE_INPUT[1]), 1);
    try testing.expectEqual(part_2(EXAMPLE_INPUT[2]), 1);
    try testing.expectEqual(part_2(EXAMPLE_INPUT[3]), 1);
    try testing.expectEqual(part_2(EXAMPLE_INPUT[4]), 6);
    try testing.expectEqual(part_2(EXAMPLE_INPUT[5]), 6);
    try testing.expectEqual(part_2(EXAMPLE_INPUT[6]), 5);
    try testing.expectEqual(part_2(EXAMPLE_INPUT[7]), 196);
}

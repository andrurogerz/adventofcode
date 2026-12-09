//! https://adventofcode.com/2026/day/7
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("input.txt");
    {
        const result = try part_1(init.gpa, input);
        std.debug.print("part 1 result: {any}\n", .{result});
    }
}

pub fn part_1(allocator: std.mem.Allocator, comptime input: []const u8) ![2]isize {
    var arena: std.heap.ArenaAllocator = .init(allocator);
    defer arena.deinit();
    const arena_allocator = arena.allocator();
    const instruction_map = try parse_instructions(arena_allocator, input);
    return try locate("SHOVEL", instruction_map);
}

fn locate(name: []const u8, instruction_map: InstructionMap) ![2]isize {
    const instruction = instruction_map.get(name) orelse return error.InvalidInput;
    switch (instruction) {
        .exact => |exact| {
            return exact;
        },
        .between => |between| {
            const loc_1 = try locate(between[0], instruction_map);
            const loc_2 = try locate(between[1], instruction_map);
            return calc_midpoint(loc_1, loc_2);
        },
        .relative => |relative| {
            const loc = try locate(relative.origin, instruction_map);
            return .{
                loc[0] + relative.delta[0],
                loc[1] + relative.delta[1],
            };
        },
    }

    return error.Unexpected;
}

fn calc_midpoint(loc_1: [2]isize, loc_2: [2]isize) [2]isize {
    const x: isize = if (loc_1[0] > loc_2[0])
        loc_2[0] + @divFloor(loc_1[0] - loc_2[0], 2)
    else
        loc_1[0] + @divFloor(loc_2[0] - loc_1[0], 2);

    const y: isize = if (loc_1[1] > loc_2[1])
        loc_2[1] + @divFloor(loc_1[1] - loc_2[1], 2)
    else
        loc_1[1] + @divFloor(loc_2[1] - loc_1[1], 2);

    return .{ x, y };
}

const Instruction = union(Instruction.Location) {
    const Location = enum {
        exact,
        between,
        relative,
    };

    exact: [2]isize,
    between: [2][]const u8,
    relative: struct {
        origin: []const u8,
        delta: [2]isize,
    },
};

const InstructionMap = std.StringHashMapUnmanaged(Instruction);

fn parse_instructions(allocator: std.mem.Allocator, comptime input: []const u8) !InstructionMap {
    var instruction_map: InstructionMap = .empty;

    var instruction_iter = std.mem.tokenizeScalar(u8, input, '\n');
    while (instruction_iter.next()) |instruction| {
        var token_iter = std.mem.tokenizeScalar(u8, instruction, ' ');
        const location_str = token_iter.next() orelse return error.InvalidInput;
        if (!std.mem.eql(u8, "is", token_iter.next() orelse return error.InvalidInput)) return error.InvalidInput;
        const token_str = token_iter.next() orelse return error.InvalidInput;

        // Parse an exact location instruction
        if (std.mem.eql(u8, "at", token_str)) {
            const coordinates_string = token_iter.next() orelse return error.InvalidInput;
            var coordinates_iter = std.mem.tokenizeScalar(u8, coordinates_string, ',');
            const x_str = coordinates_iter.next() orelse return error.InvalidInput;
            const y_str = coordinates_iter.next() orelse return error.InvalidInput;

            try instruction_map.put(allocator, location_str, .{
                .exact = .{
                    try std.fmt.parseInt(isize, x_str, 10),
                    try std.fmt.parseInt(isize, y_str, 10),
                },
            });
            continue;
        }

        // Parse a between instruction
        if (std.mem.eql(u8, "between", token_str)) {
            const first_name_str = token_iter.next() orelse return error.InvalidInput;
            if (!std.mem.eql(u8, "and", token_iter.next() orelse return error.InvalidInput)) return error.InvalidInput;
            const second_name_str = token_iter.next() orelse return error.InvalidInput;
            if (token_iter.next()) |_| return error.InvalidInput;

            try instruction_map.put(allocator, location_str, .{
                .between = .{
                    first_name_str, second_name_str,
                },
            });
            continue;
        }

        // Parse a relative location instruction
        {
            var delta_iter = std.mem.tokenizeScalar(u8, token_str, ',');
            const dx_str = delta_iter.next() orelse return error.InvalidInput;
            const dy_str = delta_iter.next() orelse return error.InvalidInput;
            if (!std.mem.eql(u8, "from", token_iter.next() orelse return error.InvalidInput)) return error.InvalidInput;
            const origin_str = token_iter.next() orelse return error.InvalidInput;

            try instruction_map.put(allocator, location_str, .{
                .relative = .{
                    .origin = origin_str,
                    .delta = .{
                        try std.fmt.parseInt(isize, dx_str, 10),
                        try std.fmt.parseInt(isize, dy_str, 10),
                    },
                },
            });
            continue;
        }
    }

    return instruction_map;
}

const testing = std.testing;

const EXAMPLE_INPUT =
    \\A is at 10606,13707
    \\B is +17,-161 from A
    \\C is -91,+60 from D
    \\E is at 10379,13888
    \\G is +0,-0 from H
    \\SHOVEL is between F and C
    \\F is at 9960,13817
    \\D is between E and B
;

test "part 1 example input" {
    try testing.expectEqual(.{ 10185, 13797 }, part_1(testing.allocator, EXAMPLE_INPUT));
}

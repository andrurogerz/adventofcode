//! https://adventofcode.com/2026/day/8
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("input.txt");
    {
        const result = try part_1(init.gpa, input);
        defer init.gpa.free(result);
        std.debug.print("part 1 result: {s}\n", .{result});
    }
}

pub fn part_1(allocator: std.mem.Allocator, comptime input: []const u8) ![]u8 {
    const config = try parse_input(input);
    std.debug.print("{}\n", .{config});

    var password_data: std.ArrayListUnmanaged(u8) = .empty;
    defer password_data.deinit(allocator);

    try password_data.appendSlice(allocator, config.seed);
    var iter: usize = 0;
    while (password_data.items.len < config.start + config.length) {
        for (0..(iter + 1)) |idx| {
            const ch = password_data.items[iter + iter - idx];
            try password_data.append(allocator, ch);
        }
        iter += 1;
    }

    const start = config.start - 1;
    const end = start + config.length;
    const password_slice = password_data.items[start..end];
    return try allocator.dupe(u8, password_slice);
}

const Config = struct {
    seed: []const u8,
    start: usize,
    length: usize,
};

fn parse_input(comptime input: []const u8) !Config {
    var line_iter = std.mem.tokenizeScalar(u8, input, '\n');
    const seed_line_str = line_iter.next() orelse return error.InvalidInput;
    const start_line_str = line_iter.next() orelse return error.InvalidInput;
    const length_line_str = line_iter.next() orelse return error.InvalidInput;
    if (line_iter.next()) |_| return error.InvalidInput;

    var seed_iter = std.mem.tokenizeSequence(u8, seed_line_str, ": ");
    if (!std.mem.eql(u8, "Seed", seed_iter.next() orelse return error.InvalidInput)) return error.InvalidInput;
    const seed = seed_iter.next() orelse return error.InvalidInput;
    if (seed_iter.next()) |_| return error.InvalidInput;

    var start_iter = std.mem.tokenizeSequence(u8, start_line_str, ": ");
    if (!std.mem.eql(u8, "Password start", start_iter.next() orelse return error.InvalidInput)) return error.InvalidInput;
    const start = try std.fmt.parseInt(usize, start_iter.next() orelse return error.InvalidInput, 10);
    if (start_iter.next()) |_| return error.InvalidInput;

    var length_iter = std.mem.tokenizeSequence(u8, length_line_str, ": ");
    if (!std.mem.eql(u8, "Password length", length_iter.next() orelse return error.InvalidInput)) return error.InvalidInput;
    const length = try std.fmt.parseInt(usize, length_iter.next() orelse return error.InvalidInput, 10);
    if (length_iter.next()) |_| return error.InvalidInput;

    return .{
        .seed = seed,
        .start = start,
        .length = length,
    };
}

const testing = std.testing;

const EXAMPLE_INPUT =
    \\Seed: abcde
    \\Password start: 60
    \\Password length: 8
;

test "part 1 example input" {
    const pw = try part_1(testing.allocator, EXAMPLE_INPUT);
    try testing.expectEqualSlices(u8, "dceacbed", pw);
    testing.allocator.free(pw);
}

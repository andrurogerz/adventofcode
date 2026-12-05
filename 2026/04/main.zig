//! https://adventofcode.com/2026/day/4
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

pub fn part_1(comptime input: []const u8) !usize {
    const MAX_SEQ: usize = 16; // No line in the input is longer than 16.
    var total_instruction_count: usize = 0;
    var code_iter = std.mem.tokenizeSequence(u8, input, "\n");
    while (code_iter.next()) |code| {
        const min = try find_min_instructions_for_code(MAX_SEQ, code);
        std.debug.assert(min <= code.len);
        total_instruction_count += min;
    }
    return total_instruction_count;
}

pub fn part_2(comptime input: []const u8) !usize {
    // Treat the entire input as a single code; newlines are ignored.
    return try find_min_instructions_for_code(input.len, input);
}

fn find_min_instructions_for_code(comptime MAX_SEQ: usize, input: []const u8) !usize {
    for (1..MAX_SEQ) |len| if (is_solvable_with_instruction_count(MAX_SEQ, len, input)) return len;
    return error.NotFound;
}

pub fn is_solvable_with_instruction_count(comptime MAX_LEN: usize, instr_len: usize, input: []const u8) bool {
    var instr = [_]u8{'?'} ** MAX_LEN;
    var input_idx: usize = 0;
    var instr_idx: usize = 0;
    while (input_idx < input.len) {
        // Skip newlines in the input string.
        while (input_idx < input.len and std.ascii.isControl(input[input_idx])) input_idx += 1;
        if (input_idx >= input.len) break;

        const input_ch = input[input_idx];
        const instr_ch = instr[instr_idx];
        if (input_ch != '?') {
            if (instr_ch == '?') {
                instr[instr_idx] = input_ch;
            } else if (instr_ch != input_ch) {
                return false;
            }
        }
        input_idx += 1;
        instr_idx = (instr_idx + 1) % instr_len;
    }
    return true;
}

const testing = std.testing;

test "part 1 example input" {
    try testing.expectEqual(find_min_instructions_for_code(16, "rg"), 2);
    try testing.expectEqual(find_min_instructions_for_code(16, "?rv"), 2);
    try testing.expectEqual(find_min_instructions_for_code(16, "o??v???y"), 5);
    try testing.expectEqual(find_min_instructions_for_code(16, "??bg?v??"), 4);
    try testing.expectEqual(find_min_instructions_for_code(16, "??b?????"), 1);
}

test "part 2 example input" {}

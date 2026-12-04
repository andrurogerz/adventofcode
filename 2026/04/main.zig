//! https://adventofcode.com/2026/day/4
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    _ = init;
    const input = @embedFile("input.txt");
    {
        const result = try part_1(input);
        std.debug.print("part 1 result: {}\n", .{result});
    }
}

pub fn part_1(input: []const u8) !usize {
    const MAX_SEQ: usize = 16; // No code in the input is longer than 16.
    var total_instruction_count: usize = 0;
    var code_iter = std.mem.tokenizeSequence(u8, input, "\n");
    while (code_iter.next()) |code| {
        const min = min_instructions_for_code(MAX_SEQ, code);
        std.debug.assert(min <= code.len);
        total_instruction_count += min;
    }
    return total_instruction_count;
}

fn min_instructions_for_code(comptime MAX_SEQ: usize, code: []const u8) usize {
    var instr: [MAX_SEQ]u8 = undefined;
    return min_instructions_for_code_recursive(MAX_SEQ, &instr, 0, code);
}

fn min_instructions_for_code_recursive(comptime MAX_SEQ: usize, instr: *[MAX_SEQ]u8, len: usize, code: []const u8) usize {
    std.debug.assert(len < MAX_SEQ);

    if (len > code.len) return std.math.maxInt(usize);
    if (is_valid_instructions_for_code(instr[0..len], code)) return len;

    if (code[len] == '?') {
        // Next instruction in the sequence is unknown, so recursively try every possibility and
        // keep track of the shorted sequence found. There may be multiple sequences that are
        // equally short, but that doesn't impact the result.
        var min: usize = std.math.maxInt(usize);
        for ("roygbv") |ch| {
            instr[len] = ch;
            const new_min = min_instructions_for_code_recursive(MAX_SEQ, instr, len + 1, code);
            min = if (new_min < min) new_min else min;
        }
        return min;
    }

    // Instruction at this position is known, so fill it in and try the next position.
    instr[len] = code[len];
    return min_instructions_for_code_recursive(MAX_SEQ, instr, len + 1, code);
}

fn is_valid_instructions_for_code(instr: []const u8, code: []const u8) bool {
    if (instr.len == 0 or instr.len > code.len) return false;
    var code_idx: usize = 0;
    var instr_idx: usize = 0;
    while (code_idx < code.len) {
        const ch = code[code_idx];
        std.debug.assert(is_valid_code_char(ch));
        if (ch != '?' and ch != instr[instr_idx]) return false;
        code_idx += 1;
        instr_idx = (instr_idx + 1) % instr.len;
    }
    return true;
}

fn is_valid_code_char(ch: u8) bool {
    return switch (ch) {
        '?', 'r', 'o', 'y', 'g', 'b', 'v' => true,
        else => false,
    };
}

const testing = std.testing;

test "part 1 instruction validation" {
    try testing.expect(is_valid_instructions_for_code("vr", "?rv"));
    try testing.expect(is_valid_instructions_for_code("vrv", "?rv"));
    try testing.expect(is_valid_instructions_for_code("ovyvo", "o??v???y"));
    try testing.expect(is_valid_instructions_for_code("bvbg", "??bg?v??"));
    try testing.expect(is_valid_instructions_for_code("b", "??b?????"));

    try testing.expect(!is_valid_instructions_for_code("rv", "?rv"));
    try testing.expect(!is_valid_instructions_for_code("rvr", "?rv"));
    try testing.expect(!is_valid_instructions_for_code("bv", "?rv"));
}

test "part 1 example input" {
    try testing.expectEqual(min_instructions_for_code(16, "rg"), 2);
    try testing.expectEqual(min_instructions_for_code(16, "?rv"), 2);
    try testing.expectEqual(min_instructions_for_code(16, "o??v???y"), 5);
    try testing.expectEqual(min_instructions_for_code(16, "??bg?v??"), 4);
    try testing.expectEqual(min_instructions_for_code(16, "??b?????"), 1);
}

test "part 2 example input" {}

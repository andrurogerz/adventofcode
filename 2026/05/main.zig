//! https://adventofcode.com/2026/day/5
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("input.txt");
    {
        const result = try part_1(init.gpa, input);
        std.debug.print("part 1 result: {}\n", .{result});
    }
    {
        const result = try part_2(init.gpa, input);
        std.debug.print("part 2 result: {}\n", .{result});
    }
}

const ValueSet = std.AutoHashMapUnmanaged(usize, void);

pub fn part_1(allocator: std.mem.Allocator, comptime input: []const u8) !usize {
    var button_list: std.ArrayListUnmanaged(Button) = .empty;
    defer button_list.deinit(allocator);

    var button_iter = std.mem.tokenizeAny(u8, input, " \n");
    while (button_iter.next()) |button_str| {
        const button = try parse_button(button_str);
        try button_list.append(allocator, button);
    }

    var result_set: ValueSet = .empty;
    defer result_set.deinit(allocator);

    // evaluate every combination of 1, 2, and 3 button presses
    for (button_list.items) |b1| {
        // one button press
        const r1 = press_button(0, b1);
        if (r1 == 0) continue;
        try result_set.put(allocator, r1, {});

        for (button_list.items) |b2| {
            // two button presses
            const r2 = press_button(r1, b2);
            if (r2 == 0 or r2 == r1) continue;
            try result_set.put(allocator, r2, {});

            for (button_list.items) |b3| {
                // three button presses
                const r3 = press_button(r2, b3);
                if (r3 == 0 or r3 == r2) continue;
                try result_set.put(allocator, r3, {});
            }
        }
    }

    var result_total: usize = 0;
    var result_iter = result_set.keyIterator();
    while (result_iter.next()) |result| result_total += result.*;

    return result_total;
}

pub fn part_2(allocator: std.mem.Allocator, comptime input: []const u8) !usize {
    var button_list: std.ArrayListUnmanaged(Button) = .empty;
    defer button_list.deinit(allocator);

    var button_iter = std.mem.tokenizeAny(u8, input, " \n");
    while (button_iter.next()) |button_str| {
        const button = try parse_button(button_str);
        try button_list.append(allocator, button);
    }

    var result_set: ValueSet = .empty;
    defer result_set.deinit(allocator);

    const MAX_VALUE: usize = 9999;
    try continue_button_sequence(MAX_VALUE, allocator, &result_set, 0, button_list.items);

    var result_total: usize = 0;
    var result_iter = result_set.keyIterator();
    while (result_iter.next()) |result| result_total += result.*;

    return result_total;
}

fn continue_button_sequence(comptime MAX_VALUE: usize, allocator: std.mem.Allocator, result_set: *ValueSet, value: usize, button_list: []const Button) !void {
    try result_set.put(allocator, value, {});
    for (button_list) |button| {
        const new_value = press_button(value, button);
        if (new_value > MAX_VALUE or result_set.contains(new_value)) continue;
        try continue_button_sequence(MAX_VALUE, allocator, result_set, new_value, button_list);
    }
}

const Button = union(Button.Op) {
    const Op = enum {
        append,
        mult,
        div,
        subst,
        oct,
        bksp,
    };

    append: usize,
    mult: usize,
    div: usize,
    subst: struct {
        from: usize,
        to: usize,
    },
    oct: void,
    bksp: void,

    pub fn is_valid(self: @This()) bool {
        return switch (self) {
            .append => |value| return value < 10,
            .mult => |value| return value < 10,
            .div => |value| return value > 0 and value < 10,
            .subst => |subst| return subst.from < 10 and subst.to < 10,
            .oct => true,
            .bksp => true,
        };
    }
};

fn parse_button(button_str: []const u8) !Button {
    if (button_str.len < 3) return error.Invalid;
    if (button_str[0] != '[') return error.Invalid;

    // parse mult
    if (button_str.len == 4 and //
        button_str[1] == '*' and //
        std.ascii.isDigit(button_str[2]) and
        button_str[3] == ']') //
        return .{ .mult = button_str[2] - '0' };

    // parse div
    if (button_str.len == 4 and //
        button_str[1] == '/' and //
        std.ascii.isDigit(button_str[2]) and //
        button_str[3] == ']') //
        return .{ .div = button_str[2] - '0' };

    // parse append
    if (button_str.len == 3 and //
        std.ascii.isDigit(button_str[1]) and //
        button_str[2] == ']') //
        return .{ .append = button_str[1] - '0' };

    // parse subst (e.g. ->)
    if (button_str.len == 6 and //
        std.ascii.isDigit(button_str[1]) and //
        std.mem.eql(u8, "->", button_str[2..4]) and //
        std.ascii.isDigit(button_str[4]) and //
        button_str[5] == ']') //
        return .{ .subst = .{ .from = button_str[1] - '0', .to = button_str[4] - '0' } };

    // parse oct
    if (button_str.len == 5 and //
        std.mem.eql(u8, "oct", button_str[1..4]) and //
        button_str[4] == ']') //
        return .{ .oct = {} };

    // parse bksp
    if (button_str.len == 6 and //
        std.mem.eql(u8, "bksp", button_str[1..5]) and //
        button_str[5] == ']') //
        return .{ .bksp = {} };

    return error.Invalid;
}

fn press_button_sequence(button_seq: []const Button) usize {
    var result: usize = 0;
    for (button_seq) |button| result = press_button(result, button);
    return result;
}

fn press_button(value: usize, button: Button) usize {
    std.debug.assert(button.is_valid());
    return switch (button) {
        .append => |digit| (value * 10) + digit,
        .mult => |digit| value * digit,
        .div => |digit| value / digit,

        // This one was annoying to track down, but we have to special-case "subst from zero" for
        // the empty starting value case.
        .subst => |subst| if (value == 0 and subst.from == 0) subst.to else apply_subst(value, subst),
        .oct => apply_oct(value),
        .bksp => value / 10,
    };
}

fn apply_subst(value: usize, subst: anytype) usize {
    if (value == 0) return 0;
    const digit = value % 10;
    const result = if (digit == subst.from) subst.to else digit;
    return result + 10 * apply_subst(value / 10, subst);
}

fn apply_oct(value: usize) usize {
    if (value == 0) return 0;
    const digit = value % 8;
    return digit + 10 * apply_oct(value / 8);
}

const testing = std.testing;

test "single button presses" {
    // mult
    try testing.expectEqual(0, press_button(0, .{ .mult = 2 }));
    try testing.expectEqual(36, press_button(4, .{ .mult = 9 }));
    try testing.expectEqual(0, press_button(67, .{ .mult = 0 }));
    try testing.expectEqual(400, press_button(400, .{ .mult = 1 }));

    // div
    try testing.expectEqual(0, press_button(0, .{ .div = 1 }));
    try testing.expectEqual(65, press_button(65, .{ .div = 1 }));
    try testing.expectEqual(1, press_button(5, .{ .div = 5 }));
    try testing.expectEqual(0, press_button(7, .{ .div = 9 }));
    try testing.expectEqual(20, press_button(41, .{ .div = 2 }));

    // append
    try testing.expectEqual(6, press_button(0, .{ .append = 6 }));
    try testing.expectEqual(102, press_button(10, .{ .append = 2 }));
    try testing.expectEqual(7780, press_button(778, .{ .append = 0 }));

    // subst
    try testing.expectEqual(7, press_button(1, .{ .subst = .{ .from = 1, .to = 7 } }));
    try testing.expectEqual(9, press_button(0, .{ .subst = .{ .from = 0, .to = 9 } }));
    try testing.expectEqual(404, press_button(101, .{ .subst = .{ .from = 1, .to = 4 } }));
    try testing.expectEqual(6871, press_button(6821, .{ .subst = .{ .from = 2, .to = 7 } }));

    // oct
    try testing.expectEqual(1, press_button(1, .{ .oct = {} }));
    try testing.expectEqual(10, press_button(8, .{ .oct = {} }));
    try testing.expectEqual(11, press_button(9, .{ .oct = {} }));
    try testing.expectEqual(673, press_button(443, .{ .oct = {} }));
    try testing.expectEqual(173, press_button(123, .{ .oct = {} }));
    try testing.expectEqual(255, press_button(173, .{ .oct = {} }));

    // bksp
    try testing.expectEqual(1, press_button(11, .{ .bksp = {} }));
    try testing.expectEqual(0, press_button(0, .{ .bksp = {} }));
    try testing.expectEqual(70, press_button(701, .{ .bksp = {} }));
    try testing.expectEqual(71, press_button(710, .{ .bksp = {} }));
}

test "button press sequences" {
    try testing.expectEqual(0, press_button_sequence(&[_]Button{}));
    try testing.expectEqual(1, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[oct]"), try parse_button("[bksp]") }));
    try testing.expectEqual(2, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[/2]"), try parse_button("[/2]") }));
    try testing.expectEqual(4, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[/2]") }));
    try testing.expectEqual(5, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[oct]"), try parse_button("[/2]") }));
    try testing.expectEqual(8, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[*9]"), try parse_button("[bksp]") }));
    try testing.expectEqual(9, press_button_sequence(&[_]Button{try parse_button("[9]")}));
    try testing.expectEqual(11, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[oct]") }));
    try testing.expectEqual(13, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[oct]"), try parse_button("[oct]") }));
    try testing.expectEqual(36, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[/2]"), try parse_button("[*9]") }));
    try testing.expectEqual(40, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[*9]"), try parse_button("[/2]") }));
    try testing.expectEqual(49, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[9]"), try parse_button("[/2]") }));
    try testing.expectEqual(81, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[*9]") }));
    try testing.expectEqual(89, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[*9]"), try parse_button("[1->9]") }));
    try testing.expectEqual(99, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[9]") }));
    try testing.expectEqual(119, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[oct]"), try parse_button("[9]") }));
    try testing.expectEqual(121, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[*9]"), try parse_button("[oct]") }));
    try testing.expectEqual(143, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[9]"), try parse_button("[oct]") }));
    try testing.expectEqual(729, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[*9]"), try parse_button("[*9]") }));
    try testing.expectEqual(819, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[*9]"), try parse_button("[9]") }));
    try testing.expectEqual(891, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[9]"), try parse_button("[*9]") }));
    try testing.expectEqual(999, press_button_sequence(&[_]Button{ try parse_button("[9]"), try parse_button("[9]"), try parse_button("[9]") }));
}

const EXAMPLE_INPUT = "[9] [*9] [/2] [1->9] [oct] [bksp]";

test "part 1 example input" {
    try testing.expectEqual(4268, part_1(testing.allocator, EXAMPLE_INPUT));
}

test "part 2 example input" {
    try testing.expectEqual(35332647, part_2(testing.allocator, EXAMPLE_INPUT));
}

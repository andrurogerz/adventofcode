//! https://adventofcode.com/2026/day/6
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const input = @embedFile("input.txt");
    {
        const result = try part_1(init.gpa, input);
        std.debug.print("part 1 result: {}\n", .{result});
    }
}

const NodeSet = std.AutoHashMapUnmanaged(usize, void);
const Graph = std.AutoHashMapUnmanaged(usize, NodeSet);

pub fn part_1(allocator: std.mem.Allocator, comptime input: []const u8) !usize {
    var arena: std.heap.ArenaAllocator = .init(allocator);
    defer arena.deinit();
    const arena_allocator = arena.allocator();

    var graph: Graph = try parse_graph(arena_allocator, input);
    //debug_print_graph(&graph);

    // Assume the graph has a well-formed square grid layout based on the
    // problem definitions. To determine the center node in the graph, start by
    // identifying the four corners. If it is well-formed, there will be exactly
    // four nodes with two connected nodes.
    const corners = try find_corners(&graph);
    std.debug.print("corners: {any}\n", .{corners});

    // Once we have the four corners, we need to find the node that is equal
    // min distance from each of the four corners. There must be only one if
    // the square is well-formed with a single center node.
    var graph_iter = graph.iterator();
    while (graph_iter.next()) |node| {
        if (node.value_ptr.count() > 4) return error.InvalidGraphNode;

        // Only interior examine graph nodes (4 connections)
        if (node.value_ptr.count() != 4) continue;
        var distance_to_corners: [4]usize = undefined;
        for (0..4) |corner_idx| {
            //std.debug.print("{} -> {} : ", .{ node.key_ptr.*, corners[corner_idx] });

            distance_to_corners[corner_idx] = try min_distance(arena_allocator, &graph, node.key_ptr.*, corners[corner_idx]);

            if (distance_to_corners[corner_idx] == std.math.maxInt(usize)) return error.InvalidGraph;
            //std.debug.print("{}\n", .{ distance_to_corners[corner_idx] });
        }

        if (distance_to_corners[0] == distance_to_corners[1] and //
            distance_to_corners[1] == distance_to_corners[2] and //
            distance_to_corners[3] == distance_to_corners[3]) return node.key_ptr.*;
    }

    return 0;
}

fn parse_graph(allocator: std.mem.Allocator, comptime input: []const u8) !Graph {
    var graph: Graph = .empty;

    var instruction_iter = std.mem.tokenizeAny(u8, input, " \n");
    while (instruction_iter.next()) |instruction| {
        var light_iter = std.mem.tokenizeScalar(u8, instruction, '-');
        const light_id_str = light_iter.next() orelse return error.Unexpected;
        const light_id = try std.fmt.parseInt(usize, light_id_str, 10);

        const connections_str = light_iter.next() orelse return error.Unexpected;
        if (light_iter.next()) |_| return error.Unexpected;

        var connection_str_iter = std.mem.tokenizeScalar(u8, connections_str, ',');
        while (connection_str_iter.next()) |node_id_str| {
            const node_id = try std.fmt.parseInt(usize, node_id_str, 10);
            std.debug.assert(node_id < 5000);
            try add_graph_connection(allocator, &graph, light_id, node_id);
        }
    }

    return graph;
}

fn add_graph_connection(allocator: std.mem.Allocator, graph: *Graph, node_1: usize, node_2: usize) !void {
    const edges = [_][2]usize{ .{ node_1, node_2 }, .{ node_2, node_1 } };
    for (edges) |edge| {
        const record = try graph.getOrPut(allocator, edge[0]);
        if (!record.found_existing) record.value_ptr.* = .empty;
        try record.value_ptr.put(allocator, edge[1], {});
    }
}

fn debug_print_graph(graph: *const Graph) void {
    var graph_iter = graph.iterator();
    while (graph_iter.next()) |node| {
        std.debug.print("{}:", .{node.key_ptr.*});
        var value_iter = node.value_ptr.keyIterator();
        while (value_iter.next()) |value| std.debug.print("{},", .{value.*});
        std.debug.print("\n", .{});
    }
}

fn find_corners(graph: *const Graph) ![4]usize {
    var corners: [4]usize = undefined;
    var idx: usize = 0;

    var graph_iter = graph.iterator();
    while (graph_iter.next()) |node| {
        if (node.value_ptr.count() != 2) continue;
        if (idx >= corners.len) return error.TooManyCorners;
        corners[idx] = node.key_ptr.*;
        idx += 1;
    }

    if (idx != corners.len) return error.InsufficientCorners;
    return corners;
}

fn min_distance(allocator: std.mem.Allocator, graph: *const Graph, start_node_id: usize, end_node_id: usize) !usize {
    var deque: std.Deque(usize) = .empty;

    var distances: std.AutoHashMapUnmanaged(usize, usize) = .empty;

    try deque.pushBack(allocator, start_node_id);
    try distances.put(allocator, start_node_id, 0);

    while (deque.popFront()) |node_id| {
        const distance = distances.get(node_id) orelse return error.Unexpected;
        const edges = graph.get(node_id) orelse return error.InvalidGraph;
        var edges_iter = edges.keyIterator();
        while (edges_iter.next()) |next_node_id_ptr| {
            const next_node_id = next_node_id_ptr.*;
            if (next_node_id == end_node_id) return distance + 1;
            if (distances.contains(next_node_id)) continue; // no back-tracking
            try distances.put(allocator, next_node_id, distance + 1);
            try deque.pushBack(allocator, next_node_id);
        }
    }

    return error.InvalidGraph;
}

const testing = std.testing;

const EXAMPLE_INPUT =
    \\7-8
    \\6-9,8
    \\1-4,6
    \\5-7,6,2
    \\9-2,4
    \\3-1
    \\8-3
;

test "part 1 example input" {
    try testing.expectEqual(6, part_1(testing.allocator, EXAMPLE_INPUT));
}

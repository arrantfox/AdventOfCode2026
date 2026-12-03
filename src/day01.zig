const std = @import("std");

const Tuple = struct { id: u64, number: u64 };

fn sortByNumberDsc(_: void, a: Tuple, b: Tuple) bool {
    return a.number > b.number;
}

fn sortByNumberAsc(_: void, a: Tuple, b: Tuple) bool {
    return a.number < b.number;
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    var map: std.AutoHashMap(u64, u64) = .init(gpa);
    defer map.deinit();

    var lines = std.mem.splitScalar(u8, input, '\n');

    while (lines.next()) |line| {
        if (line.len == 0) {
            break;
        }

        const k = try std.fmt.parseInt(u64, line, 10);
        const v = (map.get(k) orelse 0) + 1;
        try map.put(k, v);
    }


    var elements: std.ArrayList(Tuple) = try .initCapacity(gpa, map.count());
    defer elements.deinit(gpa);

    var it = map.iterator();
    while (it.next()) |e| {
        elements.appendAssumeCapacity(.{ .id = e.key_ptr.*, .number = e.value_ptr.* });
    }

    std.mem.sort(Tuple, elements.items, {}, sortByNumberDsc);
    const result = elements.items[0].id * elements.items[1].id * elements.items[2].id;

    return gpa.print("{any}", .{result});
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    var map: std.AutoHashMap(u64, u64) = .init(gpa);
    defer map.deinit();

    var lines = std.mem.splitScalar(u8, input, '\n');

    while (lines.next()) |line| {
        if (line.len == 0) {
            break;
        }

        const k = try std.fmt.parseInt(u64, line, 10);
        const v = (map.get(k) orelse 0) + 1;
        try map.put(k, v);
    }


    var elements: std.ArrayList(Tuple) = try .initCapacity(gpa, map.count());
    defer elements.deinit(gpa);

    var it = map.iterator();
    while (it.next()) |e| {
        elements.appendAssumeCapacity(.{ .id = e.key_ptr.*, .number = e.value_ptr.* });
    }

    std.mem.sort(Tuple, elements.items, {}, sortByNumberAsc);
    const result = elements.items[0].id * elements.items[1].id * elements.items[2].id;

    return gpa.print("{any}", .{result});
}

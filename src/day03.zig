const std = @import("std");

const Tree = struct {
    x: usize,
    y: usize,
};

fn parse(gpa: std.mem.Allocator, input: []const u8) !struct { std.AutoHashMapUnmanaged(Tree, void), usize } {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, input, &[_]u8{ ' ', '\n', '\t' }), '\n');
    const width = (lines.peek() orelse unreachable).len;

    var trees: std.AutoHashMapUnmanaged(Tree, void) = .empty;

    var y: usize = 0;
    while (lines.next()) |l| {
        for (l, 0..) |c, x| {
            if (c == '#') {
                try trees.put(gpa, .{ .x = x, .y = y }, {});
            }
        }
        y += 1;
    }

    return .{trees, width};
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    var trees, const width = try parse(gpa, input);
    defer trees.deinit(gpa);

    var squares: usize = 0;
    var it = trees.keyIterator();
    while (it.next()) |t| {
        for (1..(width - t.x)) |l| {
            if (trees.contains(.{ .x = t.x + l, .y = t.y })
            and trees.contains(.{ .x = t.x,     .y = t.y + l })
            and trees.contains(.{ .x = t.x + l, .y = t.y + l })) {
                squares += 1;
            }
        }
    }

    return gpa.print("{any}", .{squares});
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    var trees, const width = try parse(gpa, input);
    defer trees.deinit(gpa);

    _ = width;

    var squares: usize = 0;
    var it = trees.keyIterator();
    while (it.next()) |t1| {
        var it2 = trees.keyIterator();
        while (it2.next()) |t2| {
            if (t1.x == t2.x and t1.y == t2.y) {
                continue;
            }
            if (t1.x >= t2.x or t1.y > t2.y) {
                continue;
            }

            const dx = t2.x - t1.x;
            const dy = t2.y - t1.y;

            if (t1.x < dy or t2.x < dy) {
                continue;
            }

            if (trees.contains(.{ .x = t1.x - dy, .y = t1.y + dx })
            and trees.contains(.{ .x = t2.x - dy, .y = t2.y + dx })) {
                squares += 1;
            }

        }
    }

    return gpa.print("{any}", .{squares});
}

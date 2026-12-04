const std = @import("std");

const Color = enum {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,
    any,
};

fn colorFromChar(c: u8) Color {
    return switch (c) {
        'r' => .red,
        'o' => .orange,
        'y' => .yellow,
        'g' => .green,
        'b' => .blue,
        'v' => .violet,
        '?' => .any,
        else => unreachable,
    };
}

fn sameColor(a: Color, b: Color) bool {
    return a == .any or b == .any or a == b;
}

fn canPrint(instructionNum: usize, barcode: []Color) bool {
    if (instructionNum > barcode.len) {
        return false;
    }

    for (0..instructionNum) |i| {
        var color = barcode[i];
        var pos = i + instructionNum;

        while (pos < barcode.len) {
            if (!sameColor(color, barcode[pos])) {
                return false;
            }

            if (color == .any) {
                color = barcode[pos];
            }

            pos += instructionNum;
        }
    }
    return true;
}

fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, &[_]u8{ ' ', '\n', '\t' });
}

fn parse(arena: std.mem.Allocator, input: []const u8) ![][]Color {
    const trimmedInput = trim(input);

    const linesNum = std.mem.countScalar(u8, trimmedInput, '\n') + 1;
    var lines = std.mem.splitScalar(u8, input, '\n');

    var result = try arena.alloc([]Color, linesNum);
    for (0..linesNum) |i| {
        const line = trim(lines.next().?);
        result[i] = try arena.alloc(Color, line.len);

        for (line, 0..) |c, j| {
            result[i][j] = colorFromChar(c);
        }
    }
    return result;
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    var colorsArena = std.heap.ArenaAllocator.init(gpa);
    defer colorsArena.deinit();

    const colors = try parse(colorsArena.allocator(), input);

    var result: usize = 0;
    var n: usize = 0;
    for (colors) |barcode| {
        for (1..barcode.len + 1) |l| {
            if (canPrint(l, barcode)) {
                result += l;
                n += 1;
                break;
            }
        }
    }
    return gpa.print("{any}", .{result});
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    const trimmedInput = trim(input);
    var lines = std.mem.splitScalar(u8, trimmedInput, '\n');
    var slices = try gpa.alloc([]const u8, std.mem.countScalar(u8, trimmedInput, '\n') + 1);
    defer gpa.free(slices);

    var n: usize = 0;
    while (lines.next()) |l| {
        slices[n] = l;
        n += 1;
    }

    const newInput = try std.mem.concat(gpa, u8, slices);
    defer gpa.free(newInput);

    const result = try part1(gpa, newInput);
    return result;
}

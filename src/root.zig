//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

pub const utils = @import("utils.zig");

const day = struct {
    part1: *const fn (std.mem.Allocator, []const u8) anyerror![]const u8,
    part2: *const fn (std.mem.Allocator, []const u8) anyerror![]const u8,
};

pub const days = [_]day{
    toDay(@import("day01.zig")),
    toDay(@import("day02.zig")),
    toDay(@import("day03.zig")),
    toDay(@import("day04.zig")),
    toDay(@import("day05.zig")),
};

fn toDay(comptime T: type) day {
    return .{
        .part1 = T.part1,
        .part2 = T.part2,
    };
}

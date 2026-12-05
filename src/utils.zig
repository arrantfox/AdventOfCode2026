const std = @import("std");

pub fn trimString(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, &[_]u8{ ' ', '\n', '\t' });
}

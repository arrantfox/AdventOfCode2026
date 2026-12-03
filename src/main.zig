const aoc = @import("AdventOfCode2026");
const std = @import("std");
const Io = std.Io;

const days = aoc.days;

const AdventOfCode2026 = @import("AdventOfCode2026");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const gpa = init.gpa;
    const io = init.io;

    const args = try init.minimal.args.toSlice(arena);
    const day: usize = if (args.len >= 2) blk: {
        break :blk std.fmt.parseInt(usize, args[1], 10) catch 1;
    } else 1;

    if (day > days.len or day == 0) {
        std.debug.print("Err: Invalid day {d}. Day should be <= {d} and > 0 \n", .{ day, days.len });
        return;
    }

    const example = false;

    const inputPath = try arena.print("./inputs/day{d:02}{s}",.{day, if (example) "_example" else ""});
    const input = try std.Io.Dir.readFileAlloc(.cwd(), io, inputPath, arena, .unlimited);

    const output1 = try days[day - 1].part1(gpa, input);
    defer gpa.free(output1);
    std.debug.print("part1 output: {s}\n", .{output1});

    const output2 = try days[day - 1].part2(gpa, input);
    defer gpa.free(output2);
    std.debug.print("part2 output: {s}\n", .{output2});
}

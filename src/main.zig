const aoc = @import("AdventOfCode2026");
const std = @import("std");
const Io = std.Io;

const days = aoc.days;

const AdventOfCode2026 = @import("AdventOfCode2026");

fn printHelpAndExit(io: Io, programName: []const u8) noreturn {
    var buffer: [128]u8 = @splat(0);
    var writer = std.Io.File.stdout().writerStreaming(io, &buffer);

    writer.interface.print("Usage: {s} [-p <1|2>] [-i <path>] [-e] <day>\n", .{programName}) catch std.process.exit(2);
    writer.flush() catch std.process.exit(2);

    std.process.exit(1);
}

const Part = enum {
    part1,
    part2,
    both,
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const gpa = init.gpa;
    const io = init.io;

    var day: ?usize = null;
    var part: Part = .both;
    var example = false;
    var inputPath: ?[]const u8 = null;

    var args = init.minimal.args.iterate();
    defer args.deinit();
    const programName = args.next() orelse unreachable;

    while (args.next()) |a| {
        if (std.mem.eql(u8, a, "-e")) {
            example = true;
        } else if (std.mem.eql(u8, a, "-p")) {
            const p = args.next() orelse printHelpAndExit(io, programName);
            if (std.mem.eql(u8, p, "1")) {
                part = .part1;
            } else if (std.mem.eql(u8, p, "2")) {
                part = .part2;
            } else {
                printHelpAndExit(io, programName);
            }
        } else if (std.mem.eql(u8, a, "-i")) {
            inputPath = args.next() orelse printHelpAndExit(io, programName);
        } else {
            day = std.fmt.parseInt(usize, a, 10) catch printHelpAndExit(io, programName);
        }
    }

    if (day == null) {
        printHelpAndExit(io, programName);
    }
    if (day.? > days.len or day.? == 0) {
        std.debug.print("Err: Invalid day {d}. Day should be > 0 and <= {d}\n\n", .{ day.?, days.len });
        printHelpAndExit(io, programName);
    }
    if (inputPath == null) {
        inputPath = try arena.print("./inputs/day{d:02}{s}", .{ day.?, if (example) "_example" else "" });
    }

    const input = try std.Io.Dir.readFileAlloc(.cwd(), io, inputPath.?, arena, .unlimited);

    if (part == .part1 or part == .both) {
        const output1 = try days[day.? - 1].part1(gpa, input);
        defer gpa.free(output1);
        std.debug.print("part1 output: {s}\n", .{output1});
    }
    if (part == .part2 or part == .both) {
        const output2 = try days[day.? - 1].part2(gpa, input);
        defer gpa.free(output2);
        std.debug.print("part2 output: {s}\n", .{output2});
    }
}

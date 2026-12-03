const std = @import("std");

fn colorPosition(color: u8) u3 {
    return switch (color) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => unreachable,
    };
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    const trimmedInput = std.mem.trim(u8, input, &[_]u8{ '\n', ' ', '\t' });

    var result: usize = 0;

    var currentPos = colorPosition('r');
    for (trimmedInput) |char| {
        const command = colorPosition(char);

        if (command <= currentPos) {
            result += 6 - (currentPos - command);
        } else {
            result += command - currentPos;
        }

        currentPos = colorPosition(char);
    }
    return gpa.print("{d}", .{result});
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    const trimmedInput = std.mem.trim(u8, input, &[_]u8{ '\n', ' ', '\t' });

    var commands: [6]usize = @splat(0);
    for (trimmedInput) |char| {
        commands[colorPosition(char)] += 1;
    }

    var result: usize = 0;
    var currentPos = colorPosition('r');
    while (!std.mem.allEqual(usize, &commands, 0)) {
        var next: u3 = 0;
        for (0..5) |i| {
            const d = 6 - i;

            next = @intCast((@as(usize, currentPos) + d) % 6);
            if (commands[next] > 0) {
                break;
            }
        }

        // std.debug.print("{d}\n", .{result});

        if (next == currentPos) {
            result += 6 * commands[next];
            commands[next] = 0;
        } else {
            if (next <= currentPos) {
                result += 6 - (currentPos - next);
            } else {
                result += next - currentPos;
            }
            commands[next] -= 1;
            currentPos = next;
        }


    }

    return gpa.print("{any}", .{result});
}

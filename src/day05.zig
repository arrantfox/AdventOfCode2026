const std = @import("std");

const ButtonType = enum { append, multiply, divide, replace, octal, backspace };

const Button = union(ButtonType) {
    append: u8,
    multiply: u8,
    divide: u8,
    replace: struct { u8, u8 },
    octal: void,
    backspace: void,
};

fn parse(gpa: std.mem.Allocator, input: []const u8) ![]Button {
    const buttonNum: usize = std.mem.countScalar(u8, input, '[');
    var buttons = try gpa.alloc(Button, buttonNum);

    var buttonStrings = std.mem.splitScalar(u8, input, ' ');
    for (0..buttonNum) |i| {
        const s = buttonStrings.next().?;

        if (s[1] == '*') {
            buttons[i] = .{ .multiply = s[2] - 48 };
        } else if (s[1] == '/') {
            buttons[i] = .{ .divide = s[2] - 48 };
        } else if (s[1] == 'o') {
            buttons[i] = .{ .octal = {} };
        } else if (s[1] == 'b') {
            buttons[i] = .{ .backspace = {} };
        } else if (s[2] == '-') {
            buttons[i] = .{ .replace = .{ s[1], s[4] } };
        } else {
            buttons[i] = .{ .append = s[1] - 48 };
        }
    }

    return buttons;
}

fn pressButton(button: Button, number: usize) !usize {
    return switch (button) {
        .append => |n| number * 10 + n,
        .multiply => |n| number * n,
        .divide => |n| @divFloor(number, n),
        .replace => |a| {
            var buffer: [32]u8 = undefined;
            const s = try std.fmt.bufPrint(&buffer, "{d}", .{number});
            std.mem.replaceScalar(u8, s, a.@"0", a.@"1");
            return std.fmt.parseInt(usize, s, 10);
        },
        .octal => {
            var buffer: [32]u8 = undefined;
            const o = try std.fmt.bufPrint(&buffer, "{o}", .{number});
            return try std.fmt.parseInt(usize, o, 10);
        },
        .backspace => @divFloor(number, 10),
    };
}

fn generateNumbers(
    gpa: std.mem.Allocator,
    buttons: []Button,
    pressesLeft: usize,
) !std.AutoHashMapUnmanaged(usize, void) {
    var numbers: std.AutoHashMapUnmanaged(usize, void) = .empty;
    try numbers.put(gpa, 0, {});

    var newNumbers: std.ArrayList(usize) = .empty;
    defer newNumbers.deinit(gpa);

    for (0..pressesLeft) |_| {
        newNumbers.clearRetainingCapacity();

        for (buttons) |b| {
            var it = numbers.keyIterator();
            while (it.next()) |n| {
                try newNumbers.append(gpa, try pressButton(b, n.*));
            }
        }

        for (newNumbers.items) |n| {
            try numbers.put(gpa, n, {});
        }
    }
    return numbers;
}

fn generateNumbersWithMax(
    gpa: std.mem.Allocator,
    buttons: []Button,
    maxNumber: usize,
) !std.AutoHashMapUnmanaged(usize, void) {
    var numbers: std.AutoHashMapUnmanaged(usize, void) = .empty;

    var newNumbers: std.ArrayList(usize) = .empty;
    defer newNumbers.deinit(gpa);
    try newNumbers.append(gpa, 0);

    var prevNumbers: std.ArrayList(usize) = .empty;
    defer prevNumbers.deinit(gpa);

    while (true) {
        std.mem.swap(std.ArrayList(usize), &newNumbers, &prevNumbers);
        newNumbers.clearRetainingCapacity();

        for (buttons) |b| {
            for (prevNumbers.items) |n| {
                const num = try pressButton(b, n);
                if (num <= maxNumber and !numbers.contains(num)) {
                    try newNumbers.append(gpa, num);
                }
            }
        }

        if (newNumbers.items.len == 0) {
            break;
        }

        for (newNumbers.items) |n| {
            try numbers.put(gpa, n, {});
        }
    }
    return numbers;
}

pub fn part1(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    const buttons = try parse(gpa, input);
    defer gpa.free(buttons);

    var possibleNumbers = try generateNumbers(gpa, buttons, 3);
    defer possibleNumbers.deinit(gpa);

    var result: usize = 0;
    var it = possibleNumbers.keyIterator();
    while (it.next()) |n| {
        result += n.*;
    }

    return gpa.print("{any}", .{result});
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) ![]const u8 {
    const buttons = try parse(gpa, input);
    defer gpa.free(buttons);

    var possibleNumbers = try generateNumbersWithMax(gpa, buttons, 9999);
    defer possibleNumbers.deinit(gpa);

    var result: usize = 0;
    var it = possibleNumbers.keyIterator();
    while (it.next()) |n| {
        result += n.*;
    }

    return gpa.print("{any}", .{result});
}

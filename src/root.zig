// Caelum: Its the engine for handling printing logo with the Info.
const std = @import("std");
const vxrt = @import("vxrt");

pub inline fn isComptime(val: anytype) bool {
    return @TypeOf(.{val}).is_comptime;
}

pub const Shape = union(enum) {
    circle,
    box,
    ascii_box,
    custom: []const u8,
};

pub fn visibleWidth(line: []const u8) usize {
    var width: usize = 0;
    var i: usize = 0;
    while (i < line.len) {
        if (line[i] == 0x1b and i + 1 < line.len and line[i + 1] == '[') {
            i += 2;
            while (i < line.len and line[i] != 'm') {
                i += 1;
            }
            if (i < line.len) i += 1;
            continue;
        }
        if (line[i] >= 0x80 and line[i] <= 0xBF) {
            i += 1;
            continue;
        }
        width += 1;
        i += 1;
    }
    return width;
}

pub fn maxLogoWidth(logo: anytype) usize {
    var max: usize = 0;
    var lines = std.mem.splitScalar(u8, logo, '\n');
    while (lines.next()) |line| {
        const w = visibleWidth(line);
        if (w > max) max = w;
    }
    return max;
}

pub fn writeLogoWithInfo(logo: anytype, info: []const []const u8) void {
    var out = vxrt.OutBuf{};
    const max_w = maxLogoWidth(logo);
    var logo_lines = std.mem.splitScalar(u8, logo, '\n');
    var i: usize = 0;
    while (logo_lines.next()) |logo_line| : (i += 1) {
        const info_line: []const u8 = if (i < info.len) info[i] else "";
        const pad = max_w - visibleWidth(logo_line);
        vxrt.writeStrBuf(&out, logo_line);
        var p: usize = 0;
        while (p < pad) : (p += 1) {
            vxrt.writeStrBuf(&out, " ");
        }
        vxrt.writeStrBuf(&out, "  ");
        vxrt.writeStrBuf(&out, info_line);
        vxrt.writeStrBuf(&out, "\n");
    }
    vxrt.flush(&out);
}

pub const Info = struct {
    bufs: [16][256]u8 = undefined,
    lines: [16][]const u8 = undefined,
    count: usize = 0,

    pub fn add(self: *Info, line: []const u8) void {
        self.lines[self.count] = line;
        self.count += 1;
    }

    pub fn addFmt(self: *Info, comptime fmt: []const u8, args: anytype) void {
        const buf = &self.bufs[self.count];
        const line = std.fmt.bufPrint(buf, fmt, args) catch unreachable;
        self.lines[self.count] = line;
        self.count += 1;
    }

    pub fn addLabeled(self: *Info, label: []const u8, sep: []const u8, value: []const u8) void {
        self.addFmt("{s}{s} {s}", .{ label, sep, value });
    }

    pub fn addLabeledFmt(self: *Info, label: []const u8, sep: []const u8, comptime fmt: []const u8, args: anytype) void {
        const buf = &self.bufs[self.count];
        var out = vxrt.OutBuf{};
        vxrt.writeStrFmt(&out, "{s}{s} ", .{ label, sep });
        vxrt.writeStrFmt(&out, fmt, args);
        @memcpy(buf[0..out.len], out.data[0..out.len]);
        self.lines[self.count] = buf[0..out.len];
        self.count += 1;
    }
    pub fn addColors(self: *Info, shape: Shape) void {
        if (self.count + 2 > self.lines.len) return;
        self.lines[self.count] = writeColorRow(&self.bufs[self.count], shape, false);
        self.count += 1;
        self.lines[self.count] = writeColorRow(&self.bufs[self.count], shape, true);
        self.count += 1;
    }
    pub fn slice(self: *Info) []const []const u8 {
        return self.lines[0..self.count];
    }
};

fn writeColorRow(buf: []u8, shape: Shape, bright: bool) []const u8 {
    var tmp = vxrt.OutBuf{};
    const base: u8 = if (bright) 90 else 30;
    const bg_base: u8 = if (bright) 100 else 40;

    switch (shape) {
        .ascii_box => {
            var idx: u8 = 0;
            while (idx < 8) : (idx += 1) {
                vxrt.writeStrFmt(&tmp, "\x1b[{d}m   ", .{bg_base + idx});
            }
            vxrt.writeStrBuf(&tmp, "\x1b[0m");
        },
        else => {
            const glyph: []const u8 = switch (shape) {
                .circle => "●",
                .box => "■",
                .custom => |g| g,
                .ascii_box => unreachable,
            };
            var idx: u8 = 0;
            while (idx < 8) : (idx += 1) {
                vxrt.writeStrFmt(&tmp, "\x1b[{d}m{s} \x1b[0m", .{ base + idx, glyph });
            }
        },
    }

    @memcpy(buf[0..tmp.len], tmp.data[0..tmp.len]);
    return buf[0..tmp.len];
}

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const stardust = b.addModule("stardust", .{
        .root_source_file = b.path("../stardust/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    const caelum = b.addModule("caelum", .{
        .root_source_file = b.path("main.zig"),
        .target = target,
        .optimize = optimize,
    });
    caelum.addImport("stardust", stardust);
}

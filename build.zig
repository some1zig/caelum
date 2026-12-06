const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const vxrt = b.dependency("vxrt", .{
        .target = target,
        .optimize = optimize,
    });

    const caelum = b.addModule("caelum", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "vxrt", .module = vxrt.module("vxrt") },
        },
    });

    const tests = b.addTest(.{
        .root_module = caelum,
    });
    const run_tests = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run caelum tests");
    test_step.dependOn(&run_tests.step);
}

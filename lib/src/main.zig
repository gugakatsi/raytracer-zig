const std = @import("std");
const lib = @import("lib");

pub fn main() !void {
    DrawManager.beginFrame();
    defer DrawManager.endFrame();
    DrawManager.clearBackground();
}

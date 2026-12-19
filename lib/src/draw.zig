const rl = @import("raylib");

const c = @import("./color.zig");

pub const Draw = struct {
    pub fn putPixel(x: f32, y: f32, color: c.Color) void {
        rl.drawPixelV(.{ .x = x, .y = y }, color.toRl());
    }
};

pub const DrawManager = struct {
    pub fn init() void {}

    pub fn beginFrame() void {
        rl.beginDrawing();
    }

    pub fn endFrame() void {
        rl.endDrawing();
    }

    pub fn clearBackground() void {
        rl.clearBackground(.black);
    }
};

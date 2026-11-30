const rl = @import("raylib");

const c = @import("./color");

pub const Canvas = struct {
    w: f32 = 0,
    h: f32 = 0,

    pub fn putPixel(x: f32, y: f32, color: c.Color) !void {
        rl.drawPixelV(.{ .x = x, .y = y }, color.toRl());
    }
};

const Coordinate = @import("./coordinates.zig").Coordinate;

pub const Canvas = struct {
    w: f32 = 0,
    h: f32 = 0,

    pub fn toViewPort(self: *Canvas, x: f32, y: f32, vw: f32, vh: f32, distance: f32) Coordinate {
        return .{ .x = x * vw / self.w, .y = y * vh / self.h, .z = distance };
    }
};

pub const Coordinate = struct {
    x: f32 = 0.0,
    y: f32 = 0.0,
    z: f32 = 0.0,

    pub fn convertToCentral(x: f32, y: f32, w: f32, h: f32) Coordinate {
        return .{ .x = w / 2 + x, .y = h / 2 - y };
    }
};

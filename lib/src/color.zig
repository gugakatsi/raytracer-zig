const rl = @import("raylib");

pub const Color = struct {
    r: u8,
    g: u8,
    b: u8,
    a: u8,

    pub const white = Color{
        .r = 255,
        .g = 255,
        .b = 255,
        .a = 255,
    };

    pub fn toRl(self: Color) rl.Color {
        return rl.Color{
            .r = self.r,
            .g = self.g,
            .b = self.b,
            .a = self.a,
        };
    }

    pub fn scale(self: Color, intensity: f32) Color {
        return .{
            .r = scaleChannel(self.r, intensity),
            .g = scaleChannel(self.g, intensity),
            .b = scaleChannel(self.b, intensity),
            .a = self.a,
        };
    }
};

fn scaleChannel(channel: u8, intensity: f32) u8 {
    const value: f32 = @floatFromInt(channel);
    return @intFromFloat(
        @min(@max(value * intensity, 0.0), 255.0),
    );
}

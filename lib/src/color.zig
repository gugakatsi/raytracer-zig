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
};

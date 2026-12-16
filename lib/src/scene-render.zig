const Scene = @import("./scene").Scene;
const Coordinate = @import("./coordinates").Coordinate;
const RayTracer = @import("./raytracer");
const Draw = @import("./draw").Draw;

pub const SceneRenderer = struct {
    scene: *Scene,
    canvas: *Canvas,
    rayTracer: *RayTracer.RayTracer,

    pub fn init() !void {}

    pub fn deinit() !void {}

    pub fn render() !void {
        const rayOrigin = Coordinate {
            .x: 0.0,
            .y: 0.0,
            .z: 0.0,
        };

        var x: f32 = -self.canvas.w / 2.0;
        while (x <= self.canvas.w / 2.0) : (x += 1.0) {
            var y: f32 = -self.canvas.h/2.0;
            while (y <= self.canvas.h/2.0) : (y += 1.0) {
                const D = self.canvas.toViewPort(x, y, 1)
                const color = self.rayTracer.traceRay(rayOrigin, D, 1, -std.math.inf(f32));
                Draw.putPixel(x, y, color);
            }
        }
    }
};

const std = @import("std");

const Canvas = @import("./canvas.zig").Canvas;

const Scene = @import("./scene.zig").Scene;
const Coordinate = @import("./coordinates.zig").Coordinate;
const RayTracer = @import("./raytracer.zig");
const Draw = @import("./draw.zig").Draw;

pub const SceneRenderer = struct {
    scene: *Scene,
    canvas: *Canvas,
    rayTracer: *RayTracer.RayTracer,

    viewportW: f32 = 1.0,
    viewportH: f32 = 1.0,
    projectionDistance: f32 = 1.0,

    pub fn init(
        scene: *Scene,
        canvas: *Canvas,
        rayTracer: *RayTracer.RayTracer,
    ) SceneRenderer {
        return .{
            .scene = scene,
            .canvas = canvas,
            .rayTracer = rayTracer,
        };
    }

    pub fn deinit() !void {}

    pub fn render(self: *SceneRenderer) void {
        const rayOrigin = Coordinate{
            .x = 0.0,
            .y = 0.0,
            .z = 0.0,
        };

        var x: f32 = -self.canvas.w / 2.0;
        while (x <= self.canvas.w / 2.0) : (x += 1.0) {
            var y: f32 = -self.canvas.h / 2.0;
            while (y <= self.canvas.h / 2.0) : (y += 1.0) {
                const D = self.canvas.toViewPort(x, y, self.viewportW, self.viewportH, self.projectionDistance);
                const color = self.rayTracer.traceRay(rayOrigin, D, 1.0, std.math.inf(f32), 3);

                const screenX = self.canvas.w / 2.0 + x;
                const screenY = self.canvas.h / 2.0 - y;
                Draw.putPixel(screenX, screenY, color);
            }
        }
    }
};

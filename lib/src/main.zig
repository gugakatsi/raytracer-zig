const std = @import("std");
const lib = @import("lib");

const Scene = @import("./scene.zig").Scene;

pub fn createDemoScene(
    allocator: std.mem.Allocator,
) !Scene {
    var scene = Scene.init(allocator);
    errdefer scene.deinit();

    // Lights
    try scene.addLight(.{ .Ambient = .{
        .intensity = 0.2,
    } });

    try scene.addLight(.{ .Point = .{ .intensity = 0.6, .position = .{
        .x = 2,
        .y = 1,
        .z = 0,
    } } });

    try scene.addLight(.{ .Dir = .{ .intensity = 0.2, .direction = .{ .x = 1, .y = 4, .z = 4 } } });

    // floor
    try scene.add(.{
        .Sphere = .{
            .center = .{
                .x = 0,
                .y = -5001,
                .z = 0,
            },
            .r = 5000.0,
            .specular = 1000.0,
            .reflective = 0.2,
            .color = .{
                .r = 255,
                .g = 255,
                .b = 0,
                .a = 255,
            },
        },
    });

    // Red sphere
    try scene.add(.{
        .Sphere = .{
            .center = .{
                .x = 0,
                .y = -1,
                .z = 3,
            },
            .r = 1.0,
            .color = .{
                .r = 255,
                .g = 0,
                .b = 0,
                .a = 255,
            },
            .specular = 500.0,
            .reflective = 0.3,
        },
    });

    // Blue sphere
    try scene.add(.{
        .Sphere = .{
            .center = .{
                .x = 2,
                .y = 0,
                .z = 4,
            },
            .r = 1.0,
            .color = .{
                .r = 0,
                .g = 0,
                .b = 255,
                .a = 255,
            },
            .specular = 10.0,
            .reflective = 0.4,
        },
    });

    // Green sphere
    try scene.add(.{
        .Sphere = .{
            .center = .{
                .x = -2,
                .y = 0,
                .z = 4,
            },
            .r = 1.0,
            .color = .{
                .r = 0,
                .g = 255,
                .b = 0,
                .a = 255,
            },
            .specular = 1000.0,
            .reflective = 0.5,
        },
    });

    return scene;
}

const rl = @import("raylib");

const Canvas = @import("./canvas.zig").Canvas;
const RayTracer = @import("./raytracer.zig").RayTracer;
const SceneRenderer = @import("./scene-render.zig").SceneRenderer;

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    var scene = try createDemoScene(allocator);
    defer scene.deinit();

    var canvas = Canvas{
        .w = 600,
        .h = 600,
    };

    var rayTracer = RayTracer{ .scene = &scene };

    var renderer = SceneRenderer{
        .scene = &scene,
        .canvas = &canvas,
        .rayTracer = &rayTracer,

        .viewportW = 1.0,
        .viewportH = 1.0,
        .projectionDistance = 1.0,
    };

    rl.initWindow(600, 600, "Zig Ray Tracer");
    defer rl.closeWindow();

    rl.setTargetFPS(60);

    while (!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.white);

        renderer.render();
    }
}

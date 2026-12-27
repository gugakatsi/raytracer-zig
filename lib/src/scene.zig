const std = @import("std");

const c = @import("./color.zig");
const coords = @import("./coordinates.zig");

pub const SceneObj = union(enum) {
    Sphere: SphereObj,
};

pub const SphereObj = struct {
    color: c.Color,
    center: coords.Coordinate,
    r: f32,
    specular: f32 = 0.0,
    reflective: f32 = 0.0,
};

pub const LightSceneObj = union(enum) { Point: PointLight, Ambient: AmbientLight, Dir: DirLight };

pub const PointLight = struct {
    intensity: f32 = 0.0,
    position: coords.Coordinate,
};

pub const AmbientLight = struct {
    intensity: f32 = 0.0,
};

pub const DirLight = struct {
    intensity: f32 = 0.0,
    direction: coords.Coordinate,
};

pub const Scene = struct {
    allocator: std.mem.Allocator = undefined,
    sceneObjs: std.ArrayList(SceneObj) = .empty,
    lightObjs: std.ArrayList(LightSceneObj) = .empty,

    pub fn init(allocator: std.mem.Allocator) Scene {
        return .{
            .allocator = allocator,
            .sceneObjs = .empty,
            .lightObjs = .empty,
        };
    }

    pub fn deinit(self: *Scene) void {
        self.sceneObjs.deinit(self.allocator);
        self.lightObjs.deinit(self.allocator);
    }

    // Scene
    pub fn add(self: *Scene, obj: SceneObj) !void {
        try self.sceneObjs.append(self.allocator, obj);
    }

    pub fn getObjects(self: *const Scene) []const SceneObj {
        return self.sceneObjs.items;
    }

    pub fn count(self: *const Scene) usize {
        return self.sceneObjs.items.len;
    }

    pub fn clear(self: *Scene) void {
        self.sceneObjs.clearRetainingCapacity();
    }

    // Lights
    pub fn addLight(self: *Scene, obj: LightSceneObj) !void {
        try self.lightObjs.append(self.allocator, obj);
    }

    pub fn getLightObjects(self: *const Scene) []const SceneObj {
        return self.lightObjs.items;
    }

    pub fn countLights(self: *const Scene) usize {
        return self.lightObjs.items.len;
    }

    pub fn clearLights(self: *Scene) void {
        self.lightObjs.clearRetainingCapacity();
    }
};

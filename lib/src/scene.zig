const std = @import("std");

const c = @import("./color");
const coords = @import("./coordinates");

pub const SceneObj = union { Sphere: SphereObj };

pub const SphereObj = struct {
    color: c.Color,
    coords: coords.Coordinate,
    r: f32,
};

pub const Scene = struct {
    allocator: std.mem.allocator = null,
    sceneObjs: std.ArrayList(SceneObj) = .empty,

    pub fn init(self: *Scene) !void {
        self.sceneObjs = .empty;
    }

    pub fn deinit(self: *Scene) !void {
        self.sceneObjs.deinit(self.allocator);
    }
};

const std = @import("std");

const c = @import("./color.zig");
const coords = @import("./coordinates.zig");

pub const SceneObj = union(enum) { Sphere: SphereObj };

pub const SphereObj = struct {
    color: c.Color,
    center: coords.Coordinate,
    r: f32,
};

pub const Scene = struct {
    allocator: std.mem.Allocator = undefined,
    sceneObjs: std.ArrayList(SceneObj) = .empty,

    pub fn init(allocator: std.mem.Allocator) Scene {
        return .{
            .allocator = allocator,
            .sceneObjs = .empty,
        };
    }

    pub fn deinit(self: *Scene) void {
        self.sceneObjs.deinit(self.allocator);
    }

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
};

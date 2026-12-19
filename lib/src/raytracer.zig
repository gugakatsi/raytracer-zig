const std = @import("std");

const Scene = @import("./scene.zig");
const SceneObj = Scene.SceneObj;
const Coordinate = @import("./coordinates.zig").Coordinate;
const cc = @import("./color.zig");

const MathHelper = @import("./math-helper.zig");
const VecHelper = MathHelper.VectorHelper;

pub const RayTracer = struct {
    scene: *const Scene.Scene,

    pub fn traceRay(self: *RayTracer, rayOrigin: Coordinate, D: Coordinate, tMin: f32, tMax: f32) cc.Color {
        var closestT = std.math.inf(f32);
        var closesSceneObj: ?SceneObj = null;
        for (self.scene.getObjects()) |sceneObj| {
            switch (sceneObj) {
                .Sphere => |sphereObj| {
                    const intersection = self.intersectRaySphere(rayOrigin, D, sphereObj);
                    if (intersection.t1In(tMin, tMax) and intersection.t1 < closestT) {
                        closestT = intersection.t1;
                        closesSceneObj = .{ .Sphere = sphereObj };
                    }
                    if (intersection.t2In(tMin, tMax) and intersection.t2 < closestT) {
                        closestT = intersection.t2;
                        closesSceneObj = .{ .Sphere = sphereObj };
                    }
                },
            }
        }
        const obj = closesSceneObj orelse return cc.Color.white;
        return switch (obj) {
            .Sphere => |sphereObj| {
                return sphereObj.color;
            },
        };
    }

    pub fn intersectRaySphere(self: *RayTracer, rayOrigin: Coordinate, D: Coordinate, sphere: Scene.SphereObj) RayIntersection {
        _ = self;
        const r = sphere.r;
        const CO = VecHelper.subAsVec3(rayOrigin, sphere.center); // FIXME

        const a = VecHelper.dotAsVec3(D, D);
        const b = 2 * VecHelper.dotAsVec3(CO, D);
        const c = VecHelper.dotAsVec3(CO, CO) - r * r;

        const discr = b * b - 4 * a * c;

        if (discr < 0) {
            return .{
                .t1 = std.math.inf(f32),
                .t2 = std.math.inf(f32),
            };
        }

        const t1 = (-b + @sqrt(discr)) / (2 * a);
        const t2 = (-b - @sqrt(discr)) / (2 * a);

        return .{
            .t1 = t1,
            .t2 = t2,
        };
    }
};

pub const RayIntersection = struct {
    t1: f32,
    t2: f32,

    pub fn t1In(self: RayIntersection, min: f32, max: f32) bool {
        return std.math.isFinite(self.t1) and
            self.t1 >= min and self.t1 <= max;
    }

    pub fn t2In(self: RayIntersection, min: f32, max: f32) bool {
        return std.math.isFinite(self.t2) and
            self.t2 >= min and self.t2 <= max;
    }
};

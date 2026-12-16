const std = @import("std");

const Scene = @import("./scene");
const SceneObj = Scene.SceneObj;
const Coordinate = @import("./coordinates").Coordinate;
const c = @import("./color");

pub const RayTracer = struct {
    sceneObjs: []SceneObj,

    pub fn traceRay(self: *RayTracer, rayOrigin: Coordinate, D: Coordinate, tMin: f32, tMax: f32) c.Color {
        var closestT = std.math.inf();
        var closesSceneObj: ?SceneObj = null;
        for (self.sceneObjs) |sceneObj| {
            switch(sceneObj) |_| {
                .Sphere => |sphereObj| {
                    const intersection = self.intersectRaySphere(rayOrigin, D, sphereObj);
                    if (intersection.t1In(tMin, tMax) and intersection.t1 < closestT) {
                        closestT = intersection.t1;
                        closesSceneObj = .{
                            .Sphere = sphereObj
                        };
                    }
                    if (intersection.t2In(tMin, tMax) and intersection.t1 < closestT) {
                        closestT = intersection.t2;
                        closesSceneObj = .{
                            .Sphere = sphereObj
                        };
                    }
                }
            }
        }
        if (closesSceneObj == null) {
            return Color{}; // Background Color
        }
        return switch(closesSceneObj) {
            .Sphere => |sphereObj| {
                return sphereObj.color;
            }
        }
    }

    pub fn intersectRaySphere(self: *RayTracer, rayOrigin: f32, D: Coordinate, sphere: SceneObj.SphereObj) RayIntersection {
        const r = sphere.r;
        const CO = rayOrigin - sphere.center; // FIXME

        const a = dot(D, D)
        const b = 2*dot(CO, D)
        const c = dot(CO, CO) - r*r

        const discr = b*b - 4*a*c;

        if disc < 0 {
            return .{
                .t1 = std.math.inf(),
                .t2 = std.math.inf(),
            };
        }

        const t1 = (-b + sqrt(discr)) / (2*a);
        const t2 = (-b - sqrt(discr)) / (2*a);

        return .{
            .t1 = t1,
            .t2 = t2,
        }
    }
};

pub const RayIntersection = struct {
    t1: f32,
    t2: f32,

    pub fn t1In() {}

    pub fn t2In() {}
};
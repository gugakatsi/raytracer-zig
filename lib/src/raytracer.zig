const std = @import("std");

const Scene = @import("./scene.zig");
const SceneObj = Scene.SceneObj;
const Coordinate = @import("./coordinates.zig").Coordinate;
const cc = @import("./color.zig");

const MathHelper = @import("./math-helper.zig");
const VecHelper = MathHelper.VectorHelper;

pub const RayTracer = struct {
    scene: *const Scene.Scene,

    pub fn traceRay(
        self: *RayTracer,
        rayOrigin: Coordinate,
        D: Coordinate,
        tMin: f32,
        tMax: f32,
    ) cc.Color {
        var closestT = std.math.inf(f32);
        var closestSceneObj: ?SceneObj = null;

        for (self.scene.getObjects()) |sceneObj| {
            switch (sceneObj) {
                .Sphere => |sphereObj| {
                    const intersection = self.intersectRaySphere(
                        rayOrigin,
                        D,
                        sphereObj,
                    );

                    if (intersection.t1In(tMin, tMax) and
                        intersection.t1 < closestT)
                    {
                        closestT = intersection.t1;
                        closestSceneObj = sceneObj;
                    }

                    if (intersection.t2In(tMin, tMax) and
                        intersection.t2 < closestT)
                    {
                        closestT = intersection.t2;
                        closestSceneObj = sceneObj;
                    }
                },
            }
        }

        // No intersection
        const obj = closestSceneObj orelse return cc.Color.white;

        // Intersection point
        const P = VecHelper.addAsVec3(
            rayOrigin,
            VecHelper.multVec3ByNum(D, closestT),
        );

        return switch (obj) {
            .Sphere => |sphereObj| blk: {
                // Surface normal
                const N = VecHelper.normalizeVec3(
                    VecHelper.subAsVec3(P, sphereObj.center),
                );

                const intensity = self.computeLighting(P, N, VecHelper.negVec3(D), sphereObj.specular);

                break :blk sphereObj.color.scale(intensity);
            },
        };
    }

    pub fn computeLighting(
        self: *RayTracer,
        P: Coordinate,
        N: Coordinate,
        V: Coordinate,
        specular: f32,
    ) f32 {
        var i: f32 = 0.0;

        for (self.scene.lightObjs.items) |lightObj| {
            switch (lightObj) {
                .Ambient => |obj| {
                    i += obj.intensity;
                },
                .Point => |obj| {
                    const L = VecHelper.subAsVec3(
                        obj.position,
                        P,
                    );

                    i += computeDiffuse(N, L, obj.intensity);
                    i += computeSpecular(N, L, V, obj.intensity, specular);
                },
                .Dir => |obj| {
                    const L = obj.direction;

                    i += computeDiffuse(N, L, obj.intensity);
                    i += computeSpecular(N, L, V, obj.intensity, specular);
                },
            }
        }

        return i;
    }

    fn computeSpecular(
        N: Coordinate,
        L: Coordinate,
        V: Coordinate,
        intensity: f32,
        specular: f32,
    ) f32 {
        if (specular < 0.0) return 0.0;

        const nDotL = VecHelper.dotAsVec3(N, L);

        if (nDotL <= 0.0) return 0.0;

        const R = VecHelper.subAsVec3(
            VecHelper.multVec3ByNum(N, 2.0 * nDotL),
            L,
        );

        const rDotV = VecHelper.dotAsVec3(R, V);

        if (rDotV <= 0.0) return 0.0;

        const denominator =
            VecHelper.lenVec3(R) * VecHelper.lenVec3(V);

        if (denominator == 0.0) return 0.0;

        const cosTheta = @min(rDotV / denominator, 1.0);

        return intensity * std.math.pow(
            f32,
            cosTheta,
            specular,
        );
    }

    fn computeDiffuse(
        N: Coordinate,
        L: Coordinate,
        intensity: f32,
    ) f32 {
        const nDotL = VecHelper.dotAsVec3(N, L);

        if (nDotL <= 0.0) return 0.0;

        const denominator =
            VecHelper.lenVec3(N) * VecHelper.lenVec3(L);

        if (denominator == 0.0) return 0.0;

        return intensity * nDotL / denominator;
    }

    pub fn intersectRaySphere(
        self: *RayTracer,
        rayOrigin: Coordinate,
        D: Coordinate,
        sphere: Scene.SphereObj,
    ) RayIntersection {
        _ = self;

        const r = sphere.r;
        const CO = VecHelper.subAsVec3(rayOrigin, sphere.center);

        const a = VecHelper.dotAsVec3(D, D);
        const b = 2.0 * VecHelper.dotAsVec3(CO, D);
        const c = VecHelper.dotAsVec3(CO, CO) - r * r;

        const discr = b * b - 4.0 * a * c;

        if (discr < 0.0 or a == 0.0) {
            return .{
                .t1 = std.math.inf(f32),
                .t2 = std.math.inf(f32),
            };
        }

        const sqrtDiscr = @sqrt(discr);

        return .{
            .t1 = (-b + sqrtDiscr) / (2.0 * a),
            .t2 = (-b - sqrtDiscr) / (2.0 * a),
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

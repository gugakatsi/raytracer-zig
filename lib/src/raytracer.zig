const std = @import("std");

const Scene = @import("./scene.zig");
const SceneObj = Scene.SceneObj;
const Coordinate = @import("./coordinates.zig").Coordinate;
const cc = @import("./color.zig");

const MathHelper = @import("./math-helper.zig");
const VecHelper = MathHelper.VectorHelper;

pub const RayTracer = struct {
    scene: *const Scene.Scene,

    const shadowEpsilon: f32 = 0.001;
    const reflectionEpsilon: f32 = 0.001;

    pub fn traceRay(
        self: *const RayTracer,
        rayOrigin: Coordinate,
        D: Coordinate,
        tMin: f32,
        tMax: f32,
        depth: i32,
    ) cc.Color {
        const hit = self.closestIntersection(
            rayOrigin,
            D,
            tMin,
            tMax,
        );

        // No intersection
        const obj = hit.closestSceneObj orelse return cc.Color.white;

        // Intersection point: P = O + tD
        const P = VecHelper.addAsVec3(
            rayOrigin,
            VecHelper.multVec3ByNum(D, hit.closestT),
        );

        return switch (obj) {
            .Sphere => |sphereObj| blk: {
                // Surface normal
                const N = VecHelper.normalizeVec3(
                    VecHelper.subAsVec3(P, sphereObj.center),
                );

                // View direction
                const V = VecHelper.negVec3(D);

                // Local surface lighting
                const intensity = self.computeLighting(
                    P,
                    N,
                    V,
                    sphereObj.specular,
                );

                const localColor = sphereObj.color.scale(intensity);

                // Material reflectivity
                const r = @min(
                    @max(sphereObj.reflective, 0.0),
                    1.0,
                );

                // Recursion termination
                if (depth <= 0 or r <= 0.0) {
                    break :blk localColor;
                }

                // Reflection direction
                const R = self.reflectRay(V, N);

                // Trace reflected ray recursively
                const reflectedColor = self.traceRay(
                    P,
                    R,
                    reflectionEpsilon,
                    std.math.inf(f32),
                    depth - 1,
                );

                // Combine local and reflected colors
                break :blk blendColors(
                    localColor,
                    reflectedColor,
                    r,
                );
            },
        };
    }

    pub fn reflectRay(
        self: *const RayTracer,
        R: Coordinate,
        N: Coordinate,
    ) Coordinate {
        _ = self;

        // Reflected direction = 2N(N · R) - R
        return VecHelper.subAsVec3(
            VecHelper.multVec3ByNum(
                N,
                2.0 * VecHelper.dotAsVec3(N, R),
            ),
            R,
        );
    }

    fn blendColors(
        local: cc.Color,
        reflected: cc.Color,
        reflective: f32,
    ) cc.Color {
        return .{
            .r = blendChannel(local.r, reflected.r, reflective),
            .g = blendChannel(local.g, reflected.g, reflective),
            .b = blendChannel(local.b, reflected.b, reflective),
            .a = local.a,
        };
    }

    fn blendChannel(
        local: u8,
        reflected: u8,
        reflective: f32,
    ) u8 {
        const a: f32 = @floatFromInt(local);
        const b: f32 = @floatFromInt(reflected);

        const value =
            a * (1.0 - reflective) +
            b * reflective;

        return @intFromFloat(
            @min(@max(value, 0.0), 255.0),
        );
    }

    pub fn closestIntersection(
        self: *const RayTracer,
        O: Coordinate,
        D: Coordinate,
        tMin: f32,
        tMax: f32,
    ) ClosestIntersection {
        var result = ClosestIntersection{};

        for (self.scene.getObjects()) |sceneObj| {
            switch (sceneObj) {
                .Sphere => |sphereObj| {
                    const intersection = self.intersectRaySphere(
                        O,
                        D,
                        sphereObj,
                    );

                    if (intersection.t1In(tMin, tMax) and
                        intersection.t1 < result.closestT)
                    {
                        result.closestT = intersection.t1;
                        result.closestSceneObj = sceneObj;
                    }

                    if (intersection.t2In(tMin, tMax) and
                        intersection.t2 < result.closestT)
                    {
                        result.closestT = intersection.t2;
                        result.closestSceneObj = sceneObj;
                    }
                },
            }
        }

        return result;
    }

    pub fn computeLighting(
        self: *const RayTracer,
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

                    if (VecHelper.dotAsVec3(N, L) <= 0.0) {
                        continue;
                    }

                    // Point light is located at t = 1
                    if (self.checkForShadows(
                        P,
                        L,
                        shadowEpsilon,
                        1.0,
                    )) {
                        continue;
                    }

                    i += computeDiffuse(
                        N,
                        L,
                        obj.intensity,
                    );

                    i += self.computeSpecular(
                        N,
                        L,
                        V,
                        obj.intensity,
                        specular,
                    );
                },

                .Dir => |obj| {
                    const L = obj.direction;

                    if (VecHelper.dotAsVec3(N, L) <= 0.0) {
                        continue;
                    }

                    // Directional light is infinitely far away
                    if (self.checkForShadows(
                        P,
                        L,
                        shadowEpsilon,
                        std.math.inf(f32),
                    )) {
                        continue;
                    }

                    i += computeDiffuse(
                        N,
                        L,
                        obj.intensity,
                    );

                    i += self.computeSpecular(
                        N,
                        L,
                        V,
                        obj.intensity,
                        specular,
                    );
                },
            }
        }

        return i;
    }

    pub fn checkForShadows(
        self: *const RayTracer,
        P: Coordinate,
        L: Coordinate,
        tMin: f32,
        tMax: f32,
    ) bool {
        const hit = self.closestIntersection(
            P,
            L,
            tMin,
            tMax,
        );

        return hit.closestSceneObj != null;
    }

    fn computeDiffuse(
        N: Coordinate,
        L: Coordinate,
        intensity: f32,
    ) f32 {
        const nDotL = VecHelper.dotAsVec3(N, L);

        if (nDotL <= 0.0) return 0.0;

        const denominator =
            VecHelper.lenVec3(N) *
            VecHelper.lenVec3(L);

        if (denominator == 0.0) return 0.0;

        return intensity * nDotL / denominator;
    }

    fn computeSpecular(
        self: *const RayTracer,
        N: Coordinate,
        L: Coordinate,
        V: Coordinate,
        intensity: f32,
        specular: f32,
    ) f32 {
        // Negative exponent disables specular lighting
        if (specular < 0.0) return 0.0;

        const nDotL = VecHelper.dotAsVec3(N, L);

        if (nDotL <= 0.0) return 0.0;

        // Reuse the reflection helper
        const R = self.reflectRay(L, N);

        const rDotV = VecHelper.dotAsVec3(R, V);

        if (rDotV <= 0.0) return 0.0;

        const denominator =
            VecHelper.lenVec3(R) *
            VecHelper.lenVec3(V);

        if (denominator == 0.0) return 0.0;

        const cosTheta = @min(
            rDotV / denominator,
            1.0,
        );

        return intensity * std.math.pow(
            f32,
            cosTheta,
            specular,
        );
    }

    pub fn intersectRaySphere(
        self: *const RayTracer,
        rayOrigin: Coordinate,
        D: Coordinate,
        sphere: Scene.SphereObj,
    ) RayIntersection {
        _ = self;

        const r = sphere.r;

        const CO = VecHelper.subAsVec3(
            rayOrigin,
            sphere.center,
        );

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

pub const ClosestIntersection = struct {
    closestSceneObj: ?SceneObj = null,
    closestT: f32 = std.math.inf(f32),
};

pub const RayIntersection = struct {
    t1: f32,
    t2: f32,

    pub fn t1In(
        self: RayIntersection,
        min: f32,
        max: f32,
    ) bool {
        return std.math.isFinite(self.t1) and
            self.t1 >= min and self.t1 <= max;
    }

    pub fn t2In(
        self: RayIntersection,
        min: f32,
        max: f32,
    ) bool {
        return std.math.isFinite(self.t2) and
            self.t2 >= min and self.t2 <= max;
    }
};

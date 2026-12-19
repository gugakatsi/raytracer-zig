const std = @import("std");
const Coordinate = @import("./coordinates.zig").Coordinate;

pub const VectorHelper = struct {
    pub fn subAsVec3(vec1: Coordinate, vec2: Coordinate) Coordinate {
        return .{ .x = vec1.x - vec2.x, .y = vec1.y - vec2.y, .z = vec1.z - vec2.z };
    }

    pub fn dotAsVec3(vec1: Coordinate, vec2: Coordinate) f32 {
        return vec1.x * vec2.x + vec1.y * vec2.y + vec1.z * vec2.z;
    }
};

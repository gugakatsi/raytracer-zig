const std = @import("std");
const Coordinate = @import("./coordinates.zig").Coordinate;

pub const VectorHelper = struct {
    pub fn subAsVec3(vec1: Coordinate, vec2: Coordinate) Coordinate {
        return .{ .x = vec1.x - vec2.x, .y = vec1.y - vec2.y, .z = vec1.z - vec2.z };
    }

    pub fn dotAsVec3(vec1: Coordinate, vec2: Coordinate) f32 {
        return vec1.x * vec2.x + vec1.y * vec2.y + vec1.z * vec2.z;
    }

    pub fn addAsVec3(vec1: Coordinate, vec2: Coordinate) Coordinate {
        return .{ .x = vec1.x + vec2.x, .y = vec1.y + vec2.y, .z = vec1.z + vec2.z };
    }

    pub fn normalizeVec3(self: Coordinate) Coordinate {
        const len_sq = self.x * self.x + self.y * self.y + self.z * self.z;
        if (len_sq == 0) return .{ .x = 0, .y = 0, .z = 0 };
        const inv_len = 1.0 / @sqrt(len_sq);
        return .{
            .x = self.x * inv_len,
            .y = self.y * inv_len,
            .z = self.z * inv_len,
        };
    }
    
    pub fn negVec3(vec1: Coordinate) Coordinate {
        return .{
            .x = -vec1.x,
            .y = -vec1.y,
            .z = -vec1.z,
        };
    }

    pub fn multVec3ByNum(vec1: Coordinate, num: f32) Coordinate {
        return .{
            .x = vec1.x * num,
            .y = vec1.y * num,
            .z = vec1.z * num,
        };
    }

    pub fn lenVec3(vec1: Coordinate) f32 {
        return @sqrt(vec1.x * vec1.x +
            vec1.y * vec1.y +
            vec1.z * vec1.z);
    }
};

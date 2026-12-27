# Ray Tracer in Zig

A small, hackish CPU ray tracer written in Zig, with Raylib used for displaying the rendered image.

This is an educational project aimed at exploring the mathematics, geometry, and physics behind computer graphics. The goal was not to build a production-ready rendering engine, but to understand how images can be generated from mathematical descriptions of a scene, without relying on existing rendering abstractions.

## Features

- Perspective projection
- Ray-sphere intersections
- Surface normal calculations
- Ambient, point, and directional lights
- Diffuse and Phong specular lighting
- Hard shadows
- Material reflectivity
- Recursive ray tracing
- Basic vector mathematics implemented from scratch

## What I explored

- Parametric ray equations
- Simplified models of light and reflection
- Recursive rendering algorithms

## Running

Requires Zig and Raylib.

```sh
zig build run
```

For better rendering performance:

```sh
zig build run -Doptimize=ReleaseFast
```

## Project philosophy

This project is intentionally small, experimental, and somewhat hackish. Simplicity and understanding the underlying concepts were prioritized over performance, numerical robustness, and architectural sophistication.

Raylib is used for displaying pixels; the ray tracing algorithm itself is implemented from scratch.


For now, I'm moving on to implementing a software rasterizer from scratch. I plan to revisit ray tracing later, with a deeper understanding of rendering techniques, light transport, and performance optimization.

## References

- *Computer Graphics from Scratch* — Gabriel Gambetta

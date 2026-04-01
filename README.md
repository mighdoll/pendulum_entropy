# Pendulum Entropy

Heat map of entropy in a chaotic spring pendulum.
Each pixel shows the Shannon entropy when the pendulum is started from that position. 
Bright colors mean chaotic trajectories, dark means predictable.

## How it works

A spring pendulum is simulated using Hamiltonian mechanics with RK4 integration.
For each pixel, the pendulum starts at rest from the corresponding (angle, length) and
runs for many steps. The phase-space trajectory is binned into a histogram,
and Shannon entropy of the distribution is mapped to color.

## Controls

| Parameter      | Description                              |
| -------------- | ---------------------------------------- |
| `num_steps`    | Simulation steps per pixel (100–3000)    |
| `dt`           | Integration time step (0.001–0.05)       |
| `gravity`      | Gravity strength (default 9.81)          |
| `rest_length`  | Spring equilibrium length                |
| `angular_only` | Simplify to angular phase space only     |

The shader source is editable live in the left panel.

## Tech

WebGPU shader written in [WESL](https://wesl.dev),
with [wgsl-play](https://github.com/nicmcd/wgsl-play) for rendering
and [wgsl-edit](https://github.com/nicmcd/wgsl-edit) for live editing.
Built with Vite.

## Run

```sh
pnpm install
pnpm dev
```
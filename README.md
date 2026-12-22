# litorch-sim

MuJoCo physics, raylib 2D/3D engine, trajectory optimization/MPC, and Reinforcement Learning packages for LiTorch.

Part of the [LiTorch](https://github.com/ylecun/litorch) package ecosystem.

## Install via `lipip`

```bash
# Install the entire litorch-sim bundle:
./lipip install gh:ylecun/litorch-sim

# Or install any single package (with optional --sys-deps for native C++ extensions):
./lipip install mujoco --sys-deps
```

## Included Packages (4)

- `packages/mujoco` — `./lipip install mujoco`
- `packages/raylib` — `./lipip install raylib`
- `packages/control` — `./lipip install control`
- `packages/rl` — `./lipip install rl`

## Running Tests

After installing into LiTorch (`./lipip install gh:ylecun/litorch-sim`), run any test script with `litorch tests/test_<pkg>.scm`.

## License

Apache License 2.0 — see [LICENSE](LICENSE).

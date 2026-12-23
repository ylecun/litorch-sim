# litorch-sim

MuJoCo physics & robotics simulation, raylib 2D/3D game engine, trajectory optimization & MPC, and Reinforcement Learning packages for LiTorch.

Part of the [LiTorch](https://github.com/ylecun/litorch) package ecosystem.

## Install via `lipip`

```bash
# Install the entire litorch-sim bundle:
./lipip install gh:ylecun/litorch-sim

# Or install any single package:
./lipip install mujoco
./lipip install raylib
./lipip install control
./lipip install rl
```

## Included Packages (4)

| Package | Description | Install |
| :--- | :--- | :--- |
| [`mujoco`](packages/mujoco/README.md) | Native C++17 Google DeepMind MuJoCo physics & robotics simulation with PyTorch Tensor state/kinematics/linearization I/O and Qt 6 + OpenGL `MjViewer` | `./lipip install mujoco` |
| [`raylib`](packages/raylib/README.md) | Native C++17 raylib 5.5 2D/3D game engine & hardware OpenGL renderer with direct PyTorch Tensor texture/framebuffer interoperability | `./lipip install raylib` |
| [`control`](packages/control/README.md) | Trajectory optimization & Model Predictive Control on PyTorch Tensors: `CEMPlanner`, `MPPIPlanner`, differentiable `ShootingMPC`, and `ILQRPlanner` | `./lipip install control` |
| [`rl`](packages/rl/README.md) | Complete Reinforcement Learning suite: Gymnasium-style environments, Bandits, DP, Tabular RL, DQN/Double/Dueling, REINFORCE, A2C, PPO, DDPG, TD3, SAC, and MCTS | `./lipip install rl` |

## Running Tests

After installing into LiTorch (`./lipip install gh:ylecun/litorch-sim`), run any test script with:

```bash
./litorch tests/test_<pkg>.scm
```

## License

Apache License 2.0 — see [LICENSE](LICENSE).

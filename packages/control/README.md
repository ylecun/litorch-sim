# `control` — Trajectory Optimization & Model Predictive Control (MPC)

`packages/control` unifies **sampling-based**, **second-order**, and **gradient-based** trajectory optimization and Model Predictive Control (MPC) directly on PyTorch Tensors. Every planner works seamlessly with differentiable physics, JEPA world models, Energy-Based Models, or external simulators such as [`packages/mujoco`](../mujoco/README.md).

## Installation

```bash
./lipip install control
# Or install the full litorch-sim bundle:
./lipip install gh:ylecun/litorch-sim
```

No native C++ compilation or external system dependencies are required.

## Quick Start

```scheme
(import "control")

;; Drive a 2D point mass from (3, -2, 0, 0) to the origin (0, 0, 0, 0)
(define x0 (tensor '(3.0 -2.0 0.0 0.0)))

;; Vectorized batch cost for CEM / MPPI (X: [N, 4], U: [N, 2])
(define (pm-cost-batch X U _t)
  (+ (tensor-sum (* (X [:, 0:2]) (X [:, 0:2])) 1)
     (* 0.2 (tensor-sum (* (X [:, 2:4]) (X [:, 2:4])) 1))
     (* 0.05 (tensor-sum (* U U) 1))))

;; Single-trajectory differentiable cost for ShootingMPC
(define (pm-cost-single x u _t)
  (+ (tensor-sum (* (x [0:2]) (x [0:2])))
     (* 0.2 (tensor-sum (* (x [2:4]) (x [2:4]))))
     (* 0.05 (tensor-sum (* u u)))))

;; 1. Cross-Entropy Method (vectorized)
(define cem (CEMPlanner point-mass-2d-step pm-cost-batch 2
                        'horizon 15 'num-samples 200 'num-elites 24
                        'iters 5 'u-min -4.0 'u-max 4.0))

;; 2. Model Predictive Path Integral Control (MPPI)
(define mppi (MPPIPlanner point-mass-2d-step pm-cost-batch 2
                          'horizon 15 'num-samples 200 'iters 4
                          'temp 1.5 'noise-std 1.0 'u-min -4.0 'u-max 4.0))

;; 3. Differentiable Direct Shooting MPC (Adam BPTT through dynamics)
(define shoot (ShootingMPC point-mass-2d-step pm-cost-single 2
                           'horizon 15 'iters 35 'lr 0.25 'u-min -4.0 'u-max 4.0))

;; 4. Iterative LQR (Riccati backward pass + LM line search)
(define ilqr (ILQRPlanner point-mass-2d-step 4 2
                          'horizon 15 'iters 10 'u-min -4.0 'u-max 4.0
                          'Q (tensor-diag (tensor '(1.0 1.0 0.2 0.2)))
                          'R (tensor-diag (tensor '(0.05 0.05)))))

;; Closed-loop receding-horizon MPC rollout:
(define res (shoot 'plan x0))   ; => (list u0 U-seq total-cost)
(define u0  (car res))
(define x1  (point-mass-2d-step x0 u0))
```

## Planners & Environments

| Symbol | Paradigm | Description |
| :--- | :--- | :--- |
| `CEMPlanner` | Sampling-based (vectorized) | Cross-Entropy Method over Gaussian action distributions (`'horizon`, `'num-samples`, `'num-elites`, `'iters`, `'u-min`, `'u-max`). Supports warm-starting across receding-horizon steps. |
| `MPPIPlanner` | Information-theoretic sampling | Model Predictive Path Integral control with Boltzmann-weighted trajectory averaging (`'temp`, `'noise-std`, `'horizon`, `'num-samples`, `'iters`). |
| `ShootingMPC` | Gradient-based (Autograd BPTT) | Differentiable direct shooting optimizing the action sequence directly through PyTorch autograd (`'horizon`, `'iters`, `'lr`, `'u-min`, `'u-max`). |
| `ILQRPlanner` | Second-order Riccati | Iterative Linear Quadratic Regulator with finite-difference dynamics Jacobians, Riccati backward pass, and Levenberg–Marquardt line search (`'Q`, `'R`, `'Qf`, `'horizon`, `'iters`). |
| `pendulum-step` | Built-in environment | Differentiable nonlinear inverted-pendulum transition `(pendulum-step x u [dt])`. |
| `point-mass-2d-step` | Built-in environment | Differentiable 2D double-integrator point-mass transition `(point-mass-2d-step x u [dt])`. |

Every planner exposes `(planner 'plan x0)` returning `(list u0 action-sequence cost)` for one-line receding-horizon closed-loop control.

## Tests

- [test_control.scm](../../tests/test_control.scm) — Closed-loop verification of `CEMPlanner`, `MPPIPlanner`, `ShootingMPC`, and `ILQRPlanner` on 2D point-mass navigation and nonlinear inverted-pendulum stabilization

## Documentation

- Repository index: [litorch-sim README](../../README.md)

# Robust Attitude Control of the ANT-X Quadrotor

Cascade attitude control for the lateral and longitudinal axes of the ANT-X quadrotor, with robust stability verified by μ-analysis and checked by a 500-run Monte Carlo simulation.

Group project for *Aerospace Control Systems*, Politecnico di Milano, academic year 2025/26.
Authors: Suryansh Tiwari, Shrushti Shinde, Arjun Nair

![Natural frequency and damping of 500 Monte Carlo samples](results/figures/task5_wn_zeta_requirement_scatter.png)

## Requirements

- Dominant closed-loop poles: natural frequency of at least 10 rad/s and damping ratio of at least 0.9
- Control effort within ±0.05 (normalised moment) for a ±10° doublet command
- Stability for all parameter values within ±3σ, and for axis coupling angles within ±15°

## Main results

| Quantity | Lateral | Longitudinal |
|---|---|---|
| Natural frequency | 10.24 rad/s | 10.21 rad/s |
| Damping ratio | 0.939 | 0.940 |
| Peak μ, single axis | 0.0387 | 0.0343 |
| Monte Carlo runs meeting the pole requirements | 100% | 100% |

With both axes coupled, the peak μ is 0.0633. Robust stability needs a value below 1, so the uncertainty could grow about 15.8 times before stability is no longer guaranteed.

**Control effort:** the ±0.05 limit is met because the simulation clips the command. Without the limiter, the 20° reversal in the doublet asks for up to 0.082, and none of the 500 runs stays within the limit.

## Method

1. **Nominal design:** three-state linear model per axis. An outer angle loop and an inner rate loop are tuned by pole placement, with small integral and derivative terms in the rate loop.
2. **Uncertain models:** the stability and control derivatives become `ureal` parameters with ±3σ bounds.
3. **Robustness of each axis:** the P-Δ form is extracted with `lftdata` and the μ bounds are computed with `mussv`.
4. **Robustness with coupling:** the sine and cosine of the coupling angle are treated as independent uncertainties, which is conservative. A sweep over exact angles checks the result.
5. **Monte Carlo validation:** 500 runs with Gaussian parameters and a uniformly distributed coupling angle.

| Lateral doublet response | μ bounds with coupled axes |
|---|---|
| ![Doublet response](results/figures/task1_lat_doublet_validation.png) | ![Coupled mu bounds](results/figures/task4_coupled_mu_bounds.png) |

All plots are in [`results/figures`](results/figures), and the full story is in the [final presentation](presentation/ACS_Presentation.pdf).

## Files

| File | Purpose |
|---|---|
| `run_ACS_project.m` | Runs all five tasks in order |
| `task1_nominal_design.m` | Nominal models, controller design, doublet test |
| `task2_uncertain_models.m` | Uncertain models with ±3σ bounds |
| `task3_robustness_analysis.m` | Robust stability of each axis |
| `task4_coupling_robustness.m` | Robust stability with the axes coupled |
| `task5_monte_carlo_validation.m` | Monte Carlo validation |
| `acs_common.m` | Project data and shared functions |

## How to run

You need MATLAB with the Control System Toolbox and the Robust Control Toolbox.

```matlab
run_ACS_project
```

Figures and a results `.mat` file are written to `results/`.

## Future prospects

- Shape the reference command so that the ±0.05 effort limit is met without clipping.
- Include the limiter in the stability analysis. The μ results cover the linear loop only.
- Add actuator dynamics, time delay and sensor noise to the model.
- Compare the cascade design with a structured H∞ controller.
- Reduce the conservatism of the coupling model by using a single uncertain parameter for the angle.
- Test the controller on the real ANT-X quadrotor, starting with hardware-in-the-loop simulation.

## References

- M. Lovera, *Robust multivariable control of the lateral/longitudinal dynamics of a multirotor UAV*, exam project brief, Politecnico di Milano, 2026.
- M. Lovera, *Rotorcraft SCAS design and impact on flight characteristics*, lecture slides, Politecnico di Milano.
- S. Skogestad and I. Postlethwaite, *Multivariable Feedback Control: Analysis and Design*, 2nd ed., Wiley, 2005.
- K. Zhou, J. C. Doyle and K. Glover, *Robust and Optimal Control*, Prentice Hall, 1996.

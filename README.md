# Wind-aided fuzzy logic steering for carbon monoxide leak localisation

Simulink models, MATLAB scripts and result tables for the paper **"Wind-Aided Fuzzy Logic Steering for Carbon Monoxide Leak Localisation: A Simulation Study Toward a Low-Cost Microcontroller Rover"**, submitted to the journal *Digital Engineering* (Elsevier).

Carbon monoxide gives no warning, so finding a leak quickly is a safety problem. This work simulates a small mobile robot that finds a CO leak with four gas sensors and one wind sensor. A fuzzy-logic controller does the steering, and it needs only simple arithmetic, so it could run on a low-cost microcontroller such as an Arduino.

## What is in this repository

The work has two stages, and each has its own folder.

| Folder | What it simulates |
|:--|:--|
| `stage1_full_size_vehicle/` | A full-size vehicle steering toward a static Gaussian gas source in still air with a five-rule Sugeno fuzzy controller. |
| `stage2_rover_wind/` | An Arduino-scale rover (0.13 m sensor spacing) searching for a leak in wind, with a 25-rule wind-frame Sugeno controller and three search modes. |

### Stage 1: `stage1_full_size_vehicle/`

| File | Purpose |
|:--|:--|
| `Perfect.slx` | Simulink model of the full-size vehicle, four virtual gas sensors and the fuzzy steering. |
| `GasSteer.fis` | The five-rule Sugeno fuzzy inference system (input: normalised left-right sensor difference, output: steering angle within plus or minus 15 degrees). |
| `gasField.m` | Gaussian gas concentration at any point. |
| `showInfo.m` | Writes the live sensor readings and distance error on the vehicle position plot. |
| `drawPlume.m`, `Graph_Display.mlx`, `gasDiffusion2D.mlx` | Plotting and gas-diffusion live scripts used for the figures. |

The gas source, its strength and the vehicle geometry are set in the model's `InitFcn` callback (source at x = 40 m, y = 20 m, peak reading 1000, spread 15 m).

### Stage 2: `stage2_rover_wind/`

| File | Purpose |
|:--|:--|
| `Perfect_2.slx` | Simulink model of the rover, the wind plume and the controllers. All settings are in the model's `InitFcn` callback. |
| `gasSolve.m` | Finite-difference solver of the two-dimensional advection-diffusion equation that makes the gas field. It stops with an error if the cell size is too large for the wind and spreading. |
| `gasFuzzySteer.m` | The 25-rule wind-frame Sugeno controller. It uses four gas readings and the wind direction, and needs no toolbox. |
| `spiralSteer.m` | Spiral search, used while no gas is sensed (mode 2). |
| `bendSteer.m` | Wind-guided search with bends to either side of the wind, used while no gas is sensed (mode 3). |
| `windVane.m` | What a wind vane on the moving rover reads (true wind minus the rover's own motion). |
| `stopGo.m` | Stop-and-measure cycle for wind sensing (modes 1 and 3). |
| `drawPlume.m`, `showInfo.m` | The live "Rover View" plot of the gas field, the rover and its readings. |
| `Gas Leakage Results.xlsx` | Search results from the eight start points for the three modes. |

Default settings in `Perfect_2.slx`: cell size 0.025 m, wind speed 2 m/s blowing toward 180 degrees, spreading coefficient 0.05 m²/s, leak at (4 m, 0.5 m) with peak reading 1000, rover speed 0.4 m/s, sensor spacing 0.13 m.

## Requirements

- MATLAB R2024b with Simulink (the models were saved in R2024b, so older releases may not open them).
- Vehicle Dynamics Blockset, which supplies the Vehicle Body 3DOF block used by both models.
- Fuzzy Logic Toolbox, only if you want to open or edit `GasSteer.fis` in the Fuzzy Logic Designer.
- The stage 2 scripts (`gasSolve.m`, `gasFuzzySteer.m` and the others) need no extra toolbox.

## How to run

1. Download or clone the repository.
2. In MATLAB, set the current folder to `stage1_full_size_vehicle` or `stage2_rover_wind`. The scripts must stay in the same folder as the model.
3. Open the `.slx` file and press **Run**. The `InitFcn` callback loads all settings and, in stage 2, solves the gas field before the simulation starts.
4. Stage 2 only: pick the search mode with the **Mode Select** switch in the model.

| Mode | Search used while no gas is sensed |
|:--|:--|
| 1 | Wind-guided: head upwind, stopping to measure the wind |
| 2 | Spiral: circle outward, growing the radius by 0.2 m every 5 s |
| 3 | Wind with bends: head upwind, bending 60 degrees either side every 5 s |

5. Watch the **Rover View** figure: it shows the gas plume, the wind arrow, the rover's path and its live readings. The distance line turns green once the distance error drops below 15 %.

To try other conditions, change the values in the `InitFcn` callback (wind speed `U`, wind direction `thW`, spreading `K`, leak position `xs`, `ys`) and run again. Keep the cell size `dx` at or below 2K/U, or `gasSolve.m` will report an error.

## Results from the paper

Search results from the five start points in clean air (no gas at the start):

| Mode | Leak found | Mean time to find (s) |
|:--|:--|:--|
| Spiral | 5 of 5 | 36.6 |
| Wind-guided | 1 of 5 | 18.8 |
| Wind with bends | 2 of 5 | 14.5 |

Starting inside the plume, all three modes reach the leak. The wind-based modes are up to 1.9 times faster where they work, and the spiral took up to 51.8 s. The full per-point table is in `stage2_rover_wind/Gas Leakage Results.xlsx`.

## Citation

If you use these files, please cite the paper:

> Annan, J. K., Amoah, R. K., Tetteh, J., John, A. R., Amoakwah, E. Wind-Aided Fuzzy Logic Steering for Carbon Monoxide Leak Localisation: A Simulation Study Toward a Low-Cost Microcontroller Rover. Submitted to *Digital Engineering*, 2026.

## Authors

- Joshua Kofi Annan (corresponding author), Ashesi University, Ghana: joshua.annan@ashesi.edu.gh
- Richmond Kwesi Amoah, University of Mines and Technology, Tarkwa, Ghana
- Joseph Tetteh, University of Mines and Technology, Tarkwa, Ghana
- Arthur Ransford John, West African Gas Pipeline Company, Ghana
- Eugene Amoakwah, ERA AXIS, Ghana

## Licence

Released under the MIT Licence (see `LICENSE`). You may use, copy and modify the files, provided the copyright notice is kept.

# Wind-aided fuzzy logic steering for carbon monoxide leak localisation

Simulink models, MATLAB scripts and result tables for the paper "Wind-Aided Fuzzy Logic Steering for Carbon Monoxide Leak Localisation: A Simulation Study Toward a Low-Cost Microcontroller Rover" (submitted to Digital Engineering).

## Contents
- `stage1_full_size_vehicle/`: full-size vehicle model steering toward a static Gaussian source in still air with the five-rule Sugeno controller (`Perfect.slx`, `GasSteer.fis`, helper scripts).
- `stage2_rover_wind/`: Arduino-scale rover in wind (`Perfect_2.slx`). `gasSolve.m` is the finite-difference advection-diffusion solver, `gasFuzzySteer.m` the 25-rule wind-frame Sugeno controller, `spiralSteer.m` and `bendSteer.m` the search modes used before gas is sensed. `Gas Leakage Results.xlsx` holds the search results from eight start points.

## How to run
Open the `.slx` file of the stage you want in MATLAB with Simulink, keep the folder on the MATLAB path, and run the model. The scripts need no extra toolbox.

## Authors
Joshua Kofi Annan, Richmond Kwesi Amoah, Joseph Tetteh, Arthur Ransford John, Eugene Amoakwah.

## Licence
[To be chosen by the authors, for example MIT.]

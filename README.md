# Plasma-Facing Tile under High Heat Flux

Through-thickness temperature distribution in a plasma-facing component (first wall or divertor tile) cooled on the rear face.

## Geometry
- Tile length: 50 mm
- Thickness: 10 mm
- Plasma-facing surface at y = thickness
- Cooled rear surface at y = 0

## Heat Loads and Cooling
- Plasma-side heat flux: 0.5 MW/m² (prescribed)  
  or equivalent radiative form ε σ (T_eff^4 - T_wall^4)
- Rear-side cooling: forced convection  
  q = h (T - T_cool)  
  (h = 5000 W/m²·K, T_cool = 400 K — pressurized water range)
- Side walls: insulated

## Material
Thermal conductivity k = 100 W/m·K (representative of tungsten or high-conductivity alloy)

## Results
Clear through-thickness gradient from hot plasma face to cooler rear face.

![Plasma-facing tile temperature](plasma_facing_tile.png)

## Notes on Plasma Radiation
Core plasma temperature (~10^8 K) is never inserted directly into the Stefan-Boltzmann law. Engineering models use a prescribed heat flux (0.1–several MW/m²) obtained from plasma edge simulations. An effective radiating temperature of order 1500–2000 K reproduces typical first-wall loads.

## Interview Relevance
Illustrates thermal margin to material limits (recrystallization, creep) under rear-side cooling.

```@meta
CurrentModule = Fathom
```

```@setup Fathom
using CairoMakie
using CairoMakie.Makie.PlotUtils
using CairoMakie.Colors
using Makie
using Fathom
```

# Fathom

Documentation for [Fathom](https://github.com/brendanjohnharris/Fathom.jl); a Makie theme and some utilities.


## Default theme
```@example Fathom
using CairoMakie
using Fathom
fathom() |> Makie.set_theme!
fig = Fathom.demofigure()
```

## Theme options
Any combination of the keywords below can be used to customise the theme.
### Dark
```@example Fathom
fathom(:dark, :transparent) |> Makie.set_theme!
fig = Fathom.demofigure()
```

### Transparent
```@example Fathom
fathom(:dark, :transparent) |> Makie.set_theme!
fig = Fathom.demofigure()
```

### Serif
```@example Fathom
fathom(:serif) |> Makie.set_theme!
fig = Fathom.demofigure()
```

### Physics
```@example Fathom
fathom(:physics) |> Makie.set_theme!
fig = Fathom.demofigure()
```

### Nature
The `:nature` preset sizes `OnePanel` for an 89 mm column and the wider helpers for 183 mm.
Panel helpers warn when a figure exceeds Nature's 170 mm height limit.
The theme uses 5 to 7 pt text in Fathom's fonts and colors; `fathom(:nature; fonts = :helvetica)` switches to TeX Gyre Heros, a Helvetica clone bundled with Makie.
`addlabels!` labels panels a, b, and c in 8 pt bold.
Import the units for points and millimeters with `using Fathom: pt, mm`.

```@example Fathom
fathom(:nature) |> Makie.set_theme!
f = TwoPanel()
ax = Axis(f[1, 1]; xlabel = "Time (s)", ylabel = "Rate (Hz)")
lines!(ax, 0:0.1:10, sin)
Axis(f[1, 2])
addlabels!(f)
save("figure.pdf", f)  # Embeds fonts. For a 300 dpi PNG, pass px_per_unit = 3.125
f
```

### Physical Review
The `:physical_review` preset sizes `OnePanel` for an 85 mm column and the wider helpers for two columns, 170 mm.
The journals set minimums rather than sizes: text runs from 9 to 10 pt, so capitals are at least 2 mm tall, lines are at least 0.18 mm wide and markers 2 mm across.
`addlabels!` labels panels (a), (b), and (c) in 10 pt bold.
Add `:physics` for boxed axes with inward and minor ticks.

```@example Fathom
fathom(:physical_review, :physics) |> Makie.set_theme!
f = OnePanel()
ax = Axis(f[1, 1]; xlabel = "Field (T)", ylabel = "Resistance (Ω)")
lines!(ax, 0:0.1:10, sin)
save("figure.pdf", f)  # For a 600 dpi PNG, pass px_per_unit = 6.25
f
```


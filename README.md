# Fathom.jl

[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://brendanjohnharris.github.io/Fathom.jl/dev/)
[![Build Status](https://github.com/brendanjohnharris/Fathom.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/brendanjohnharris/Fathom.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/brendanjohnharris/Fathom.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/brendanjohnharris/Fathom.jl)
[![code style: runic](https://img.shields.io/badge/code_style-%E1%9A%B1%E1%9A%A2%E1%9A%BE%E1%9B%81%E1%9A%B2-black)](https://github.com/fredrikekre/Runic.jl)

A Makie theme and some utilities.
# Installation
```Julia
using Pkg
Pkg.add(url = "https://github.com/brendanjohnharris/Fathom.jl")
```
# Usage
```Julia
using CairoMakie
using Fathom
fathom() |> Makie.set_theme!
fig = Fathom.demofigure()
```
![demo](test/demos/demo.png)

## Theme options
Any combination of the keywords below can be used to customise the theme.
### Dark
```Julia
fathom(:dark) |> Makie.set_theme!
fig = Fathom.demofigure()
```
![demo](test/demos/dark.png)

### Transparent
```Julia
fathom(:dark, :transparent) |> Makie.set_theme!
fig = Fathom.demofigure()
```
![demo](test/demos/transparent.png)

### Serif
```Julia
fathom(:serif) |> Makie.set_theme!
fig = Fathom.demofigure()
```
![demo](test/demos/serif.png)

### Physics
```Julia
fathom(:physics) |> Makie.set_theme!
fig = Fathom.demofigure()
```
![demo](test/demos/physics.png)

### Nature
The `:nature` preset sizes `OnePanel` for an 89 mm column and the wider helpers for 183 mm.
Panel helpers warn when a figure exceeds Nature's 170 mm height limit.
The theme uses 5 to 7 pt text in Fathom's fonts and colors; `fathom(:nature; fonts = :helvetica)` switches to TeX Gyre Heros, a Helvetica clone bundled with Makie.
`addlabels!` labels panels a, b, and c in 8 pt bold.
Import the units for points and millimeters with `using Fathom: pt, mm`.

```julia
fathom(:nature) |> Makie.set_theme!
f = TwoPanel()
ax = Axis(f[1, 1]; xlabel = "Time (s)", ylabel = "Rate (Hz)")
lines!(ax, 0:0.1:10, sin)
Axis(f[1, 2])
addlabels!(f)
save("figure.pdf", f)  # Embeds fonts. For a 300 dpi PNG, pass px_per_unit = 3.125
```
![demo](test/demos/nature.png)

The demo gallery is a twelve-panel figure, taller than Nature allows.

### Physical Review
The `:physical_review` preset sizes `OnePanel` for an 85 mm column and the wider helpers for two columns, 170 mm.
The journals set minimums rather than sizes: text runs from 9 to 10 pt, so capitals are at least 2 mm tall, lines are at least 0.18 mm wide and markers 2 mm across.
`addlabels!` labels panels (a), (b), and (c) in 10 pt bold.
Add `:physics` for boxed axes with inward and minor ticks.

```julia
fathom(:physical_review, :physics) |> Makie.set_theme!
f = OnePanel()
ax = Axis(f[1, 1]; xlabel = "Field (T)", ylabel = "Resistance (Ω)")
lines!(ax, 0:0.1:10, sin)
save("figure.pdf", f)  # For a 600 dpi PNG, pass px_per_unit = 6.25
```
![demo](test/demos/physical_review.png)

The demo gallery is drawn 212 mm tall, since twelve panels at 9 pt need more height than a 170 mm square gives them.

# Utilities

### addlabels!

Add labels to a provided grid layout, automatically searching for blocks to label.

```julia
f = Fathom.demofigure(labels = false)
addlabels!(f)
display(f)
```

### seethrough

Converts a color gradient into a transparent version.

```julia
C = cgrad(:viridis)
transparent_gradient = seethrough(C)
```

### scientific

Generate string representation of a number in scientific notation with a specified number of significant digits.

```julia
scientific(1/123.456, 3) # "8.10 × 10⁻³"
```

There is also an `lscientific` method, which returns a LaTeX string:
```julia
lscientific(1/123.456, 3) # "8.10 \\times 10^{-3}"
```

### brighten and darken

Brighten a color by a given factor:

```julia
brighten(baikal, 0.2) # Brightens the color by 20%
```

Or, darken a color:
```julia
darken(baikal, 0.2) # Darkens the color by 20%
```

### widen

Slightly widens an interval by a fraction δ.

```julia
x = (0.0, 1.0)
wider_interval = Fathom.widen(x, 0.1)
```

### freeze!

Freezes the axis limits of a Makie figure.
```julia
fig, ax, plt = scatter(rand(10), rand(10))
freeze!(ax)
```

### clip

Copies a Makie figure to the clipboard.
```julia
fig, ax, plt = scatter(rand(10), rand(10))
clip(fig)
```

# Colors
The theme is based on the colors `[baikal, bermejo, qinghai, seohae, ianthina]`:

![palette](test/palette.svg)

It also provides the following colormaps:
#### sunrise
![sunrise](test/colormaps/sunrise.svg)
#### cyclicsunrise
![cyclicsunrise](test/colormaps/cyclicsunrise.svg)
#### sunset
![sunset](test/colormaps/sunset.svg)
#### darksunset
![darksunset](test/colormaps/darksunset.svg)
#### lightsunset
![lightsunset](test/colormaps/lightsunset.svg)
#### binarysunset
![binarysunset](test/colormaps/binarysunset.svg)
#### cyclic
![cyclic](test/colormaps/cyclic.svg)
#### pelagic
![pelagic](test/colormaps/pelagic.svg)

# Recipes
The following recipes are exported:

- `polarhist`
- `polardensity`
- `covellipse`
- `prism`
- `ziggurat`
- `bandwidth`

Details and examples can be found in the [recipes docs](https://brendanjohnharris.github.io/Fathom.jl/dev/recipes/).

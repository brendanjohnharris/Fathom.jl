```@meta
CurrentModule = Fathom
```

```@setup Fathom
using CairoMakie
using Makie
using Fathom
```

# Journal styles

A journal preset sets figure widths, text and line sizes, and panel letters to suit the journal's figure guidelines.
Fonts, colors and colormaps stay Fathom's own; `fonts = :helvetica` switches to TeX Gyre Heros, a Helvetica clone bundled with Makie.

| Preset | Journal | `OnePanel` width | `TwoPanel` width | Text | Panel letters |
|---|---|---|---|---|---|
| `:nature` | [Nature](#Nature) | 89 mm | 183 mm | 6 to 7 pt | a, b, c |
| `:physical_review` | [Physical Review](#Physical-Review) | 85 mm | 170 mm | 9 to 10 pt | (a), (b), (c) |
| `:science` | [Science](#Science) | 57 mm | 121 mm | 7 pt | A, B, C |
| `:pnas` | [PNAS](#PNAS) | 87 mm | 178 mm | 7 to 8 pt | (a), (b), (c) |
| `:network_neuroscience` | [Network Neuroscience](#Network-Neuroscience) | 88.9 mm | 177.8 mm | 8 to 9 pt | (a), (b), (c) |

Sizes hold when a figure is saved as a PDF or SVG, at CairoMakie's default scale, and placed at its original size.
For a PNG at a given dpi, pass `px_per_unit = dpi / 96`.
Import the units for points and millimeters with `using Fathom: pt, mm`.

## Nature
The `:nature` preset sizes `OnePanel` for an 89 mm column and the wider helpers for 183 mm.
Panel helpers warn when a figure exceeds Nature's 170 mm height limit.
`addlabels!` labels panels a, b, and c in 8 pt bold; `edge = :outer` sets the letters over the y-axis labels.

```@example Fathom
fathom(:nature) |> Makie.set_theme!
f = TwoPanel()
ax = Axis(f[1, 1]; xlabel = "Time (s)", ylabel = "Rate (Hz)")
lines!(ax, 0:0.1:10, sin)
Axis(f[1, 2])
addlabels!(f)
save("figure.pdf", f)
f
```

The demo figure has twelve panels, and is taller than Nature allows:

```@example Fathom
Fathom.demofigure()
```

## Physical Review
The `:physical_review` preset sizes `OnePanel` for an 85 mm column and the wider helpers for two columns, 170 mm.
The journals set minimums rather than sizes: text runs from 9 to 10 pt, so capitals are at least 2 mm tall, lines are at least 0.18 mm wide and markers 2 mm across.
`addlabels!` labels panels (a), (b), and (c) in 10 pt bold.
Add `:physics` for boxed axes with inward and minor ticks.

```@example Fathom
fathom(:physical_review, :physics) |> Makie.set_theme!
f = OnePanel()
ax = Axis(f[1, 1]; xlabel = "Field (T)", ylabel = "Resistance (Ω)")
lines!(ax, 0:0.1:10, sin)
save("figure.pdf", f)
f
```

The demo figure is drawn 212 mm tall, since twelve panels at 9 pt need more height than a 170 mm square gives them:

```@example Fathom
fathom(:physical_review) |> Makie.set_theme!
f = Fathom.demofigure()
resize!(f, 642, 802)
f
```

## Science
Science's initial submission guide gives typical print widths of 57, 121 and 184 mm for one, two and three columns.
It gives no maximum height.
The `:science` preset uses 57 mm for `OnePanel`, 121 mm for `TwoPanel`, `FourPanel` and `SixPanel`, and 184 mm for `NinePanel` and `TwelvePanel`.

Science asks for text close to 7 pt with little variation and nothing below 5 pt.
The preset uses 7 pt throughout except for panel letters.
As Science requires, `addlabels!` places bold 10 pt capitals A, B, C at the upper left of each panel.
Science sets minimums of 6 pt for symbols and 0.5 pt for lines.
The preset uses 6 pt markers, 1 pt data lines and 0.5 pt spines, ticks and patch outlines.

Science asks that axes extend only as far as the data.
Use `tightlimits!(ax)` for a line plot, as in panel A.
The preset keeps the default margins so the frame does not clip markers in panel B.

```@example Fathom
fathom(:science) |> Makie.set_theme!
f = TwoPanel()
ax = Axis(f[1, 1]; xlabel = "Time (s)", ylabel = "Voltage (V)")
lines!(ax, 0:0.01:5, t -> 5exp(-t))
tightlimits!(ax)
ax = Axis(f[1, 2]; xlabel = "Current (mA)", ylabel = "Power (mW)")
scatter!(ax, 1:5, [1, 4, 9, 16, 25])
addlabels!(f)
save("figure.pdf", f)
f
```

The twelve-panel demo uses all three columns.

```@example Fathom
Fathom.demofigure()
```

## PNAS
PNAS specifies 87 mm for one column, 114 mm for 1.5 columns and 178 mm for two columns.
The `:pnas` preset gives `Figure()` and `OnePanel()` a width of 87 mm and a 4:3 aspect ratio.
All wider panel helpers use 178 mm.
PNAS recommends a maximum height of 225 mm to leave room for the figure legend.
Panel helpers warn above that height.

PNAS asks for 6 to 8 pt text as prepared and allows 6 to 12 pt after reduction.
The preset uses 7 pt for tick labels, legends and other small text and 8 pt for axis labels and titles.
PNAS gives no rule for panel letters, so `addlabels!` uses Fathom's (a), (b), (c) in 10 pt bold.
PNAS sets minimums of 6 pt for symbols and 0.25 pt for graph lines.
The preset uses 6 pt markers, 1 pt data lines and 0.5 pt spines, ticks and patch outlines.

For the 114 mm width, set the figure size directly.

```@example Fathom
using Fathom: mm
fathom(:pnas) |> Makie.set_theme!
f = Figure(size = (114mm, 80mm))
ax = Axis(f[1, 1]; xlabel = "Time (h)", ylabel = "Seed germination (%)")
t = 0:12:96
scatterlines!(ax, t, [0, 0, 4, 12, 28, 52, 64, 72, 76]; label = "15 °C")
scatterlines!(ax, t, [0, 4, 20, 56, 80, 92, 96, 96, 96]; label = "25 °C")
axislegend(ax; position = :lt)
save("figure.pdf", f)
f
```

The twelve-panel demo uses both columns.

```@example Fathom
Fathom.demofigure()
```

## Network Neuroscience
Network Neuroscience limits published figures to 7 by 10 inches (177.8 by 254 mm) and gives no column widths.
The `:network_neuroscience` preset uses the full 177.8 mm for `TwoPanel` and all wider helpers.
Fathom chooses half that width (88.9 mm) and a 4:3 aspect ratio for `Figure()` and `OnePanel()`.
Panel helpers warn above 254 mm in height.

The journal asks for APA style in revised manuscripts.
APA calls for sans serif text from 8 to 14 pt in figures.
The preset uses 8 pt for tick labels, legends and other small text and 9 pt for axis labels and titles.
Fathom's default Source Sans 3 meets the typeface rule, but adding `:serif` breaks it.
The journal asks for clear panel labels and leaves their style open.
`addlabels!` uses Fathom's (a), (b), (c) in 10 pt bold.
Fathom chooses 6 pt markers, 1 pt data lines and 0.5 pt spines, ticks and patch outlines.

This example models how connection probability and conduction delay vary with distance.

```@example Fathom
fathom(:network_neuroscience) |> Makie.set_theme!
f = TwoPanel()
ax = Axis(f[1, 1]; xlabel = "Distance (mm)", ylabel = "Connection probability")
lines!(ax, 0:120, d -> exp(-d / 30))
ax = Axis(f[1, 2]; xlabel = "Distance (mm)", ylabel = "Conduction delay (ms)")
lines!(ax, 0:120, d -> d / 5)
addlabels!(f)
save("figure.pdf", f)
f
```

The twelve-panel demo uses the full 177.8 mm width and a height of 222.25 mm to give the polar plots more room.

```@example Fathom
f = Fathom.demofigure()
resize!(f, 672, 840)
f
```

```@setup Fathom
fathom() |> Makie.set_theme!  # pages share one session
```

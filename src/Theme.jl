const pt = 4 / 3
const mm = 72 / 25.4 * pt
_floorsize(x) = floor.(Int, x .+ 1.0e-6) # Allow for roundoff near whole units.

"""
The Fathom colors: `baikal`, `bermejo`, `qinghai`, `seohae`, `ianthina`, `glas`, `abyad`.
"""
const colors = cgrad(
    [
        baikal, bermejo,
        qinghai, seohae,
        ianthina, glas,
        abyad,
    ],
    categorical = true
)

const colororder = [c for c in colors]
const patchcolororder = [(c, 0.5) for c in colors]
palette = (;
    color = colororder,
    linecolor = colororder,
    patchcolor = patchcolororder,
    patchstrokecolor = colororder,
)

patchcycle = Cycle(
    [
        :color => :patchcolor,
        :strokecolor => :patchstrokecolor,
    ],
    covary = true
)

decoration_color = dark(abyad)
textcolor = :black
tickalign = 0.5 # Crosses the axis

function _fathom(;
        globalfonts = fathomfonts(), globalfontsize = fathomfontsize(),
        titlesize = globalfontsize * 1.2, labelsize = globalfontsize * 1.1,
        linewidth = 3, markersize = 15, patchstrokewidth = 3,
        spinewidth = 1, ticksize = 4, tickwidth = 1.5,
        palette = Fathom.palette, colormap = sunrise
    )
    return Theme(;
        colormap,
        strokewidth = 5,
        strokecolor = baikal,
        strokevisible = true,
        font = :regular,
        fonts = globalfonts,
        palette,
        linewidth,
        patchstrokewidth,
        markersize,
        fontsize = globalfontsize,
        linecap = :round,
        joinstyle = :round,
        Figure = (; size = (360, 270)),
        Axis = (;
            backgroundcolor = :white,
            topspinecolor = decoration_color,
            leftspinecolor = decoration_color,
            bottomspinecolor = decoration_color,
            rightspinecolor = decoration_color,
            leftspinevisible = true,
            rightspinevisible = true,
            bottomspinevisible = true,
            topspinevisible = true,
            xgridvisible = false,
            ygridvisible = false,
            xminorgridvisible = false,
            yminorgridvisible = false,
            xticksvisible = true,
            yticksvisible = true,
            xminorticksvisible = false,
            yminorticksvisible = false,
            xtickcolor = decoration_color,
            ytickcolor = decoration_color,
            xminortickcolor = decoration_color,
            yminortickcolor = decoration_color,
            xtickalign = tickalign,
            ytickalign = tickalign,
            xminortickalign = tickalign,
            yminortickalign = tickalign,
            spinewidth,
            xticklabelcolor = textcolor,
            yticklabelcolor = textcolor,
            titlecolor = textcolor,
            xticksize = ticksize,
            yticksize = ticksize,
            xtickwidth = tickwidth,
            ytickwidth = tickwidth,
            xlabelpadding = 3,
            ylabelpadding = 3,
            palette,
            titlefont = :bold,
            titlesize = titlesize,
            xlabelsize = labelsize,
            ylabelsize = labelsize,
        ),
        Legend = (;
            framevisible = false,
            padding = (1, 1, 1, 1),
            patchcolor = :transparent,
            titlefont = :bold,
        ),
        Axis3 = (;
            xspinesvisible = true,
            yspinesvisible = true,
            zspinesvisible = true,
            xgridvisible = false,
            ygridvisible = false,
            zgridvisible = false,
            yzpanelcolor = :white,
            xzpanelcolor = :white,
            xypanelcolor = :white,
            xticksvisible = true,
            yticksvisible = true,
            zticksvisible = true,
            xspinecolor_1 = decoration_color,
            xspinecolor_2 = decoration_color,
            xspinecolor_3 = decoration_color,
            xspinecolor_4 = decoration_color,
            yspinecolor_1 = decoration_color,
            yspinecolor_2 = decoration_color,
            yspinecolor_3 = decoration_color,
            yspinecolor_4 = decoration_color,
            zspinecolor_1 = decoration_color,
            zspinecolor_2 = decoration_color,
            zspinecolor_3 = decoration_color,
            zspinecolor_4 = decoration_color,
            xtickcolor = decoration_color,
            ytickcolor = decoration_color,
            ztickcolor = decoration_color,
            xtickalign = tickalign,
            ytickalign = tickalign,
            ztickalign = tickalign,
            titlefont = :bold,
            titlesize = titlesize,
            xlabelsize = labelsize,
            ylabelsize = labelsize,
            zlabelsize = labelsize,
            palette,
        ),
        PolarAxis = (;
            spinecolor = decoration_color,
            rtickcolor = decoration_color,
            thetatickcolor = decoration_color,
            rminortickcolor = decoration_color,
            thetaminortickcolor = decoration_color,
            rtickalign = tickalign,
            thetatickalign = tickalign,
            rminortickalign = tickalign,
            thetaminortickalign = tickalign,
            rticksvisible = true,
            thetaticksvisible = true,
            backgroundcolor = :transparent,
            clip = false,
            clipcolor = :transparent,
            palette,
        ),
        Colorbar = (;
            spinecolor = decoration_color,
            tickcolor = :white,
            tickalign = tickalign,
            ticklabelcolor = textcolor,
            spinewidth = 0,
            ticklabelpad = 5,
        ),
        Textbox = (;),
        Scatter = (;),
        Lines = (;
            linecap = :round,
            joinstyle = :round,
        ),
        Surface = (; specular = 0.25),
        Hist = (; cycle = patchcycle),
        RainClouds = (;
            clouds = hist, hist_bins = 10, jitter_width = 0.3,
            boxplot_width = 0.15,
            cloud_width = 0.3,
            markersize = 5,
            cycle = patchcycle,
        ),
        Density = (; cycle = patchcycle),
        Ziggurat = (; cycle = patchcycle),
        PolarHist = (; cycle = patchcycle),
        PolarDensity = (; cycle = patchcycle),
        Bandwidth = (; cycle = patchcycle),
        Violin = (; cycle = patchcycle, mediancolor = darker(abyad), show_median = true),
        BoxPlot = (;
            whiskercolor = darker(abyad), cycle = patchcycle,
            mediancolor = darker(abyad),
        ),
        BarPlot = (; cycle = patchcycle),
        Band = (; strokewidth = 0, cycle = patchcycle),
        Rangebars = (;
            color = darker(abyad),
            cycle = nothing,
        ),
        Label = (;
            valign = :top, halign = :left, font = :bold,
            fontsize = titlesize,
        )
    )
end

_style(::Val{:serif}) = (; globalfonts = fathomfonts(:serif))
_fathom!(::Attributes, ::Val{:serif}) = nothing

function _style(::Val{:nature})
    return (;
        globalfontsize = 6pt,
        labelsize = 7pt, titlesize = 7pt,
        linewidth = 1pt, markersize = 4pt, patchstrokewidth = 0.5pt,
        spinewidth = 0.5pt, ticksize = 2pt, tickwidth = 0.5pt,
    )
end

function _fathom!(thm::Attributes, ::Val{:nature})
    ax = thm[:Axis]
    ax[:topspinevisible] = false
    ax[:rightspinevisible] = false
    ax[:leftspinecolor] = :black
    ax[:bottomspinecolor] = :black
    ax[:xtickcolor] = :black
    ax[:ytickcolor] = :black
    ax[:xtickalign] = 0
    ax[:ytickalign] = 0

    thm[:size] = _floorsize((89mm, 66.75mm))
    thm[:Legend][:patchsize] = (8pt, 8pt)
    thm[:figure_padding] = 4pt
    thm[:rowgap] = 6pt
    thm[:colgap] = 6pt

    fs = to_value(thm[:fontsize])
    thm[:Contour] = Attributes(; labelsize = fs)
    thm[:Contour3d] = Attributes(; labelsize = fs)
    thm[:Tooltip] = Attributes(; fontsize = fs)
    thm[:fathom] = Attributes(;
        columns = (89mm, 183mm), maxheight = 170mm,
        panellabelsize = 8pt, panelparens = false
    )
    return
end

# Physical Review sets minimums rather than sizes: capitals and numerals at least 2 mm tall
# (9 pt in Fathom's fonts, whose capitals are 0.66 em), lines at least 0.18 mm and symbols at
# least 2 mm wide.
function _style(::Val{:physical_review})
    return (;
        globalfontsize = 9pt,
        labelsize = 10pt, titlesize = 10pt,
        linewidth = 1pt, markersize = 6pt, patchstrokewidth = 0.6pt,
        spinewidth = 0.6pt, ticksize = 3pt, tickwidth = 0.6pt,
    )
end

function _fathom!(thm::Attributes, ::Val{:physical_review})
    ax = thm[:Axis]
    for k in (:leftspinecolor, :rightspinecolor, :bottomspinecolor, :topspinecolor, :xtickcolor, :ytickcolor, :xminortickcolor, :yminortickcolor)
        ax[k] = :black  # as much black-white contrast as possible
    end

    thm[:size] = _floorsize((85mm, 63.75mm))
    thm[:Legend][:patchsize] = (12pt, 9pt)
    thm[:figure_padding] = 4pt
    thm[:rowgap] = 8pt
    thm[:colgap] = 8pt

    fs = to_value(thm[:fontsize])
    thm[:Contour] = Attributes(; labelsize = fs)
    thm[:Contour3d] = Attributes(; labelsize = fs)
    thm[:Tooltip] = Attributes(; fontsize = fs)
    thm[:fathom] = Attributes(; columns = (85mm, 170mm), panellabelsize = 10pt)  # no height limit
    return
end

"""
    fathom(options...; fonts)

Return a Makie theme. The presets `:serif`, `:nature` and `:physical_review` set the base theme before the other
options apply in the order given. An explicit `fonts` overrides the preset's fonts.
For one-off changes, use `merge(Theme(linewidth = 2), fathom())`, since Makie's
`merge` keeps the values of its first argument.

## Options
- `:dark`: Use a dark background and light text.
- `:transparent`: Make the background transparent.
- `:minorgrid`: Show minor gridlines.
- `:serif`: Use a serif font.
- `:nature`: Size figures for Nature at 89 or 183 mm wide, with 5 to 7 pt text and 8 pt panel
  labels (a, b, c). Pass `fonts = :helvetica` for a Helvetica clone.
- `:physical_review`: Size figures for the Physical Review journals at 85 or 170 mm wide, with
  9 to 10 pt text (capitals at least 2 mm tall) and panel labels (a), (b), (c). Combine with
  `:physics` for boxed axes with inward and minor ticks.
- `:physics`: Set a theme that resembles typical plots in physics journals.
"""
function fathom(options...; fonts = nothing)
    ispreset(o) = hasmethod(_style, Tuple{Val{o}})
    presets = filter(ispreset, options)
    modifiers = filter(!ispreset, options)
    style = merge((;), _style.(Val.(presets))...)
    if fonts !== nothing
        style = merge(style, (; globalfonts = fathomfonts(fonts isa String ? Symbol(fonts) : fonts)))
    end
    thm = _fathom(; style...)
    _fathom!.((thm,), Val.(presets))
    _fathom!.((thm,), Val.(modifiers))
    return thm
end

function setall!(thm::Attributes, attribute, value)
    thm[attribute] = value
    for a in keys(thm)
        if thm[a] isa Attributes
            if value isa Attributes
                thm[a] = value
            else
                if haskey(thm[a], attribute)
                    thm[a][attribute] = value
                end
            end
        end
    end
    return
end

transparent = Makie.RGBA(0, 0, 0, 0)
function _fathom!(thm::Attributes, ::Val{:transparent})
    setall!(thm, :backgroundcolor, transparent)
    setall!(thm, :yzpanelcolor, transparent)
    setall!(thm, :xzpanelcolor, transparent)
    thm[:PolarAxis][:clip] = false
    thm[:PolarAxis][:clipcolor] = :transparent
    setall!(thm, :xypanelcolor, transparent)
    return
end
function _fathom!(thm::Attributes, ::Val{:minorgrid})
    setall!(thm, :xminorgridvisible, true)
    setall!(thm, :yminorgridvisible, true)
    setall!(thm, :zminorgridvisible, true)
    return
end
function _fathom!(thm::Attributes, ::Val{:dark})
    gridcolor = :gray38
    minorgridcolor = :gray51
    strokecolor = baikal
    textcolor = :white
    setall!(thm, :strokecolor, strokecolor)
    setall!(thm, :backgroundcolor, chernoe)
    setall!(thm, :textcolor, textcolor)
    setall!(thm, :xgridcolor, gridcolor)
    setall!(thm, :ygridcolor, gridcolor)
    setall!(thm, :zgridcolor, gridcolor)
    setall!(thm, :xtickcolor, gridcolor)
    setall!(thm, :ytickcolor, gridcolor)
    setall!(thm, :ztickcolor, gridcolor)
    setall!(thm, :xminorgridcolor, minorgridcolor)
    setall!(thm, :yminorgridcolor, minorgridcolor)
    setall!(thm, :zminorgridcolor, minorgridcolor)
    setall!(thm, :xticklabelcolor, textcolor)
    setall!(thm, :yticklabelcolor, textcolor)
    setall!(thm, :zticklabelcolor, textcolor)
    setall!(thm, :titlecolor, textcolor)
    setall!(thm, :yzpanelcolor, :transparent)
    setall!(thm, :xzpanelcolor, :transparent)
    setall!(thm, :xypanelcolor, :transparent)
    setall!(thm, :tickcolor, textcolor)
    setall!(thm, :ticklabelcolor, textcolor)
    setall!(thm, :spinecolor, gridcolor)
    thm[:Axis][:topspinecolor] = gridcolor
    thm[:Axis][:leftspinecolor] = gridcolor
    thm[:Axis][:bottomspinecolor] = gridcolor
    thm[:Axis][:rightspinecolor] = gridcolor
    thm[:Colorbar][:spinecolor] = gridcolor
    thm[:Axis3][:xspinesvisible] = true
    thm[:Axis3][:yspinesvisible] = true
    thm[:Axis3][:zspinesvisible] = true
    thm[:Axis3][:xticksvisible] = true
    thm[:Axis3][:yticksvisible] = true
    return thm[:Axis3][:zticksvisible] = true
end
function _fathom!(thm::Attributes, ::Val{:physics})
    setall!(thm, :topspinevisible, true)
    setall!(thm, :rightspinevisible, true)
    setall!(thm, :bottomspinevisible, true)
    setall!(thm, :leftspinevisible, true)
    setall!(thm, :xticksvisible, true)
    setall!(thm, :yticksvisible, true)
    setall!(thm, :zticksvisible, true)
    setall!(thm, :xtickalign, true)
    setall!(thm, :ytickalign, true)
    setall!(thm, :ztickalign, true)
    setall!(thm, :xminortickalign, true)
    setall!(thm, :yminortickalign, true)
    setall!(thm, :zminortickalign, true)

    setall!(thm, :xminorticksvisible, true)
    setall!(thm, :yminorticksvisible, true)
    setall!(thm, :zminorticksvisible, true)
    setall!(thm, :xminorticks, IntervalsBetween(5))
    setall!(thm, :yminorticks, IntervalsBetween(5))
    setall!(thm, :zminorticks, IntervalsBetween(5))

    setall!(thm, :topspinecolor, :black)
    setall!(thm, :rightspinecolor, :black)
    setall!(thm, :bottomspinecolor, :black)
    setall!(thm, :leftspinecolor, :black)

    setall!(thm, :xgridvisible, false)
    setall!(thm, :ygridvisible, false)
    setall!(thm, :zgridvisible, false)
    setall!(thm, :xminorgridvisible, false)
    setall!(thm, :yminorgridvisible, false)
    setall!(thm, :zminorgridvisible, false)

    setall!(thm, :xminorgridstyle, :dash)
    setall!(thm, :yminorgridstyle, :dash)
    setall!(thm, :zminorgridstyle, :dash)

    thm[:Axis3][:xgridvisible] = true
    thm[:Axis3][:ygridvisible] = true
    return thm[:Axis3][:zgridvisible] = true
end

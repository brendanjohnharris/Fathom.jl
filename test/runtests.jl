using Test
using TestItems
using TestItemRunner

@run_package_tests

@testsnippet Setup begin
    using CairoMakie
    using CairoMakie.Makie.PlotUtils
    using Statistics
    using LinearAlgebra
    using Fathom
    using CairoMakie.Makie.Distributions
    using LaTeXStrings

    flat(a::Attributes, p = "") = reduce(vcat, (flat(a[k], "$p.$k") for k in sort!(collect(keys(a)))); init = [p => "Attributes"])
    flat(x, p = "") = [p => repr(to_value(x))]

    function _strokewidths(thm)
        ax, ax3, polar = thm.Axis, thm.Axis3, thm.PolarAxis
        return (
            thm.patchstrokewidth[], ax.spinewidth[], ax.xtickwidth[], ax.ytickwidth[],
            ax3.xspinewidth[], ax3.yspinewidth[], ax3.zspinewidth[], ax3.xtickwidth[], ax3.ytickwidth[], ax3.ztickwidth[],
            polar.spinewidth[], polar.rtickwidth[], polar.thetatickwidth[], thm.Colorbar.tickwidth[],
        )
    end

    function _textsizes(f)  # Include sizes inherited from Makie.
        ax = Axis(f[1, 1]; title = "t", subtitle = "s", xlabel = "x", ylabel = "y")
        lines!(ax, 1:3; label = "l")
        leg = Legend(f[1, 2], ax, "Legend")
        ax3 = Axis3(f[2, 1]; title = "t")
        pax = PolarAxis(f[2, 2]; title = "t")
        hm = heatmap!(Axis(f[3, 1]), rand(3, 3))
        cb = Colorbar(f[3, 2], hm; label = "c")
        lab = Label(f[0, :], "Label")
        tx = text!(ax, 0, 0; text = "x")
        ct = contour!(Axis(f[4, 1]), rand(5, 5); labels = true)
        ct3 = contour3d!(ax3, rand(5, 5); labels = true)
        tt = tooltip!(ax, 1, 1, "x")
        return to_value.(
            [
                ax.titlesize, ax.subtitlesize, ax.xlabelsize, ax.ylabelsize, ax.xticklabelsize, ax.yticklabelsize,
                leg.labelsize, leg.titlesize, ax3.titlesize, ax3.xlabelsize, ax3.ylabelsize, ax3.zlabelsize,
                ax3.xticklabelsize, ax3.yticklabelsize, ax3.zticklabelsize, pax.titlesize, pax.rticklabelsize,
                pax.thetaticklabelsize, cb.labelsize, cb.ticklabelsize, lab.fontsize, tx.fontsize,
                ct.labelsize, ct3.labelsize, tt.fontsize,
            ]
        )
    end
end

@testitem "Theme presets" setup = [Setup] tags = [:theme] begin
    @test flat(fathom(:serif; fonts = :sans)) == flat(fathom())  # explicit fonts beat a preset
    @test flat(fathom(:dark, :serif)) == flat(fathom(:serif, :dark))
    @test fathom(:serif).fonts.regular[] == Fathom.fathomfonts(:serif).regular[]
    @test_throws MethodError fathom(:notanoption)
    thm = Fathom._fathom(; linewidth = 1, ticksize = 2, tickwidth = 0.5)
    @test thm.linewidth[] == 1
    @test thm.Axis.xticksize[] == thm.Axis.yticksize[] == 2
    @test thm.Axis.xtickwidth[] == thm.Axis.ytickwidth[] == 0.5
end

@testitem "Nature style" setup = [Setup] tags = [:theme, :nature] begin
    using Fathom: pt, mm
    @test pt ≈ 4 / 3 && mm ≈ 72 / 25.4 * 4 / 3
    @test Fathom._floorsize((360 * 0.7, 252.28)) == (252, 252)
    thm = fathom(:nature)
    @test thm.fonts.regular[] == Fathom.fathomfonts().regular[]  # Fathom's default fonts
    @test thm.palette.color[] == Fathom.colororder && thm.colormap[] == fathom().colormap[]  # Fathom's colors
    @test thm.palette.patchcolor[] == Fathom.patchcolororder && thm.patchstrokewidth[] == 0.5pt
    @test !thm.Axis.topspinevisible[] && !thm.Axis.rightspinevisible[]
    @test thm.Axis.xtickalign[] == thm.Axis.ytickalign[] == 0
    @test thm.Axis3.xtickcolor[] == thm.Axis3.ztickcolor[]  # Axis3 colors untouched
    @test all(==(0.5pt), _strokewidths(thm))
    @test thm.RainClouds.markersize[] == thm.markersize[] == 4pt
    @test !haskey(thm[:Ziggurat], :fillalpha)  # Fathom recipes keep fillalpha = 0.5 by design
    dn = fathom(:dark, :nature)
    @test flat(dn) == flat(fathom(:nature, :dark))
    @test dn.Axis.leftspinecolor[] == dn.Axis.xtickcolor[] == fathom(:dark).Axis.leftspinecolor[]
    @test fathom(:nature; fonts = :serif).fonts.regular[] == Fathom.fathomfonts(:serif).regular[]
    @test fathom(:nature; fonts = :helvetica).fonts.regular[] == "TeX Gyre Heros Makie"
    ns = fathom(:nature, :serif)  # :serif sets the fonts; :nature sizes stay
    @test ns.fontsize[] == 6pt && occursin("STIX", ns.fonts.regular[])

    sizes = with_theme(thm) do
        f = Figure()
        @test collect(f.scene.viewport[].widths) == [336, 252]
        _textsizes(f)
    end
    @test all(s -> 5pt <= s <= 7pt + 1.0e-3, sizes)
end

@testitem "Physical Review style" setup = [Setup] tags = [:theme, :physical_review] begin
    using Fathom: pt, mm
    FTA = Makie.FreeTypeAbstraction
    caps(font) = maximum(c -> FTA.inkboundingbox(FTA.get_extent(Makie.to_font(font), c)).widths[2], ('H', '0'))
    thm = fathom(:physical_review)
    @test thm.palette.color[] == Fathom.colororder && thm.colormap[] == fathom().colormap[]  # Fathom's colors
    @test thm.Axis.leftspinecolor[] == thm.Axis.bottomspinecolor[] == thm.Axis.xtickcolor[] == :black
    @test thm.Axis.topspinevisible[] && thm.Axis.rightspinevisible[]  # Fathom's box stays
    @test all(==(0.6pt), _strokewidths(thm))
    @test min(thm.linewidth[], _strokewidths(thm)...) >= 0.18mm
    @test thm.RainClouds.markersize[] == thm.markersize[] >= 2mm
    @test !haskey(thm[:Ziggurat], :fillalpha)  # Fathom recipes keep fillalpha = 0.5 by design
    pp = fathom(:physical_review, :physics)  # :physics adds its ticks; the sizes stay
    @test pp.fontsize[] == 9pt && pp.Axis.xminorticksvisible[]

    sizes = with_theme(thm) do
        f = Figure()
        @test collect(f.scene.viewport[].widths) == floor.(Int, [85mm, 63.75mm])
        _textsizes(f)
    end
    @test maximum(sizes) <= 10pt + 1.0e-3
    for fonts in (:sans, :serif, :helvetica)  # capitals and numerals at least 2 mm tall
        @test minimum(sizes) * caps(Fathom.fathomfonts(fonts).regular[]) >= 2mm
    end
end

@testitem "Science style" setup = [Setup] tags = [:theme, :science] begin
    using Fathom: pt, mm
    thm = fathom(:science)
    base = fathom()
    @test flat(thm.fonts) == flat(base.fonts)
    @test flat(thm.palette) == flat(base.palette) && thm.colormap[] == base.colormap[]
    @test !haskey(thm[:Ziggurat], :fillalpha)
    ax = thm.Axis
    @test ax.leftspinevisible[] && ax.rightspinevisible[] && ax.topspinevisible[] && ax.bottomspinevisible[]
    @test ax.xtickalign[] == ax.ytickalign[] == base.Axis.xtickalign[]
    @test ax.leftspinecolor[] == base.Axis.leftspinecolor[] && ax.xtickcolor[] == base.Axis.xtickcolor[]
    @test !ax.xgridvisible[] && !ax.ygridvisible[] && !ax.xminorticksvisible[] && !ax.yminorticksvisible[]
    @test !haskey(ax, :xautolimitmargin) && !haskey(ax, :yautolimitmargin)
    @test all(==(0.5pt), _strokewidths(thm))
    @test thm.linewidth[] == 1pt
    @test thm.markersize[] == thm.RainClouds.markersize[] == 6pt
    dark = fathom(:science, :dark)
    @test flat(dark) == flat(fathom(:dark, :science))
    @test dark.fontsize[] == 7pt && dark.Axis.leftspinecolor[] == fathom(:dark).Axis.leftspinecolor[]
    serif = fathom(:science, :serif)
    @test serif.fontsize[] == 7pt && serif.fonts.regular[] == Fathom.fathomfonts(:serif).regular[]
    @test fathom(:science; fonts = :helvetica).fonts.regular[] == "TeX Gyre Heros Makie"

    sizes = with_theme(thm) do
        f = Figure()
        @test collect(f.scene.viewport[].widths) == floor.(Int, [57mm, 42.75mm])
        _textsizes(f)
    end
    @test minimum(sizes) >= 5pt
    @test all(s -> isapprox(s, 7pt; atol = 1.0e-3), sizes)
end

@testitem "PNAS style" setup = [Setup] tags = [:theme, :pnas] begin
    using Fathom: pt, mm
    thm = fathom(:pnas)
    base = fathom()
    @test flat(thm.fonts) == flat(base.fonts)
    @test flat(thm.palette) == flat(base.palette) && thm.colormap[] == base.colormap[]
    @test !haskey(thm[:Ziggurat], :fillalpha)
    ax = thm.Axis
    @test ax.leftspinevisible[] && ax.rightspinevisible[] && ax.topspinevisible[] && ax.bottomspinevisible[]
    @test ax.xtickalign[] == ax.ytickalign[] == base.Axis.xtickalign[]
    @test ax.leftspinecolor[] == base.Axis.leftspinecolor[] && ax.xtickcolor[] == base.Axis.xtickcolor[]
    @test thm.fontsize[] == 7pt
    @test ax.xlabelsize[] == ax.ylabelsize[] == ax.titlesize[] == 8pt
    ax3 = thm.Axis3
    @test ax3.xlabelsize[] == ax3.ylabelsize[] == ax3.zlabelsize[] == ax3.titlesize[] == 8pt
    strokes = _strokewidths(thm)
    @test all(>=(0.25pt), (thm.linewidth[], strokes...))
    @test thm.linewidth[] == 1pt && all(==(0.5pt), strokes)
    @test thm.markersize[] == thm.RainClouds.markersize[] == 6pt
    @test thm.Legend.patchsize[] == (9pt, 9pt)
    @test thm.figure_padding[] == 5pt && thm.rowgap[] == thm.colgap[] == 7pt
    dark = fathom(:pnas, :dark)
    @test flat(dark) == flat(fathom(:dark, :pnas))
    @test dark.fontsize[] == 7pt && dark.Axis.leftspinecolor[] == fathom(:dark).Axis.leftspinecolor[]
    serif = fathom(:pnas, :serif)
    @test serif.fontsize[] == 7pt && serif.fonts.regular[] == Fathom.fathomfonts(:serif).regular[]
    @test fathom(:pnas; fonts = :helvetica).fonts.regular[] == "TeX Gyre Heros Makie"

    sizes = with_theme(thm) do
        f = Figure()
        @test collect(f.scene.viewport[].widths) == floor.(Int, [87mm, 65.25mm])
        _textsizes(f)
    end
    @test all(s -> 6pt <= s <= 12pt, sizes)
    @test all(s -> s ≈ 7pt || s ≈ 8pt, Float32.(sizes))
end

@testitem "Network Neuroscience style" setup = [Setup] tags = [:theme, :network_neuroscience] begin
    using Fathom: pt, mm
    thm = fathom(:network_neuroscience)
    base = fathom()
    @test thm.fathom.columns[] == (88.9mm, 177.8mm) && thm.fathom.maxheight[] == 254mm
    @test flat(thm.fonts) == flat(base.fonts)
    @test flat(thm.palette) == flat(base.palette) && thm.colormap[] == base.colormap[]
    @test !haskey(thm[:Ziggurat], :fillalpha)
    ax, ax3 = thm.Axis, thm.Axis3
    @test ax.leftspinevisible[] && ax.rightspinevisible[] && ax.topspinevisible[] && ax.bottomspinevisible[]
    @test ax.xtickalign[] == ax.ytickalign[] == base.Axis.xtickalign[]
    @test ax.leftspinecolor[] == base.Axis.leftspinecolor[] && ax.xtickcolor[] == base.Axis.xtickcolor[]
    @test thm.fontsize[] == 8pt
    @test ax.xlabelsize[] == ax.ylabelsize[] == ax.titlesize[] == 9pt
    @test ax3.xlabelsize[] == ax3.ylabelsize[] == ax3.zlabelsize[] == ax3.titlesize[] == 9pt
    @test thm.linewidth[] == 1pt && all(==(0.5pt), _strokewidths(thm))
    @test thm.markersize[] == thm.RainClouds.markersize[] == 6pt
    @test thm.Legend.patchsize[] == (10pt, 10pt)
    @test thm.figure_padding[] == 6pt && thm.rowgap[] == thm.colgap[] == 8pt
    dark = fathom(:network_neuroscience, :dark)
    @test flat(dark) == flat(fathom(:dark, :network_neuroscience))
    @test dark.fontsize[] == 8pt && dark.Axis.leftspinecolor[] == fathom(:dark).Axis.leftspinecolor[]
    serif = fathom(:network_neuroscience, :serif)
    @test serif.fontsize[] == 8pt && serif.fonts.regular[] == Fathom.fathomfonts(:serif).regular[]
    @test fathom(:network_neuroscience; fonts = :helvetica).fonts.regular[] == "TeX Gyre Heros Makie"

    sizes = with_theme(thm) do
        f = Figure()
        @test collect(f.scene.viewport[].widths) == [336, 252]
        _textsizes(f)
    end
    @test all(s -> 8pt <= s <= 14pt, sizes)
    @test all(s -> s ≈ 8pt || s ≈ 9pt, Float32.(sizes))
end

@testitem "Network Neuroscience layouts" setup = [Setup] tags = [:layout, :network_neuroscience] begin
    using Fathom: pt, mm
    dims(f) = collect(f.scene.viewport[].widths)
    with_theme(fathom(:network_neuroscience)) do
        @test dims(OnePanel()) == [336, 252]
        @test dims(TwoPanel())[1] == dims(FourPanel())[1] == dims(SixPanel())[1] == 672
        @test dims(NinePanel())[1] == dims(TwelvePanel())[1] == 672
        @test_logs TwelvePanel(; size = (177.8mm, 254mm))
        @test_logs (:warn, r"254") TwelvePanel(; size = (672, 961))
        f = TwoPanel()
        Axis.(subdivide(f, 1, 2))
        addlabels!(f)
        ls = [l for l in f.content if l isa Label]
        @test [l.text[] for l in ls] == ["(a)", "(b)"]
        @test all(l -> l.font[] == :bold && l.fontsize[] ≈ 10pt, ls)
    end
end

@testitem "PNAS layouts" setup = [Setup] tags = [:layout, :pnas] begin
    using Fathom: pt, mm
    dims(f) = collect(f.scene.viewport[].widths)
    with_theme(fathom(:pnas)) do
        @test dims(OnePanel()) == floor.(Int, [87mm, 65.25mm])
        @test dims(TwoPanel())[1] == dims(FourPanel())[1] == dims(SixPanel())[1] == floor(Int, 178mm)
        @test dims(NinePanel())[1] == dims(TwelvePanel())[1] == floor(Int, 178mm)
        @test dims(Figure(size = (114mm, 80mm))) == round.(Int, [114mm, 80mm])
        @test_logs TwelvePanel(; size = (178mm, 225mm))
        @test_logs (:warn, r"225") TwelvePanel(; size = (178mm, 226mm))
        f = TwoPanel()
        Axis.(subdivide(f, 1, 2))
        addlabels!(f)
        ls = [l for l in f.content if l isa Label]
        @test [l.text[] for l in ls] == ["(a)", "(b)"]
        @test all(l -> l.font[] == :bold && l.fontsize[] ≈ 10pt, ls)
    end
end

@testitem "Science layouts" setup = [Setup] tags = [:layout, :science] begin
    using Fathom: pt, mm
    dims(f) = collect(f.scene.viewport[].widths)
    with_theme(fathom(:science)) do
        @test dims(OnePanel()) == floor.(Int, [57mm, 42.75mm])
        @test dims(TwoPanel())[1] == dims(FourPanel())[1] == dims(SixPanel())[1] == floor(Int, 121mm)
        @test dims(NinePanel())[1] == dims(TwelvePanel())[1] == floor(Int, 184mm)
        @test dims(OnePanel(; width = 360.5))[1] == floor(Int, 121mm)
        @test_throws ArgumentError OnePanel(; width = 0)
        @test_logs TwelvePanel(; scale = 2)
        f = NinePanel()
        Axis.(subdivide(f, 1, 3))
        addlabels!(f)
        ls = [l for l in f.content if l isa Label]
        @test [l.text[] for l in ls] == ["A", "B", "C"]
        @test all(l -> l.font[] == :bold && l.fontsize[] ≈ 10pt, ls)
    end
    @test Fathom._default_label(1; upper = true) == "(A)"
    @test Fathom._default_label(26; upper = true, parens = false) == "Z"
    @test Fathom._default_label(27; upper = true, parens = false) == "AA"
end

@testitem "Physical Review layouts" setup = [Setup] tags = [:layout, :physical_review] begin
    using Fathom: pt, mm
    dims(f) = collect(f.scene.viewport[].widths)
    with_theme(fathom(:physical_review)) do
        @test dims(OnePanel()) == floor.(Int, [85mm, 85mm * 270 / 360])
        @test dims(TwoPanel())[1] == floor(Int, 170mm)  # two columns
        @test_logs SixPanel()  # no height limit
        f = TwoPanel(); Axis(f[1, 1]); Axis(f[1, 2]); addlabels!(f)
        ls = [l for l in f.content if l isa Label]
        @test [l.text[] for l in ls] == ["(a)", "(b)"] && [l.fontsize[] for l in ls] ≈ [10pt, 10pt]
    end
end

@testitem "Nature layouts" setup = [Setup] tags = [:layout, :nature] begin
    using Fathom: pt, mm
    dims(f) = collect(f.scene.viewport[].widths)
    texts(f) = [l.text[] for l in f.content if l isa Label]
    sizes(f) = [l.fontsize[] for l in f.content if l isa Label]  # may be Float32: compare with ≈
    panel(P) = (f = P(); Axis(f[1, 1]); f)

    with_theme(fathom()) do  # no :fathom key: unchanged
        @test dims(OnePanel()) == [360, 270]
        @test dims(OnePanel(; scale = 1.33)) == [478, 359]  # rounded down; nearest gave 479
        @test dims(OnePanel(; scale = 0.7)) == [252, 189]  # 360 * 0.7 == 251.99999999999997
        f = panel(OnePanel); addlabels!(f)
        @test texts(f) == ["(a)"] && sizes(f) ≈ [14 * 1.2]
    end
    with_theme(fathom(:nature)) do
        @test dims(OnePanel()) == floor.(Int, [89mm, 89mm * 270 / 360])  # [336, 252]
        @test dims(TwoPanel())[1] == floor(Int, 183mm)  # 691
        @test dims(FourPanel()) == floor.(Int, [183mm, 183mm * 540 / 720])  # [691, 518]
        @test dims(OnePanel(; scale = 2))[1] == floor(Int, 178mm)  # 672
        @test_logs (:warn, r"170") SixPanel()
        @test_logs (:warn, r"170") OnePanel(; size = (336, 700))  # explicit size, checked as built
        @test_logs SixPanel(; size = (691, 500))  # explicit size within the limit: no warning
        f = TwoPanel(); Axis(f[1, 1]); Axis(f[1, 2]); addlabels!(f)
        @test texts(f) == ["a", "b"] && sizes(f) ≈ [8pt, 8pt]
        f = panel(OnePanel); addlabels!(f, ["x"]; fontsize = 10)
        @test texts(f) == ["x"] && sizes(f) ≈ [10]
    end
    fn = with_theme(() -> panel(OnePanel), fathom(:nature))  # labelled after with_theme returns
    fd = with_theme(() -> panel(OnePanel), fathom())
    with_theme(fathom()) do
        addlabels!(fn)
        @test texts(fn) == ["a"] && sizes(fn) ≈ [8pt]
    end
    with_theme(fathom(:nature)) do
        addlabels!(fd)
        @test texts(fd) == ["(a)"]
    end
end

@testitem "Scientific formatting" setup = [Setup] begin
    x = scientific(1.0e-3, 1)
    @test x == "1.0 × 10⁻³"
    x = scientific(1.0e-3, 0)
    @test x == "1 × 10⁻³"
    x = scientific(π, 5)
    @test x == "3.14159"
    x = scientific(-π * 10^-6, 3)
    @test x == "-3.142 × 10⁻⁶"

    x = lscientific(1.0e-3, 1)
    @test x == "1.0\\times 10^{-3}"
    x = lscientific(1.0e-3, 0)
    @test x == "1\\times 10^{-3}"
    x = lscientific(π, 5)
    @test x == "3.14159"
    x = lscientific(-π * 10^-6, 3)
    @test x == "-3.142\\times 10^{-6}"

    x = (rand(1000) .- 0.5) .* 10 .|> exp10
    @test_nowarn scientific.(x)
    @test_nowarn lscientific.(x)
    @test_nowarn Lscientific.(x)
end

@testitem "Ziggurat plot" setup = [Setup] begin
    x = randn(1000)
    y = randn(1000) .+ 2
    f = Figure()
    ax = Axis(f[1, 1])
    ziggurat!(ax, x .- 1; normalization = :probability)
    ziggurat!(ax, x; normalization = :probability)
    ziggurat!(ax, y; color = :green, bins = 50, normalization = :pdf, linewidth = 4)
    display(f)
end

@testitem "Bandwidth plot" setup = [Setup] begin
    x = range(-4π, 4π, length = 1000)
    y = sinc.(x)
    f = Figure()
    ax = Axis(f[1, 1])
    bandwidth!(ax, x, y; bandwidth = range(0.0001, 0.1, length = length(x)))

    bandwidth!(
        ax, x, y .+ 0.25; bandwidth = range(0.5, 0.0, length = length(x)),
        direction = :y, alpha = 0.5
    )
    display(f)
end

@testitem "SVGImage plot" setup = [Setup] begin
    using Rsvg # loads FathomRsvgExt alongside CairoMakie

    # Blue canvas with a red circle in the upper-left quadrant, so a y-flip shows up.
    svg = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 100">
      <rect x="0" y="0" width="200" height="100" fill="#0000ff"/>
      <circle cx="50" cy="25" r="20" fill="#ff0000"/>
    </svg>
    """
    @test Fathom.svgsize(svg) == (200.0, 100.0)
    @test !isnothing(Base.get_extension(Fathom, :FathomRsvgExt))

    # Vector pass-through: librsvg's paths land in the saved SVG, not a rasterised <image>.
    f = Figure(size = (400, 300))
    ax = Axis(f[1, 1]; aspect = DataAspect())
    hidedecorations!(ax)
    p = svgimage!(ax, svg)
    @test p.x[] == (0.0, 200.0) && p.y[] == (0.0, 100.0) # default extents = intrinsic size
    out = mktempdir()
    save(joinpath(out, "svgimage.svg"), f)
    saved = read(joinpath(out, "svgimage.svg"), String)
    @test !occursin("<image", saved)
    @test occursin(r"rgb\(100%,\s*0%,\s*0%\)"i, saved)

    # Data-space placement and orientation, checked by pixel.
    f = Figure(size = (400, 300))
    ax = Axis(f[1, 1]; limits = ((0, 4), (0, 2)))
    svgimage!(ax, (1, 3), (0.5, 1.5), svg)
    img = colorbuffer(f)
    dpx = function (x, y) # data coordinates -> colorbuffer index
        p = Makie.project(ax.scene, Point2f(x, y)) .+ minimum(ax.scene.viewport[])
        s = size(img, 2) / size(f.scene)[1]
        CartesianIndex(round(Int, size(img, 1) - s * p[2]), round(Int, s * p[1]))
    end
    @test RGBf(img[dpx(1.5, 1.25)]).r > 0.8       # circle centre, upper-left of the rect
    @test RGBf(img[dpx(1.5, 0.75)]).b > 0.8       # canvas below it
    @test RGBf(img[dpx(0.5, 1.0)]).g > 0.8        # background outside the rect

    # visible = false draws nothing.
    f = Figure(size = (400, 300))
    ax = Axis(f[1, 1]; limits = ((0, 4), (0, 2)))
    svgimage!(ax, (1, 3), (0.5, 1.5), svg; visible = false)
    img = colorbuffer(f)
    @test !any(c -> (c = RGBf(c); c.b > 0.8 && c.r < 0.2 && c.g < 0.2), img)
end

@testitem "Polar histogram" setup = [Setup] begin
    x = [rand(Distributions.VonMises(-3, 10), 10000); rand(VonMises(1, 10), 10000)]

    f = Figure()
    ax = PolarAxis(f[1, 1])
    polarhist!(ax, x; bins = 100, strokewidth = 0)
    hist!(ax, x; bins = 100, strokewidth = 0, color = (:red, 0.1)) # Messed up
    display(f)
end

@testitem "Polar density" setup = [Setup] begin
    x = [rand(Distributions.VonMises(-3, 10), 10000); rand(VonMises(1, 10), 10000)]
    f = Figure()
    ax = PolarAxis(f[1, 1])
    polardensity!(ax, x; strokewidth = 10, strokecolor = bermejo)
    display(f)

    x = randn(1000) .* 2
    f = Figure()
    ax = PolarAxis(f[1, 1])
    polardensity!(
        ax, x; strokewidth = 5, strokecolor = :angle,
        strokecolormap = cyclic, alpha = 0.5
    )
    display(f)
end

@testitem "addlabels!" setup = [Setup] begin
    f = Figure()
    gps = subdivide(f, 2, 2)
    @test_nowarn addlabels!(gps)
    @test_nowarn display(f)

    f = Fathom.demofigure(labels = false)
    @test_nowarn addlabels!(f)
    @test_nowarn display(f)

    f = Fathom.demofigure(labels = false)
    @test_nowarn addlabels!(f; dims = 1)
    @test_nowarn display(f)

    f = Fathom.demofigure(labels = false)
    @test_nowarn addlabels!(f, string.(1:12))
    @test_nowarn display(f)

    f = Fathom.demofigure(labels = false)
    @test_nowarn addlabels!(f, i -> "[$i]")
    @test_nowarn display(f)
end

@testitem "Demo figure" setup = [Setup] tags = [:demo] begin

    for f in readdir(joinpath(@__DIR__, "demos"); join = true)
        endswith(f, ".png") && rm(f)
    end

    @test_nowarn Makie.set_theme!(fathom())
    f = Fathom.demofigure()
    save("./demos/demo.png", f, px_per_unit = 5)

    @test_nowarn Makie.set_theme!(fathom(:dark))
    f = Fathom.demofigure()
    save("./demos/dark.png", f, px_per_unit = 5)

    @test_nowarn Makie.set_theme!(fathom(:dark, :transparent))
    f = Fathom.demofigure()
    save("./demos/transparent.png", f, px_per_unit = 5)

    Makie.set_theme!(fathom(:serif))
    f = Fathom.demofigure()
    save("./demos/serif.png", f, px_per_unit = 5)

    Makie.set_theme!(fathom(:physics))
    f = Fathom.demofigure()
    save("./demos/physics.png", f, px_per_unit = 5)

    save("./palette.svg", cgrad(Fathom.colororder, categorical = true))

    for (name, c) in Fathom.fathom_colormaps
        save("./colormaps/$name.svg", c)
    end
    @test_nowarn freeze!(f)
end

@testitem "Seethrough" setup = [Setup] begin
    C = sunrise
    transparent_gradient = seethrough(C)
    @test transparent_gradient isa PlotUtils.ContinuousColorGradient
    transparent_gradient = @test_nowarn seethrough(C, 0.5, 1.0)
    @test transparent_gradient isa PlotUtils.ContinuousColorGradient
end

@testitem "Write base colors to YAML" setup = [Setup] tags = [:demo] begin
    include("./generate_yaml.jl")
end

@testitem "Swatches" setup = [Setup] tags = [:demo] begin
    include("./swatches.jl")
end

@testitem "Colormaps" setup = [Setup] tags = [:demo] begin
    include("./colormaps.jl")
end

@testitem "Prism plots" setup = [Setup] tags = [:demo] begin
    f = 1:100
    x = randn(1000, 4)
    y = x * [1.0; 0.5; 0.01; 1.5] .+
        randn(1000, 4) *
        [1.0 0.04 0.09 0.4; 0.04 1.0 0.01 0.1; 0.09 0.01 1.0 0.2; 0.4 0.1 0.2 1.0]
    z = [x y]
    Σ² = cov(z; dims = 1)
    # heatmap(Σ²; colormap=:binary)

    @test_nowarn H = prism(Σ²)

    xs = 0:0.001:(π * 1.5)
    ys = [sin.(xs .+ i) for i in 0.1:0.1:(2π)]
    ys = hcat(ys...)
    ys = ys + randn(size(ys)) ./ 10
    Σ² = cov(ys; dims = 1)
    H = prism(Σ²; palette = [baikal, bermejo])

    Makie.set_theme!(fathom())
    f = OnePanel()
    limits = (0, maximum(abs.(Σ²)))
    g, ax = prismplot!(f[1, 1], H; limits, colorbarlabel = "Covariance magnitude")
    axislegend(
        ax,
        [
            PolyElement(color = (baikal, 0.7)),
            PolyElement(color = (bermejo, 0.7)),
        ],
        ["PC 1", "PC 2"], position = :lt
    )
    ax.xlabel = ax.ylabel = "Variable"
    f
    save("./recipes/prism_light.png", f; px_per_unit = 5)

    Makie.set_theme!(fathom(:dark, :transparent))
    f = OnePanel()
    limits = (0, maximum(abs.(Σ²)))
    g, ax = prismplot!(f[1, 1], H; limits, colorbarlabel = "Covariance magnitude")
    axislegend(
        ax,
        [
            PolyElement(color = (baikal, 0.7)),
            PolyElement(color = (bermejo, 0.7)),
        ],
        ["PC 1", "PC 2"], position = :lt
    )
    ax.xlabel = ax.ylabel = "Variable"
    f
    save("./recipes/prism_dark.png", f; px_per_unit = 5)
end

@testitem "covellipse" setup = [Setup] tags = [:demo] begin
    x = randn(10000)
    y = x .+ 0.5 .* randn(10000)
    xy = hcat(x, y)
    μ = mean(xy, dims = 1)
    Σ² = cov(xy)

    Makie.set_theme!(fathom())
    f = Figure()
    ax = Axis(f[1, 1]; xlabel = "x", ylabel = "y")
    @test_nowarn covellipse!(
        ax, μ, Σ², color = (baikal, 0.1),
        strokecolor = baikal,
        strokewidth = 5, scale = 2
    )
    scatter!(ax, x, y; markersize = 2, color = (baikal, 0.42))
    save("./recipes/covellipse_light.png", f; px_per_unit = 5)

    Makie.set_theme!(fathom(:dark, :transparent))
    f = Figure()
    ax = Axis(f[1, 1]; xlabel = "x", ylabel = "y")
    @test_nowarn covellipse!(
        ax, μ, Σ², color = (baikal, 0.1),
        strokecolor = baikal,
        strokewidth = 5, scale = 2
    )
    scatter!(ax, x, y; markersize = 2, color = (baikal, 0.42))
    save("./recipes/covellipse_dark.png", f; px_per_unit = 5)
end

@testitem "Default demo" setup = [Setup] begin
    Makie.set_theme!(fathom())
    save("./demos/default.png", Fathom.demofigure(), px_per_unit = 5)
end

@testitem "Layout inspection" setup = [Setup] begin
    f = Fathom.demofigure()
    ax = first(filter(x -> x isa Axis, f.content))

    # drawnbox is the painted rect; for an aspect-locked axis it is smaller than the box the
    # layout handed over, which is exactly what the slack breakdown is for.
    @test Fathom.drawnbox(ax) == ax.scene.viewport[]
    sl = Fathom.layoutslack(ax)
    @test sl.total == sl.cell .+ sl.aspect

    g = Figure()
    a = Axis(g[1, 1]; width = 100, height = 100, aspect = DataAspect())
    Axis(g[1, 2]; width = 400, height = 300)
    resize_to_layout!(g)
    # The fixed 100x100 axis sits in a row sized by its 300-tall neighbour, so it has cell slack
    # in y and none in x.
    s = Fathom.layoutslack(a)
    @test s.cell[1] == 0
    @test s.cell[2] > 100
    @test fitsize(g) == size(g.scene)   # both dimensions determinable here

    # A layout with a non-determinable dimension cannot be pinned, and says so.
    h = Figure()
    Axis(h[1, 1]; height = 120)          # width left to fill whatever it is given
    @test fitsize(h)[1] === nothing
    @test fitsize(h)[2] isa Int

    for fn in (layouttree, layoutslack, layoutedges, layoutlabels)
        io = IOBuffer()
        fn(f; io)
        @test !isempty(String(take!(io)))
    end
end

@testitem "Detached panel labels" setup = [Setup] tags = [:layout] begin
    # An aspect-locked axis letterboxes inside a wider cell; its letter must follow the drawn
    # panel, not the cell, so layoutlabels finds nothing detached, before and after a resize.
    g = Figure(size = (900, 300))
    Axis(g[1, 1]; height = 150, aspect = 1.0)   # cell far wider than the 150 px panel
    Axis(g[1, 2]; width = 500, height = 150)
    addlabels!(g)
    for sz in ((900, 300), (1200, 300))
        resize!(g, sz...)
        io = IOBuffer()
        layoutlabels(g; io)
        @test !occursin("detached", String(take!(io)))
    end
end

@testitem "Panel label placement" setup = [Setup] tags = [:layout] begin
    # Rectangles as (left, right, bottom, top) in figure units
    lrbt(r) = (r.origin[1], r.origin[1] + r.widths[1], r.origin[2], r.origin[2] + r.widths[2])
    sep(a, b) = max(a[1] - b[2], b[1] - a[2], a[3] - b[4], b[3] - a[4])  # negative: overlap
    letters(f) = filter(x -> x isa Label, f.content)
    box(l) = lrbt(l.layoutobservables.computedbbox[])
    frame(ax) = lrbt(ax.scene.viewport[])
    settle(f) = (Makie.update_state_before_display!(f); f)
    function boxes!(out, p, s)  # the strings of a text plot
        o = s.viewport[].origin
        for b in Makie.string_boundingboxes(p)
            all(isfinite, b.origin) && b.widths[1] > 0 || continue
            lo, hi = (Makie.project(s, p.markerspace[], :pixel, q) for q in extrema(b))
            push!(out, (min(lo[1], hi[1]) + o[1], max(lo[1], hi[1]) + o[1], min(lo[2], hi[2]) + o[2], max(lo[2], hi[2]) + o[2]))
        end
        return out
    end
    function textboxes(f)  # every visible string in the figure, except Labels
        out = NTuple{4, Float64}[]
        function walk(s)
            s.visible[] || return
            foreach(p -> p isa Makie.Text && p.visible[] && boxes!(out, p, s), s.plots)
            return foreach(walk, s.children)
        end
        foreach(b -> b isa Label || walk(b.blockscene), f.content)
        return out
    end
    titlebox(b) = only(boxes!([], only(filter(p -> p isa Makie.Text && b.title[] in p.input_text[], b.blockscene.plots)), b.blockscene))
    clearance(f) = (settle(f); minimum(sep(box(l), t) for l in letters(f) for t in textboxes(f)))
    near(a, b; atol = 1) = all(abs.(a .- b) .<= atol)

    Makie.set_theme!(fathom())

    # Letters clear the end tick labels, titles, subtitles, a neighbour's overflowing title and
    # a colorbar's end label
    f = OnePanel()
    lines!(Axis(f[1, 1]; limits = (0, 10, 0, 10)), 0:10, 0:10)
    addlabels!(f)
    @test clearance(f) >= -1.0e-3  # touching, to rounding
    f = OnePanel()
    Axis(f[1, 1]; limits = (0, 1, 0, 1), xaxisposition = :top)
    addlabels!(f)
    @test clearance(f) >= -1.0e-3  # touching, to rounding
    f = Figure(size = (277, 200))
    Axis(f[1, 1]; title = "Response to stimulation over time")
    addlabels!(f)
    @test clearance(f) >= -1.0e-3  # touching, to rounding
    f = Figure(size = (277, 200))
    Axis(f[1, 1]; title = "Control", subtitle = "Average response after stimulation (Hz)")
    addlabels!(f)
    @test clearance(f) >= -1.0e-3  # touching, to rounding
    for ylims in ((0, 10), (0, 1000))  # wide tick labels: room needs no growing, yet the title clashes
        f = Figure(size = (490, 210))
        Axis(f[1, 1]; title = "Average response to stimulation", titlealign = :left, limits = (nothing, ylims))
        Axis(f[1, 2]; title = "Control", limits = (nothing, ylims))
        addlabels!(f)
        @test clearance(f) >= -1.0e-3  # touching, to rounding
        @test box(letters(f)[1])[3] ≈ box(letters(f)[2])[3]  # one baseline per row
    end
    f = Figure(size = (550, 240))
    Colorbar(
        f[1, 1]; vertical = false, flipaxis = true, valign = :top, tellheight = false,
        limits = (0, 1), ticks = ([0, 1], ["Low", "High response"])
    )
    Axis(f[1, 2])
    addlabels!(f)
    @test clearance(f) >= -1.0e-3  # touching, to rounding

    # Letters sit level with their panels' titles where nothing is in the way, one baseline per
    # row; in the titles' font and size, level means the bottoms meet
    f = Figure(size = (700, 300))
    ax = Axis(f[1, 1]; title = "Bandwidth", limits = (0, 10, 0, 10), yticks = [0, 5])
    pa = PolarAxis(f[1, 2]; title = "Polar histogram")
    addlabels!(f; font = ax.titlefont[], fontsize = ax.titlesize[])
    settle(f)
    level = maximum(b -> titlebox(b)[3], (ax, pa))
    @test all(near(box(l)[3], level; atol = 0.5) for l in letters(f))
    @test clearance(f) >= -1.0e-3  # touching, to rounding

    # A letter blocked by its title shifts left within its panel's margin before rising, and its
    # column shifts with it
    f = Figure(size = (300, 400))
    a = Axis(f[1, 1]; ylabel = "Response (Hz)", yticks = ([0, 5], ["0", "5000"]), title = "A considerably longer title here")
    Axis(f[2, 1]; ylabel = "Rate (Hz)", yticks = ([0, 5], ["0", "5000"]))
    addlabels!(f)
    @test clearance(f) >= -1.0e-3
    @test box(letters(f)[1])[3] ≈ titlebox(a)[3]  # beside the title, not above it
    @test box(letters(f)[1])[1] >= frame(a)[1] - a.layoutobservables.protrusions[].left - 0.01
    @test box(letters(f)[1])[1] ≈ box(letters(f)[2])[1]
    title = minimum(t[1] for t in textboxes(f) if t[3] > frame(a)[4])  # the title's left end
    @test title - box(letters(f)[1])[2] >= 0.25 * letters(f)[1].fontsize[] - 0.01  # a space apart

    # edge = :outer sets letters at their panels' outer left edges: over the y-axis label, or
    # over a label shared by a nested group
    f = Figure(size = (600, 320))
    a1 = Axis(f[1, 1]; ylabel = "Rate (Hz)", title = "Short")
    g = GridLayout(f[1, 2])
    Axis(g[1, 1]), Axis(g[2, 1])
    shared = Label(g[1:2, 1, Left()], "Shared"; rotation = pi / 2, padding = (0, 20, 0, 0), valign = :center)
    addlabels!([f[1, 1], f[1, 2]], f; edge = :outer)
    la, lb = filter(!=(shared), letters(f))
    settle(f)
    @test near(box(la)[1], frame(a1)[1] - a1.layoutobservables.protrusions[].left; atol = 0.5)
    @test near(box(lb)[1], box(shared)[1]; atol = 0.5)
    @test minimum(sep(box(l), t) for l in (la, lb) for t in [textboxes(f); [box(shared)]]) >= -1.0e-3
    f = Figure()
    Axis(f[1, 1])
    @test_throws ArgumentError addlabels!(f; edge = :middle)

    # Letters follow the drawn panel, not its cell: aspect-locked, fixed-size and polar axes
    f = Figure(size = (900, 300))
    a = Axis(f[1, 1]; height = 150, aspect = 1)
    Axis(f[1, 2]; width = 500, height = 150)
    addlabels!(f)
    for w in (900, 1200)
        resize!(f, w, 300)
        settle(f)
        @test abs(box(letters(f)[1])[2] - frame(a)[1]) <= 1
    end
    f = Figure(size = (520, 400))
    a = Axis(f[1, 1]; width = 110, height = 100, title = "Signal")
    Axis(f[1, 2]; height = 300, title = "Tall")
    addlabels!(f)
    settle(f)
    @test 0 <= box(letters(f)[1])[3] - frame(a)[4] < 25
    f = Figure(size = (620, 210))
    PolarAxis(f[1, 1])
    addlabels!(f)
    settle(f)
    @test abs(minimum(t[1] for t in textboxes(f)) - box(only(letters(f)))[2]) <= 2

    # Letters down a column share a left edge, whether found automatically or given as positions
    f = Figure(size = (350, 390))
    Axis(f[1, 1]; ylabel = "Count", yticks = ([0, 5], ["0", "5000000"]))
    Axis(f[2, 1])
    addlabels!(f, ["(i)", "(m)"])
    settle(f)
    @test box(letters(f)[1])[1] ≈ box(letters(f)[2])[1]
    function stacked(byfigure)
        f = Figure(size = (360, 400))
        gs = subdivide(f, 2, 1)
        Axis(gs[1][1, 1]; ylabel = "Count", yticks = ([0, 5], ["0", "5000000"]))
        Axis(gs[2][1, 1])
        byfigure ? addlabels!(f) : addlabels!(gs)
        return box.(letters(settle(f)))
    end
    @test all(near.(stacked(true), stacked(false)))

    # Reading order follows the layout's nesting, whatever order the axes were made in
    for rightfirst in (true, false)
        f = Figure(size = (700, 220))
        rightfirst && Axis(f[1, 2])
        g = GridLayout(f[1, 1])
        Axis(g[1, 1])
        Axis(g[1, 2])
        rightfirst || Axis(f[1, 2])
        addlabels!(f)
        settle(f)
        @test [l.text[] for l in sort(letters(f); by = l -> box(l)[1])] == ["(a)", "(b)", "(c)"]
    end

    # One letter per panel: twin axes and insets share their panel's letter, and a main panel
    # aligned within its cell is still labelled
    f = OnePanel()
    Axis(f[1, 1])
    hidexdecorations!(Axis(f[1, 1]; yaxisposition = :right))
    addlabels!(f)
    @test length(letters(f)) == 1
    f = TwoPanel()
    Axis(f[1, 1])
    inset!(f[1, 1])
    Axis(f[1, 2])
    inset!(f[1, 2]; halign = :center, valign = :center)
    addlabels!(f)
    @test length(letters(f)) == 2
    f = TwoPanel()
    Axis(f[1, 1]; height = 130, valign = :top)
    Axis(f[1, 2]; height = 180)
    addlabels!(f)
    @test length(letters(f)) == 2

    # Positions inside a nested layout, including a group that starts at column 0
    f = TwoPanel()
    gs = subdivide(GridLayout(f[1, 1]), 1, 2)
    Axis.(gs)
    addlabels!(gs)
    @test length(letters(f)) == 2
    f = TwoPanel()
    gs = subdivide(f, 1, 2)
    a = Axis(gs[1][1, 0])
    Axis(gs[1][1, 1])
    Axis(gs[2])
    addlabels!(gs)
    settle(f)
    @test abs(box(letters(f)[1])[2] - frame(a)[1]) <= 1

    # Letters made before their panels settle when the figure is shown
    f = FourPanel()
    gs = subdivide(f, 2, 2)
    addlabels!(gs)
    for (i, g) in enumerate(gs)
        lines!(Axis(g; limits = (0, 10, 0, 10), title = i == 1 ? "A title running into the next panel" : ""), 0:10, 0:10)
    end
    @test clearance(f) >= -1.0e-3
    W, H = size(f.scene)
    @test all(b -> b[1] >= 0 && b[2] <= W && b[3] >= 0 && b[4] <= H, box.(letters(f)))

    # dx and dy shift a letter relative to its panel
    function shifted(; kw...)
        f = OnePanel()
        a = Axis(f[1, 1])
        addlabels!(f; kw...)
        settle(f)
        return box(only(letters(f))) .- (frame(a)[1], frame(a)[1], frame(a)[4], frame(a)[4])
    end
    @test near(shifted(dx = 5, dy = -3) .- shifted(), (5, 5, -3, -3); atol = 0.5)

    # The demos: twelve letters, inside the figure and clear of all text
    for thm in (fathom(), fathom(:nature), fathom(:physical_review), fathom(:science), fathom(:pnas), fathom(:network_neuroscience))
        with_theme(thm) do
            f = Fathom.demofigure()
            @test length(letters(f)) == 12
            @test clearance(f) >= -1.0e-3  # touching, to rounding
            W, H = size(f.scene)
            @test all(b -> b[1] >= 0 && b[2] <= W && b[3] >= 0 && b[4] <= H, box.(letters(f)))
        end
    end
end

@testitem "Panel label stress" setup = [Setup] tags = [:layout, :stress] begin
    # Layouts of growing complexity, each checked for what every placement must satisfy: one
    # letter per panel; inside the figure; clear of all text, plotting areas, legends, colorbars
    # and other letters, with a word space beside any text level with them; above-left of its
    # own panel and within a few letters of it; settled, and unchanged when settled again; and
    # reserving no more room than it takes. Set FATHOM_STRESS_DIR to save each figure there.
    using Fathom: mm
    lrbt(r) = (r.origin[1], r.origin[1] + r.widths[1], r.origin[2], r.origin[2] + r.widths[2])
    sep(a, b) = max(a[1] - b[2], b[1] - a[2], a[3] - b[4], b[3] - a[4])  # negative: overlap
    isletter(x) = x isa Label && haskey(Fathom._PANELLETTERS, x)
    letters(f) = filter(isletter, f.content)
    box(l) = lrbt(l.layoutobservables.computedbbox[])
    function textboxes(f)  # every visible string except the letters
        out = NTuple{4, Float64}[]
        function walk(s)
            s.visible[] || return
            o = s.viewport[].origin
            for p in s.plots
                p isa Makie.Text && p.visible[] || continue
                for b in Makie.string_boundingboxes(p)
                    all(isfinite, b.origin) && b.widths[1] > 0 || continue
                    lo, hi = (Makie.project(s, p.markerspace[], :pixel, q) for q in extrema(b))
                    push!(out, (min(lo[1], hi[1]) + o[1], max(lo[1], hi[1]) + o[1], min(lo[2], hi[2]) + o[2], max(lo[2], hi[2]) + o[2]))
                end
            end
            return foreach(walk, s.children)
        end
        foreach(b -> isletter(b) || walk(b.blockscene), f.content)
        return out
    end
    EDGE = Ref(:frame)  # the `edge` every case passes to `addlabels!`
    function audit(f)  # the names of the properties that fail
        logs, = Test.collect_test_logs(() -> Makie.update_state_before_display!(f); min_level = Base.CoreLogging.Warn)
        ls = letters(f)
        bs, F, texts = box.(ls), lrbt(f.scene.viewport[]), textboxes(f)
        areas = [lrbt(b isa Axis ? b.scene.viewport[] : b.layoutobservables.computedbbox[]) for b in f.content if b isa Union{Axis, Legend, Colorbar}]
        Ds = [lrbt(Fathom._cellframe(Fathom._PANELLETTERS[l])) for l in ls]
        h = maximum(b -> b[4] - b[3], bs)
        gaps = [0.25 * l.fontsize[] for l in ls]  # a word space
        Makie.update_state_before_display!(f)
        checks = (;
            settled = !any(r -> occursin("did not settle", string(r.message)), logs),
            inside = all(b -> b[1] >= F[1] - 0.5 && b[2] <= F[2] + 0.5 && b[3] >= F[3] - 0.5 && b[4] <= F[4] + 0.5, bs),
            clear = all(sep(b, t) >= -1.0e-3 for b in bs for t in texts),
            offplot = all(sep(b, a) >= -1.0e-3 for b in bs for a in areas),
            apart = all(sep(bs[i], bs[j]) >= -1.0e-3 for i in eachindex(bs) for j in (i + 1):length(bs)),
            spaced = all(max(t[1] - b[2], b[1] - t[2]) >= g - 0.01 for (b, g) in zip(bs, gaps) for t in texts if b[3] < t[4] - 1.0e-3 && t[3] < b[4] - 1.0e-3),
            aboveleft = all(b[EDGE[] === :outer ? 1 : 2] <= D[1] + 0.5 && b[3] >= D[4] - 0.5 for (b, D) in zip(bs, Ds)),
            near = all(D[1] - b[2] <= 4h && b[3] - D[4] <= 4h for (b, D) in zip(bs, Ds)),
            stable = box.(ls) == bs,
            snug = all(ls) do l
                sp = Fathom._PANELLETTERS[l].spacer
                c, q = sp.layoutobservables.suggestedbbox[], l.layoutobservables.computedbbox[]
                need = (c.origin[1] + c.widths[1] - q.origin[1], q.origin[2] + q.widths[2] - c.origin[2])
                sp.width[] <= max(0, ceil(need[1])) + 1 && sp.height[] <= max(0, ceil(need[2])) + 1
            end,
        )
        return [k for (k, v) in pairs(checks) if !v]
    end

    Makie.set_theme!(fathom())
    xs = range(0, 10, 50)
    trace!(ax; label = nothing) = (lines!(ax, xs, sin.(xs); label); ax)
    field = [sin(i / 3) * cos(j / 4) for i in 1:30, j in 1:30]
    function nest!(pos, depth, across, n = Ref(0))  # a binary tree of layouts; returns its panel count
        if depth == 0
            trace!(Axis(pos; title = isodd(n[] += 1) ? "Leaf $(n[])" : ""))
            return 1
        end
        g = GridLayout(pos)
        return nest!(g[1, 1], depth - 1, !across, n) + nest!(across ? g[1, 2] : g[2, 1], depth - 1, !across, n)
    end
    function kitchensink()
        f = Figure(size = (1000, 800))
        Label(f[0, 1:3], "A figure-wide heading"; fontsize = 20, font = :bold)
        a = trace!(Axis(f[1, 1]; title = "Response to stimulation over time", titlealign = :left, ylabel = "Rate (Hz)", limits = (nothing, (0, 1.0e5))); label = "sine")
        hm = heatmap!(Axis(f[1, 2]; aspect = 1, title = "Map", xaxisposition = :top), field)
        Colorbar(f[1, 3], hm; label = "Power")
        g = GridLayout(f[2, 1:2]; colgap = 0)
        PolarAxis(g[1, 1]; title = "Phase")
        surface!(Axis3(g[1, 2]; title = "Surface"), field)
        trace!(Axis(g[1, 3]; xticklabelrotation = pi / 4, title = "Rotated", subtitle = "with a subtitle"))
        trace!(inset!(g[1, 3]; size = 0.4))
        Legend(f[2, 3], a)
        trace!(Axis(f[3, 1:3]; height = 80, title = "Timeline", ylabel = "Units"))
        addlabels!(f; edge = EDGE[])
        return f, 6
    end
    cases = [
        "one panel" => function ()
            f = Figure(size = (300, 250))
            trace!(Axis(f[1, 1]; title = "Signal", ylabel = "Amplitude"))
            addlabels!(f; edge = EDGE[])
            return f, 1
        end,
        "uneven grid" => function ()
            f = Figure(size = (750, 450))
            for i in 1:2, j in 1:3
                trace!(
                    Axis(
                        f[i, j]; title = ("Short", "A much longer title for this panel", "")[j],
                        titlealign = (:center, :left)[i], ylabel = j == 1 ? "Amplitude" : "",
                        limits = (nothing, j == 2 ? (0, 1.0e5) : (-1, 1)), xaxisposition = (i, j) == (2, 3) ? :top : :bottom,
                        subtitle = (i, j) == (2, 1) ? "a subtitle" : ""
                    )
                )
            end
            addlabels!(f; edge = EDGE[])
            return f, 6
        end,
        "mixed blocks" => function ()
            f = Figure(size = (900, 600))
            trace!(Axis(f[1, 1]; title = "Cartesian"))
            PolarAxis(f[1, 2]; title = "Polar")
            surface!(Axis3(f[1, 3]; title = "Three-dimensional"), field)
            trace!(Axis(f[2, 1]; aspect = DataAspect(), title = "Aspect"))
            g = GridLayout(f[2, 2])
            Colorbar(g[1, 2], heatmap!(Axis(g[1, 1]; title = "Heatmap"), field))
            axislegend(trace!(Axis(f[2, 3]; title = "Legend inside"); label = "sine"))
            addlabels!(f; edge = EDGE[])
            return f, 6
        end,
        "spanning cells" => function ()
            f = Figure(size = (800, 650))
            trace!(Axis(f[1:2, 1]; title = "Overview", ylabel = "Signal"))
            trace!(Axis(f[1, 2]; title = "Detail"))
            hm = heatmap!(Axis(f[2, 2]), field)
            Colorbar(f[1:2, 3], hm)
            trace!(Axis(f[3, 1:3]; title = "Summary across all conditions", titlealign = :left))
            addlabels!(f; edge = EDGE[])
            return f, 4
        end,
        "nested panels" => function ()
            f = Figure(size = (900, 650))
            left = GridLayout(f[1, 1])
            trace!(Axis(left[1, 1]; title = "Upper", xticklabelsvisible = false))
            trace!(Axis(left[2, 1]; ylabel = "Lower"))
            trace!(Axis(f[1, 2]; title = "Beside a stack"))
            bottom = GridLayout(f[2, 1:2])
            hm = [heatmap!(Axis(bottom[1, j]; title = "Condition $j"), field) for j in 1:3]
            Colorbar(bottom[1, 4], hm[1])
            addlabels!(f; edge = EDGE[])
            return f, 6
        end,
        "group letters" => function ()
            f = Figure(size = (800, 650))
            gs = subdivide(f, 2, 2)
            g = GridLayout(gs[1, 1])
            trace!(Axis(g[1, 1]; title = "Top of a pair"))
            trace!(Axis(g[2, 1]))
            PolarAxis(gs[1, 2]; title = "Polar")
            trace!(Axis(gs[2, 2]; title = "With an inset"))
            trace!(inset!(gs[2, 2]; size = 0.35))
            addlabels!(gs; edge = EDGE[])  # gs[2, 1] stays empty
            return f, 4
        end,
        "deep nesting" => function ()
            f = Figure(size = (1000, 800))
            n = nest!(f[1, 1], 4, true)
            addlabels!(f; edge = EDGE[])
            return f, n
        end,
        "kitchen sink" => kitchensink,
        "nature" => function ()
            f = with_theme(fathom(:nature)) do
                f = Figure(size = (89mm, 70mm))
                trace!(Axis(f[1, 1]; title = "Rate", ylabel = "Hz"))
                PolarAxis(f[1, 2]; title = "Phase")
                g = GridLayout(f[2, 1:2])
                for j in 1:3
                    trace!(Axis(g[1, j]; title = j == 1 ? "A long left title" : "", titlealign = :left, yticklabelsvisible = j == 1))
                end
                addlabels!(f; edge = EDGE[])
                f
            end
            return f, 5
        end,
        "physical review" => function ()
            f = with_theme(fathom(:physical_review, :physics)) do
                f = Figure(size = (85mm, 70mm))
                trace!(Axis(f[1, 1]; title = "Rate", ylabel = "Hz"))
                trace!(Axis(f[1, 2]; ylabel = "Energy (meV)"))
                g = GridLayout(f[2, 1:2])
                for j in 1:2
                    trace!(Axis(g[1, j]; xlabel = "Time (s)", yticklabelsvisible = j == 1))
                end
                addlabels!(f; edge = EDGE[])
                f
            end
            return f, 4
        end,
        "science" => function ()
            f = with_theme(fathom(:science)) do
                f = FourPanel()
                trace!(Axis(f[1, 1]; title = "Rate", ylabel = "Frequency (Hz)"))
                trace!(Axis(f[1, 2]; ylabel = "Pressure (MPa)"))
                g = GridLayout(f[2, 1:2])
                for j in 1:2
                    trace!(Axis(g[1, j]; xlabel = "Time (s)", yticklabelsvisible = j == 1))
                end
                addlabels!(f; edge = EDGE[])
                f
            end
            return f, 4
        end,
        "pnas" => function ()
            f = with_theme(fathom(:pnas)) do
                f = Figure(size = (87mm, 70mm))
                trace!(Axis(f[1, 1]; title = "Response", ylabel = "Rate (Hz)"))
                trace!(Axis(f[1, 2]; ylabel = "Voltage (mV)"))
                g = GridLayout(f[2, 1:2])
                for j in 1:2
                    trace!(Axis(g[1, j]; xlabel = "Time (s)", yticklabelsvisible = j == 1))
                end
                addlabels!(f; edge = EDGE[])
                f
            end
            return f, 4
        end,
        "network neuroscience" => function ()
            f = with_theme(fathom(:network_neuroscience)) do
                f = Figure(size = (88.9mm, 70mm))
                trace!(Axis(f[1, 1]; title = "Response", ylabel = "Firing rate (Hz)"))
                trace!(Axis(f[1, 2]; ylabel = "Correlation"))
                g = GridLayout(f[2, 1:2])
                for j in 1:2
                    trace!(Axis(g[1, j]; xlabel = "Time (s)", yticklabelsvisible = j == 1))
                end
                addlabels!(f; edge = EDGE[])
                f
            end
            return f, 4
        end,
        "labels first" => function ()
            f = Figure(size = (700, 550))
            gs = subdivide(f, 2, 2)
            addlabels!(gs; edge = EDGE[])
            trace!(Axis(gs[1, 1]; title = "Added after the letters, with a long title", limits = (0, 10, 0, 10)))
            trace!(Axis(gs[1, 2]; yaxisposition = :right))
            hm = heatmap!(Axis(gs[2, 1][1, 1]), field)
            Colorbar(gs[2, 1][1, 2], hm)
            PolarAxis(gs[2, 2]; title = "Polar")
            return f, 4
        end,
        "resized" => function ()
            f, n = kitchensink()
            Makie.update_state_before_display!(f)
            resize!(f, 700, 950)
            return f, n
        end,
    ]
    for edge in (:frame, :outer), (i, (name, build)) in enumerate(cases)
        EDGE[] = edge
        @testset "$name ($edge)" begin
            f, n = build()
            @test length(letters(f)) == n
            @test audit(f) == Symbol[]
            dir = get(ENV, "FATHOM_STRESS_DIR", "")
            isempty(dir) || save(joinpath(dir, "$(lpad(i, 2, '0'))_$(replace(name, ' ' => '_'))_$edge.png"), f; px_per_unit = 1.5)
        end
    end
end

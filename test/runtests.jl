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
    @test thm.palette.color[] == Makie.wong_colors()
    @test thm.palette.patchcolor[] == [(c, 0.5) for c in Makie.wong_colors()] && thm.patchstrokewidth[] == 0.5pt
    @test !thm.Axis.topspinevisible[] && !thm.Axis.rightspinevisible[]
    @test thm.Axis.xtickalign[] == thm.Axis.ytickalign[] == 0
    @test thm.Axis3.xtickcolor[] == thm.Axis3.ztickcolor[]  # Axis3 untouched
    @test !haskey(thm[:Ziggurat], :fillalpha)  # Fathom recipes keep fillalpha = 0.5 by design
    dn = fathom(:dark, :nature)
    @test flat(dn) == flat(fathom(:nature, :dark))
    @test dn.Axis.leftspinecolor[] == dn.Axis.xtickcolor[] == fathom(:dark).Axis.leftspinecolor[]
    @test fathom(:nature; fonts = :serif).fonts.regular[] == Fathom.fathomfonts(:serif).regular[]
    @test fathom(:nature; fonts = :helvetica).fonts.regular[] == "TeX Gyre Heros Makie"
    ns = fathom(:nature, :serif)  # :serif sets the fonts; :nature sizes stay
    @test ns.fontsize[] == 6pt && occursin("STIX", ns.fonts.regular[])

    sizes = with_theme(thm) do  # realized sizes, including those inherited from Makie defaults
        f = Figure()
        @test collect(f.scene.viewport[].widths) == [336, 252]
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
        tt = tooltip!(ax, 1, 1, "x")
        to_value.(
            [
                ax.titlesize, ax.subtitlesize, ax.xlabelsize, ax.ylabelsize, ax.xticklabelsize, ax.yticklabelsize,
                leg.labelsize, leg.titlesize, ax3.titlesize, ax3.xlabelsize, ax3.ylabelsize, ax3.zlabelsize,
                ax3.xticklabelsize, ax3.yticklabelsize, ax3.zticklabelsize, pax.titlesize, pax.rticklabelsize,
                pax.thetaticklabelsize, cb.labelsize, cb.ticklabelsize, lab.fontsize, tx.fontsize,
                ct.labelsize, tt.fontsize,
            ]
        )
    end
    @test all(s -> 5pt <= s <= 7pt + 1.0e-3, sizes)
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

@testitem "Nature demo" setup = [Setup] tags = [:demo, :nature] begin
    with_theme(fathom(:nature)) do
        f = @test_logs (:warn, r"170") match_mode = :any Fathom.demofigure()  # TwelvePanel: 182.8 mm tall
        save(joinpath(@__DIR__, "demos", "nature.png"), f, px_per_unit = 5)
    end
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

@testitem "Detached panel labels" setup = [Setup] begin
    # An aspect-locked axis letterboxes inside a wider cell, and addlabels! anchors the letter
    # to the CELL, so the letter drifts off the panel. layoutslack cannot see this (it reports
    # on axes, and the thing that moved is a label), which is what layoutlabels is for.
    g = Figure(size = (900, 300))
    a = Axis(g[1, 1]; height = 150, aspect = 1.0)   # cell far wider than the 150 px panel
    Axis(g[1, 2]; width = 500, height = 150)
    addlabels!(g)
    io = IOBuffer()
    layoutlabels(g; io)
    out = String(take!(io))
    @test occursin("detached", out)
    @test count("detached", out) == 1               # only the letterboxed cell

    # Pinning the column to the drawn width reattaches it.
    colsize!(g.layout, 1, 150)
    io = IOBuffer()
    layoutlabels(g; io)
    @test !occursin("detached", String(take!(io)))
end

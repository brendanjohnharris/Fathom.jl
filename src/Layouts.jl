export addlabels!, inset!, OnePanel, TwoPanel, FourPanel, SixPanel, NinePanel,
    TwelvePanel, subdivide
import Makie.GridLayoutBase.GridContent
import Makie: make_block_docstring  # Makie.@Block calls it unqualified in the caller's module

# * A set of consistent figure layouts
function _fathomkey(x, name::Symbol, default)
    k = Makie.theme(x, :fathom)
    return k === nothing || !haskey(k, name) ? default : to_value(k[name])
end

function _panels(args...; height = 270, width = 720, scale = 1.0, kwargs...)
    dims = (width, height)
    columns = _fathomkey(nothing, :columns, nothing)
    if columns !== nothing
        width > 0 || throw(ArgumentError("Panel width must be positive"))
        columnwidth = columns[Int(min(cld(width, 360), length(columns)))]
        dims = dims .* (columnwidth / width)
    end
    f = Figure(args...; size = _floorsize(dims .* scale), kwargs...)
    actual = f.scene.viewport[].widths[2]
    maxheight = _fathomkey(nothing, :maxheight, Inf)
    if actual > maxheight
        @warn "Figure height $(round(actual / mm; digits = 1)) mm exceeds the $(round(maxheight / mm; digits = 1)) mm maximum of the current theme"
    end
    return f
end
function OnePanel(args...; kwargs...)
    f = _panels(args...; height = 270, width = 360, kwargs...)
    return f
end
function TwoPanel(args...; kwargs...)
    f = _panels(args...; height = 270, width = 720, kwargs...)
    return f
end
function FourPanel(args...; kwargs...)
    f = _panels(args...; height = 540, width = 720, kwargs...)
    return f
end
function SixPanel(args...; kwargs...)
    f = _panels(args...; height = 810, width = 720, kwargs...)
    return f
end
function NinePanel(args...; kwargs...)
    f = _panels(args...; height = 810, width = 1080, kwargs...)
    return f
end
function TwelvePanel(args...; kwargs...)
    f = _panels(args...; height = 1080, width = 1080, kwargs...)
    return f
end

struct SubdivideArray{T, N, A <: AbstractArray{T, N}} <: AbstractArray{T, N}
    parent::A
end

# Define array interface
Base.size(A::SubdivideArray) = size(A.parent)
Base.IndexStyle(::Type{<:SubdivideArray}) = IndexLinear()

# Cartesian indexing - works normally
Base.getindex(A::SubdivideArray, i::Int, j::Int) = A.parent[i, j]
Base.setindex!(A::SubdivideArray, v, i::Int, j::Int) = (A.parent[i, j] = v)

# Linear indexing - row-major order
function Base.getindex(A::SubdivideArray, i::Int)
    nrows, ncols = size(A)
    row = div(i - 1, ncols) + 1
    col = mod(i - 1, ncols) + 1
    return A.parent[row, col]
end

function Base.setindex!(A::SubdivideArray, v, i::Int)
    nrows, ncols = size(A)
    row = div(i - 1, ncols) + 1
    col = mod(i - 1, ncols) + 1
    return A.parent[row, col] = v
end

"""
    subdivide(f, nrows::Int, ncols::Int)::Matrix{GridPosition}

Subdivides a figure `f` into a grid with specified number of rows and columns.
Returns the corresponding grid positions

# Example
```julia
f = Figure()
gs = subdivide(f, 2, 2)
axs = Axis.(gs)
display(f)
```
"""
function subdivide(f, nrows::Int, ncols::Int)
    return grid = [f[i, j] for i in 1:nrows, j in 1:ncols] |> SubdivideArray
end
function subdivide(f, sz::Tuple{Int, Int})
    nrows, ncols = sz
    return subdivide(f, nrows, ncols)
end

"""
    _default_label(i::Integer; parens = true, upper = false)

Return the panel label for the 1-based index `i` in the sequence `(a), (b), …, (z), (aa), (ab), …`.
Set `parens = false` to omit the parentheses and `upper = true` for capital letters.
"""
function _default_label(i::Integer; parens::Bool = true, upper::Bool = false)
    a = upper ? 'A' : 'a'
    s = ""
    while i > 0
        i, r = divrem(i - 1, 26)
        s = string(Char(a + r), s)
    end
    return parens ? "($s)" : s
end

# Broadcast a scalar offset to all `n` labels, or validate that a per-label collection covers
# them (extra entries are ignored; too few is an error).
function _peroffset(x, n, name)
    x isa Union{Tuple, AbstractVector} || return fill(x, n)
    length(x) >= n && return x
    return error("`$name` has length $(length(x)), but $n labels need placing")
end

"""
    addlabels!(gridpositions, f::Figure, [text]; dx = 0, dy = 0, edge = :frame, fontsize, allowedblocks, kwargs...)

Add a panel letter to each grid position, in the linear order of `gridpositions`.

Each letter sits at the top-left corner of the panel as drawn (an aspect-locked axis included),
level with the panel's title where nothing is in the way, and otherwise clear of tick labels,
titles and neighbouring text: it shifts left within the panel's margin if that suffices, and
rises otherwise. Letters share a left edge down a
column and a baseline along a row, and the layout reserves room for them. A position holding
several panels (a nested layout) gets one letter at the corner of the group; an empty position
gets one at the corner of its cell. Letters are placed again whenever the figure is shown or
saved, so panels added or edited after `addlabels!` count.

## Arguments
- `gridpositions`: An iterator of `GridPosition`s as produced by e.g. [`subdivide`](@ref).
- `f`: The figure associated with the grid positions (optional)
- `text`: An iterator of strings or a function of the panel index. Labels default to
  `(a), (b), …`, including under `:physical_review`, `:pnas` and `:network_neuroscience`.
  Figures built under `:nature` use `a, b, …` and those under `:science` use `A, B, …`.
- `dx`, `dy`: The horizontal and vertical shift of each letter from its placed position, in
  figure units (positive `dx` rightward, positive `dy` upward; defaults `0`, `0`). A scalar
  applies to every letter; a tuple/vector applies element-wise to letters `(a), (b), …` and
  must provide at least as many offsets as there are letters.
- `edge`: `:frame` (default) sets each letter's right edge at the panel's frame; `:outer`
  sets its left edge at the panel's outer edge, over the y-axis label or a label beside a
  nested group, as in most Nature figures.
- `fontsize`: Defaults to the panel label size of the theme the figure was built under
  (8 pt for `:nature`, 10 pt for `:physical_review`, `:science`, `:pnas` and `:network_neuroscience`),
  otherwise `1.2 * fathomfontsize()`.
- `allowedblocks`: The block types that count as panels (defaults to `[Axis, Axis3,
  PolarAxis]`).
- `kwargs`: Keyword arguments to be passed to the `Label` function.

## Examples
```julia
f = Figure()
gs = subdivide(f, 2, 2)
addlabels!(gs)
display(f)
```
"""
function addlabels!(
        gridpositions, f::Figure = Makie.get_figure(first(gridpositions)),
        text = nothing; dx = 0, dy = 0, edge = :frame, allowedblocks = [Axis, Axis3, PolarAxis],
        fontsize = _fathomkey(f.scene, :panellabelsize, fathomfontsize() * 1.2), kwargs...
    )
    edge in (:frame, :outer) || throw(ArgumentError("`edge` must be :frame or :outer, not $(repr(edge))"))
    if !(eltype(gridpositions) <: GridPosition)
        throw(TypeError(:addlabels!, "Fathom", GridPosition, first(gridpositions)))
    end

    n = length(gridpositions)

    if isnothing(text)
        text = _default_label.(
            1:n; parens = _fathomkey(f.scene, :panelparens, true),
            upper = _fathomkey(f.scene, :panelupper, false)
        )
    end
    if text isa Function
        text = text.(1:n)
    end
    if length(text) < n
        error("Number of labels does not match the number of valid blocks")
    end

    dxs = _peroffset(dx, n, "dx")
    dys = _peroffset(dy, n, "dy")

    letters = map(enumerate(gridpositions)) do (i, gp)
        anchor = Observable(Rect2f(0, 0, 0, 0))
        label = Label(
            f; bbox = anchor, halign = :left, valign = :bottom, text = text[i], fontsize,
            kwargs...
        )
        # Room for the letter: an empty layout in the cell's TopLeft protrusion, sized later
        spacer = GridLayout(gp.layout[gp.span.rows, gp.span.cols, TopLeft()]; width = 0, height = 0)
        letter = (; label, anchor, cell = gp, spacer, allowedblocks, edge, offset = Point2f(dxs[i], dys[i]))
        _PANELLETTERS[label] = letter
        letter
    end
    hook = _PanelLetters(f, letters, Ref(false); bbox = Rect2f(0, 0, 0, 0))
    Makie.update_state_before_display!(hook)
    _follow!(f, letters, hook.busy)
    return
end

"""
    inset!(pos; size = 0.55, halign = :right, valign = :top, decorate = false, kwargs...)

An `Axis` floating inside the grid position `pos` rather than filling it: it takes the
fraction `size` of the cell and is pinned to one corner, over a transparent background.
Decorations and spines are hidden unless `decorate = true`. Remaining `kwargs` are passed
to `Axis`. [`addlabels!`](@ref) skips insets, so the panel label stays with the main block.

## Examples
```julia
f = Figure()
ax = Axis(f[1, 1])
ax2 = inset!(f[1, 1]; size = 0.4)
```
"""
function inset!(
        pos; size = 0.55, halign = :right, valign = :top, decorate = false,
        backgroundcolor = :transparent, kwargs...
    )
    ax = Axis(
        pos; width = Relative(size), height = Relative(size), halign, valign,
        backgroundcolor, kwargs...
    )
    if !decorate
        hidedecorations!(ax)
        hidespines!(ax)
    end
    return ax
end

# Whether a block floats inside its cell rather than filling it, as an [`inset!`](@ref)
# does: an explicit size *and* an off-centre alignment. Panels pinned to a common size
# (`width`/`height` with the default centred alignment) are not insets.
function _isinset(block)
    sized = !isnothing(block.width[]) || !isnothing(block.height[])
    return sized && (block.halign[] !== :center || block.valign[] !== :center)
end

# Collect `block => key` for every allowed block. `key` holds the (row, col) of each enclosing
# cell from the outermost layout in, so sorted keys give reading order by nesting, whatever
# order the blocks were made in.
function _labeltargets(gl::GridLayout, allowed, key = (), acc = Pair{Any, Any}[])
    for gc in gl.content
        gc.side isa Makie.GridLayoutBase.Inner || continue
        k = (key..., (gc.span.rows.start, gc.span.cols.start))
        block = gc.content
        if block isa GridLayout
            _labeltargets(block, allowed, k, acc)
        elseif any(block isa T for T in allowed)
            push!(acc, block => k)
        end
    end
    return acc
end

"""
    addlabels!(f::Figure, [text]; dims=2, allowedblocks = [Axis, Axis3, PolarAxis], kwargs...)

Add panel letters to a figure, automatically searching for blocks to label.

## Arguments
- `f`: The figure to add labels to.
- `text`: An iterator of strings or a function of the panel index. Labels default to
  `(a), (b), …`, including under `:physical_review`, `:pnas` and `:network_neuroscience`.
  Figures built under `:nature` use `a, b, …` and those under `:science` use `A, B, …`.
- `dims`: The order in which labels are incremented; `1` increments down each column first
  (column-major), `2` increments along each row first (row-major; default). Panels in a
  nested layout are lettered together, in the same order within the layout.
- `allowedblocks`: The types of blocks to consider for labelling (optional; defaults to `[Axis,
  Axis3, PolarAxis]`). Nested `GridLayout`s are always recursed into. Blocks sharing a cell
  (twin axes, [`inset!`](@ref)s) share one letter, placed by the main panel.
- `kwargs`: Passed to the grid-position method, as `dx`, `dy`, `fontsize` or `Label` keywords.

## Examples
```julia
f = Fathom.demofigure(labels = false)
addlabels!(f)
display(f)
```
See also: [`addlabels!`](@ref)
"""
function addlabels!(
        f::Figure, text = nothing;
        dims = 2,
        allowedblocks = [Axis, Axis3, PolarAxis], kwargs...
    )
    targets = _labeltargets(f.layout, allowedblocks)
    by = dims == 2 ? last : t -> map(reverse, last(t))  # row- vs column-major at every level
    sort!(targets; by)
    cells = unique(
        map(targets) do (block, _)
            b = block.layoutobservables.gridcontent[]
            b.parent[b.span.rows, b.span.cols]
        end
    )
    return addlabels!(cells, f, text; allowedblocks, kwargs...)
end

# * Panel letter placement. Rectangles are in figure units, origin at the bottom left.
const _PANELLETTERS = WeakKeyDict{Label, Any}()  # letter => its placement record

_lft(r) = r.origin[1]
_rgt(r) = r.origin[1] + r.widths[1]
_bot(r) = r.origin[2]
_top(r) = r.origin[2] + r.widths[2]
# Overlap by more than `ε`: touching to rounding is not overlap, so every shift and rise that
# clears an overlap makes progress
function _overlaps(a, b; ε = 1.0f-3)
    return _lft(a) < _rgt(b) - ε && _lft(b) < _rgt(a) - ε && _bot(a) < _top(b) - ε && _bot(b) < _top(a) - ε
end

# Rectangles of the visible strings under a block's scene, clipped to the scenes that hold
# them. The plots in its data scene are passed over (clipped to the plotting area, which no
# letter enters), but not the scenes inside it, where PolarAxis keeps its tick labels. Text
# equal to `skip` is left out.
function _textrects!(out, b::Makie.Block; skip = nothing)
    return _textrects!(out, b.blockscene, hasproperty(b, :scene) ? b.scene : nothing; skip)
end
function _textrects!(out, scene::Scene, data; skip)
    scene.visible[] || return out
    scene === data || foreach(p -> _textrects!(out, p, scene; skip), scene.plots)
    foreach(s -> _textrects!(out, s, data; skip), scene.children)
    return out
end
_shown(p) = !haskey(p.attributes, :visible) || p.visible[]
function _textrects!(out, p::Makie.Plot, scene; skip)
    _shown(p) || return out
    if !(p isa Makie.Text)
        foreach(q -> _textrects!(out, q, scene; skip), p.plots)
        return out
    end
    strs = haskey(p.attributes, :input_text) ? p.input_text[] : p.text[]  # `text` may be a placeholder
    !isnothing(skip) && skip in string.(vcat(strs)) && return out
    v, ms = scene.viewport[], p.markerspace[]
    for bb in Makie.string_boundingboxes(p)
        all(isfinite, minimum(bb)) && widths(bb)[1] > 0 || continue
        lo, hi = (Makie.project(scene, ms, :pixel, q) .+ (v.origin..., 0) for q in extrema(bb))
        l, r = max(min(lo[1], hi[1]), _lft(v)), min(max(lo[1], hi[1]), _rgt(v))
        b, t = max(min(lo[2], hi[2]), _bot(v)), min(max(lo[2], hi[2]), _top(v))
        l < r && b < t && push!(out, Rect2f(l, b, r - l, t - b))
    end
    return out
end

# The panel as drawn: an Axis's plotting area, or for blocks that draw inside a larger box
# the extent of their decorations, title aside. An Axis3 box can rise above its labels, so it
# also spans the block's layout box (ponytail: exact only when the box fills it, as with
# `viewmode = :stretch` or `:fitzoom`; project the box corners if `:fit` needs it).
_frame(b::Axis) = Rect2f(b.scene.viewport[])
_frame(b::Axis3) = union(_decorations(b), Rect2f(b.layoutobservables.computedbbox[]))
_frame(b) = _decorations(b)
function _decorations(b)
    title = hasproperty(b, :title) ? string(b.title[]) : ""
    rs = _textrects!(Rect2f[], b; skip = isempty(title) ? nothing : title)
    return isempty(rs) ? Rect2f(b.layoutobservables.computedbbox[]) : reduce(union, rs)
end

# The panels in a grid position, through nested layouts; insets give way to a main panel
function _cellblocks(gp, allowed)
    bs = Any[]
    for gc in gp.layout.content
        gc.side isa Makie.GridLayoutBase.Inner || continue
        issubset(gc.span.rows, gp.span.rows) && issubset(gc.span.cols, gp.span.cols) || continue
        if gc.content isa GridLayout
            append!(bs, first.(_labeltargets(gc.content, allowed)))
        elseif any(gc.content isa T for T in allowed)
            push!(bs, gc.content)
        end
    end
    main = filter(!_isinset, bs)
    return isempty(main) ? bs : main
end

# The drawn extent of a letter's panels, or its empty cell's top-left corner
function _cellframe(letter)
    bs = _cellblocks(letter.cell, letter.allowedblocks)
    isempty(bs) || return reduce(union, _frame.(bs))
    c = letter.spacer.layoutobservables.suggestedbbox[]  # the TopLeft protrusion ends at the corner
    return Rect2f(_rgt(c), _bot(c), 0, 0)
end

# The height that puts a letter's baseline on its panel's title baseline (-Inf with no title).
# Text boxes run from descender to ascender, so each baseline sits one descent above its box.
function _titlelevel(letter)
    lp = _textplot(letter.label.blockscene)
    return maximum(_cellblocks(letter.cell, letter.allowedblocks); init = -Inf32) do b
        title = hasproperty(b, :title) ? string(b.title[]) : ""
        tp = isempty(title) ? nothing : _textplot(b.blockscene, title)
        rs = isnothing(tp) ? Rect2f[] : _textrects!(Rect2f[], tp, b.blockscene; skip = nothing)
        isempty(rs) ? -Inf32 : _bot(first(rs)) + _descent(tp) - _descent(lp)
    end
end
function _textplot(scene, str = nothing)
    ps = filter(Makie.collect_atomic_plots(scene.plots)) do p
        p isa Makie.Text && _shown(p) && (isnothing(str) || str in string.(vcat(p.input_text[])))
    end
    return isempty(ps) ? nothing : first(ps)
end
_descent(p) = -Makie.FreeTypeAbstraction.descender(Makie.to_font(p.fonts[], p.font[])) * p.fontsize[]

# The outer left edge of a letter's cell: the leftmost ink of its panels, their decorations and
# any label beside them in a nested layout (Inf for an empty cell). Letters shift no further
# left than this, so a shift stays in room the layout already gives them.
_outerleft(letter) = minimum(_inkleft, _cellcontent(letter.cell); init = Inf32)
_inkleft(b::Axis) = _lft(_frame(b)) - b.layoutobservables.protrusions[].left
_inkleft(b::Union{Axis3, PolarAxis}) = _lft(_frame(b))
_inkleft(b) = _lft(Rect2f(b.layoutobservables.computedbbox[])) - b.layoutobservables.protrusions[].left
function _cellcontent(gp, out = Any[])  # every block in a grid position, through nested layouts
    for gc in gp.layout.content
        issubset(gc.span.rows, gp.span.rows) && issubset(gc.span.cols, gp.span.cols) || continue
        c = gc.content
        c isa GridLayout ? _cellcontent(c[:, :], out) : c isa Makie.Block && push!(out, c)
    end
    return out
end

# Everything a letter must not cover: all text but the letters', then plotting areas, legends
# and colorbars
function _obstacles(f)
    texts, areas = Rect2f[], Rect2f[]
    for b in f.content
        (haskey(_PANELLETTERS, b) || b isa _PanelLetters) && continue
        _textrects!(texts, b)
        b isa Axis && push!(areas, Rect2f(b.scene.viewport[]))
        b isa Union{Legend, Colorbar} && push!(areas, Rect2f(b.layoutobservables.computedbbox[]))
    end
    return texts, areas
end

# Clear a `w × h` letter at `(x0, y)` of `rects`: shift it left of what it covers, no further
# than `xmin`, then failing that raise it past whatever it covers at `x0`, and try again
function _clear(x0, xmin, y, (w, h), rects)
    hits(x, y) = filter(r -> _overlaps(Rect2f(x, y, w, h), r), rects)
    while true
        x = x0
        while true
            hs = hits(x, y)
            isempty(hs) && return (x, y)
            x = minimum(_lft, hs) - w
            x < xmin && break
        end
        y = maximum(_top, hits(x0, y))
    end
    return
end

# Place each letter at the top-left corner of its drawn panel, level with its title if higher,
# shifted left or raised clear of obstacles, with one baseline per row and one left edge per
# column of panels aligned to within a letter. Only obstacles that start below the letter's own
# height are avoided; the rest are kept apart by the layout. With `own`, only each panel's own decorations count. Returns the
# letter rectangles.
function _place!(f, letters; own = false)
    Ds = map(_cellframe, letters)
    sz = map(l -> Float32.(l.label.layoutobservables.autosize[]), letters)
    y0 = [max(_top(D), _titlelevel(l)) for (D, l) in zip(Ds, letters)]
    texts, areas = own ? (nothing, Rect2f[]) : _obstacles(f)
    obstacles = map(eachindex(letters)) do i
        ts = own ? mapreduce(
                b -> _textrects!(Rect2f[], b), vcat,
                _cellblocks(letters[i].cell, letters[i].allowedblocks); init = Rect2f[]
            ) : texts
        g = 0.25f0 * letters[i].label.fontsize[]  # a word space beside text
        rs = vcat([Rect2f(_lft(r) - g, _bot(r), widths(r)[1] + 2g, widths(r)[2]) for r in ts], areas)
        filter(r -> _bot(r) < y0[i] + sz[i][2], rs)
    end
    tol = maximum(last, sz; init = 0.0f0)
    near(a, b) = abs(a - b) <= tol
    idx = eachindex(letters)
    outer = map(_outerleft, letters)
    incol(i) = (j for j in idx if near(_lft(Ds[j]), _lft(Ds[i])))  # letters over one column of panels
    start(j) = letters[j].edge === :outer && isfinite(outer[j]) ? outer[j] : _lft(Ds[j]) - sz[j][1]
    x0 = [minimum(start, incol(i)) for i in idx]
    xmin = [min(x0[i], outer[i]) for i in idx]
    ys, xs = copy(y0), copy(x0)
    for _ in idx  # raise each row to its highest letter and clear again; heights only grow
        pos = [_clear(x0[i], xmin[i], ys[i], sz[i], obstacles[i]) for i in idx]
        xs, cleared = first.(pos), last.(pos)
        target = [maximum(cleared[j] for j in idx if near(_top(Ds[j]), _top(Ds[i]))) for i in idx]
        target == ys && break
        ys = target
    end
    xc = [minimum(xs[j] for j in incol(i)) for i in idx]
    for i in idx  # a column shifts with its furthest-shifted letter, where the others can follow
        q = Rect2f(xc[i], ys[i], sz[i]...)
        xc[i] >= xmin[i] && !any(r -> _overlaps(q, r), obstacles[i]) && (xs[i] = xc[i])
    end
    return map(idx) do i
        q = Rect2f(xs[i] + letters[i].offset[1], ys[i] + letters[i].offset[2], sz[i]...)
        letters[i].anchor[] == q || (letters[i].anchor[] = q)
        q
    end
end

# Grow each letter's spacer until the layout leaves room for the letter, first against its own
# panel's decorations, then against everything. Spacers start from nothing each time, so the
# result does not depend on earlier edits. Room claimed while the layout was still moving (a
# letter lifted over the row above before the rows parted) can outlast the need, so once the
# spacers stop growing they are cut to what the letters take, and settle again.
function _settle!(f, letters, busy)
    busy[] = true  # hold off _follow! while the layout moves
    try
        foreach(l -> _resize!(l.spacer, (0, 0)), letters)
        trimmed = false
        for pass in 1:12
            needs = [_need(l.spacer, q) for (l, q) in zip(letters, _place!(f, letters; own = pass == 1))]
            grew = false
            for (l, (w, h)) in zip(letters, needs)
                w > l.spacer.width[] && (l.spacer.width[] = w; grew = true)
                h > l.spacer.height[] && (l.spacer.height[] = h; grew = true)
            end
            pass > 1 && !grew || continue
            trimmed && return
            trimmed = true
            all(((l, n),) -> (l.spacer.width[], l.spacer.height[]) == n, zip(letters, needs)) && return
            foreach(((l, n),) -> _resize!(l.spacer, n), zip(letters, needs))
        end
        @warn "addlabels!: panel letters did not settle; check them for overlaps"
    finally
        busy[] = false
    end
    return
end

# The room a letter takes in its cell's top-left protrusion, whose corner its spacer marks
function _need(spacer, q)
    c = spacer.layoutobservables.suggestedbbox[]
    return max(0.0f0, ceil(_rgt(c) - _lft(q))), max(0.0f0, ceil(_top(q) - _bot(c)))
end
function _resize!(spacer, (w, h))
    spacer.width[] == w || (spacer.width[] = w)
    spacer.height[] == h || (spacer.height[] = h)
    return
end

# An invisible block that settles a set of letters in Makie's pre-display hook, so panels added
# or edited after `addlabels!` count when the figure is shown or saved.
Makie.@Block _PanelLetters begin
    letters::Vector{Any}
    busy::Base.RefValue{Bool}
    @attributes begin
    end
end
function Makie.initialize_block!(h::_PanelLetters, letters, busy)
    h.letters, h.busy = vec(collect(Any, letters)), busy
    return
end
function Makie.update_state_before_display!(h::_PanelLetters)
    f = h.parent
    foreach(c -> c isa _PanelLetters || Makie.update_state_before_display!(c), f.content)  # final limits
    return _settle!(f, h.letters, h.busy)
end

# Re-place the letters whenever their panels move (resizes, limits, cameras). Placement never
# changes the layout, so this cannot feed back on itself.
function _follow!(f, letters, busy)
    function update(_)
        busy[] && return
        busy[] = true
        try
            _place!(f, letters)
        finally
            busy[] = false
        end
        return
    end
    for letter in letters
        on(update, f.scene, letter.spacer.layoutobservables.suggestedbbox; priority = -10)
        for b in _cellblocks(letter.cell, letter.allowedblocks)
            on(update, f.scene, b isa Axis ? b.scene.viewport : b.layoutobservables.computedbbox; priority = -10)
            b isa Axis3 && foreach(o -> on(update, f.scene, o; priority = -10), (b.azimuth, b.elevation))
        end
    end
    return
end

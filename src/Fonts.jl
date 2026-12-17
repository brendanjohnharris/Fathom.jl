fathomfontsize() = 14

const FONT_DIR = joinpath(@__DIR__, "..", "fonts")

const sansbase = joinpath(FONT_DIR, "SourceSans3")
const stixbase = joinpath(FONT_DIR, "STIXTwoText")
const mathbase = joinpath(FONT_DIR, "STIXTwoMath")

"""
    set_stixfamily!()

Render LaTeXStrings in STIX serif, text and math alike, except that `\\textsf{...}` sets its
contents in Source Sans. One label can then put the theme's sans words beside STIX math:
`L"\\theta\\textsf{ redundancy}"`. MathTeXEngine parses `\\textsf` but has no sans font for it.
"""
function set_stixfamily!()
    stix(w) = joinpath(stixbase, "STIXTwoText-$w.ttf")
    sans(w) = joinpath(sansbase, "SourceSans3-$w.ttf")
    fonts = Dict(
        :regular => stix("Regular"), :bold => stix("Bold"),
        :italic => stix("Italic"), :bolditalic => stix("BoldItalic"),
        :medium => stix("Medium"), :mediumitalic => stix("MediumItalic"),
        :semibold => stix("SemiBold"), :semibolditalic => stix("SemiBoldItalic"),
        :math => joinpath(mathbase, "STIXTwoMath-Regular.ttf"),
        :sans => sans("Regular"), :sansbold => sans("Bold"),
        :sansitalic => sans("Italic"), :sansbolditalic => sans("BoldItalic")
    )
    modifiers = Dict( # MathTeXEngine's \rm, \it and \bf, extended to the sans fonts, plus \sf
        :rm => Dict(:italic => :regular, :bolditalic => :bold, :sansitalic => :sans, :sansbolditalic => :sansbold),
        :it => Dict(:regular => :italic, :bold => :bolditalic, :sans => :sansitalic, :sansbold => :sansbolditalic),
        :bf => Dict(:regular => :bold, :italic => :bolditalic, :sans => :sansbold, :sansitalic => :sansbolditalic),
        :sf => Dict(:regular => :sans, :bold => :sansbold, :italic => :sansitalic, :bolditalic => :sansbolditalic)
    )
    return Makie.MathTeXEngine.set_texfont_family!(
        Makie.MathTeXEngine.FontFamily(fonts; font_modifiers = modifiers)
    )
end

function fathomfonts(font = :sans)
    return if font === :sans
        set_stixfamily!() # plain theme text stays Source Sans below

        Attributes(
            :black => joinpath(sansbase, "SourceSans3-Black.ttf"),
            :blackitalic => joinpath(sansbase, "SourceSans3-BlackItalic.ttf"),
            :bold => joinpath(sansbase, "SourceSans3-Bold.ttf"),
            :bolditalic => joinpath(sansbase, "SourceSans3-BoldItalic.ttf"),
            :extrabold => joinpath(sansbase, "SourceSans3-ExtraBold.ttf"),
            :extrabolditalic => joinpath(sansbase, "SourceSans3-ExtraBoldItalic.ttf"),
            :extralight => joinpath(sansbase, "SourceSans3-ExtraLight.ttf"),
            :extralightitalic => joinpath(sansbase, "SourceSans3-ExtraLightItalic.ttf"),
            :italic => joinpath(sansbase, "SourceSans3-Italic.ttf"),
            :light => joinpath(sansbase, "SourceSans3-Light.ttf"),
            :lightitalic => joinpath(sansbase, "SourceSans3-LightItalic.ttf"),
            :medium => joinpath(sansbase, "SourceSans3-Medium.ttf"),
            :mediumitalic => joinpath(sansbase, "SourceSans3-MediumItalic.ttf"),
            :regular => joinpath(sansbase, "SourceSans3-Regular.ttf"),
            :semibold => joinpath(sansbase, "SourceSans3-SemiBold.ttf"),
            :semibolditalic => joinpath(sansbase, "SourceSans3-SemiBoldItalic.ttf")
        )


    elseif font === :serif
        set_stixfamily!()

        Attributes(
            :regular => joinpath(stixbase, "STIXTwoText-Regular.ttf"),
            :bold => joinpath(stixbase, "STIXTwoText-Bold.ttf"),
            :italic => joinpath(stixbase, "STIXTwoText-Italic.ttf"),
            :bolditalic => joinpath(stixbase, "STIXTwoText-BoldItalic.ttf"),
            :medium => joinpath(stixbase, "STIXTwoText-Medium.ttf"),
            :mediumitalic => joinpath(stixbase, "STIXTwoText-MediumItalic.ttf"),
            :semibold => joinpath(stixbase, "STIXTwoText-SemiBold.ttf"),
            :semibolditalic => joinpath(stixbase, "STIXTwoText-SemiBoldItalic.ttf")
        )

    elseif font === :helvetica # Makie's bundled Helvetica clone
        set_stixfamily!()

        Attributes(;
            regular = "TeX Gyre Heros Makie",
            bold = "TeX Gyre Heros Makie Bold",
            italic = "TeX Gyre Heros Makie Italic",
            bolditalic = "TeX Gyre Heros Makie Bold Italic"
        )

    else
        font
    end
end

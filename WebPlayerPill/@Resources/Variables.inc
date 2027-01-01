[Variables]
;===============================================
; WebPlayerPill — Scalable centered layout
; Scroll mouse wheel over widget to resize
;===============================================

Scale=0.95
ScaleMin=0.45
ScaleMax=2.5
ScaleStep=0.05

; Base dimensions (at Scale=1.0)
BaseSidePad=24
BaseProgressW=200
BaseCoverSize=200
BasePadding=16
BaseCornerRadius=22
BaseCoverCornerRadius=14
BaseButtonSize=32
BaseButtonGap=12
BaseFontTitle=14
BaseFontArtist=11
BaseFontAlbum=10
BaseFontTime=10
BaseTextGap=8
BaseSectionGap=10
BaseProgressH=3

; Scaled layout
SidePad=(#BaseSidePad# * #Scale#)
ProgressW=(#BaseProgressW# * #Scale#)
CoverSize=(#BaseCoverSize# * #Scale#)
Padding=(#BasePadding# * #Scale#)
CornerRadius=(#BaseCornerRadius# * #Scale#)
CoverCornerRadius=(#BaseCoverCornerRadius# * #Scale#)
ButtonSize=(#BaseButtonSize# * #Scale#)
ButtonGap=(#BaseButtonGap# * #Scale#)
FontTitle=(#BaseFontTitle# * #Scale#)
FontArtist=(#BaseFontArtist# * #Scale#)
FontAlbum=(#BaseFontAlbum# * #Scale#)
FontTime=(#BaseFontTime# * #Scale#)
TextGap=(#BaseTextGap# * #Scale#)
SectionGap=(#BaseSectionGap# * #Scale#)
ProgressHeight=(#BaseProgressH# * #Scale#)

; Background hugs progress bar + side whitespace
SkinWidth=(#ProgressW# + (#SidePad# * 2))

; Vertical layout (computed)
CoverX=((#SkinWidth# - #CoverSize#) / 2)
CoverY=#SidePad#
TitleY=(#CoverY# + #CoverSize# + #TextGap#)
ArtistY=(#TitleY# + #FontTitle# + 7)
AlbumY=(#ArtistY# + #FontArtist# + 1)
ProgressY=(#AlbumY# + #FontAlbum# + #SectionGap#)
TimeY=(#ProgressY# + #ProgressHeight# + 5)
ButtonsY=(#TimeY# + #FontTime# + #SectionGap#)
SkinHeight=(#ButtonsY# + #ButtonSize# + #Padding#)

TextW=(#SkinWidth# - (#SidePad# * 2))

; Button icon centers (Shape meters don't expose reliable W/H)
BtnPrevCX=((#SkinWidth# / 2) - #ButtonSize# - #ButtonGap#)
BtnPlayCX=(#SkinWidth# / 2)
BtnNextCX=((#SkinWidth# / 2) + #ButtonSize# + #ButtonGap#)
BtnCY=(#ButtonsY# + (#ButtonSize# / 2))
BtnPlayCY=(#BtnCY# + (#ButtonSize# * 0.04))

; COLORS — dark glass
GlassFill=12,14,20,50
GlassStroke=0,255,255,35
PlaceholderColor=30,32,40,120

TextColorPrimary=255,255,255,255
TextColorSecondary=210,210,220,200
TextColorTertiary=150,155,170,160
TextShadow=0,0,0,120

ButtonColor=255,255,255,14
ButtonHoverColor=255,255,255,28
IconColor=255,255,255,230

AccentColor=0,255,255,210
AccentHoverColor=0,255,255,255
ProgressBarBg=255,255,255,18

FontFace=Segoe UI

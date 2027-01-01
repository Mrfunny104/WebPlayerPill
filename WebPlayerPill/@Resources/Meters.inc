;===============================================
; Glass container
;===============================================

[MeterGlass]
Meter=Shape
MeterStyle=StyleScroll
X=0
Y=0
Shape=Rectangle 0,0,#SkinWidth#,#SkinHeight#,#CornerRadius# | Fill Color #GlassFill# | StrokeWidth 1 | Stroke Color #GlassStroke#
DynamicVariables=1

;===============================================
; Album cover (centered)
;===============================================

[MeterCoverPlaceholder]
Meter=Shape
MeterStyle=StyleScroll
X=#CoverX#
Y=#CoverY#
Shape=Rectangle 0,0,#CoverSize#,#CoverSize#,#CoverCornerRadius# | Fill Color #PlaceholderColor# | StrokeWidth 0
DynamicVariables=1

[MeterCover]
Meter=Image
MeterStyle=StyleScroll
MeasureName=MeasureCover
X=#CoverX#
Y=#CoverY#
W=#CoverSize#
H=#CoverSize#
PreserveAspectRatio=2
Clip=2
Shape=Rectangle 0,0,#CoverSize#,#CoverSize#,#CoverCornerRadius#
DynamicVariables=1

;===============================================
; Title & artist (below cover)
;===============================================

[MeterTitleShadow]
Meter=String
MeterStyle=StyleScroll
MeasureName=MeasureTitle
X=((#SkinWidth# / 2) + 1)
Y=(#TitleY# + 1)
W=#TextW#
FontFace=#FontFace#
FontSize=[MeasureFontTitle]
FontColor=#TextShadow#
StringAlign=CenterTop
ClipString=1
Text=%1
AntiAlias=1
DynamicVariables=1

[MeterTitle]
Meter=String
MeterStyle=StyleScroll
MeasureName=MeasureTitle
X=(#SkinWidth# / 2)
Y=#TitleY#
W=#TextW#
FontFace=#FontFace#
FontSize=[MeasureFontTitle]
FontColor=#TextColorPrimary#
StringAlign=CenterTop
ClipString=1
Text=%1
AntiAlias=1
DynamicVariables=1

[MeterArtistShadow]
Meter=String
MeterStyle=StyleScroll
MeasureName=MeasureArtist
X=((#SkinWidth# / 2) + 1)
Y=(#ArtistY# + 1)
W=#TextW#
FontFace=#FontFace#
FontSize=[MeasureFontArtist]
FontColor=#TextShadow#
StringAlign=CenterTop
ClipString=1
Text=%1
AntiAlias=1
DynamicVariables=1

[MeterArtist]
Meter=String
MeterStyle=StyleScroll
MeasureName=MeasureArtist
X=(#SkinWidth# / 2)
Y=#ArtistY#
W=#TextW#
FontFace=#FontFace#
FontSize=[MeasureFontArtist]
FontColor=#TextColorSecondary#
StringAlign=CenterTop
ClipString=1
Text=%1
AntiAlias=1
DynamicVariables=1

[MeterAlbum]
Meter=String
MeterStyle=StyleScroll
MeasureName=MeasureAlbum
X=(#SkinWidth# / 2)
Y=#AlbumY#
W=#TextW#
FontFace=#FontFace#
FontSize=[MeasureFontAlbum]
FontColor=#TextColorTertiary#
StringAlign=CenterTop
ClipString=1
Text=%1
AntiAlias=1
DynamicVariables=1

;===============================================
; Progress bar
;===============================================

[MeterProgressBg]
Meter=Shape
MeterStyle=StyleScroll
X=#SidePad#
Y=#ProgressY#
Shape=Rectangle 0,0,#ProgressW#,#ProgressHeight#,(#ProgressHeight# / 2) | Fill Color #ProgressBarBg# | StrokeWidth 0
DynamicVariables=1

[MeterProgress]
Meter=Shape
MeterStyle=StyleScroll
X=#SidePad#
Y=#ProgressY#
Shape=Rectangle 0,0,(#ProgressW# * ([MeasurePosition:] / ([MeasureDuration:] = 0 ? 1 : [MeasureDuration:]))),#ProgressHeight#,(#ProgressHeight# / 2) | Fill Color #AccentColor# | StrokeWidth 0
DynamicVariables=1

[MeterProgressHitbox]
Meter=Image
MeterStyle=StyleScroll
X=(#SidePad# - 4)
Y=(#ProgressY# - 6)
W=(#ProgressW# + 8)
H=Round((14 * #Scale#))
SolidColor=0,0,0,1
DynamicVariables=1
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "SetPosition $MouseX:%$"]

;===============================================
; Time labels
;===============================================

[MeterTimePosition]
Meter=String
MeterStyle=StyleScroll
MeasureName=MeasurePosition
X=(#SidePad# - 2)
Y=#TimeY#
FontFace=#FontFace#
FontSize=[MeasureFontTime]
FontColor=#TextColorTertiary#
StringAlign=LeftTop
Text=%1
AntiAlias=1
DynamicVariables=1

[MeterTimeDuration]
Meter=String
MeterStyle=StyleScroll
MeasureName=MeasureDuration
X=(#SidePad# + #ProgressW# + 2)
Y=#TimeY#
FontFace=#FontFace#
FontSize=[MeasureFontTime]
FontColor=#TextColorTertiary#
StringAlign=RightTop
Text=%1
AntiAlias=1
DynamicVariables=1

;===============================================
; Transport buttons (centered)
;===============================================

[MeterButtonPrevious]
Meter=Shape
MeterStyle=StyleScroll
X=((#SkinWidth# / 2) - (#ButtonSize# * 1.5) - #ButtonGap#)
Y=#ButtonsY#
Shape=Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #ButtonColor# | StrokeWidth 0
DynamicVariables=1
MouseOverAction=[!SetOption MeterButtonPrevious Shape "Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #ButtonHoverColor# | StrokeWidth 0"][!UpdateMeter MeterButtonPrevious][!Redraw]
MouseLeaveAction=[!SetOption MeterButtonPrevious Shape "Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #ButtonColor# | StrokeWidth 0"][!UpdateMeter MeterButtonPrevious][!Redraw]
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "Previous"]

[MeterButtonPreviousIcon]
Meter=String
MeterStyle=StyleScroll
X=#BtnPrevCX#
Y=#BtnPlayCY#
FontFace=Webdings
FontSize=[MeasurePlayIconFont]
FontColor=#IconColor#
StringAlign=CenterCenter
Text=9
AntiAlias=1
DynamicVariables=1
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "Previous"]

[MeterButtonPlayPause]
Meter=Shape
MeterStyle=StyleScroll
X=((#SkinWidth# / 2) - (#ButtonSize# / 2))
Y=#ButtonsY#
Shape=Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #AccentColor# | StrokeWidth 0
DynamicVariables=1
MouseOverAction=[!SetOption MeterButtonPlayPause Shape "Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #AccentHoverColor# | StrokeWidth 0"][!UpdateMeter MeterButtonPlayPause][!Redraw]
MouseLeaveAction=[!SetOption MeterButtonPlayPause Shape "Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #AccentColor# | StrokeWidth 0"][!UpdateMeter MeterButtonPlayPause][!Redraw]
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "PlayPause"]

[MeterButtonPlayIcon]
Meter=String
MeterStyle=StyleScroll
X=#BtnPlayCX#
Y=#BtnPlayCY#
FontFace=Webdings
FontSize=[MeasurePlayIconFont]
FontColor=0,0,0,220
StringAlign=CenterCenter
Text=4
AntiAlias=1
DynamicVariables=1
Hidden=([MeasureStateRaw:] = 1)
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "PlayPause"]

[MeterButtonPauseIcon]
Meter=String
MeterStyle=StyleScroll
X=#BtnPlayCX#
Y=#BtnPlayCY#
FontFace=Webdings
FontSize=[MeasurePlayIconFont]
FontColor=0,0,0,220
StringAlign=CenterCenter
Text=<
AntiAlias=1
DynamicVariables=1
Hidden=([MeasureStateRaw:] <> 1)
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "PlayPause"]

[MeterButtonNext]
Meter=Shape
MeterStyle=StyleScroll
X=((#SkinWidth# / 2) + (#ButtonSize# / 2) + #ButtonGap#)
Y=#ButtonsY#
Shape=Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #ButtonColor# | StrokeWidth 0
DynamicVariables=1
MouseOverAction=[!SetOption MeterButtonNext Shape "Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #ButtonHoverColor# | StrokeWidth 0"][!UpdateMeter MeterButtonNext][!Redraw]
MouseLeaveAction=[!SetOption MeterButtonNext Shape "Ellipse (#ButtonSize# / 2),(#ButtonSize# / 2),(#ButtonSize# / 2) | Fill Color #ButtonColor# | StrokeWidth 0"][!UpdateMeter MeterButtonNext][!Redraw]
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "Next"]

[MeterButtonNextIcon]
Meter=String
MeterStyle=StyleScroll
X=#BtnNextCX#
Y=#BtnPlayCY#
FontFace=Webdings
FontSize=[MeasurePlayIconFont]
FontColor=#IconColor#
StringAlign=CenterCenter
Text=:
AntiAlias=1
DynamicVariables=1
LeftMouseUpAction=[!CommandMeasure MeasurePlayer "Next"]

;===============================================
; Window anchor
;===============================================

[MeterAnchor]
Meter=Image
MeterStyle=StyleScroll
X=#SkinWidth#
Y=#SkinHeight#
W=1
H=1
SolidColor=0,0,0,1
DynamicVariables=1

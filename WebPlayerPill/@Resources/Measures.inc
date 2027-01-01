;===============================================
; WebNowPlaying Measures
;===============================================

[MeasurePlayer]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Status
OnChangeAction=[!UpdateMeter *][!Redraw]

[MeasureTitle]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Title
UpdateDivider=5

[MeasureArtist]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Artist
UpdateDivider=5

[MeasureAlbum]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Album
UpdateDivider=5

[MeasureCover]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Cover
DefaultPath=#@#Images\nocover.png
UpdateDivider=5

[MeasurePosition]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Position

[MeasureDuration]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Duration
UpdateDivider=5

[MeasureStateRaw]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=State

[MeasureProgressPct]
Measure=Plugin
Plugin=WebNowPlaying
PlayerType=Progress
UpdateDivider=2

;===============================================
; Scaled font sizes (Round() only works in Calc)
;===============================================

[MeasureFontTitle]
Measure=Calc
Formula=Round(#BaseFontTitle# * #Scale#)
DynamicVariables=1

[MeasureFontArtist]
Measure=Calc
Formula=Round(#BaseFontArtist# * #Scale#)
DynamicVariables=1

[MeasureFontAlbum]
Measure=Calc
Formula=Round(#BaseFontAlbum# * #Scale#)
DynamicVariables=1

[MeasureFontTime]
Measure=Calc
Formula=Round(#BaseFontTime# * #Scale#)
DynamicVariables=1

[MeasureIconFont]
Measure=Calc
Formula=Round(12 * #Scale#)
DynamicVariables=1

[MeasurePlayIconFont]
Measure=Calc
Formula=Round(12 * #Scale# * 1.02)
DynamicVariables=1

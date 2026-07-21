; Shared mouse-wheel resize actions (applied via MeterStyle=StyleScroll)

[StyleScroll]
MouseScrollUpAction=[!SetVariable Scale "(#Scale# + #ScaleStep# > #ScaleMax# ? #ScaleMax# : #Scale# + #ScaleStep#)"][!WriteKeyValue Variables Scale "(#Scale# + #ScaleStep# > #ScaleMax# ? #ScaleMax# : #Scale# + #ScaleStep#)" "#@#Variables.inc"][!Refresh]
MouseScrollDownAction=[!SetVariable Scale "(#Scale# - #ScaleStep# < #ScaleMin# ? #ScaleMin# : #Scale# - #ScaleStep#)"][!WriteKeyValue Variables Scale "(#Scale# - #ScaleStep# < #ScaleMin# ? #ScaleMin# : #Scale# - #ScaleStep#)" "#@#Variables.inc"][!Refresh]

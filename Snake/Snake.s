; "nes" linker config requires a STARTUP section, even if it's empty
.segment "HEADER"
  ; .byte "NES", $1A      ; iNES header identifier
  .byte $4E, $45, $53, $1A
  .byte 2               ; 2x 16KB PRG code
  .byte 1               ; 1x  8KB CHR data
  .byte $01, $00        ; mapper 0, vertical mirroring


.segment "VECTORS"
  .addr reset
  .addr $8000
.segment "CHARS"

.segment "STARTUP"
.segment "CODE"

reset:
BRK;
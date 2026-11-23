; Snake - BaflKayu

;*****************************************************************
; Define NES control register values
;*****************************************************************

; Define PPU Registers
PPU_CONTROL = $2000 ; PPU Control Register 1 (Write)
PPU_MASK = $2001 ; PPU Control Register 2 (Write)
PPU_STATUS = $2002; PPU Status Register (Read)
PPU_SPRRAM_ADDRESS = $2003 ; PPU SPR-RAM Address Register (Write)
PPU_SPRRAM_IO = $2004 ; PPU SPR-RAM I/O Register (Write)
PPU_SCROLL = $2005 ; PPU VRAM Address Register 1 (Write)
PPU_VRAM_ADDRESS = $2006 ; PPU VRAM Address Register 2 (Write)
PPU_VRAM_IO = $2007 ; VRAM I/O Register (Read/Write)
SPRITE_DMA = $4014 ; Sprite DMA Register

; Define APU Registers
APU_DM_CONTROL = $4010 ; APU Delta Modulation Control Register (Write)
APU_CLOCK = $4015 ; APU Sound/Vertical Clock Signal Register (Read/Write)

; Joystick/Controller values
JOYPAD1 = $4016 ; Joypad 1 (Read/Write)
JOYPAD2 = $4017 ; Joypad 2 (Read/Write)

; Gamepad bit values
PAD_A      = $80
PAD_B      = $40
PAD_SELECT = $20
PAD_START  = $10
PAD_U      = $08
PAD_D      = $04
PAD_L      = $02
PAD_R      = $01

; snake_field grid size
SNAKE_GRID_ROWS = 26
SNAKE_GRID_COLUMNS = 30

; bounds of grid
SNAKE_GRID_START_X = 8
SNAKE_GRID_END_X   = SNAKE_GRID_START_X + SNAKE_GRID_COLUMNS * 8
SNAKE_GRID_START_Y = 7
SNAKE_GRID_END_Y   = SNAKE_GRID_START_Y + SNAKE_GRID_ROWS * 8

; nametable address of the score digits: the row under the bottom wall, right after "SCORE: " (7 characters)
SCORE_DIGITS_ADDRESS = $2000 + (SNAKE_GRID_ROWS + 2) * 32 + 7

; Background tile indices
BACKGROUND_TRANSPARANT_INDEX = 0
BACKGROUND_EMPTY_INDEX = 1
BACKGROUND_FRUIT_INDEX = 2
BACKGROUND_WALL_INDEX = 3
BACKGROUND_BODY_HORIZONTAL_LR_INDEX = 4

; Snake sprite (Head + Tail) OAM offsets
SNAKE_HEAD_SPRITE_Y         = oam
SNAKE_HEAD_SPRITE_TILE      = oam + 1
SNAKE_HEAD_SPRITE_ATTRIBUTE = oam + 2
SNAKE_HEAD_SPRITE_X         = oam + 3

SNAKE_TAIL_SPRITE_Y         = oam + 4
SNAKE_TAIL_SPRITE_TILE      = oam + 5
SNAKE_TAIL_SPRITE_ATTRIBUTE = oam + 6
SNAKE_TAIL_SPRITE_X         = oam + 7

;*****************************************************************
; Define NES cartridge Header
;*****************************************************************

.segment "HEADER"
INES_MAPPER = 0 ; 0 = NROM
INES_MIRROR = 0 ; 0 = horizontal mirroring, 1 = vertical mirroring
INES_SRAM   = 0 ; 1 = battery backed SRAM at $6000-7FFF

.byte 'N', 'E', 'S', $1A ; ID 
.byte $02 ; 16k PRG bank count
.byte $01 ; 8k CHR bank count
.byte INES_MIRROR | (INES_SRAM << 1) | ((INES_MAPPER & $f) << 4)
.byte (INES_MAPPER & %11110000)
.byte $0, $0, $0, $0, $0, $0, $0, $0 ; padding

;*****************************************************************
; Import both the background and sprite character sets
;*****************************************************************

.segment "TILES"
.incbin "characterdata.chr"

;*****************************************************************
; Define NES interrupt vectors
;*****************************************************************

.segment "VECTORS"
.word nmi
.word reset
.word irq

;*****************************************************************
; 6502 Zero Page Memory (256 bytes)
;*****************************************************************

.segment "ZEROPAGE"

temp_variable: 				.res 1 ; use for whatever if you need a temp 8bits somewhere

nmi_ready:					.res 1 ; set to 1 to push a PPU frame update, 
					   		   ; 2 to turn rendering off next NMI

gamepad:					.res 1 ; stores the current gamepad values

direction:					.res 1 ; indicator of direction

current_head_index: 		.res 2 ; the index the head is currently on

current_tail_index: 		.res 2 ; the index the tail is currently on NOT INITIALISED YET

grid_pointer: 				.res 2 ; 16-bit pointer for snake_grid memory access (780cells)

nmi_changed_tiles_indices_offset: 	.res 1 ; amount of changes in one loop that need to be checked, 10 is max, needs to be checked so you cannot implement more (overflow) and reset on nmi

score_hundreds:				.res 1 ; holds score in hundreds, tens and units seperate, easier for writing, no need for thousands as capped to grid
score_tens: 				.res 1  
score_units:     			.res 1

;*****************************************************************
; Sprite OAM Data area - copied to VRAM in NMI routine
;*****************************************************************

.segment "OAM"
oam: .res 256	; sprite OAM data

;*****************************************************************
; Remainder of normal RAM area
;*****************************************************************

.segment "BSS"
palette: .res 32 ; current palette buffer

nmi_changed_tiles_indices: .res 20 ; 10 16bit pointers 

snake_grid: .res SNAKE_GRID_ROWS * SNAKE_GRID_COLUMNS ; 780 cells, 30 (-2 walls) x 26 (-2 walls -2 score padding) 

;*****************************************************************
; Some useful functions
;*****************************************************************

.segment "CODE"
; ppu_wait_update: waits until next NMI, turns rendering on (if not already), uploads OAM, palette, and nametable update to PPU
.proc ppu_wait_update
	lda #1 ;settign to 1 as that means I want an update
	sta nmi_ready
	loop:
		lda nmi_ready ;nmi will get called and return 0 if it happened
		bne loop
	rts
.endproc

; ppu_off: waits until next NMI, turns rendering off (now safe to write PPU directly via PPU_VRAM_IO)
.proc ppu_off
	lda #2
	sta nmi_ready
	loop:
		lda nmi_ready
		bne loop
	rts
.endproc

;*****************************************************************
; Main application entry point for starup/reset
;*****************************************************************

; the reset
.segment "CODE"
.proc reset
	sei			; mask interrupts
	lda #0
	sta PPU_CONTROL	; disable NMI
	sta PPU_MASK	; disable rendering
	sta APU_DM_CONTROL	; disable DMC IRQ
	lda #$40
	sta JOYPAD2		; disable APU frame IRQ

	cld			; disable decimal mode
	ldx #$FF
	txs			; initialise stack

	; wait for first vBlank
	bit PPU_STATUS
wait_vblank:
	bit PPU_STATUS ;store bit 7 into negative flag, which is 0 if vblank hasn't happened
	bpl wait_vblank ;bpl works cause negative flag 0 -> we branch back to waiting

	; clear all RAM to 0
	lda #0
	ldx #0
clear_ram:
	sta $0000,x
	sta $0100,x
	sta $0200,x
	sta $0300,x
	sta $0400,x
	sta $0500,x
	sta $0600,x
	sta $0700,x
	inx
	bne clear_ram ;breaks out when inx ends up looping back from FF (256) to 0

	; place all sprites offscreen at Y=255, hiding them as 240-255 are hidden y values.
	lda #255
	ldx #0
clear_oam:
	sta oam,x ;sets the y position (at 0,4,8,...)
	inx ;jumping over the tile index
	inx ;jumping over the attributes
	inx ;jumping over the x pos
	inx ;x = 4,8,... -> the next sprite
	bne clear_oam ;breaks again if we loop back to 0, havign done them all
	; note there is only 64 sprites as 256/4 = 64

; wait for second vBlank
wait_vblank2:
	bit PPU_STATUS
	bpl wait_vblank2
	
	; NES is initialized and ready to begin
	; - enable the NMI for graphical updates and jump to our main program
	lda #%10001000
	sta PPU_CONTROL
	jmp setup
.endproc

;*****************************************************************
; NMI Routine - called every vBlank
;*****************************************************************

.segment "CODE"
;if nmi_ready == 0 -> skip, nmi_ready == 1 -> do update, nmi_ready == 2 -> 
.proc nmi
	; save registers
	pha
	txa
	pha
	tya
	pha

	lda nmi_ready
	bne :+ ; bne -> branch if zero flag is 0
		;if we loaded in 0, then zero flag would be automatically set to 1
		jmp ppu_update_end ; nmi_ready == 0 not ready to update PPU
	:
	cmp #2 ;zero flag = 1 if nmi_ready is 2, casue 2-2 = 0 <- zero flag is set as result is 0
	bne cont_render
		lda #%00000000 ; nmi_ready == 2 turns rendering off
		sta PPU_MASK
		ldx #0
		stx nmi_ready
		jmp ppu_update_end

cont_render:
	; transfer sprite OAM data using DMA
	ldx #0
	stx PPU_SPRRAM_ADDRESS
	lda #>oam
	sta SPRITE_DMA

	; transfer current palette to PPU
	lda #%10001000 ; set horizontal nametable increment <- bit 2 = 0
	;bit 7 enables nmi, which we want and bit 3 sets background pattern table at $1000-1FFF instead of $0000-0FFF
	sta PPU_CONTROL 
	lda PPU_STATUS
	lda #$3F ; set PPU address to $3F00
	ldx #0
	sta PPU_VRAM_ADDRESS
	stx PPU_VRAM_ADDRESS

	ldx #0 ; transfer the 32 bytes to VRAM
loop:
	lda palette, x
	sta PPU_VRAM_IO
	inx
	cpx #32
	bcc loop

	; restore PPU_CONTROL after palette upload
	lda #%10001000
	sta PPU_CONTROL

	; write the score digits into the nametable ; apple score
	lda PPU_STATUS ; reset the write latch
	lda #>SCORE_DIGITS_ADDRESS
	sta PPU_VRAM_ADDRESS
	lda #<SCORE_DIGITS_ADDRESS
	sta PPU_VRAM_ADDRESS
	lda score_hundreds
	clc
	adc #'0' ; digit -> tile of that number
	sta PPU_VRAM_IO
	lda score_tens
	clc
	adc #'0'
	sta PPU_VRAM_IO
	lda score_units
	clc
	adc #'0'
	sta PPU_VRAM_IO

	; resetting scroll to make sure we work with no offset
	lda PPU_STATUS          ; reset the write latch
	lda #0                  
	sta PPU_SCROLL   ; set x offset to 0
	sta PPU_SCROLL   ; set y offset to 0

	; enable rendering
	lda #%00011110
	sta PPU_MASK
	; flag PPU update complete
	ldx #0
	stx nmi_ready

ppu_update_end:
	; restore registers and return
	pla
	tay
	pla
	tax
	pla
	rti
.endproc

;*****************************************************************
; IRQ Clock Interrupt Routine
;*****************************************************************

.segment "CODE"
irq:
	rti

;*****************************************************************
;Setup application logic section
;*****************************************************************
 .segment "CODE"
 .proc setup
	; setup, reset jumps here before jumping to mainloop
	; main application - rendering is currently off
 	; initialize palette table
 	ldx #0
paletteloop:
	lda default_palette, x
	sta palette, x
	inx
	cpx #32
	bcc paletteloop

	; empty score
	lda #0
	sta score_units
	sta score_tens
	sta score_hundreds

	; initialise to 0 changed tiles
	lda #0
	sta nmi_changed_tiles_indices_offset

	; Initialise snake_grid
	jsr snake_grid_init

	; overwrite nametable TODO needs startscreen instead
	jsr background_init

	; resetting scroll to make sure we work with no offset
	lda PPU_STATUS          ; reset the write latch
	lda #0                  
	sta PPU_SCROLL   ; set x offset to 0
	sta PPU_SCROLL   ; set y offset to 0

 	; initialise snake head sprite on the screen
 	lda #180
 	sta SNAKE_HEAD_SPRITE_Y ; set Y
 	lda #120
 	sta SNAKE_HEAD_SPRITE_X ; set X
 	lda #1
 	sta SNAKE_HEAD_SPRITE_TILE ; set which index of sprite we are using
	;settign any to 1 will do -> 
	;bit 7: flip vertically
	;bit 6: flip horizontal
	;bit 5: behind background
	;bit 2-4: unused
	;bit 0+1: which pallete 00,01,10 or 11, 
 	lda #%01000000 ; setting all attributes to default
 	sta SNAKE_HEAD_SPRITE_ATTRIBUTE ; set attributes

	; Calculate initial head grid index
	ldx SNAKE_HEAD_SPRITE_X
	ldy SNAKE_HEAD_SPRITE_Y
	jsr calculate_grid_index
	stx current_head_index
	sty current_head_index + 1

 	; place our tail sprite on the screen
 	lda #180
 	sta SNAKE_TAIL_SPRITE_Y ; set Y
	lda #128
 	sta SNAKE_TAIL_SPRITE_X ; set X
 	lda #2
 	sta SNAKE_TAIL_SPRITE_TILE ; set pattern + (1 * 4)
 	lda #%00000000
 	sta SNAKE_TAIL_SPRITE_ATTRIBUTE ; set atttibutes

	; Calculate initial tail grid index
	ldx SNAKE_TAIL_SPRITE_X
	ldy SNAKE_TAIL_SPRITE_Y
	jsr calculate_grid_index
	stx current_tail_index
	sty current_tail_index + 1
 	
	jsr spawn_apple ;spawn in apple before game starts
 	; get the screen to render
 	jsr ppu_wait_update

	;ready for mainloop
	jmp main
 .endproc

;*****************************************************************
; Main application logic section includes the game loop
;*****************************************************************

 .segment "CODE"
 .proc main
 mainloop:
 	; skip reading controls if and change has not been drawn
 	lda nmi_ready
 	cmp #0
 	bne mainloop
 	; read the gamepad
 	jsr gamepad_poll

 	; now move the snake if left or right pressed
 	lda gamepad
 	and #PAD_L
 	beq NOT_GAMEPAD_LEFT
 		; gamepad has been pressed left
 		lda oam + 3 ; get current X
 		cmp #0
 		beq NOT_GAMEPAD_LEFT
 		sec
 		sbc #1
 		sta oam + 3 ; change X to the left
NOT_GAMEPAD_LEFT:
 	lda gamepad
 	and #PAD_R
 	beq NOT_GAMEPAD_RIGHT
 		; gamepad has been pressed right
 		lda oam + 3 ; get current X
 		cmp #248
 		beq NOT_GAMEPAD_RIGHT
 		clc
 		adc #1
 		sta oam + 3 ; change X to the left
NOT_GAMEPAD_RIGHT:
 ;code added to allow up and down movement
	lda gamepad
	and #PAD_U
	beq NOT_GAMEPAD_UP
		;gamepad has been pressed up
		lda oam ; get current Y
		cmp #0
		beq NOT_GAMEPAD_UP
		sec
		sbc #1
		sta oam
NOT_GAMEPAD_UP:
	lda gamepad
	and #PAD_D
	beq NOT_GAMEPAD_DOWN
		;gamepad has been pressed down
		lda oam
		cmp #231 ; sprite is 8bits, but y+1 so 231 +1 + 8 = 240
		beq NOT_GAMEPAD_DOWN
		clc
		adc #1
		sta oam
NOT_GAMEPAD_DOWN:
 	
	 	jsr update_apple ; update apple
 	; ensure our changes are rendered
 	lda #1
 	sta nmi_ready
 	jmp mainloop
.endproc


;*****************************************************************
; Score adder
;*****************************************************************
.segment "CODE"
.proc add_score
	; no need for thousands as capped to grid
	; increase by one
	inc score_units

	; compare if 10
	lda score_units
	cmp #10
	bne :+	;jump out if not 10

	; set to 0 if 10
	lda #0
	sta score_units

	; add 10's
	inc score_tens

	; compare if tens is 10
	lda score_tens
	cmp #10
	bne :+

	; reset tens
	lda #0
	sta score_tens

	; increase hundreds
	inc score_hundreds
	:
.endproc

;*****************************************************************
; head movement grid position checker
;*****************************************************************

.segment "CODE"
.proc head_check_grid_position
    ; Save registers
    pha
    txa
    pha
    tya
    pha

    lda direction
    cmp #PAD_U
    beq check_up
    cmp #PAD_D
    beq check_down
    cmp #PAD_L
    beq check_left
    cmp #PAD_R
    beq check_right

    jmp restore_registers

check_up:
    lda SNAKE_HEAD_SPRITE_Y
	and #%00000111 ; modulo 8, we get a result of 0-7
    cmp #6	; with offset of rendering, y = 7 -> is actually sprite shown at 8, so if we have modulo 6 we just went up one from the center and should be considered in the cell above
    beq add_index_up

    jmp restore_registers

check_down:
    lda SNAKE_HEAD_SPRITE_Y
	and #%00000111
    cmp #0 ; if modulo is 0 we are 1 pixel below the center
    beq add_index_down

    jmp restore_registers

check_left:
    lda SNAKE_HEAD_SPRITE_X
	and #%00000111
    cmp #7
    beq add_index_left

    jmp restore_registers

check_right:
    lda SNAKE_HEAD_SPRITE_X
	and #%00000111
    cmp #1
    beq add_index_right

    jmp restore_registers

add_index_up:
    ; spawn body piece on previous cell
    jsr head_spawn_body_piece

    ; current_head_index -= 30
    lda current_head_index
    sec
    sbc #30
    sta current_head_index
    lda current_head_index + 1
    sbc #0	; if we had less than 30 in low byte -> carry was set to 0 -> substracting WITH 0 as carry -> substracts high byte with 1
    sta current_head_index + 1

    jmp restore_registers

add_index_down:
    jsr head_spawn_body_piece

    ; current_head_index += 30
    lda current_head_index
    clc
    adc #30
    sta current_head_index
    lda current_head_index + 1
    adc #0 ; if we added more than 256 to low byte -> overflow and carry is set -> add WITH 1 as carry -> adds 1 to high byte
    sta current_head_index + 1

    jmp restore_registers

add_index_left:
    jsr head_spawn_body_piece

    ; current_head_index -= 1
    lda current_head_index ;loading in to check if zero -> zero flag gets set if zero
	bne :+ ;if zero flag is 0, branch out
		dec current_head_index + 1	; else decrease +1 adress also
	:
	dec current_head_index ; do our guaranteed substract

	jmp restore_registers

add_index_right:
    jsr head_spawn_body_piece

    ; current_head_index += 1
    inc current_head_index
	bne :+ ; if we overflowed zero flag is set. so we can branch out if we didn't overflow.
		inc current_head_index + 1 ; else we also increase high byte
	:

restore_registers:
    pla
    tay
    pla
    tax
    pla
    rts
.endproc

;*****************************************************************
; Helper function - adding to nmi_changed_tiles_indices queue
; Input:  A = low byte index
;         Y = high byte index
; Output: stores to nmi_changed_tiles_indices
;*****************************************************************
.segment "CODE"
.proc add_nmi_changed_tiles_indices
	; ONLY CALL IF YOU READ ABOVE

    ldx nmi_changed_tiles_indices_offset

	sta nmi_changed_tiles_indices, x ; storing low byte
    inx ; Increasing offset

	tya	; transfering the high byte into A
    sta nmi_changed_tiles_indices, x ; storing high byte

	inx ; Increasing offset again cause low and high are stored
    stx nmi_changed_tiles_indices_offset ; storing new offset

	rts
.endproc

;*****************************************************************
; Body Piece Placement by Head
;*****************************************************************
.segment "CODE"
.proc head_spawn_body_piece
	; gets called by head_check_grid_position if the head is in a new grid index automatically

    ; Calculate address of current_head_index in snake_grid by adding it together.
    clc
    lda #<snake_grid
    adc current_head_index
    sta grid_pointer
    lda #>snake_grid
    adc current_head_index + 1
    sta grid_pointer + 1

	; TODO logic here for spawning CORRECT body piece, currently spawning horizontal body piece place-holder
    lda #BACKGROUND_BODY_HORIZONTAL_LR_INDEX

	; spawn it into the snake_grid
	ldy #0	;indirect address needs an offset even if 0
    sta (grid_pointer), y

	; presetting index into A and Y for subroutine
    lda current_head_index 
	ldy current_head_index + 1 
	jsr add_nmi_changed_tiles_indices

	rts
.endproc


;*****************************************************************
; Snake_grid initialisation
;*****************************************************************

.segment "CODE"
.proc snake_grid_init
    lda #<snake_grid
    sta grid_pointer
    lda #>snake_grid
    sta grid_pointer + 1

    ldx #SNAKE_GRID_ROWS
init_row:
    lda #BACKGROUND_EMPTY_INDEX
    ldy #0
	init_column:
    	sta (grid_pointer), y
    	iny
    	cpy #SNAKE_GRID_COLUMNS
    	bne init_column

    clc
    lda grid_pointer
    adc #SNAKE_GRID_COLUMNS
    sta grid_pointer
    bcc :+
    inc grid_pointer + 1
    :

    dex
    bne init_row

    rts
.endproc

;*****************************************************************
; Helper function - calculate grid index from sprite coordinates
; Input:  X = sprite X coordinate
;         Y = sprite Y coordinate
; Output: X = grid index low byte
;         Y = grid index high byte
; Uses:   grid_pointer as temporary storage
;		  temp_variable as temporary storage
;*****************************************************************
.segment "CODE"
.proc calculate_grid_index
	; ONLY CALL IF YOU READ ABOVE

	; Check X is within playable area (8–247)
    cpx #SNAKE_GRID_START_X
    bcc invalid_position	; Carry clear if value was lower than 8
    cpx #SNAKE_GRID_END_X
    bcs invalid_position	; Carry set if value was 248 or higher

    ; Check Y is within playable area (7–215)
    cpy #SNAKE_GRID_START_Y
    bcc invalid_position
    cpy #SNAKE_GRID_END_Y
    bcs invalid_position

    ; Calculate column
    txa
    sec
    sbc #8	; Substract 8 for the initial wall
    lsr		; 3x lsr is int divide by 8
    lsr
    lsr
    pha                 ; Save column

    ; Calculate row
    tya
    sec
    sbc #7 ; Substract 7 for the initial wall (sprites have offset of 1 pixel on y)
    lsr
    lsr
    lsr
	tay				

    ; Calculate row * 2 and save it (we'll use to substract)
    tya ; row number into a
    asl	; x2
    sta temp_variable ; store in temp

	; Calculate row * 32 (16-bit) (as 32 is multiple of 2)
    tya						; original row number into a again
    sta grid_pointer		; store in low byte
    lda #0
    sta grid_pointer + 1	; store 0 into high byte

    asl grid_pointer		; Shift low byte left, overflow goes into Carry
    rol grid_pointer + 1	; Shift high byte left, Carry enters bit 0
    asl grid_pointer
    rol grid_pointer + 1	; x4
    asl grid_pointer
    rol grid_pointer + 1	; x8
    asl grid_pointer
    rol grid_pointer + 1	; x16
    asl grid_pointer
    rol grid_pointer + 1	; x32

	; Subtract row * 2 to get row * 30
    sec
    lda grid_pointer 
    sbc temp_variable 		; substract our row * 2
    sta grid_pointer 

    lda grid_pointer + 1
    sbc #0					; if previous substract went below 0 -> carry flag is 0 ->  substract with extra -1
    sta grid_pointer + 1

    ; Add column
    pla						; pop our collum
    clc
    adc grid_pointer	
    sta grid_pointer

    lda grid_pointer + 1
    adc #0					; if overflowed -> carry flag is 1 ->  addition with extra +1
    sta grid_pointer + 1

    ; Return 16-bit index
    ldx grid_pointer		; low byte in x
    ldy grid_pointer + 1	; high byte in y
    rts

invalid_position:
    ldx #0
    ldy #0
    rts
.endproc

;*****************************************************************
; Background initialisation
;*****************************************************************

.segment "CODE"
.proc background_init

 	lda PPU_STATUS ; reset address latch
  	lda #$20 ; set PPU address to $2000 (top left)
  	sta PPU_VRAM_ADDRESS
  	lda #$00
  	sta PPU_VRAM_ADDRESS

	; top wall
 	lda #BACKGROUND_WALL_INDEX
 	ldx #32 ; 32 columns
	top_wall_loop:
 		STA PPU_VRAM_IO
 		dex
  		bne top_wall_loop

	lda #<snake_grid
	sta grid_pointer
	lda #>snake_grid
	sta grid_pointer + 1

 	ldx #SNAKE_GRID_ROWS
 	field_loop:
 		lda #BACKGROUND_WALL_INDEX	; left wall
 		STA PPU_VRAM_IO	
		
 		ldy #0
 		read_field_loop:
			lda (grid_pointer), y
 			STA PPU_VRAM_IO

			; check continue loop
 			iny
			cpy #SNAKE_GRID_COLUMNS
 			bne read_field_loop

		; advance grid_pointer by 30
		clc
    	lda grid_pointer
    	adc #SNAKE_GRID_COLUMNS
    	sta grid_pointer
    	bcc :+
    	inc grid_pointer + 1
    	:

		lda #BACKGROUND_WALL_INDEX	; right wall
 		STA PPU_VRAM_IO

 		dex
 		bne field_loop

	;bottom wall
 	lda #BACKGROUND_WALL_INDEX
 	ldx #32 ; 32 columns
 	bottom_wall_loop:
		STA PPU_VRAM_IO
 		dex
  		bne bottom_wall_loop

	ldx #0
	score_text_loop:
    	lda score_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp score_text_loop
	:

	; write score, should be 000
	lda score_hundreds
	clc
	adc #'0'
	sta PPU_VRAM_IO

	lda score_tens
	clc
	adc #'0'
	sta PPU_VRAM_IO

	lda score_units
	clc
	adc #'0'
	sta PPU_VRAM_IO

 	; Fill remaining score row with empty tiles to make sure it's empty
	; + the extra row
    lda #BACKGROUND_TRANSPARANT_INDEX
    ldx #54
    score_row_padding:
        sta PPU_VRAM_IO
        dex
        bne score_row_padding

    ; Empty attribute table
	lda #0
    ldx #64
    attribute_loop:
        sta PPU_VRAM_IO
        dex
        bne attribute_loop
	rts
.endproc

;*****************************************************************
; gamepad_poll: this reads the gamepad state into the variable labelled "gamepad"
; This only reads the first gamepad, and also if DPCM samples are played they can
; conflict with gamepad reading, which may give incorrect results.
;*****************************************************************

.segment "CODE"
.proc gamepad_poll
	;strobe and set a gamepad so it can stop after 8
    lda #1
    sta JOYPAD1
    sta gamepad
    lsr a
    sta JOYPAD1

poll_loop:
	;asks next button of joypad
    lda JOYPAD1
	; right shifting our result into the carry
    lsr a
	; rotating the carry out into gamepad
    rol gamepad
	; checking is carry is still 0 (cause we set gamepad up with a 1 at start, will get rol'ed into carry)
    bcc poll_loop

    rts
.endproc

;*****************************************************************
; Our default palette table 16 entries for tiles and 16 entries for sprites
;*****************************************************************

.segment "RODATA"
default_palette:
.byte $0F,$15,$26,$37 ; bg0 purple/pink
.byte $0F,$09,$19,$29 ; bg1 green
.byte $0F,$01,$11,$21 ; bg2 blue
.byte $0F,$00,$10,$30 ; bg3 greyscale
.byte $0F,$18,$28,$38 ; sp0 yellow
.byte $0F,$14,$24,$34 ; sp1 purple
.byte $0F,$1B,$2B,$3B ; sp2 teal
.byte $0F,$12,$22,$32 ; sp3 marine

score_txt:
.byte 'S','C','O','R', 'E', ':', ' ', 0

;*****************************************************************
; Apple
;*****************************************************************

APPLE_OAM    = oam + (2 * 4) ; sprite slot 2 (0 = head, 1 = tail)   ;; MOVE TO PPU REGITERS ETC >cleanup reasons (overview)
APPLE_TILE   = 3 ; 
APPLE_ATTR   = %00000001 
APPLE_SIZE   = 8 ; 


.segment "ZEROPAGE"
rng_seed:		.res 2 ;  Reserve 2 bytes (16 bit)

.segment "CODE"
; random: (0-255) in A ; 16-bit Galois Linear-Feedback Shift Register (LFSR
.proc random
	lda rng_seed
	ora rng_seed + 1
	bne :+ ;Branch if Not Equal: only if zero flag is clear; a seed of 0 would keep giving 0 forever
		lda #$A5 ; so give it a start value that isn't 0
		sta rng_seed
	:
	ldy #8 ; 8 steps -> 8 new random bits
	lda rng_seed
	step:
		asl ; shift low byte left, bit 7 falls into the carry flag
		rol rng_seed + 1 ; carry goes into high byte, bit 15 falls into the carry
		bcc :+ ; only eor if the bit that fell out was a 1
			eor #$39
		:
		dey
		bne step
	sta rng_seed ; remember it for the next call
	rts
.endproc

; apple on a random empty cell inside the grid
; never on body piece / on snake head
.proc spawn_apple
	; set which sprite and which palette the apple uses
	lda #APPLE_TILE
	sta APPLE_OAM + 1 ; set which index of sprite we are using
	lda #APPLE_ATTR
	sta APPLE_OAM + 2 ; set attributes

random_column:
	jsr random
	and #%00011111 ; 0-31
	cmp #SNAKE_GRID_COLUMNS ; carry is set if column >= 30, outside the grid
	bcs random_column ; so try again with a new number
	asl ; x8 -> pixel offset of the column (max 29 * 8 = 232, fits in a byte)
	asl
	asl
	clc
	adc #SNAKE_GRID_START_X ; skip the left wall
	sta APPLE_OAM + 3 ; set X

random_row:
	jsr random
	and #%00011111 ; 0-31
	cmp #SNAKE_GRID_ROWS ; carry is set if row >= 26, outside the grid
	bcs random_row
	asl ; x8 -> pixel offset of the row
	asl
	asl
	clc
	adc #SNAKE_GRID_START_Y ; skip the top wall (includes the 1 pixel sprite Y offset)
	sta APPLE_OAM ; set Y

	; make sure the cell in snake_grid is empty (no body piece)
	ldx APPLE_OAM + 3
	ldy APPLE_OAM
	jsr calculate_grid_index ; X = index low byte, Y = index high byte
	txa
	clc
	adc #<snake_grid ; grid_pointer = snake_grid + index
	sta grid_pointer
	tya
	adc #>snake_grid
	sta grid_pointer + 1
	ldy #0
	lda (grid_pointer), y
	cmp #BACKGROUND_EMPTY_INDEX
	bne random_column ; cell is taken, pick a new location

	; make sure we didn't spawn on top of the snake head
	jsr apple_overlap
	bcs random_column ; carry set -> it overlaps, so pick a new location
	rts
.endproc

; apple_overlap: checks if the snake head overlaps the apple
; carry flag = 1 if they overlap, carry flag = 0 if they don't
.proc apple_overlap
	; check the distance on the X axis
	lda oam + 3 ; get head X
	sec
	sbc APPLE_OAM + 3 ; head X - apple X
	bcs :+ ; carry set means the result is positive
		; result is negative, so flip it to get the distance (two's complement)
		eor #$FF ; carry is 0 here, so adc #1 adds exactly 1
		adc #1
	:
	cmp #APPLE_SIZE ; carry = 1 if distance >= 8 -> not touching
	bcs no_overlap

	; check the distance on the Y axis
	lda oam ; get head Y
	sec
	sbc APPLE_OAM ; head Y - apple Y
	bcs :+
		eor #$FF
		adc #1
	:
	cmp #APPLE_SIZE
	bcs no_overlap

	; both distances are smaller than 8, so the sprites overlap
	sec
	rts
no_overlap:
	clc
	rts
.endproc

; update_apple: call this every frame in the mainloop
; if the head overlaps the apple, add 10 to the score and spawn a new apple
.proc update_apple
	; advance the random number every frame, so the next apple location
	; depends on how long the player took to get there
	jsr random

	jsr apple_overlap
	bcc no_pickup ; carry clear -> head isn't touching the apple
		jsr add_score ; picked up an apple -> score + 10
		jsr spawn_apple ; place a new apple somewhere else
no_pickup:
	rts
.endproc

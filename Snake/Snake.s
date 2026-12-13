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
; ABSS UDLR
PAD_A      = $80
PAD_B      = $40
PAD_SELECT = $20
PAD_START  = $10

PAD_U      = $08
PAD_D      = $04
PAD_L      = $02
PAD_R      = $01 

; snake starting pos
SNAKE_HEAD_START_POS_Y = 111
SNAKE_HEAD_START_POS_X = 112
SNAKE_TAIL_START_POS_Y = 135
SNAKE_TAIL_START_POS_X = 112

; snake_field grid size
SNAKE_GRID_ROWS = 26
SNAKE_GRID_COLUMNS = 30

; how many walls thickness on each side
SNAKE_GRID_WALL_LEFT = 1
SNAKE_GRID_WALL_RIGHT = 1
SNAKE_GRID_WALL_TOP = 1
SNAKE_GRID_WALL_DOWN = 1

; Grid pixel bounds
SNAKE_GRID_START_X = SNAKE_GRID_WALL_LEFT * 8
SNAKE_GRID_END_X = SNAKE_GRID_START_X + SNAKE_GRID_COLUMNS * 8
SNAKE_GRID_START_Y = SNAKE_GRID_WALL_TOP * 8 - 1
SNAKE_GRID_END_Y = SNAKE_GRID_START_Y + SNAKE_GRID_ROWS * 8

; Grid NMI tile updates
GRID_TILE_UPDATES_MAX_ENTRIES = 10
GRID_TILE_UPDATES_ENTRY_SIZE = 3
GRID_TILE_UPDATES_MAX_OFFSET = GRID_TILE_UPDATES_MAX_ENTRIES * GRID_TILE_UPDATES_ENTRY_SIZE

; important ppu adresses
SNAKE_GRID_PPU_START = $2000 + (SNAKE_GRID_WALL_TOP * 32) + SNAKE_GRID_WALL_LEFT
SCORE_TEXT_PPU_START = $2000 + (SNAKE_GRID_ROWS + SNAKE_GRID_WALL_TOP + SNAKE_GRID_WALL_DOWN) * 32
SCORE_NUMBERS_PPU_START = SCORE_TEXT_PPU_START + 7

; nametable address of the score digits: the row under the bottom wall, right after "SCORE: " (7 characters)
SCORE_DIGITS_ADDRESS = $2000 + (SNAKE_GRID_ROWS + 2) * 32 + 7

; Background tile indices
BACKGROUND_TRANSPARANT_INDEX = 0
BACKGROUND_EMPTY_INDEX = 1
BACKGROUND_FRUIT_INDEX = 2 ; not used for rendering, only head check
BACKGROUND_WALL_INDEX = 3

BACKGROUND_BODY_HORIZONTAL = 4
BACKGROUND_BODY_VERTICAL = 5

BACKGROUND_BODY_DOWN_LEFT = 6
BACKGROUND_BODY_DOWN_RIGHT = 7
BACKGROUND_BODY_UP_LEFT = 8
BACKGROUND_BODY_UP_RIGHT = 9

BACKGROUND_BODY_FAT_FIRST = 10

; Grass decoration tiles, only used for drawing: snake_grid keeps BACKGROUND_EMPTY_INDEX for empty cells ; picked in grass_tile
GRASS_TILE_FIRST = $60 ; decoration tiles $10-$14 (CHR $0100-$0140)
GRASS_TILE_COUNT = 5

; Pink flowers decorations r sprites (sprite tiles $0B-$0F, CHR $10B0-$10F0)
; NES draws max 8 sprites on one scanline, sprites after the 8th disappear on that line
; sprite slots 0-2 r head, tail and apple, max 5 grass sprites on one grid row
GRASS_SPRITE_FIRST_TILE = $0B
GRASS_SPRITE_TILE_COUNT = 5 ; $0B-$0F
GRASS_SPRITE_COUNT = 13 ; parameter: how many grass decorations are on the field
GRASS_SPRITE_MAX_PER_ROW = 5 ; parameter: max grass decorations on the same grid row (= same height)
.assert GRASS_SPRITE_MAX_PER_ROW <= 5, error, "max 8 sprites per line: head + tail + apple + 5 grass"
.assert GRASS_SPRITE_COUNT <= SNAKE_GRID_ROWS * GRASS_SPRITE_MAX_PER_ROW, error, "not enough rows for this many grass sprites"
.assert GRASS_SPRITE_COUNT <= 32, error, "grass_sprites_init uses bmi on the OAM offset, so max 32 sprites (offset < 128)"
GRASS_SPRITE_ATTRIBUTES = %00000010 ; sprite palette 10 (sp2, the pink colours)

GRASS_SPRITE_OAM = oam + 16

BACKGROUND_TELEPORT_ENTRY_RIGHT	= 16
BACKGROUND_TELEPORT_ENTRY_LEFT	= 17
BACKGROUND_TELEPORT_ENTRY_UP	= 18
BACKGROUND_TELEPORT_ENTRY_DOWN	= 19

BACKGROUND_TELEPORT_EXIT_RIGHT 	= 20
BACKGROUND_TELEPORT_EXIT_LEFT 	= 21
BACKGROUND_TELEPORT_EXIT_UP 	= 22
BACKGROUND_TELEPORT_EXIT_DOWN 	= 23

BACKGROUND_TELEPORT_POINT	 	= 24 ; Location where the snake will be teleporting to.

; Sprite tile indices
HEAD_SPRITE_VERTICAL	= 1
HEAD_SPRITE_HORIZONTAL	= 2

TAIL_SPRITE_VERTICAL	= 3
TAIL_SPRITE_HORIZONTAL	= 4



; gamestate indices
STATE_START		= 0
STATE_PLAYING	= 1
STATE_PAUSED	= 2
STATE_DEAD		= 3

; Snake sprite RAM adresses (Head + Tail) oam offsets
SNAKE_HEAD_SPRITE_Y         = oam
SNAKE_HEAD_SPRITE_TILE      = oam + 1
SNAKE_HEAD_SPRITE_ATTRIBUTE = oam + 2
SNAKE_HEAD_SPRITE_X         = oam + 3

SNAKE_TAIL_SPRITE_Y         = oam + 4
SNAKE_TAIL_SPRITE_TILE      = oam + 5
SNAKE_TAIL_SPRITE_ATTRIBUTE = oam + 6
SNAKE_TAIL_SPRITE_X         = oam + 7

; Apple sprite RAM adresses oam offsets, sprite slot 2 (0 = head, 1 = tail)
APPLE_SPRITE_Y              = oam + 8
APPLE_SPRITE_TILE           = oam + 9
APPLE_SPRITE_ATTRIBUTE      = oam + 10
APPLE_SPRITE_X              = oam + 11

; Apple sprite values
APPLE_TILE_INDEX = 5 ; which index of sprite we are using for the apple
APPLE_ATTRIBUTES = %00000001 ; sprite palette 01 (sp1 purple)
APPLE_SIZE = 8 ; sprites are 8x8 pixels

;Teleport point data
TELEPORT_POINT_Y			= oam + 12
TELEPORT_POINT_TILE			= oam + 13
TELEPORT_POINT_ATTRIBUTE	= oam + 14
TELEPORT_POINT_X			= oam + 15

;teleport point consts
TELEPORT_POINT_SPRITE = 6

;gamemodes
GAMEMODE_BASE				= 0
GAMEMODE_WALL				= 1
GAMEMODE_TELEPORTATION		= 2
GAMEMODE_WALL_TP			= 3

GAMEMODE_LABEL_ROW			= 3
GAMEMODE_AMOUNT				= 4 ; the total amount of gamemodes available. used to switch modes in the start screen


START_LABEL_COL				= 13
START_LABEL_ROW				= 6

SMALLER_THAN_SYMBOL			= 29
GREATER_THAN_SYMBOL			= 30
STARTSCREEN_EMPTY_TILE		= 31 ; used as a black color for the start screen

SNAKE_CHAIR_BEGIN_TILE 		= $68
SNAKE_CHAIR_START_OFFSET	= 13

; SFX Track Numbers
SFX_SNAKE_SPAWN = 0
SFX_SNAKE_TP = 1
SFX_EAT_APPLE_SOUND = 2
SFX_WALL_SPAWN = 3
SFX_SNAKE_SAD = 4
SFX_SNAKE_HAPPY = 5
SFX_SNAKE_SELECT = 6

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

temp_variable: 				.res 1 ; General-purpose 8 bits variable
temp_x:						.res 1 ; used in turning grid idx into x pos
temp_y:						.res 1 ; used in turning grid idx into y pos
temp_pointer: 				.res 2 ; General-purpose 16-bit pointer
temp_index:					.res 2 ; Temporary index

nmi_ready:					.res 1 ; set to 1 to push a PPU frame update, 
					   		       ; 2 to turn rendering off next NMI

gamepad:					.res 1 ; stores the current gamepad values
gamestate:					.res 1 ; stores the current gamestate
gamemode:					.res 1	; enumeration of the gamemodes
									; 0: base game
									; 1: random wall place when eating fruit
									; 2: teleportation
									; 3: 2 player


;variables for randomly assigning locations to cells
random_cell_x:				.res 1 ; used in the random cell generation for an x position
random_cell_y:				.res 1 ; used in the random cell generation for a  y position
random_cell_index:			.res 2 ; used for holding the random cell index
random_cell_placement_idx:	.res 1 ; used for holding the cell to place on the grid

; Special gamemode variables
can_spawn_teleport_exit:.res 1 ; used to check if the head_spawn_body_piece should spawn exit or entry
next_teleport_pos:		.res 16; can hold up to 5 positions
head_teleport_byte_pos:	.res 1
tail_teleport_byte_pos:	.res 1; these two are used to keep track of the next teleportation position in line.


; snake variables
tail_direction:				.res 1 ;
direction:					.res 1 ; indicator of direction -> NNNN Up down left right
new_direction: 				.res 1 ; same as direction

can_tail_move: 				.res 1 ; indicates if the tail can move, used during fruit consumption

background_placement_idx:	.res 1 ; save the sprite that the head will place.
can_spawn_fat:				.res 1 ; if enabled, this will spawn a fat piece instead of a normal body piece

current_head_index: 		.res 2 ; the index the head is currently on
current_tail_index: 		.res 2 ; the index the tail is currently on 
current_fruit_index: 		.res 2 ; the index the fruit is currently on, easy to compare to the head's index to check if we hit


rng_seed:					.res 2 ;  Reserve 2 bytes (16 bit), used for apple spawning randomness

grass_seed:					.res 2 ; seed of the grass layout, taken from rng_seed when START is pressed -> new layout every game
grass_tile_temp:			.res 1 ; temporary storage of the picked grass tile in grass_tile
grass_sprite_offset:		.res 1 ; OAM offset of the sprite being placed in grass_sprites_init (sprite number * 4)
grass_sprite_x:				.res 1 ; temporary sprite X in grass_sprites_init

grid_row: 					.res 1 ; temporary grid row used by calculate_grid_ppu_address
grid_column: 				.res 1 ; temporary grid column used by calculate_grid_ppu_address

nmi_changed_tiles_offset: 	.res 1 ; number of bytes currently used in the queue (max 30 bytes = 10 tile updates)

score_hundreds:				.res 1 ; holds score in hundreds, tens and units seperate, easier for writing, no need for thousands as capped to grid
score_tens: 				.res 1  
score_units:     			.res 1

sfx_track:					.res 1 ; temp variable used to set the current sfx nr you wnat to play
sfx_current_channel:		.res 1 ; current channel for sfx, updates between 0 and 1


restart_variable: 			.res 1 ; if set to 1: restart at next main loop cycle.
scroll_offset_y:			.res 1 ; set the y scroll offset
gamemode_label_col:			.res 1 ; used to offset the gamemode during start to center the label

gamemode_latch:				.res 1 ; used to only draw the gamemode screen if it updates
pause_screen_draw_latch:	.res 1 ; used to draw the pause screen once after the game started
select_button_latch:		.res 1 ; used to only take one input to pause the game. 0 means not buffered, 1 buffered in pause screen, 2 buffered in playing screen
start_button_latch:			.res 1 ; used to only take one input while starting the game. by default set to 1 and kept as long as the start button is held down
left_button_latch:			.res 1 ; used to only take one input while switching gamemodes.
right_button_latch:			.res 1 ; used to only take one input while switching gamemodes.
snake_chair_current_tile:	.res 1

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

nmi_changed_tiles_queue: .res GRID_TILE_UPDATES_MAX_OFFSET ; 10 entries × 3 bytes (tile index + 16-bit PPU address)

snake_grid: .res SNAKE_GRID_ROWS * SNAKE_GRID_COLUMNS ; 780 cells, 30 (-2 walls) x 26 (-2 walls -2 score padding)


; ADD FAMISTUDIO ENGINE INTO PROGRAM
.segment "CODE"
; set that we will configure instead of famistudio engine
FAMISTUDIO_CFG_EXTERNAL = 1 
; support PAL, don't support NTSC
FAMISTUDIO_CFG_PAL_SUPPORT = 1
FAMISTUDIO_CFG_NTSC_SUPPORT = 0
; enable sfx
FAMISTUDIO_CFG_SFX_SUPPORT = 1
FAMISTUDIO_CFG_SFX_STREAMS = 2
; TODO required features for "music.s", dependant on songtable
; FAMISTUDIO_USE_SLIDE_NOTES = 1
; FAMISTUDIO_USE_ARPEGGIO = 1

;defines famistudios zeropage, ram and program
.define FAMISTUDIO_CA65_ZP_SEGMENT   ZEROPAGE
.define FAMISTUDIO_CA65_RAM_SEGMENT  BSS
.define FAMISTUDIO_CA65_CODE_SEGMENT CODE

;include famistudio engine
.include "famistudio_ca65.s"
;include the songtable
.include "music.s"
;include the soundeffects
.include "soundEffect.s"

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
; Main application entry point for startup/reset
;*****************************************************************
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
	sta nmi_changed_tiles_offset

	; Initialise snake_grid
	jsr snake_grid_init

	; overwrite nametable TODO needs startscreen instead
	jsr background_init
	jsr init_start_screen
	jsr draw_chair_snake

	; resetting scroll to make sure we work with no offset
	lda PPU_STATUS          ; reset the write latch
	lda #0                  
	sta PPU_SCROLL   ; set x offset to 0
	sta PPU_SCROLL   ; set y offset to 0

 	; initialise snake head sprite on the screen
 	lda #SNAKE_HEAD_START_POS_Y
 	sta SNAKE_HEAD_SPRITE_Y ; set Y
 	lda #SNAKE_HEAD_START_POS_X
 	sta SNAKE_HEAD_SPRITE_X ; set X
 	lda #HEAD_SPRITE_VERTICAL
 	sta SNAKE_HEAD_SPRITE_TILE ; set which index of sprite we are using
	;settign any to 1 will do -> 
	;bit 7: flip vertically
	;bit 6: flip horizontal
	;bit 5: behind background
	;bit 2-4: unused
	;bit 0+1: which pallete 00,01,10 or 11, 
 	lda #%01000000 ; setting all attributes to default
 	sta SNAKE_HEAD_SPRITE_ATTRIBUTE ; set attributes

 	lda #%01000010
	sta TELEPORT_POINT_ATTRIBUTE

	lda #TELEPORT_POINT_SPRITE
	sta TELEPORT_POINT_TILE
	

	; Calculate initial head grid index
	ldx SNAKE_HEAD_SPRITE_X
	ldy SNAKE_HEAD_SPRITE_Y
	jsr calculate_grid_index
	stx current_head_index
	sty current_head_index + 1

 	; place our tail sprite on the screen
 	lda #SNAKE_TAIL_START_POS_Y
 	sta SNAKE_TAIL_SPRITE_Y ; set Y
	lda #SNAKE_TAIL_START_POS_X
 	sta SNAKE_TAIL_SPRITE_X ; set X
 	lda #TAIL_SPRITE_VERTICAL
 	sta SNAKE_TAIL_SPRITE_TILE ; set pattern + (1 * 4)
 	lda #%00000000
 	sta SNAKE_TAIL_SPRITE_ATTRIBUTE ; set atttibutes

	; Calculate initial tail grid index
	ldx SNAKE_TAIL_SPRITE_X
	ldy SNAKE_TAIL_SPRITE_Y
	jsr calculate_grid_index
	stx current_tail_index
	sty current_tail_index + 1

	jsr test_nametable_palette_change
 	
	;jsr spawn_apple ;spawn in apple before game starts
 	; get the screen to render
 	jsr ppu_wait_update

snake_initialisation: ;initializations of the snake variables
 	lda #PAD_U ;set up as the beginning direction
 	sta direction
	sta tail_direction
	sta new_direction
	
	lda #BACKGROUND_BODY_VERTICAL ; the first body piece moving up
	sta background_placement_idx

	lda #1 ;allow tail to move from the beginning
	sta can_tail_move

	lda #STATE_START ; start game of at the playing state
	sta gamestate

	lda #0
	sta can_spawn_fat ;do not allow a fat piece to spawn right of the bat
	sta can_spawn_teleport_exit

	; TODO change the name of the song
	; prepare BGM for songtable, in this case, defined in music.s
	lda #0 ; [in] a : Playback platform, zero for PAL, non-zero for NTSC. <- from famistudio documentation
	ldx #.lobyte(music_data_welcome_to_space) ;loading low bit into x
	ldy #.hibyte(music_data_welcome_to_space) ;loading high bit into y
	jsr famistudio_init

	; prepare Sound effect table
	lda #0 ; [in] a : Playback platform, zero for PAL, non-zero for NTSC. <- from famistudio documentation
	ldx #.lobyte(sounds) ;loading low bit into x
	ldy #.hibyte(sounds) ;loading high bit into y
	jsr famistudio_sfx_init

	; start play bgm song, song will loop
	jsr start_bgm


	; Fill the 2 pieces beneath the snake head and tail to a vertical body piece
	lda current_head_index
    clc
    adc #SNAKE_GRID_COLUMNS
    sta current_head_index
	jsr head_spawn_body_piece

	lda current_head_index
    clc
    adc #SNAKE_GRID_COLUMNS
    sta current_head_index
	jsr head_spawn_body_piece

	lda current_head_index
    sec
    sbc #SNAKE_GRID_COLUMNS
    sbc #SNAKE_GRID_COLUMNS
    sta current_head_index

	lda #GAMEMODE_TELEPORTATION
	sta gamemode

	jsr hide_all_sprites

	lda #1
	sta start_button_latch

	lda #1
	sta gamemode_latch

	lda #0
	sta tail_teleport_byte_pos
	sta head_teleport_byte_pos

	;ready for mainloop
	jmp main
 .endproc
;*****************************************************************
; NMI Routine - called every vBlank
;*****************************************************************
.segment "CODE"
; if nmi_ready == 0 -> skip, nmi_ready == 1 -> do update, nmi_ready == 2 -> 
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

	lda gamestate
	cmp #STATE_START
		bne :+
	lda #1
	cmp gamemode_latch
		bne :+
	jsr update_gamemode_label
	: ;skips the update call

	lda pause_screen_draw_latch
	cmp #1
	bne :+
	jsr draw_pause_screen
	:

	; restore PPU_CONTROL after palette upload
	lda #%10001000
	sta PPU_CONTROL

	; applying our grid changes
	jsr nmi_update_grid

	; update score
	jsr nmi_update_score

	; resetting scroll to make sure we work with no offset
	lda PPU_STATUS          ; reset the write latch
	lda #0                  
	sta PPU_SCROLL   ; set x offset to 0
	lda scroll_offset_y   ; set y offset
	sta PPU_SCROLL

	; enable rendering
	ldx #%00011110
	lda gamestate
	cmp #STATE_DEAD
	bne :+
		ldx #%00011111
		; ldx #%00011111
	:
	stx PPU_MASK

	; flag PPU update complete
	ldx #0
	stx nmi_ready

ppu_update_end:

	; update APU
	jsr famistudio_update ; needs to be called at regular interval to play song correctly

	; restore registers and return
	pla
	tay
	pla
	tax
	pla
	rti
.endproc

;*****************************************************************
; nmi - handle nmi_changed_tiles_queue
;*****************************************************************
.segment "CODE"
.proc nmi_update_grid
tiles_loop:
	ldx nmi_changed_tiles_offset
    cpx #0
    beq tiles_done
		; if we still have tiles to do
		dex ; decreasing offset adress once as was set up for next input

		; setting PPU address
		lda PPU_STATUS  ; reset the write latch
    	lda nmi_changed_tiles_queue, x	; read high byte PPU address
    	sta PPU_VRAM_ADDRESS
    	dex
    	lda nmi_changed_tiles_queue, x	; read low byte PPU address
    	sta PPU_VRAM_ADDRESS

		; update tile in PPU
    	dex
    	lda nmi_changed_tiles_queue, x
		sta PPU_VRAM_IO

		; Update offset and process next entry
    	stx nmi_changed_tiles_offset

		jmp tiles_loop

tiles_done:
    lda #0
    sta nmi_changed_tiles_offset

	rts
.endproc

;*****************************************************************
; Updating the score visually in nmi
;*****************************************************************
.segment "CODE"
.proc nmi_update_score
	; setting PPU address
	lda PPU_STATUS  ; reset the write latch
    lda #>SCORE_NUMBERS_PPU_START ; high byte PPU address
    sta PPU_VRAM_ADDRESS
    lda #<SCORE_NUMBERS_PPU_START	; low byte PPU address
    sta PPU_VRAM_ADDRESS

	; update score
	lda score_hundreds
	clc
	adc #'0'	; converts it to ascii tile index 0 = 48, .chr has these set correctly
	sta PPU_VRAM_IO

	lda score_tens
	clc
	adc #'0'
	sta PPU_VRAM_IO

	lda score_units
	clc
	adc #'0'
	sta PPU_VRAM_IO

	rts
.endproc

;*****************************************************************
; IRQ Clock Interrupt Routine
;*****************************************************************

.segment "CODE"
irq:
	rti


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

	lda restart_variable
    cmp #1
    beq restart

	; update apple
	jsr update_apple 

	; read the gamepad
 	jsr gamepad_poll

	
	lda gamestate ; check the gamestate and branch accordingly
		cmp #STATE_START
		beq start_state_handler

		cmp #STATE_PLAYING
		beq playing_state_handler

		cmp #STATE_PAUSED
		beq pause_state_handler

		cmp #STATE_DEAD
		beq dead_state_handler

		jmp end_of_mainloop

playing_state_handler: ; the gamestate of the main gameloop

	; Sets the scroll to the main screen
	jsr scroll_to_main_namespace

	; Check the control inputs
	jsr control_check
	
	; update apple
	jsr update_apple 

	; Handle the snake movement
	jsr movement

	
	;if the tail can move, we allow movement. 
	lda can_tail_move
	cmp #1
	bne :+
		jsr tail_movement
	:


	; Handle the head position on the grid
	jsr head_check_grid_position
	
	; update apple
	jsr update_apple
	
	; after a single pixel movement, we will check if we have died or not
	jsr check_death

	; check if the head has entered a cell completely
	jsr cell_entered

	jsr check_screen_input

	jmp end_of_mainloop

dead_state_handler:
    jsr check_screen_input ;checks for the reset button to be pressed 
	jmp end_of_mainloop

pause_state_handler:
	jsr scroll_to_secondary_namespace ;Scrolls to the pause menu
	jsr check_screen_input
	jmp end_of_mainloop

start_state_handler:
    jsr scroll_to_secondary_namespace ;Scrolls to the starting menu
	jsr random ; advance the apple randomizer every frame, how long the player waits makes the grass random
    jsr check_screen_input ;checks if the start screen was pressed and changes the gamestate
	lda gamestate
	cmp #STATE_PLAYING
	bne :+ ; still on the start screen
		lda #SFX_SNAKE_SPAWN ; play sfx spanwing in snake
		sta sfx_track
		jsr play_sfx

		jsr new_grass_layout ; START was pressed -> new random grass for this game
		jsr spawn_apple
	:
	jmp end_of_mainloop

end_of_mainloop:
	; ensure our changes are rendered
 	lda #1
 	sta nmi_ready
	jmp mainloop

restart:
	jmp reset
.endproc

;*****************************************************************
; Score adder
;*****************************************************************
.segment "CODE"
.proc add_score
	; no need for thousands as capped to grid
	; already at 999? Ignore increment
    lda score_hundreds
    cmp #9
    bne :+
    lda score_tens
    cmp #9
    bne :+
    lda score_units
    cmp #9
    beq done
:
	; increase by one
	inc score_units

	; compare if 10
	lda score_units
	cmp #10
	bne done	; jump out if not 10

	; set to 0 if 10
	lda #0
	sta score_units

	; add 10's
	inc score_tens

	; compare if tens is 10
	lda score_tens
	cmp #10
	bne done

	; reset tens
	lda #0
	sta score_tens

	; increase hundreds
	inc score_hundreds

done:
	rts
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
	;change the tail index
	jsr tail_index_change
    ; spawn body piece on previous cell
    jsr head_spawn_body_piece

    ; current_head_index -= 30
    lda current_head_index
    sec
    sbc #SNAKE_GRID_COLUMNS
    sta current_head_index
    lda current_head_index + 1
    sbc #0	; if we had less than 30 in low byte -> carry was set to 0 -> substracting WITH 0 as carry -> substracts high byte with 1
    sta current_head_index + 1

    jmp restore_registers

add_index_down:
	jsr tail_index_change

    jsr head_spawn_body_piece

    ; current_head_index += 30
    lda current_head_index
    clc
    adc #SNAKE_GRID_COLUMNS
    sta current_head_index
    lda current_head_index + 1
    adc #0 ; if we added more than 256 to low byte -> overflow and carry is set -> add WITH 1 as carry -> adds 1 to high byte
    sta current_head_index + 1

    jmp restore_registers

add_index_left:
	jsr tail_index_change
    jsr head_spawn_body_piece

    ; current_head_index -= 1
    lda current_head_index ;loading in to check if zero -> zero flag gets set if zero
	bne :+ ;if zero flag is 0, branch out
		dec current_head_index + 1	; else decrease +1 adress also
	:
	dec current_head_index ; do our guaranteed substract

	jmp restore_registers

add_index_right:
	jsr tail_index_change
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
	rts;
.endproc

;*****************************************************************
; Tail should change index based on its direction
; This code is heavily based off of sacha's head index change with some minor tweaks:
; a big comparison in the beginning for the direction and a check if it is 
; allowed to move
;*****************************************************************
.segment "CODE"
.proc tail_index_change

; check if the tail is allowed to move
lda can_tail_move
cmp #1
beq :+
	jmp end_tail_index_change
:

;check the tail direction and jump accordingly
lda tail_direction
cmp #PAD_L
beq check_t_index_left
cmp #PAD_R
beq check_t_index_right
cmp #PAD_U
beq check_t_index_up
cmp #PAD_D
beq check_t_index_down


jmp end_tail_index_change


check_t_index_left:
	lda current_tail_index
	bne :+ ;if zero flag is 0, branch out
		dec current_tail_index + 1	; else decrease +1 adress also
	:
	dec current_tail_index
	jmp end_tail_index_change

check_t_index_right:
	inc current_tail_index
	bne end_tail_index_change
		inc current_tail_index + 1 ; else we also increase high byte
	
	jmp end_tail_index_change

check_t_index_up:
	lda current_tail_index
	sec
	sbc #SNAKE_GRID_COLUMNS
	sta current_tail_index
	lda current_tail_index + 1
	sbc #0	; if we had less than 30 in low byte -> carry was set to 0 -> substracting WITH 0 as carry -> substracts high byte with 1
	sta current_tail_index + 1
	jmp end_tail_index_change

check_t_index_down:
	lda current_tail_index
	clc
	adc #SNAKE_GRID_COLUMNS
	sta current_tail_index
	lda current_tail_index + 1
	adc #0 ; if we added more than 256 to low byte -> overflow and carry is set -> add WITH 1 as carry -> adds 1 to high byte
	sta current_tail_index + 1
	jmp end_tail_index_change

end_tail_index_change:
	rts
.endproc

;*****************************************************************
; Body Piece Removal by Tail
; the exact code for placing a body piece on the head by Sacha, except it guarantees an empty
; piece placement.
; Uses : temp_variable, temp_pointer
;*****************************************************************
.segment "CODE"
.proc tail_remove_body_piece
	; gets called by head_check_grid_position if the head is in a new grid index automatically

    ; Calculate address of current_head_index in snake_grid by adding it together.
    clc
    lda #<snake_grid
    adc current_tail_index
    sta temp_pointer
    lda #>snake_grid
    adc current_tail_index + 1
    sta temp_pointer + 1

	; store an empty cell piece
    lda #BACKGROUND_EMPTY_INDEX

	; spawn it into the snake_grid
	ldy #0	;indirect address needs an offset even if 0
    sta (temp_pointer), y

	; calculating the PPU address setting temp_pointer to head_index
	lda current_tail_index
	sta temp_pointer
	lda current_tail_index + 1
	sta temp_pointer + 1
	jsr calculate_grid_ppu_address

	; on screen the empty cell gets its own grass tile back
	; (calculate_grid_ppu_address just set grid_row and grid_column, that's the input of grass_tile)
	jsr grass_tile ; A = grass tile of this cell (doesn't change temp_pointer)

	; calling subroutine where out temp_pointer = ppu adress and a = tile index
	jsr add_nmi_changed_tiles

	rts
.endproc

;*****************************************************************
; Body Piece Placement by Head
; Uses : temp_variable, temp_pointer
;*****************************************************************
.segment "CODE"
.proc head_spawn_body_piece
	; gets called by head_check_grid_position if the head is in a new grid index automatically

    ; Calculate address of current_head_index in snake_grid by adding it together.
    clc
    lda #<snake_grid
    adc current_head_index
    sta temp_pointer
    lda #>snake_grid
    adc current_head_index + 1
    sta temp_pointer + 1

	jsr look_for_body_piece

	; spawn it into the snake_grid
	ldy #0	;indirect address needs an offset even if 0
    sta (temp_pointer), y

	pha ; preserving our tile index in stack
	; calculating the PPU address setting temp_pointer to head_index
	lda current_head_index
	sta temp_pointer
	lda current_head_index + 1
	sta temp_pointer + 1
	jsr calculate_grid_ppu_address

	; calling subroutine where out temp_pointer = ppu adress and a = tile index
	pla ; pulling our tile index
	jsr add_nmi_changed_tiles

	rts
.endproc

.proc look_for_body_piece ;return an X value of the body piece of choice

	; store our next body piece into X
	ldx background_placement_idx

	lda can_spawn_fat ; we check the bool if we ate a fruit ( spawn a fat piece )
	cmp #0 ; if it is 0, we skip this
	beq :+
		lda gamemode
		cmp #GAMEMODE_TELEPORTATION
		beq teleportation_piece_selection
		cmp #GAMEMODE_WALL_TP
		beq teleportation_piece_selection

		ldy #6 ;we load 6 into our Y register
		sty can_spawn_fat
	:
	clc ; clear the carry
	txa ; we load our new piece from x into a
	adc can_spawn_fat 	; we add our can_spawn_fat to our A -> if fat piece wasnt created
						; it will add a 0, else it will add a 6 (and jump over all the normal
						; pieces to the fat piece with the same directions)
						; this requires the fat piece to be ordered the same way
						; in the sprite sheet as the normal body pieces.
	ldy #0 
	sty can_spawn_fat ;we then reset our fat piece back to 0
	rts
teleportation_piece_selection:
	lda can_spawn_teleport_exit
	cmp #0
	bne teleport_piece_exit
	lda direction
	cmp #PAD_L
	bne :+
		ldx #BACKGROUND_TELEPORT_ENTRY_RIGHT
	:
	cmp #PAD_R
	bne :+
		ldx #BACKGROUND_TELEPORT_ENTRY_LEFT
	:
	cmp #PAD_U
	bne :+
		ldx #BACKGROUND_TELEPORT_ENTRY_DOWN
	:
	cmp #PAD_D
	bne :+
		ldx #BACKGROUND_TELEPORT_ENTRY_UP
	:
	jmp teleport_piece_end

teleport_piece_exit:
	lda direction
	cmp #PAD_L
	bne :+
		ldx #BACKGROUND_TELEPORT_EXIT_LEFT
	:
	cmp #PAD_R
	bne :+
		ldx #BACKGROUND_TELEPORT_EXIT_RIGHT
	:
	cmp #PAD_U
	bne :+
		ldx #BACKGROUND_TELEPORT_EXIT_UP
	:
	cmp #PAD_D
	bne :+
		ldx #BACKGROUND_TELEPORT_EXIT_DOWN
	:
	ldy #0
	sty can_spawn_teleport_exit
	jmp teleport_piece_end

teleport_piece_end:
	sty can_spawn_fat ;we then reset our fat piece back to 0
	txa
	rts
.endproc

;*****************************************************************
; Helper function - adding to nmi_changed_tiles_queue queue
; Input:  A = tile index
;		  temp_pointer = 16-bit PPU address	
; Output: stores all 3 bytes to nmi_changed_tiles_queue
;*****************************************************************
.segment "CODE"
.proc add_nmi_changed_tiles
	; ONLY CALL IF YOU READ ABOVE

	ldx nmi_changed_tiles_offset
    cpx #GRID_TILE_UPDATES_MAX_OFFSET ; comparing if our current buffer is at max capacity
    bcs queue_full ; Carry flag set to 1 if max capacity (or higher)

    sta nmi_changed_tiles_queue, x ; storing tile index
    inx

    lda temp_pointer
    sta nmi_changed_tiles_queue, x ; storing PPU address low byte
    inx

    lda temp_pointer+1
    sta nmi_changed_tiles_queue, x ; storing PPU address high byte
    inx

    stx nmi_changed_tiles_offset

queue_full:
	rts
.endproc

;*****************************************************************
; Helper function - Calculate PPU address from grid index
; Input:  temp_pointer = 16-bit snake_grid index
; Output: temp_pointer = 16-bit PPU address
; Used:   grid_row, grid_column, temp_variable
;*****************************************************************
.segment "CODE"
.proc calculate_grid_ppu_address
	; ONLY CALL IF YOU READ ABOVE

    ; Calculate row and column from grid index
    lda temp_pointer
    sta grid_column		; temp storage low byte
    lda temp_pointer+1
    sta temp_variable	; temp storage high byte

    lda #0
    sta grid_row ; put initial value of 0

divide_loop:
	; check if high byte is not 0, if it's not 0 we know low byte has atleast 256 or higher
    lda temp_variable  
    bne subtract_max_column ; if high byte in temp storage is 0 -> zero flag set to 1 -> we don't branch

	; compare low byte to the amount of max columns we have
    lda grid_column
    cmp #SNAKE_GRID_COLUMNS ; if low byte >= columns -> carry is set
    bcc divide_done ; we only branch out if it's lower than max columns, giving us our actual column 0-29

subtract_max_column:
    sec
    lda grid_column
    sbc #SNAKE_GRID_COLUMNS ; substract max column amount (30)
    sta grid_column

    lda temp_variable 
    sbc #0				; if we substracted more than we had we do -1 on high byte also
    sta temp_variable

    inc grid_row ; increase our row count
    jmp divide_loop

divide_done:
    ; Get PPU row address from lookup table
    lda grid_row 
    asl ; multiply grid_row by 2 because each lookup table entry (.word) occupies 2 bytes
    tax

	; looking up where our current row starts it's PPU address
    lda grid_row_ppu_addresses_LUT, x ; lookup our low byte 
    sta temp_pointer

    inx
    lda grid_row_ppu_addresses_LUT, x ; lookup our high byte
    sta temp_pointer+1

    ; Add grid column to PPU address and if overflow add to high byte
    clc
    lda temp_pointer
    adc grid_column
    sta temp_pointer

    lda temp_pointer+1
    adc #0
    sta temp_pointer+1

    rts
.endproc

;*****************************************************************
; Snake_grid initialisation
;*****************************************************************

.segment "CODE"
.proc snake_grid_init
    lda #<snake_grid
    sta temp_pointer
    lda #>snake_grid
    sta temp_pointer + 1

    ldx #SNAKE_GRID_ROWS
init_row:
    lda #BACKGROUND_EMPTY_INDEX
    ldy #0
	init_column:
    	sta (temp_pointer), y
    	iny
    	cpy #SNAKE_GRID_COLUMNS
    	bne init_column

    clc
    lda temp_pointer
    adc #SNAKE_GRID_COLUMNS
    sta temp_pointer
    bcc :+
    inc temp_pointer + 1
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
; Uses:   temp_pointer as temporary storage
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
    sbc #SNAKE_GRID_START_X	; Substract 8 for the initial wall
    lsr		; 3x lsr is int divide by 8
    lsr
    lsr
    pha                 ; Save column

    ; Calculate row
    tya
    sec
    sbc #SNAKE_GRID_START_Y ; Substract 7 for the initial wall (sprites have offset of 1 pixel on y)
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
    sta temp_pointer		; store in low byte
    lda #0
    sta temp_pointer + 1	; store 0 into high byte

    asl temp_pointer		; Shift low byte left, overflow goes into Carry
    rol temp_pointer + 1	; Shift high byte left, Carry enters bit 0
    asl temp_pointer
    rol temp_pointer + 1	; x4
    asl temp_pointer
    rol temp_pointer + 1	; x8
    asl temp_pointer
    rol temp_pointer + 1	; x16
    asl temp_pointer
    rol temp_pointer + 1	; x32

	; Subtract row * 2 to get row * 30
    sec
    lda temp_pointer 
    sbc temp_variable 		; substract our row * 2
    sta temp_pointer 

    lda temp_pointer + 1
    sbc #0					; if previous substract went below 0 -> carry flag is 0 ->  substract with extra -1
    sta temp_pointer + 1

    ; Add column
    pla						; pop our collum
    clc
    adc temp_pointer	
    sta temp_pointer

    lda temp_pointer + 1
    adc #0					; if overflowed -> carry flag is 1 ->  addition with extra +1
    sta temp_pointer + 1

    ; return 16-bit index
    ldx temp_pointer		; low byte in x
    ldy temp_pointer + 1	; high byte in y
    rts

invalid_position:
    ldx #0
    ldy #0
    rts
.endproc

;*****************************************************************
; Handle the direction for each of the controls
;*****************************************************************
.segment "CODE"
.proc control_check
; Originally designed by Sacha
control_check_left:
	lda direction ; load direction into A
	and #PAD_R ; compare with the right side
	; if it is going right, we cannot handle the left function, snake can not backtrack.
	bne control_check_right
	 	lda gamepad
	 	and #PAD_L ; check if the button press was the left button
	 	beq control_check_right
			lda #PAD_L; we store our left button into new_direction
			sta new_direction;

control_check_right:
	lda direction
	and #PAD_L
	bne control_check_up
 		lda gamepad
 		and #PAD_R
 		beq control_check_up
			lda #PAD_R;
			sta new_direction;

control_check_up:
	lda direction
	and #PAD_D
	bne control_check_down
 		lda gamepad
 		and #PAD_U
 		beq control_check_down
			lda #PAD_U;
			sta new_direction;

control_check_down:
	lda direction
	and #PAD_U
	bne end_control_check
 		lda gamepad
 		and #PAD_D
 		beq end_control_check
			lda #PAD_D;
			sta new_direction;


end_control_check:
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
	sta temp_pointer
	lda #>snake_grid
	sta temp_pointer + 1

 	ldx #SNAKE_GRID_ROWS
 	field_loop:
 		lda #BACKGROUND_WALL_INDEX	; left wall
 		STA PPU_VRAM_IO

 		ldy #0
 		read_field_loop:
			lda (temp_pointer), y
			cmp #BACKGROUND_EMPTY_INDEX ;grass background
			bne :+ ; not an empty cell -> draw the grid value as it is
				; grass_tile needs the grid row and column: row = SNAKE_GRID_ROWS - rows left (X counts down)
				stx grid_row
				lda #SNAKE_GRID_ROWS
				sec
				sbc grid_row
				sta grid_row
				sty grid_column
				jsr grass_tile ; empty cell -> A = the grass tile of this cell (keeps X and Y)
			:
 			STA PPU_VRAM_IO

			; check continue loop
 			iny
			cpy #SNAKE_GRID_COLUMNS
 			bne read_field_loop

		; advance temp_pointer by 30
		clc
    	lda temp_pointer
    	adc #SNAKE_GRID_COLUMNS
    	sta temp_pointer
    	bcc :+
    	inc temp_pointer + 1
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
; ;*****************************************************************
; ; movement: it moves the snake according to the "direction" variable.
; ;*****************************************************************
.segment "CODE"
.proc movement
look_for_direction:
	lda direction
	cmp #PAD_L
	beq check_move_left
	cmp #PAD_R
	beq check_move_right
	cmp #PAD_U
	beq check_move_up
	cmp #PAD_D
	beq check_move_down


check_move_left:
	lda #HEAD_SPRITE_HORIZONTAL
	sta SNAKE_HEAD_SPRITE_TILE
	lda #%01000000
 	sta SNAKE_HEAD_SPRITE_ATTRIBUTE

	; direction is set to left:
	lda SNAKE_HEAD_SPRITE_X ; get current X
	sec ; set carry for a specific substraction ( A - M - inverse C)
	sbc #1 ; move the x pos 1 to the left
	sta SNAKE_HEAD_SPRITE_X ; store it into the head X

	jmp return

check_move_right:
	lda #HEAD_SPRITE_HORIZONTAL
	sta SNAKE_HEAD_SPRITE_TILE
	lda #%00000000
 	sta SNAKE_HEAD_SPRITE_ATTRIBUTE

	; direction is set to right:
	lda SNAKE_HEAD_SPRITE_X
	clc
	adc #1
	sta SNAKE_HEAD_SPRITE_X

	jmp return

check_move_up:
	lda #HEAD_SPRITE_VERTICAL
	sta SNAKE_HEAD_SPRITE_TILE
	lda #%00000000
 	sta SNAKE_HEAD_SPRITE_ATTRIBUTE

	lda SNAKE_HEAD_SPRITE_Y
	sec
	sbc #1
	sta SNAKE_HEAD_SPRITE_Y

	jmp return

check_move_down:
	lda #HEAD_SPRITE_VERTICAL
	sta SNAKE_HEAD_SPRITE_TILE
	lda #%10000000
 	sta SNAKE_HEAD_SPRITE_ATTRIBUTE

	lda SNAKE_HEAD_SPRITE_Y
	clc
	adc #1
	sta SNAKE_HEAD_SPRITE_Y

	jmp return

return:
 	rts
.endproc

;*****************************************************************
; The check used if the head fully entered a cell.
; if it has: this will let the tail read a new piece, let the head place a piece,
; redecide if the tail can move until next cell enter check and let the tail 
; remove the piece it has read.
;*****************************************************************

.segment "CODE"
.proc cell_entered

check_head_cell_enter:
	;Check if y pos is completely in cell
	lda SNAKE_HEAD_SPRITE_Y
	and #%00000111
	cmp #7
	bne return_cell_enter_check

	;Check if x pos is completely in cell
	lda SNAKE_HEAD_SPRITE_X
	and #%00000111
	cmp #0
	bne return_cell_enter_check

	lda can_spawn_fat
	cmp #1
	bne :+
		jsr fruit_eaten_extra_effects ; a subroutine for handling apple effects depending on the gamemode
	:

	jsr prepare_body_piece

	lda can_tail_move ;check if we can move the tail
	cmp #1
	beq :+
		lda #1; if not, we allow the tail to move next cell enter
		sta can_tail_move
		rts
	:
	jsr tail_read_body
	jsr tail_remove_body_piece
	

return_cell_enter_check:
	rts
.endproc

;*****************************************************************
; the code for placing a body piece
;*****************************************************************
.segment "CODE"
.proc prepare_body_piece
	lda new_direction
	cmp direction
	beq flatten_body_piece ; if the new and old direction are the same, we place a fat piece


	;store the new_direction into direction
	jsr corner_piece_placement ; we look for a corner piece and save it in A
	jmp add_general_piece

flatten_body_piece:
	lda #PAD_D ; first we check for both the up and down direction
	clc
	adc #PAD_U
	and direction ; if its neither up or down, we store a horizontal piece in A
	beq :+
		lda #BACKGROUND_BODY_VERTICAL ; else A gets a vertical piece
		jmp add_general_piece
	:
	lda #BACKGROUND_BODY_HORIZONTAL
	jmp add_general_piece

add_general_piece: ; REQUIRES A BODY PIECE STORED IN A -> general code used for placing the piece
	sta background_placement_idx ; whatever piece is in A, save it to this label
	lda new_direction ; save the new direction, and write it to the current direction
	sta direction
	rts
.endproc

;*****************************************************************
; We place the corner piece depending on both the snake's direction and the new direction
; this fills A up with a body piece. 
;*****************************************************************
.segment "CODE"
.proc corner_piece_placement

check_for_angle: ;we first check our past direction and branch accordingly
	lda direction
	cmp #PAD_U
	beq check_last_up
	cmp #PAD_D
	beq check_last_down
	cmp #PAD_L
	beq check_last_left
	cmp #PAD_R
	beq check_last_right
	jmp check_last_failed


check_last_up:
	;check conditions for last direction being up
	lda new_direction ; load direction
	cmp #PAD_L ; check if it is going left
	beq :+ ; if it is not going left, check the right side instead
	lda #BACKGROUND_BODY_DOWN_RIGHT ; save the DOWN-RIGHT body shape
	jmp return_corner_check ; Add the piece
	
	:
	cmp #PAD_R ; check this time with the right side 
	beq check_last_failed ; if not going right, note it as a failed body piece and place a wall
	lda #BACKGROUND_BODY_DOWN_LEFT ; save the DOWN-LEFT piece in a
	jmp return_corner_check ; add the piece


check_last_down:
	lda new_direction
	cmp #PAD_R
	beq :+ 
	lda #BACKGROUND_BODY_UP_LEFT
	jmp return_corner_check
	
	:
	cmp #PAD_L 
	beq check_last_failed 
	lda #BACKGROUND_BODY_UP_RIGHT
	jmp return_corner_check 


check_last_left:
	lda new_direction
	cmp #PAD_D
	beq :+
	lda #BACKGROUND_BODY_UP_RIGHT
	jmp return_corner_check
	
	:
	cmp #PAD_U
	beq check_last_failed 
	lda #BACKGROUND_BODY_DOWN_RIGHT
	jmp return_corner_check 


check_last_right:
	lda new_direction
	cmp #PAD_D 
	beq :+ 
	lda #BACKGROUND_BODY_UP_LEFT
	jmp return_corner_check
	
	:
	cmp #PAD_U
	beq check_last_failed 
	lda #BACKGROUND_BODY_DOWN_LEFT
	jmp return_corner_check 


check_last_failed:
	lda #BACKGROUND_WALL_INDEX
	jmp return_corner_check

return_corner_check:
	rts
.endproc

;*****************************************************************
; Let the tail read the body part to decide on a new direction
;*****************************************************************
.segment "CODE"
.proc tail_read_body
	;First we save the snake tail piece position in temp pointer to get the grid idx
	clc
    lda #<snake_grid
    adc current_tail_index
    sta temp_pointer
    lda #>snake_grid
    adc current_tail_index + 1
    sta temp_pointer + 1
	
	ldy #0
	lda (temp_pointer), y

	; store the grid value where the temp pointer is pointing at into y
	tay 

	tya ; store the grid cell value back in a for comparisons
	cmp #BACKGROUND_BODY_FAT_FIRST
	bcc :+ ; we compare with the first fat value, if it is less we skip this part
		ldx #0 
		stx can_tail_move ;we set the tail_move bool to  false

		lda gamemode
		cmp #GAMEMODE_TELEPORTATION
		beq teleport_direction_check
		cmp #GAMEMODE_WALL_TP
		beq teleport_direction_check

		tya
		sec
		sbc #6 ; we substract 6 from the body piece to fall back to the original body piece to getthe new direction out
		tay 
	:
	jmp general_direction_check

teleport_direction_check:
	jsr tail_remove_body_piece

	jsr handle_tail_teleport
	clc
    lda #<snake_grid
    adc current_tail_index
    sta temp_pointer
    lda #>snake_grid
    adc current_tail_index + 1
    sta temp_pointer + 1

	ldy #0
	lda (temp_pointer), y
	tay

	cmp #BACKGROUND_TELEPORT_EXIT_LEFT
	bne :+
		lda #PAD_L
		jmp check_tail_succes
	:
	cmp #BACKGROUND_TELEPORT_EXIT_RIGHT
	bne :+
		lda #PAD_R
		jmp check_tail_succes
	:
	cmp #BACKGROUND_TELEPORT_EXIT_UP
	bne :+
		lda #PAD_U
		jmp check_tail_succes
	:
	cmp #BACKGROUND_TELEPORT_EXIT_DOWN
	bne :+
		lda #PAD_D
		jmp check_tail_succes
	:
	jmp check_tail_failed
general_direction_check:
	; Here we check if the tail sees either a vertical, horizontal or an empty cell
	; in such cases we dont change the direction and let it simply continue
	cmp #BACKGROUND_BODY_HORIZONTAL
	beq check_tail_failed
	cmp #BACKGROUND_BODY_VERTICAL
	beq check_tail_failed
	cmp #BACKGROUND_EMPTY_INDEX
	beq check_tail_failed

	; Here we handle the checks for each direction, and then jump into the corresponding label.
	lda tail_direction
	cmp #PAD_U
	beq check_tail_up
	cmp #PAD_D
	beq check_tail_down
	cmp #PAD_L
	beq check_tail_left
	cmp #PAD_R
	beq check_tail_right
	jmp check_tail_failed


check_tail_up:
	; check conditions for last direction being up ->means the next body piece can either 
	; be DOWN-RIGHT or DOWN-LEFT, depending on the piece we will change the tail-dir accordingly
	tya ; load direction
	cmp #BACKGROUND_BODY_DOWN_RIGHT ; check if it is going left
	beq :+ ; if it is not going left, check the right side instead
	lda #PAD_L ; save the DOWN-RIGHT body shape
	jmp check_tail_succes ; Add the piece
	
	:
	cmp #BACKGROUND_BODY_DOWN_LEFT
	beq check_tail_failed ; if not the right side, a bug has happened and we keep the same direction
	lda #PAD_R
	jmp check_tail_succes


check_tail_down:
	tya
	cmp #BACKGROUND_BODY_UP_LEFT
	beq :+
	lda #PAD_R
	jmp check_tail_succes
	
	:
	cmp #BACKGROUND_BODY_UP_RIGHT
	beq check_tail_failed
	lda #PAD_L
	jmp check_tail_succes

check_tail_left:
	tya
	cmp #BACKGROUND_BODY_UP_RIGHT
	beq :+
	lda #PAD_D
	jmp check_tail_succes
	
	:
	cmp #BACKGROUND_BODY_DOWN_RIGHT
	beq check_tail_failed
	lda #PAD_U
	jmp check_tail_succes

check_tail_right:
	tya
	cmp #BACKGROUND_BODY_UP_LEFT
	beq :+
	lda #PAD_D
	jmp check_tail_succes
	
	:
	cmp #BACKGROUND_BODY_DOWN_LEFT
	beq check_tail_failed
	lda #PAD_U
	jmp check_tail_succes


check_tail_succes: ;the new direction, which was loaded into a, will now be stored into the tail direction
	sta tail_direction
	rts

check_tail_failed: ; this is used for a return on branches
	rts

.endproc

;*****************************************************************
; Move the tail by the tail_direction, this moves seperately from the head
; but with the same speed as the head.
;*****************************************************************

.segment "CODE"
.proc tail_movement

; first we check the direction and branch accordingly into a different label
lda tail_direction
cmp #PAD_L
beq move_tail_left
cmp #PAD_R
beq move_tail_right
cmp #PAD_U
beq move_tail_up
cmp #PAD_D
beq move_tail_down

rts ; no direction found

move_tail_left: ; if going left
	;first handle the sprite direction
	lda #TAIL_SPRITE_HORIZONTAL
	sta SNAKE_TAIL_SPRITE_TILE
	lda #%01000000
 	sta SNAKE_TAIL_SPRITE_ATTRIBUTE

	lda SNAKE_TAIL_SPRITE_X ;we load our current tail x position into a
	sec ; we set our carry for exact substraction
	sbc #1 ; we substract 1 from the x position -> going left
	sta SNAKE_TAIL_SPRITE_X ; we store our new position back
	rts


move_tail_right:
	lda #TAIL_SPRITE_HORIZONTAL
	sta SNAKE_TAIL_SPRITE_TILE
	lda #%00000000
 	sta SNAKE_TAIL_SPRITE_ATTRIBUTE

	lda SNAKE_TAIL_SPRITE_X
	clc
	adc #1
	sta SNAKE_TAIL_SPRITE_X
	rts


move_tail_up:
	lda #TAIL_SPRITE_VERTICAL
	sta SNAKE_TAIL_SPRITE_TILE
	lda #%00000000
 	sta SNAKE_TAIL_SPRITE_ATTRIBUTE

	lda SNAKE_TAIL_SPRITE_Y
	sec
	sbc #1
	sta SNAKE_TAIL_SPRITE_Y
	rts


move_tail_down:
	lda #TAIL_SPRITE_VERTICAL
	sta SNAKE_TAIL_SPRITE_TILE
	lda #%10000000
 	sta SNAKE_TAIL_SPRITE_ATTRIBUTE

	lda SNAKE_TAIL_SPRITE_Y
	clc
	adc #1
	sta SNAKE_TAIL_SPRITE_Y
	rts
.endproc


;*****************************************************************
; Apple 
;*****************************************************************
.segment "CODE"
; random: (0-255) in A ; 16-bit Galois Linear-Feedback Shift Register (LFSR)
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

; random_grid_position: random cell inside the grid, as sprite pixel position ; used by spawn_apple and grass_sprites_init
; Output: X = pixel X (column 0-29), A = pixel Y (row 0-25) ; Uses: A, X, Y (random overwrites Y)
.proc random_grid_position
random_column:
	jsr random
	and #%00011111 ; 0-31
	cmp #SNAKE_GRID_COLUMNS ; carry is set if column >= 30, outside the grid
	bcs random_column ; so try again with a new number
	asl ; x8 -> pixel offset of the column (max 29 * 8 = 232, fits in a byte)
	asl
	asl ; no clc needed: the column is < 32, so only 0 bits were shifted out -> carry is clear
	adc #SNAKE_GRID_START_X ; skip the left wall
	tax ; X = pixel X (random keeps X)

random_row:
	jsr random
	and #%00011111 ; 0-31
	cmp #SNAKE_GRID_ROWS ; carry is set if row >= 26, outside the grid
	bcs random_row ; so try again with a new number
	asl ; x8 -> pixel offset of the row
	asl
	asl ; (carry is clear, same as the column)
	adc #SNAKE_GRID_START_Y ; skip the top wall (includes the 1 pixel sprite Y offset)
	rts ; A = pixel Y
.endproc

; apple on a random empty cell inside the grid ; never on body piece / on snake head
; the fruit is stored in snake_grid as BACKGROUND_FRUIT_INDEX + drawn as background tile,
; the apple sprite is placed on top of it ; Uses: temp_pointer, temp_variable, grid_row, grid_column
.proc spawn_apple
	; set which sprite and which palette the apple uses
	lda #APPLE_TILE_INDEX
	sta APPLE_SPRITE_TILE ; set which index of sprite we are using
	lda #APPLE_ATTRIBUTES
	sta APPLE_SPRITE_ATTRIBUTE ; set attributes

random_column:
	jsr random_grid_position ; X = pixel X, A = pixel Y of a random cell
	stx APPLE_SPRITE_X ; set X
	sta APPLE_SPRITE_Y ; set Y

	; make sure we didn't spawn on top of the snake head
	jsr apple_overlap
	bcs random_column ; carry set -> it overlaps, so pick a new location

	; calculate the grid index of the apple and remember it
	ldx APPLE_SPRITE_X
	ldy APPLE_SPRITE_Y
	jsr calculate_grid_index ; X = index low byte, Y = index high byte
	stx current_fruit_index
	sty current_fruit_index + 1

	; make sure the cell in snake_grid is empty (no body piece)
	clc
	lda #<snake_grid ; temp_pointer = snake_grid + index
	adc current_fruit_index
	sta temp_pointer
	lda #>snake_grid
	adc current_fruit_index + 1
	sta temp_pointer + 1
	ldy #0 ; indirect address needs an offset even if 0
	lda (temp_pointer), y
	cmp #BACKGROUND_EMPTY_INDEX
	bne random_column ; cell is taken, pick a new location

	; spawn the fruit into the snake_grid
	lda #BACKGROUND_FRUIT_INDEX
	sta (temp_pointer), y

	; calculating the PPU address setting temp_pointer to fruit_index
	lda current_fruit_index
	sta temp_pointer
	lda current_fruit_index + 1
	sta temp_pointer + 1
	jsr calculate_grid_ppu_address

	; calling subroutine where our temp_pointer = ppu adress and a = tile index
	lda #BACKGROUND_FRUIT_INDEX
	jsr add_nmi_changed_tiles
	rts
.endproc

; remove_fruit: sets the cell at current_fruit_index back to empty, in snake_grid and on screen ;Uses: temp_pointer, temp_variable, grid_row, grid_column
.proc remove_fruit
	; empty the cell in the snake_grid
	clc
	lda #<snake_grid ; temp_pointer = snake_grid + index
	adc current_fruit_index
	sta temp_pointer
	lda #>snake_grid
	adc current_fruit_index + 1
	sta temp_pointer + 1
	lda #BACKGROUND_EMPTY_INDEX
	ldy #0
	sta (temp_pointer), y

	; calculating the PPU address setting temp_pointer to fruit_index
	lda current_fruit_index
	sta temp_pointer
	lda current_fruit_index + 1
	sta temp_pointer + 1
	jsr calculate_grid_ppu_address

	; on screen the empty cell gets its own grass tile back
	; (calculate_grid_ppu_address just set grid_row and grid_column, that's the input of grass_tile)
	jsr grass_tile ; A = grass tile of this cell (doesn't change temp_pointer)

	; calling subroutine where our temp_pointer = ppu adress and a = tile index
	jsr add_nmi_changed_tiles
	rts
.endproc

; apple_overlap: checks if the snake head overlaps the apple
; carry flag = 1 if they overlap, carry flag = 0 if they don't
.proc apple_overlap
	; check the distance on the X axis
	lda SNAKE_HEAD_SPRITE_X ; oam + 3 ; get head X
	sec
	sbc APPLE_SPRITE_X ; head X - apple X
	bcs :+ ; carry set means the result is positive
		; result is negative, so flip it to get the distance (two's complement)
		eor #$FF ; carry is 0 here, so adc #1 adds exactly 1
		adc #1
	:
	cmp #APPLE_SIZE ; carry = 1 if distance >= 8 -> not touching
	bcs no_overlap

	; check the distance on the Y axis
	lda SNAKE_HEAD_SPRITE_Y ; get head Y
	sec
	sbc APPLE_SPRITE_Y ; head Y - apple Y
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
		
		; let head spawn a fat piece
		lda #1
		sta can_spawn_fat

		; play SFX as we ate the apple
		ldx #SFX_EAT_APPLE_SOUND ; default
		jsr random
		and #%00000001
		beq :+
			ldx #SFX_SNAKE_HAPPY ; potential other sound
		:
		
		stx sfx_track
		jsr play_sfx

		jsr add_score ; picked up an apple -> add to score
		jsr remove_fruit ; clear the old fruit tile from the grid
		jsr spawn_apple ; place a new apple somewhere else
no_pickup:
	rts
.endproc
;*****************************************************************
; End of Apple by Kaat
;*****************************************************************
;*****************************************************************
; Grass decorations
;*****************************************************************
; grass_tile: gives back which background tile an empty cell shows on screen
; the field is split in blocks of 2 x 2 cells, each block rolls one random number (seeded with its block id):
;   bits 0-1 -> which of the 4 cells gets the decoration
;   bits 2-4 -> which tile: 0-4 = $10-$14, 5-7 = no decoration in this block
; Input:  grid_row, grid_column = grid row and column of the cell
; Output: A = tile index (BACKGROUND_EMPTY_INDEX / one of the grass decoration tiles)
.segment "CODE"
.proc grass_tile
	; save X and Y (random overwrites Y, background_init uses them as loop counters) and the game's seed
	txa
	pha
	tya
	pha
	lda rng_seed
	pha
	lda rng_seed + 1
	pha

	; block id = (row / 2) * 16 + column / 2, fits in one byte (max 12 * 16 + 14)
	lda grid_row
	and #%11111110 ; (row / 2) * 2
	asl ; * 8 -> (row / 2) * 16
	asl
	asl
	sta grass_tile_temp
	lda grid_column
	lsr ; column / 2
	ora grass_tile_temp

	; seed = block id eor grass_seed, the number random gives back follows the HIGH byte, so the id goes there
	eor grass_seed
	sta rng_seed + 1
	lda grass_seed + 1
	sta rng_seed

	; random only uses eor and shifts, so blocks next to each other would look alike (stripes),
	; adding the low byte into the high byte between 2 runs mixes it up
	jsr random
	clc
	lda rng_seed + 1
	adc rng_seed
	sta rng_seed + 1
	jsr random ; A = the random number of this block
	sta grass_tile_temp

	; which cell of the block is this: (row & 1) * 2 + (column & 1)
	lda grid_column
	lsr ; bit 0 of the column -> carry
	lda grid_row
	rol ; bit 0 of the row -> bit 1, carry -> bit 0
	eor grass_tile_temp
	and #%00000011 ; 0 if bits 0-1 of the random number point at this cell
	bne plain_grass

	lda grass_tile_temp
	lsr ; bits 2-4 -> 0-7
	lsr
	and #%00000111
	cmp #GRASS_TILE_COUNT
	bcs plain_grass ; 5-7 -> no decoration in this block
	adc #GRASS_TILE_FIRST ; carry is clear here, 0-4 -> $10-$14
	bne tile_picked ; always branches, A isn't 0
plain_grass:
	lda #BACKGROUND_EMPTY_INDEX
tile_picked:
	sta grass_tile_temp

	; put back the game's seed, Y and X (in the opposite order we pushed them)
	pla
	sta rng_seed + 1
	pla
	sta rng_seed
	pla
	tay
	pla
	tax
	lda grass_tile_temp ; A = the picked tile
	rts
.endproc

; grass_sprites_init: places the pink flower decoration sprites (sprite tiles $0B-$0F) on random cells
; random row + column, max GRASS_SPRITE_MAX_PER_ROW sprites on one row, ranmdom by apple
; called in setup and again by new_grass_layout when the game starts
; Uses: A, X, Y
.proc grass_sprites_init
	lda #0
	sta grass_sprite_offset ; start with sprite 0 (OAM offset 0)

sprite_loop:
	; random cell, same as the apple, but never more than GRASS_SPRITE_MAX_PER_ROW sprites on the same row
	jsr random_grid_position ; X = pixel X, A = pixel Y
	stx grass_sprite_x

	; check the Y of the already placed sprites in OAM, A keeps the Y we want to use
	ldy #GRASS_SPRITE_MAX_PER_ROW ; Y = how many sprites may still go on this row
	ldx grass_sprite_offset ; X = OAM offset of this sprite
count_row:
	dex ; - 4 -> OAM offset of the previous sprite
	dex
	dex
	dex
	bmi row_free ; went below 0 -> checked them all, the row is not full
	cmp GRASS_SPRITE_OAM, x
	bne count_row ; other row, skip it
	dey ; same row, 1 less place left
	bne count_row ; still room, check the rest
	beq sprite_loop ; (always branches) row is full, pick another cell
row_free:

	; fill in the sprite in OAM
	ldx grass_sprite_offset
	sta GRASS_SPRITE_OAM, x ; set Y
	lda grass_sprite_x
	sta GRASS_SPRITE_OAM + 3, x ; set X
	lda #GRASS_SPRITE_ATTRIBUTES
	sta GRASS_SPRITE_OAM + 2, x ; set attributes (palette sp2)

	; random tile out of the 5 decorations
random_tile:
	jsr random ; (keeps X)
	and #%00000111 ; 0-7
	cmp #GRASS_SPRITE_TILE_COUNT ; carry is set if >= 5
	bcs random_tile ; so try again, no clc needed: the carry is clear when we get past this
	adc #GRASS_SPRITE_FIRST_TILE ; 0-4 -> $0B-$0F
	sta GRASS_SPRITE_OAM + 1, x ; set which index of sprite we are using

	; next sprite: offset + 4
	txa ; (random keeps X, X is still the offset)
	adc #4 ; carry is still clear from the adc above
	sta grass_sprite_offset
	cmp #GRASS_SPRITE_COUNT * 4 ; all placed?
	bne sprite_loop
	rts
.endproc


; random ran every frame on the start screen, so how long the player waited decides the layout
.proc new_grass_layout
	; take the grass seed from the apple randomizer
	jsr random
	sta grass_seed
	jsr random
	sta grass_seed + 1

	jsr ppu_off ; writing the whole field needs rendering off (screen is black for a moment)
	jsr background_init ; redraw the field with the new grass_seed
	jmp grass_sprites_init ; new places for the pink sprites, its rts returns for us
	; rendering comes back on at the next NMI update
.endproc
;*****************************************************************
; Grass decorations by Kaat
;*****************************************************************

;*****************************************************************
; Code for spawning a cell in a random position -> heavily inspired by Kaat's apple spawning
; requires:
;	A -> cell to spawn
; returns:
;	random_cell_placement_idx	-> the placed cell
;	random_cell_index			-> position where the cell is placed
;	random_cell_x 				-> x position of the cell
;	random_cell_y 				-> y position of the cell
;*****************************************************************
.segment "CODE"
.proc cell_spawn_random_pos

store_variables:
	sta random_cell_placement_idx

random_cell_column:
	jsr random
	and #%00011111 ; 0-31
	cmp #SNAKE_GRID_COLUMNS ; carry is set if column >= 30, outside the grid
	bcs random_cell_column ; so try again with a new number
	asl ; x8 -> pixel offset of the column (max 29 * 8 = 232, fits in a byte)
	asl
	asl
	clc
	adc #SNAKE_GRID_START_X ; skip the left wall
	sta random_cell_x ; set X

random_cell_row:
	jsr random
	and #%00011111 ; 0-31
	cmp #SNAKE_GRID_ROWS ; carry is set if row >= 26, outside the grid
	bcs random_cell_row
	asl ; x8 -> pixel offset of the row
	asl
	asl
	clc
	adc #SNAKE_GRID_START_Y ; skip the top wall (includes the 1 pixel sprite Y offset)
	sta random_cell_y ; set Y

	; make sure we didn't spawn on top of the snake head
	jsr random_cell_overlap_check
	bcs random_cell_column ; carry set -> it overlaps, so pick a new location

place_cell:
	; calculate the grid index of the apple and remember it
	ldx random_cell_x
	ldy random_cell_y
	jsr calculate_grid_index ; X = index low byte, Y = index high byte
	stx random_cell_index
	sty random_cell_index + 1

	; make sure the cell in snake_grid is empty (no body piece)
	clc
	lda #<snake_grid ; temp_pointer = snake_grid + index
	adc random_cell_index
	sta temp_pointer
	lda #>snake_grid
	adc random_cell_index + 1
	sta temp_pointer + 1
	ldy #0 ; indirect address needs an offset even if 0
	lda (temp_pointer), y
	cmp #BACKGROUND_EMPTY_INDEX
	bne random_cell_column ; cell is taken, pick a new location

	; spawn the fruit into the snake_grid
	lda random_cell_placement_idx
	sta (temp_pointer), y

	; calculating the PPU address setting temp_pointer to fruit_index
	lda random_cell_index
	sta temp_pointer
	lda random_cell_index + 1
	sta temp_pointer + 1
	jsr calculate_grid_ppu_address

	; calling subroutine where our temp_pointer = ppu adress and a = tile index
	lda random_cell_placement_idx
	jsr add_nmi_changed_tiles
	rts



random_cell_overlap_check:
	; check the distance on the X axis
	lda SNAKE_HEAD_SPRITE_X ; oam + 3 ; get head X
	sec
	sbc random_cell_x ; head X - apple X
	bcs :+ ; carry set means the result is positive
		; result is negative, so flip it to get the distance (two's complement)
		eor #$FF ; carry is 0 here, so adc #1 adds exactly 1
		adc #1
	:
	cmp #APPLE_SIZE ; carry = 1 if distance >= 8 -> not touching
	bcs no_overlap

	; check the distance on the Y axis
	lda SNAKE_HEAD_SPRITE_Y ; get head Y
	sec
	sbc random_cell_y ; head Y - apple Y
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
;*****************************************************************
; code for spawning walls randomly upon eating fruit. Requires gamemode to be 1
;*****************************************************************
.segment "CODE"
.proc spawn_wall
	lda #SFX_WALL_SPAWN ; play sfx spawning a wall
	sta sfx_track
	jsr play_sfx

	lda #BACKGROUND_WALL_INDEX
	jsr cell_spawn_random_pos
	rts

.endproc
;*****************************************************************
; code for handling teleportation of the snake
;*****************************************************************
.segment "CODE"
.proc spawn_teleport_on_start
	lda gamestate
	cmp #STATE_START
	beq :+
		rts
	:
	lda gamemode
	cmp #GAMEMODE_TELEPORTATION
	bne :+
		jsr create_teleport_point
	:
	cmp #GAMEMODE_WALL_TP
	bne :+
		jsr create_teleport_point
	:
	rts
.endproc
.proc create_teleport_point ; this part allows the creation (changing positions) of the exit
	lda #BACKGROUND_TELEPORT_POINT 
	jsr cell_spawn_random_pos

	lda random_cell_x
	sta TELEPORT_POINT_X
	lda random_cell_y
	sta TELEPORT_POINT_Y
	rts

.endproc

.proc handle_tail_teleport

	ldx tail_teleport_byte_pos

	lda next_teleport_pos, x
	sta SNAKE_TAIL_SPRITE_X

	lda next_teleport_pos + 1, x
	sta SNAKE_TAIL_SPRITE_Y

	inx
	inx
	txa
	and #%1111
	tax
	stx tail_teleport_byte_pos

	ldx	SNAKE_TAIL_SPRITE_X
	ldy SNAKE_TAIL_SPRITE_Y


	jsr calculate_grid_index

	stx current_tail_index
	sty current_tail_index + 1
	rts
.endproc
.proc handle_head_teleport

	lda #SFX_SNAKE_TP
	sta sfx_track
	jsr play_sfx
	
	jsr head_spawn_body_piece
	lda #1
	sta can_spawn_teleport_exit
	sta can_spawn_fat

	ldx head_teleport_byte_pos

	lda TELEPORT_POINT_X
	sta next_teleport_pos, x
	sta SNAKE_HEAD_SPRITE_X
	sta temp_x

	lda TELEPORT_POINT_Y
	sta next_teleport_pos + 1, x
	sta SNAKE_HEAD_SPRITE_Y
	sta temp_y

	inx
	inx
	txa
	and #%1111
	tax
	stx head_teleport_byte_pos


	ldx SNAKE_HEAD_SPRITE_X
	ldy SNAKE_HEAD_SPRITE_Y

	jsr calculate_grid_index
	

	stx current_head_index
	sty current_head_index + 1

	jsr check_death
	rts
.endproc
;*****************************************************************
; Fruit eaten extra things
;*****************************************************************
.segment "CODE"
.proc fruit_eaten_extra_effects
check_gamemode_for_effect:
	lda gamemode
	cmp #GAMEMODE_WALL
	bne :+
		jsr spawn_wall
		rts
	:
	cmp #GAMEMODE_WALL_TP
	bne :+
		jsr handle_head_teleport
		jsr create_teleport_point
		jsr spawn_wall
		rts
	:
	cmp #GAMEMODE_TELEPORTATION
	bne :+
		jsr handle_head_teleport
		jsr create_teleport_point
		rts
	:
	rts
.endproc
;*****************************************************************
; code for checking current cell -> By Bas (except for death)
;*****************************************************************
.segment "CODE"
.proc check_death

check_x_out_of_borders: ;first check if the x pos is out of the borders
	lda SNAKE_HEAD_SPRITE_X ; get current X
	cmp #7 ; this corresponded with the border after repeated trial and error
	beq dead
	cmp #241 ; this corresponded with the border after repeated trial and error
	beq dead

check_y_out_of_borders: ;second check is for the y value being in/out of the borders 
	lda SNAKE_HEAD_SPRITE_Y ; get current Y
	cmp #6 ; this corresponded with the border after repeated trial and error
	beq dead
	cmp #208 ; this corresponded with the border after repeated trial and error
	beq dead

store_temp_ptr: ; save the current cell into temp pointer
	clc
    lda #<snake_grid
    adc current_head_index
    sta temp_pointer
    lda #>snake_grid
    adc current_head_index + 1
    sta temp_pointer + 1


check_cell: ; we then check and see what the current cell is
	ldy #0
	lda (temp_pointer), y
	cmp #BACKGROUND_TELEPORT_POINT ;if it is the background, we return early
	bne :+
		rts ; we return because we did not die.
	:
	cmp #BACKGROUND_EMPTY_INDEX ;if it is the background, we return early
	bne :+
		rts ; we return because we did not die.
	:
	cmp #BACKGROUND_FRUIT_INDEX ;if not the fruit, or an empty cell, the snake should die.
	bne dead
		rts;

dead:
	; the snake is dead if we reach this part
	
	jsr stop_bgm ; stop bgm

	lda #SFX_SNAKE_SAD ;play sfx for dying
	sta sfx_track
	jsr play_sfx

	lda #STATE_DEAD
	sta gamestate
	rts

.endproc

;*****************************************************************
; Start playing the BGM
;*****************************************************************
.segment "CODE"
.proc start_bgm
	; store potential useful x and y into stack, as famistudio will overwrite x and y
	tya
	pha
	txa
	pha

	lda #0 ; TODO load track nr into a 
	jsr famistudio_music_play ; jump subroutine to famistudio <- engine we included

	; restoring x and y to the state when they entered this function
	pla
	tax
	pla
	tay

	rts	
.endproc

;*****************************************************************
; Stops playing the BGM
;*****************************************************************
.segment "CODE"
.proc stop_bgm
    ; store X and Y
    tya
    pha
    txa
    pha

    jsr famistudio_music_stop

    ; restore X and Y
    pla
    tax
    pla
    tay

    rts
.endproc

;*****************************************************************
; Plays chosen SFX
; Input:  sfx_track = track number you want to use
;*****************************************************************
.proc play_sfx
	; store potential useful x and y into stack, as famistudio will overwrite x and y
	tya
	pha
	txa
	pha

	; setting up which channel we will play our SFX in with our own round-robin
	ldx #FAMISTUDIO_SFX_CH0 ; default loading channel 0

	lda sfx_current_channel ; loading our value of 0 or 1
	beq :+		
		ldx #FAMISTUDIO_SFX_CH1 ; if not 0 we play on channel 1
	:
	lda sfx_track ; load track nummer into a
	jsr famistudio_sfx_play ;jump subroutine to famistudio <- engine we included

	; updating channel we play in
	inc sfx_current_channel ; increasing sfx_channel
	lda sfx_current_channel
	and #%00000001 ; and, as we only have channel 0 and 1
	sta sfx_current_channel

	; restoring x and y to state when they entered this function
	pla
	tax
	pla
	tay

	rts	
.endproc

;
; Florian menu
;

.segment "CODE"
.proc init_start_screen
	lda PPU_STATUS ; reset address latch
  	lda #$28 ; set PPU address to $2800 (top left)
  	sta PPU_VRAM_ADDRESS
	lda #0
	sta PPU_VRAM_ADDRESS

; Fills the entire screen with empty tiles
	ldx #32 ; the number of tiles per column
	ldy #30 ; the number of rows
	
fill_row:
fill_column:
	lda #STARTSCREEN_EMPTY_TILE

	sta PPU_VRAM_IO
	dex
	bne fill_column
	ldx #32
	dey
	bne fill_row


	lda PPU_STATUS ; reset address latch
  	lda #$28 ; set PPU address to $2800 (top left)
  	sta PPU_VRAM_ADDRESS

	lda #START_LABEL_COL ;start writting from the column specified
	ldy #START_LABEL_ROW ;start writting from the row specified

	;Loops y times and increases the address by 32 to move to the next row
	loop_row:
		adc #32 ;Moves the address to the next row
		dey ;decrements y
		bne loop_row ;continues the loop until y is 0

	sta PPU_VRAM_ADDRESS ;sets the position to x (column) and y (row)

	ldx #0
	snakey_text_loop:
    	lda snakey_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp snakey_text_loop
	:

	;sets the current gamemode number, depending on the current gamemode
	jsr update_gamemode_label

	rts
.endproc

.segment "CODE"
.proc hide_all_sprites
	;Bit 5 of the sprite attributes "hides" them behind the background

	ldx #0
hide_sprites:

	inx ; jump over y pos
	inx ; jump over tile index
	lda oam, x ;store current attribute in a
	and #%11011111; make sure our bit 5 is empty
	ora #%00100000 ; adding bit 5 to 1
	sta oam, x ;storing new value
	inx ; skipping over x value
	inx ; skipping over x value
	bne hide_sprites ; breaks automatically when looping back to 0 as zero flag gets put to 0 and 256/4 = 64 

	rts
.endproc

.segment "CODE"
.proc show_all_sprites
	;Bit 5 of the sprite attributes "hides/shows" them behind the background

ldx #0
show_sprites:
	inx ; jump over y pos
	inx ; jump over tile index
	lda oam, x ; grab current attribute
	and #%11011111; make sure our bit 5 is empty
   	sta oam, x ;storing new value
	inx ; skippign over x value
	inx ; skipping over x value
	bne show_sprites ; breaks automatically when looping back to 0 as zero flag gets put to 0 and 256/4 = 64 

	rts
.endproc

.segment "CODE"
.proc update_gamemode_label
	lda #0
	sta gamemode_latch ;resets the gamemode latch

	;loads the offsets for the gamemode labels
	lda gamemode
	cmp #GAMEMODE_BASE ;checks if the current gamemode is base mode
	bne :+
		lda #6
		sta gamemode_label_col

	:	
	cmp #GAMEMODE_WALL ;checks if the current gamemode is wall mode
	bne :+
		lda #6
		sta gamemode_label_col

	:	
	cmp #GAMEMODE_TELEPORTATION ;checks if the current gamemode is tp mode
	bne :+
		lda #2
		sta gamemode_label_col 

	:	
	cmp #GAMEMODE_WALL_TP ;checks if the current gamemode is combined mode
	bne :+
		lda #6
		sta gamemode_label_col

	:


	;clears the entire gamemode label line
	lda PPU_STATUS ; reset address latch
  	lda #$29 ; set PPU address to $2900 (middle)
  	sta PPU_VRAM_ADDRESS
	lda #0
	ldy #GAMEMODE_LABEL_ROW

	;Loops y times and increases the address by 32 to move to the next row
	set_clear_row:
		adc #32 ;Moves the address to the next row
		dey ;decrements y
		bne set_clear_row ;continues the loop until y is 0

	sta PPU_VRAM_ADDRESS

	lda #STARTSCREEN_EMPTY_TILE
	ldx #32
	clear_gamemode_label:
		sta PPU_VRAM_IO ;fills the io with an empty tile
		dex ;decrements x
		bne clear_gamemode_label ;continues the loop until x is 0

	;Draws the GameModelabel
	lda PPU_STATUS ; reset address latch
  	lda #$29 ; set PPU address to $2900 (middle)
  	sta PPU_VRAM_ADDRESS
	
	lda gamemode_label_col ;start writting from the gamemode_label_col
	ldy #GAMEMODE_LABEL_ROW ;start writting from the GAMEMODE_LABEL_ROW

	;Loops y times and increases the address by 32 to move to the next row
	loop_row2:
		adc #32 ;Moves the address to the next row
		dey ;decrements y
		bne loop_row2 ;continues the loop until y is 0

	sta PPU_VRAM_ADDRESS ;sets the position to x (column) and y (row)

	ldx #0
	gamemode_text_loop:
    	lda gamemode_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp gamemode_text_loop
	:

	;draws the gamemode label
	lda gamemode

	cmp #0 ;checks if the current gamemode is base mode
	bne :+
		jsr draw_base_mode_label

	:

	cmp #1 ;checks if the current gamemode is wall mode
	bne :+
		jsr draw_wall_mode_label
	:

	cmp #2 ;checks if the current gamemode is tp mode
	bne :+
		jsr draw_tp_mode_label
	:

	cmp #3 ;checks if the current gamemode is combined mode
	bne :+
		jsr draw_combined_mode_label
	:

	rts
.endproc

.segment "CODE"
.proc draw_base_mode_label
	ldx #0
	base_text_loop:
    	lda normal_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp base_text_loop
	:

	lda #GREATER_THAN_SYMBOL ; loads in the sprite for ">"
		sta PPU_VRAM_IO

	rts
.endproc

.segment "CODE"
.proc draw_wall_mode_label
	lda #SMALLER_THAN_SYMBOL
	sta PPU_VRAM_IO

	ldx #0
	wall_text_loop:
    	lda wall_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp wall_text_loop
	:

	lda #GREATER_THAN_SYMBOL
	sta PPU_VRAM_IO

	rts
.endproc

.segment "CODE"
.proc draw_tp_mode_label
	lda #SMALLER_THAN_SYMBOL
	sta PPU_VRAM_IO

	ldx #0
	tp_text_loop:
    	lda teleportation_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp tp_text_loop
	:

	lda #GREATER_THAN_SYMBOL
	sta PPU_VRAM_IO

	rts
.endproc

.segment "CODE"
.proc draw_combined_mode_label
lda #SMALLER_THAN_SYMBOL
	sta PPU_VRAM_IO

	ldx #0
	combined_text_loop:
    	lda combined_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp combined_text_loop
	:

	rts
.endproc



.segment "CODE"
.proc draw_pause_screen
	lda PPU_STATUS ; reset address latch
  	lda #$28 ; set PPU address to $2800 (top left)
  	sta PPU_VRAM_ADDRESS

	lda #START_LABEL_COL - 1
	ldy #START_LABEL_ROW

	;Loops y times and increases the address by 32 to move to the next row
	loop_row_pause_screen:
		adc #32 ;Moves the address to the next row
		dey ;decrements y
		bne loop_row_pause_screen ;continues the loop until y is 0

	sta PPU_VRAM_ADDRESS ;sets the position to x (column) and y (row)

	ldx #0
	pause_text_loop:
    	lda pause_txt, x
    	beq :+
   		sta PPU_VRAM_IO
    	inx
    	jmp pause_text_loop
	:

	;Clean up the "Gamemode: " tag 

	;clears the entire gamemode label line
	lda PPU_STATUS ; reset address latch
  	lda #$29 ; set PPU address to $2900 (middle)
  	sta PPU_VRAM_ADDRESS
	lda #0
	ldy #GAMEMODE_LABEL_ROW

	;Loops y times and increases the address by 32 to move to the next row
	set_clear_row:
		adc #32 ;Moves the address to the next row
		dey ;decrements y
		bne set_clear_row ;continues the loop until y is 0

	sta PPU_VRAM_ADDRESS

	lda #STARTSCREEN_EMPTY_TILE
	ldx #32
	clear_gamemode_label:
		sta PPU_VRAM_IO ;fills the io with an empty tile
		dex ;decrements x
		bne clear_gamemode_label ;continues the loop until x is 0

	lda #0
	sta pause_screen_draw_latch ;ensures that the pause screen gets drawn only once
	rts
.endproc

.segment "CODE"
.proc draw_chair_snake
	ldx #8 ;sprite width
	ldy #8 ;sprite height

	lda PPU_STATUS ; reset address latch
  	lda #$2a ; set PPU address to $2A00 (lower half)
  	sta PPU_VRAM_ADDRESS
	lda #SNAKE_CHAIR_START_OFFSET
	sta PPU_VRAM_ADDRESS

	lda #SNAKE_CHAIR_BEGIN_TILE - 1 ;-1 because we adc insantly
	clc
loop_width:
	adc #1
	sta PPU_VRAM_IO
	sta snake_chair_current_tile
	dex
	bne loop_width
	ldx #24
	lda #STARTSCREEN_EMPTY_TILE
increase_vram_adr:
	sta PPU_VRAM_IO
	dex
	bne increase_vram_adr
	ldx #8
	lda snake_chair_current_tile
	adc #7 ;jumps 7 tiles to be at the next one next loop (8-1 because we instantly increase by 1)
	dey
	cpy #0
	bne loop_width

.endproc

.segment "CODE"
.proc scroll_to_secondary_namespace
;sets the scroll to the bottom namespace
	lda #239 ;set y Scroll
	sta scroll_offset_y ;store y scroll
	rts
.endproc

.segment "CODE"
.proc scroll_to_main_namespace
;sets the scroll to the top namespace
	lda #0
	sta scroll_offset_y
	rts
.endproc

.segment "CODE"
.proc check_screen_input
	lda gamestate
	;The player should only be able to change the screen under certain conditions 
	;e.g. The Start screen can only be switched to if the player dies or if he exits through the pause menu

	cmp #STATE_START ;Checks if the current screen state is the start screen
	beq handle_start_screen_input ;branches if the current screen is the start screen

	cmp #STATE_PLAYING
	beq handle_playing_screen_input

	cmp #STATE_PAUSED
	beq handle_pause_screen_input

	cmp #STATE_DEAD
	beq handle_dead_screen_input ;branches if the current game state is dead

	rts

handle_start_screen_input:
	lda gamepad
	cmp #PAD_START ;checks if the start button is pressed
	bne :+ 
		lda start_button_latch
		cmp #1
		beq :++ ;if the start button latch is still held down, skip switching to the game
			lda #1
			sta pause_screen_draw_latch ;draws the pause screen on the next nmi cycle
			jsr switch_to_game ;branches if the start button is pressed to switch to the game screen
	:
	lda #0
	sta start_button_latch ;start button not held down
	:

	;handles the current gamemode selection. Press left to decrease and right to increase
	lda gamepad
	cmp #PAD_L
	bne :+
		lda left_button_latch
		cmp #1
		beq :++
		jsr decrease_gamemode

		rts

	:
	lda #0
	sta left_button_latch ;left button is not held down
	: ;skip resetting the latch

	lda gamepad
	cmp #PAD_R
	bne :+
		lda right_button_latch
		cmp #1
		beq :++
		jsr increase_gamemode

		rts

	:
	lda #0
	sta right_button_latch ;right button is not held down (Or left one is held down)

	: ;skip resetting the latch
	rts

handle_playing_screen_input:
	lda gamepad
	cmp #PAD_SELECT ;checks if the select button is pressed
	beq switch_to_pause ;branches if the select button is pressed to switch to the pause screen
	lda #0
	sta select_button_latch
 ;	not buffered
	rts

handle_pause_screen_input:
	lda gamepad
	cmp #PAD_SELECT ;checks if the select button is pressed
	beq switch_to_game;branches if the select button is pressed to switch to the game screen
	lda #0
	sta select_button_latch
 ;	reset the screen buffer latch if the select button is not held down anymore

	lda gamepad
	cmp #PAD_START ;checks if the start button is pressed
	beq set_restart ;branches if the start button is pressed to restart the game
	rts

handle_dead_screen_input:
	lda gamepad
	cmp #PAD_SELECT
	beq set_restart
	rts

decrease_gamemode:
	lda gamemode ; loads in the gamemode
	cmp #0 ; compares the gamemode to 0 since 0 is the lower limit
		bne :+ ;jumps to the next unnamed label if not 0
	rts

	:
	dec gamemode ;decreases the gamemode
	lda #1
	sta gamemode_latch ;sets the gamemode latch to update the label

	lda #SFX_SNAKE_SELECT
	sta sfx_track
	jsr play_sfx

	lda #1
	sta left_button_latch ;sets the left button latch to allow one input at a time
	rts

increase_gamemode:
	lda gamemode
	cmp #GAMEMODE_AMOUNT - 1
		bne :+
	rts

	:
	inc gamemode
	lda #1
	sta gamemode_latch ;sets the gamemode latch to update the label

	lda #SFX_SNAKE_SELECT
	sta sfx_track
	jsr play_sfx

	lda #1
	sta right_button_latch ;sets the right button latch to allow one input at a time
	rts


switch_to_game:
	lda select_button_latch

	cmp #1
	beq :+ ;Branches if the screen buffer latch is = 1, so when select is being held
		jsr show_all_sprites
		jsr spawn_teleport_on_start
		lda #STATE_PLAYING
		sta gamestate ;stores the game screen state into the current screen state variable
		lda #2
		sta select_button_latch
	 ;	pause screen buffered in main loop
	:
	rts

switch_to_pause:
	lda select_button_latch

		cmp #2
	beq :+
		jsr hide_all_sprites
		jsr scroll_to_secondary_namespace
		lda #STATE_PAUSED
		sta gamestate
		lda #1
		sta select_button_latch
		lda #SFX_SNAKE_SELECT
		sta sfx_track
		jsr play_sfx
	
		:
	rts

set_restart:
	lda #1
	sta restart_variable
	rts
.endproc

.segment "CODE"
.proc test_nametable_palette_change
	lda PPU_STATUS ; reset address latch
  	lda #$2B
  	sta PPU_VRAM_ADDRESS
	lda #$C0
	sta PPU_VRAM_ADDRESS
	lda #%10101010
	ldx #64
loop_attribute_table:
	sta PPU_VRAM_IO
	dex
	cpx #0
	bne loop_attribute_table
	rts
.endproc


;*****************************************************************
; Our default palette table 16 entries for tiles and 16 entries for sprites
;*****************************************************************

.segment "RODATA"
default_palette:
.byte $0F,$09,$19,$28 ; bg0 dark green, green, yellow, 
.byte $0F,$15,$26,$37 ; bg1 purplepink, pink, off-white -> the score rows
.byte $09,$0F,$19,$28 ; bg2 base palette with black not being transparent
.byte $0F,$00,$10,$30 ; bg3 greyscale

.byte $0F,$0A,$1A,$29 ; sp0 green 
.byte $0F,$06,$19,$16 ; sp1 Red 
.byte $0F,$15,$26,$37 ; sp2 purplepink, pink, off-white -> the pink grass decoration sprites (same colours as bg1)
.byte $0F,$12,$22,$32 ; sp3 marine

; lookup table for grid rows -> faster computing
; word = 16bits
.segment "RODATA"
grid_row_ppu_addresses_LUT:	
    .word $2021 ; Row 0
    .word $2041 ; Row 1
    .word $2061 ; Row 2
    .word $2081 ; Row 3
    .word $20A1 ; Row 4
    .word $20C1 ; Row 5
    .word $20E1 ; Row 6
    .word $2101 ; Row 7
    .word $2121 ; Row 8
    .word $2141 ; Row 9
    .word $2161 ; Row 10
    .word $2181 ; Row 11
    .word $21A1 ; Row 12
    .word $21C1 ; Row 13
    .word $21E1 ; Row 14
    .word $2201 ; Row 15
    .word $2221 ; Row 16
    .word $2241 ; Row 17
    .word $2261 ; Row 18
    .word $2281 ; Row 19
    .word $22A1 ; Row 20
    .word $22C1 ; Row 21
    .word $22E1 ; Row 22
    .word $2301 ; Row 23
    .word $2321 ; Row 24
    .word $2341 ; Row 25

score_txt:
.byte 'S','C','O','R', 'E', ':', ' ', 0

snakey_txt:
.byte 'S','N','A','K', 'E', 'Y', 0

gamemode_txt:
.byte 'G','A','M','E', 'M', 'O', 'D', 'E', ':', ' ', 0

normal_txt:
.byte 'N','O','R','M', 'A', 'L',' ', 0

wall_txt:
.byte ' ','W','A','L','L',' ',  0

teleportation_txt:
.byte ' ','T','E','L','E','P','O','R','T','A','T','I','O','N',' ', 0

combined_txt:
.byte ' ','C','O','M','B','I','N','E','D', 0

pause_txt:
.byte ' ','P','A','U','S','E',' ', 0

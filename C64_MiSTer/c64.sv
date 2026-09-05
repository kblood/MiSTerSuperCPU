//============================================================================
//  C64 Top level for MiSTer
//  Copyright (C) 2017-2021 Sorgelig
//
//  Used DE2-35 Top level by Dar (darfpga@aol.fr)
//
//  FPGA64 is Copyrighted 2005-2008 by Peter Wendrich (pwsoft@syntiac.com)
//  http://www.syntiac.com/fpga64.html
//
//
//  This program is free software; you can redistribute it and/or modify it
//  under the terms of the GNU General Public License as published by the Free
//  Software Foundation; either version 2 of the License, or (at your option)
//  any later version.
//
//  This program is distributed in the hope that it will be useful, but WITHOUT
//  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
//  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
//  more details.
//
//  You should have received a copy of the GNU General Public License along
//  with this program; if not, write to the Free Software Foundation, Inc.,
//  51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
//============================================================================

`include "debug_pkg.svh"

module emu
(
	//Master input clock
	input         CLK_50M,

	//Async reset from top-level module.
	//Can be used as initial reset.
	input         RESET,

	//Must be passed to hps_io module
	inout  [48:0] HPS_BUS,

	//Base video clock. Usually equals to CLK_SYS.
	output        CLK_VIDEO,

	//Multiple resolutions are supported using different CE_PIXEL rates.
	//Must be based on CLK_VIDEO
	output        CE_PIXEL,

	//Video aspect ratio for HDMI. Most retro systems have ratio 4:3.
	//if VIDEO_ARX[12] or VIDEO_ARY[12] is set then [11:0] contains scaled size instead of aspect ratio.
	output [12:0] VIDEO_ARX,
	output [12:0] VIDEO_ARY,

	output  [7:0] VGA_R,
	output  [7:0] VGA_G,
	output  [7:0] VGA_B,
	output        VGA_HS,
	output        VGA_VS,
	output        VGA_DE,    // = ~(VBlank | HBlank)
	output        VGA_F1,
	output [1:0]  VGA_SL,
	output        VGA_SCALER, // Force VGA scaler
	output        VGA_DISABLE, // analog out is off

	input  [11:0] HDMI_WIDTH,
	input  [11:0] HDMI_HEIGHT,
	output        HDMI_FREEZE,
	output        HDMI_BLACKOUT,
	output        HDMI_BOB_DEINT,

`ifdef MISTER_FB
	// Use framebuffer in DDRAM
	// FB_FORMAT:
	//    [2:0] : 011=8bpp(palette) 100=16bpp 101=24bpp 110=32bpp
	//    [3]   : 0=16bits 565 1=16bits 1555
	//    [4]   : 0=RGB  1=BGR (for 16/24/32 modes)
	//
	// FB_STRIDE either 0 (rounded to 256 bytes) or multiple of pixel size (in bytes)
	output        FB_EN,
	output  [4:0] FB_FORMAT,
	output [11:0] FB_WIDTH,
	output [11:0] FB_HEIGHT,
	output [31:0] FB_BASE,
	output [13:0] FB_STRIDE,
	input         FB_VBL,
	input         FB_LL,
	output        FB_FORCE_BLANK,

`ifdef MISTER_FB_PALETTE
	// Palette control for 8bit modes.
	// Ignored for other video modes.
	output        FB_PAL_CLK,
	output  [7:0] FB_PAL_ADDR,
	output [23:0] FB_PAL_DOUT,
	input  [23:0] FB_PAL_DIN,
	output        FB_PAL_WR,
`endif
`endif

	output        LED_USER,  // 1 - ON, 0 - OFF.

	// b[1]: 0 - LED status is system status OR'd with b[0]
	//       1 - LED status is controled solely by b[0]
	// hint: supply 2'b00 to let the system control the LED.
	output  [1:0] LED_POWER,
	output  [1:0] LED_DISK,

	// I/O board button press simulation (active high)
	// b[1]: user button
	// b[0]: osd button
	output  [1:0] BUTTONS,

	input         CLK_AUDIO, // 24.576 MHz
	output [15:0] AUDIO_L,
	output [15:0] AUDIO_R,
	output        AUDIO_S,   // 1 - signed audio samples, 0 - unsigned
	output  [1:0] AUDIO_MIX, // 0 - no mix, 1 - 25%, 2 - 50%, 3 - 100% (mono)

	//ADC
	inout   [3:0] ADC_BUS,

	//SD-SPI
	output        SD_SCK,
	output        SD_MOSI,
	input         SD_MISO,
	output        SD_CS,
	input         SD_CD,

	//High latency DDR3 RAM interface
	//Use for non-critical time purposes
	output        DDRAM_CLK,
	input         DDRAM_BUSY,
	output  [7:0] DDRAM_BURSTCNT,
	output [28:0] DDRAM_ADDR,
	input  [63:0] DDRAM_DOUT,
	input         DDRAM_DOUT_READY,
	output        DDRAM_RD,
	output [63:0] DDRAM_DIN,
	output  [7:0] DDRAM_BE,
	output        DDRAM_WE,

	//SDRAM interface with lower latency
	output        SDRAM_CLK,
	output        SDRAM_CKE,
	output [12:0] SDRAM_A,
	output  [1:0] SDRAM_BA,
	inout  [15:0] SDRAM_DQ,
	output        SDRAM_DQML,
	output        SDRAM_DQMH,
	output        SDRAM_nCS,
	output        SDRAM_nCAS,
	output        SDRAM_nRAS,
	output        SDRAM_nWE,

`ifdef MISTER_DUAL_SDRAM
	//Secondary SDRAM
	//Set all output SDRAM_* signals to Z ASAP if SDRAM2_EN is 0
	input         SDRAM2_EN,
	output        SDRAM2_CLK,
	output [12:0] SDRAM2_A,
	output  [1:0] SDRAM2_BA,
	inout  [15:0] SDRAM2_DQ,
	output        SDRAM2_nCS,
	output        SDRAM2_nCAS,
	output        SDRAM2_nRAS,
	output        SDRAM2_nWE,
`endif

	input         UART_CTS,
	output        UART_RTS,
	input         UART_RXD,
	output        UART_TXD,
	output        UART_DTR,
	input         UART_DSR,

	// Open-drain User port.
	// 0 - D+/RX
	// 1 - D-/TX
	// 2..6 - USR2..USR6
	// Set USER_OUT to 1 to read from USER_IN.
	input   [6:0] USER_IN,
	output  [6:0] USER_OUT,

	input         OSD_STATUS
);

assign {DDRAM_CLK, DDRAM_BURSTCNT, DDRAM_ADDR, DDRAM_DIN, DDRAM_BE, DDRAM_RD, DDRAM_WE} = 0;
assign {SD_SCK, SD_MOSI, SD_CS} = 'Z;

assign LED_DISK   = 0;
assign LED_POWER  = 0;
assign LED_USER   = |drive_led | ioctl_download | ioctl_upload | ezfl_mod | tape_led | ~disk_ready;
assign BUTTONS    = 0;
assign VGA_DISABLE = 0;
assign VGA_SCALER = 0;
assign HDMI_BLACKOUT = 0;
assign HDMI_BOB_DEINT = 0;

// Status Bit Map:
//              Upper                          Lower
// 0         1         2         3          4         5         6
// 01234567890123456789012345678901 23456789012345678901234567890123
// 0123456789ABCDEFGHIJKLMNOPQRSTUV 0123456789ABCDEFGHIJKLMNOPQRSTUV
// XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
//
// 6     7         8         9         10        11        12
// 45678901234567890123456789012345 67890123456789012345678901234567
// XXXXXXXXXXXXXXXXXX

`include "build_id.v"
localparam CONF_STR = {
	"C64;UART9600:2400;",
	"H7S0,D64G64T64D81,Mount #8;",
	"H0S1,D64G64T64D81,Mount #9;",
	"O[77:76],Mount Write Protected,Off,#8,#9,#8 & #9;",
	"-;",
	"F1,PRGCRTREUTAP;",
	"hAdBR[61],Save cartridge;",
	"hAO[62],Autosave,Off,On;",
	"h3-;",
	"h3R[7],Tape Play/Pause;",
	"h3R[23],Tape Unload;",
	"h3O[11],Tape Sound,Off,On;",
	"-;",

	"P1,Audio & Video;", 
 	"P1O[2],Video Standard,PAL,NTSC;",
	"P1O[35:34],VIC-II,656x,856x,Early 856x;",
	"P1O[5:4],Aspect Ratio,Original,Full Screen,[ARC1],[ARC2];",
	"P1O[10:8],Scandoubler Fx,None,HQ2x-320,HQ2x-160,CRT 25%,CRT 50%,CRT 75%;",
	"d1P1O[32],Vertical Crop,No,Yes;",
	"P1O[31:30],Scale,Normal,V-Integer,Narrower HV-Integer,Wider HV-Integer;",
	"P1-;",
	"P1O[13],Left SID,6581,8580;",
	"P1O[16],Right SID,6581,8580;",
	"D4P1O[66:64],Left Filter,Default,Custom 1,Custom 2,Custom 3,Adjustable;",
	"D5P1O[69:67],Right Filter,Default,Custom 1,Custom 2,Custom 3,Adjustable;",
	"D4D8P1O[72:70],Left Fc Offset,0,1,2,3,4,5;",
	"D5D9P1O[75:73],Right Fc Offset,0,1,2,3,4,5;",
	"P1O[22:20],Right SID Port,Same,DE00,D420,D500,DF00;",
	"P1O[37],8580 Digifix,On,Off;",
	"P1FC7,FLT,Load Custom Filters;",
	"P1-;",
	"P1O[12],Sound Expander,Disabled,OPL2;",
	"P1O[41:40],DigiMax,Disabled,DE00,DF00;",
	"P1O[19:18],Stereo Mix,None,25%,50%,100%;",

	"P2,Hardware;", 
	"P2O[52],GeoRAM,Disabled,4MB;",
	"P2O[54:53],REU,Disabled,512KB,2MB (512KB wrap),16MB;",
	"P2-;",
	"P2O[25],External IEC,Disabled,Enabled;",
	"P2O[43],Expansion,Joysticks,RS232;",
	"P2O[51],RS232 mode,UP9600,VIC-1011;",
	"P2O[33],RS232 connection,Internal,External;",
	"P2O[36],Real-Time Clock,Auto,Disabled;",
	"P2O[45],CIA,6526,8521;",
	"P2-;",
	"P2O[27:26],Pot 1/2,Joy 1 Fire 2/3,Mouse,Paddles 1/2;",
	"P2O[29:28],Pot 3/4,Joy 2 Fire 2/3,Mouse,Paddles 3/4;",
	"P2-;",
	"P2O[60:59],Key modifier,L+R Shift,L Shift,R Shift;",
	"P2-;",
	"P2O[1],Release Keys on Reset,Yes,No;",
	"P2O[24],Clear RAM on Reset,Yes,No;",
	"P2O[50],Reset & Run PRG,Yes,No;",
	"P2O[42],Pause When OSD is Open,No,Yes;",
	"P2O[39],Tape Autoplay,Yes,No;",
	"P2O[38],Boot EasyFlash,Yes,No;",
	"P2-;",
	"P2FC8,ROM,System ROM C64+C1541 ;",
	"P2FC9,ROM,System ROM C1581     ;",
	"P2FC5,CRT,Boot Cartridge       ;",
	"P2-;",
	"P2O[15:14],System ROM,Loadable C64,Standard C64,C64GS,Japanese;",

	"P3,Drives;",
	"P3O[58:57],Enable Drive #8,If Mounted,Always,Never;",
	"P3O[56:55],Enable Drive #9,If Mounted,Always,Never;",
	"P3O[44],Parallel port,Enabled,Disabled;",
	"P3-;",
	"P3O[80:78],Drive RPM    (G64),300,301,302,305,310,295,298,299;",
	"P3O[81],Drive Wobble (G64),Off,On;",
	"P3-;",
	"P3R[6],Reset Disk Drives;",

	"-;",
	"O[3],Swap Joysticks,No,Yes;",
	"-;",
	"O[47:46],Turbo mode,Off,C128,Smart;",
	"d6O[49:48],Turbo speed,2x,3x,4x;",
	"-;",
	"O[82],SuperCPU (65C816),Off,On;",
	"O[83],Debug Overlay,Off,On;",
	"O[87],Debug UART,Off,On;",
	"-;",
	"R[0],Reset;",
	"R[17],Reset & Detach Cartridge;",
	"J,Fire 1,Fire 2,Fire 3,Paddle Btn,Mod1,Mod2;",
	"jn,A,B,Y,X|P,R,L;",
	"jp,A,B,Y,X|P,R,L;",
	"V,v",`BUILD_DATE
};

wire pll_locked;
wire clk_sys;
wire clk64;
wire clk48;

pll pll
(
	.refclk(CLK_50M),
	.outclk_0(clk48),
	.outclk_1(clk64),
	.outclk_2(clk_sys),
	.reconfig_to_pll(reconfig_to_pll),
	.reconfig_from_pll(reconfig_from_pll),
	.locked(pll_locked)
);

// CPU clock domain. F.3' enable attempt (2026-05-24, RBF md5
// bcde5e56) wedged with PC=$00:0000 / SP=$0100 / CY=0000 all stable.
// Root cause: the cpu_65c816 instance has clk=clk_cpu but
// enable=enableCpu_816 (a 1-clk_sys-wide pulse from the arbiter).
// At clk_cpu=clk64 the enable pulse spans 2 clk_cpu edges, so the
// CPU advances 2 internal states per "slot" — breaks instruction
// sequencing before the reset vector ever completes. The bridge's
// MCP CDC correctly handles data; what's still missing is enable
// CDC. Three fixes available for the next attempt:
//   (a) Tie cpu_65c816 enable='1' constant when at clk_cpu=clk64
//       and rely on bridge cpu_rdy_out to gate forward progress.
//   (b) Pulse-stretch enableCpu_816 to exactly 1 clk_cpu in clk_cpu
//       domain via a posedge-detect FSM in the bridge.
//   (c) Derive a fresh CPU enable from the bridge's ack arrival
//       (effectively (b) re-using the existing ack toggle).
// F.3' enable retry (2026-05-24, Path B): root cause was NOT a CPU
// enable CDC sync issue, it was clk_cpu>clk_sys MCP path skew --
// cpu_enable fired 1 clk_cpu BEFORE cpu_rdy went high, so P65C816's
// internal EN=RDY AND CE never asserted. Fixed by deriving cpu_enable
// inside the bridge on the SAME clk_cpu edge as cpu_rdy release.
// Validated at RATIO=1/2/3 in sim/scpu_async_bridge_tb/cpu_in_bridge_tb.vhd
// with real P65C816. fpga64_sid_iec.vhd:2649 now drives CPU enable from
// bridge.cpu_enable_out; bridge generics: BRIDGE_ACTIVE='1' +
// SAME_CLOCK_PASSTHROUGH='0' (EFF_BRIDGE_ACTIVE='1').
// See memory/project_f3_mcp_data_path_broken_on_hw_2026_05_24.md.
// v3 isolation (2026-05-24): clk_cpu=clk_sys to isolate clk domain
// crossing from Path B bridge code. If this boots clean to KERNAL READY,
// the v2 wedge at $48B6 is caused specifically by the async CDC, not
// Path B bridge code. Pair with SAME_CLOCK_PASSTHROUGH='1' in
// fpga64_sid_iec.vhd to fully bypass MCP FSM at same-clock.
// Milestone B (clk_cpu=clk64 + MCP bridge) — HW-FALSIFIED 2026-05-30, kept OFF.
// Sim (RATIO=2: handshake/RMW/CIA/IRQ + system boot + SuperRAM) all PASS, and a
// full build STA-"closed" (clk64 setup +2.41ns). BUT on silicon it BOOTS yet
// intermittently WEDGES under Lorenz scpu (3/3 post-reboot runs failed; the
// 32MHz control is clean). Root cause: scpu_async_bridge SUSTAINS cpu_enable_reg
// across consecutive clk_cpu edges in CPU_IDLE (F.3' v2, for multi-cycle ops),
// so the P65C816 advances on consecutive 64MHz edges — which INVALIDATES the
// `set_multicycle_path -setup 2 -to *P65C816:cpu|*` constraint in C64.sdc (that
// constraint is only valid when enable is the sparse arbiter pulse, i.e. in
// passthrough). STA therefore MASKED real setup violations on the CPU's deep
// internal combinational paths, which do NOT close at 64MHz single-cycle.
// => clk64 is not viable with this core under sustain-enable. Path forward:
// quantify true 64MHz CPU slack (rebuild w/o that multicycle), try clk_cpu=clk48,
// or pursue the demand arbiter (Milestone C) at clk32 instead. Leave at 0.
// Full case: docs/session_handoff.md + memory project_milestone_b_*.
localparam MILESTONE_B = 0;
wire clk_cpu = MILESTONE_B ? clk64 : clk_sys;

wire [63:0] reconfig_to_pll;
wire [63:0] reconfig_from_pll;
wire        cfg_waitrequest;
reg         cfg_write;
reg   [5:0] cfg_address;
reg  [31:0] cfg_data;

pll_cfg pll_cfg
(
	.mgmt_clk(CLK_50M),
	.mgmt_reset(0),
	.mgmt_waitrequest(cfg_waitrequest),
	.mgmt_read(0),
	.mgmt_readdata(),
	.mgmt_write(cfg_write),
	.mgmt_address(cfg_address),
	.mgmt_writedata(cfg_data),
	.reconfig_to_pll(reconfig_to_pll),
	.reconfig_from_pll(reconfig_from_pll)
);

always @(posedge CLK_50M) begin
	reg ntscd = 0, ntscd2 = 0;
	reg [2:0] state = 0;
	reg ntsc_r;

	ntscd <= ntsc;
	ntscd2 <= ntscd;

	cfg_write <= 0;
	if(ntscd2 == ntscd && ntscd2 != ntsc_r) begin
		state <= 1;
		ntsc_r <= ntscd2;
	end

	if(!cfg_waitrequest) begin
		if(state) state<=state+1'd1;
		case(state)
			1: begin
					cfg_address <= 0;
					cfg_data <= 0;
					cfg_write <= 1;
				end
				/*
			3: begin
					cfg_address <= 4;
					cfg_data <= ntsc_r ? 'h20504 : 'h404;
					cfg_write <= 1;
				end
				*/
			5: begin
					cfg_address <= 7;
					cfg_data <= ntsc_r ? 3357876127 : 1503512573;
					cfg_write <= 1;
				end
			7: begin
					cfg_address <= 2;
					cfg_data <= 0;
					cfg_write <= 1;
				end
		endcase
	end
end

reg reset_n;
reg reset_wait = 0;
always @(posedge clk_sys) begin
	integer reset_counter;
	reg old_download;
	reg do_erase = 1;

	reset_n <= !reset_counter;
	old_download <= ioctl_download;

	if (RESET | status[0] | status[17] | buttons[1] | !pll_locked) begin
		if(RESET) do_erase <= 1;
		reset_counter <= 100000;
	end
	else if(~old_download & ioctl_download & load_prg & ~status[50]) begin
		// Phase D step 2: SCPU mode needs a longer reset pulse so the P65C816
		// fully clears state and RAMTAS doesn't re-loop at $FD6E-FD86. Master
		// fork verified 100000-cycle reset is required for SCPU launcher PRGs
		// to auto-run cleanly. Vanilla mode keeps the original 255 — gated on
		// supercpu_enable so bit-identical vanilla behavior is preserved.
		do_erase <= 1;
		reset_wait <= 1;
		reset_counter <= supercpu_enable ? 100000 : 255;
	end
	else if (ioctl_download & (load_crt | load_rom)) begin
		do_erase <= 1;
		reset_counter <= 255;
	end
	else if ((ioctl_download || inj_meminit) & ~reset_wait);
	else if (erasing) force_erase <= 0;
	else if (!reset_counter) begin
		do_erase <= 0;
		if(reset_wait && c64_addr == 'hFFCF) reset_wait <= 0;
	end
	else begin
		reset_counter <= reset_counter - 1;
		if (reset_counter == 100 && (~status[24] | do_erase)) force_erase <= 1;
	end
end

wire [15:0] joyA,joyB,joyC,joyD;
wire [15:0] joy = joyA | joyB | joyC | joyD;

wire [127:0] status;
wire        forced_scandoubler;

wire        ioctl_wr;
wire        ioctl_rd;
wire [24:0] ioctl_addr;
wire  [7:0] ioctl_data;
wire  [7:0] ioctl_din;
wire  [7:0] ioctl_index;
wire        ioctl_download;
wire        ioctl_upload;
wire [31:0] ioctl_file_ext;

wire [31:0] sd_lba[2];
wire  [5:0] sd_blk_cnt[2];
wire  [1:0] sd_rd;
wire  [1:0] sd_wr;
wire  [1:0] sd_ack;
wire [13:0] sd_buff_addr;
wire  [7:0] sd_buff_dout;
wire  [7:0] sd_buff_din[2];
wire        sd_buff_wr;
wire  [1:0] img_mounted;
wire [31:0] img_size;
wire        img_readonly;

wire [24:0] ps2_mouse;
wire [10:0] ps2_key;
wire  [1:0] buttons;
wire [21:0] gamma_bus;

wire  [7:0] pd1,pd2,pd3,pd4;

wire [64:0] RTC;

hps_io #(.CONF_STR(CONF_STR), .VDNUM(2), .BLKSZ(1)) hps_io
(
	.clk_sys(clk_sys),
	.HPS_BUS(HPS_BUS),

	.joystick_0(joyA),
	.joystick_1(joyB),
	.joystick_2(joyC),
	.joystick_3(joyD),

	.paddle_0(pd1),
	.paddle_1(pd2),
	.paddle_2(pd3),
	.paddle_3(pd4),

	.status(status),
	.status_menumask({ezfl_mod || ezfl_save_en, cart_ezfl, ~status[69], ~status[66], status[58], |status[47:46], status[16], status[13], tap_loaded, 1'b0, |vcrop, status[56]}),
	.buttons(buttons),
	.forced_scandoubler(forced_scandoubler),
	.gamma_bus(gamma_bus),

	.sd_lba(sd_lba),
	.sd_blk_cnt(sd_blk_cnt),
	.sd_rd(sd_rd),
	.sd_wr(sd_wr),
	.sd_ack(sd_ack),

	.sd_buff_addr(sd_buff_addr),
	.sd_buff_dout(sd_buff_dout),
	.sd_buff_din(sd_buff_din),
	.sd_buff_wr(sd_buff_wr),
	.img_mounted(img_mounted),
	.img_size(img_size),
	.img_readonly(img_readonly),

	.ps2_key(ps2_key),
	.ps2_mouse(ps2_mouse),

	.RTC(RTC),

	.ioctl_download(ioctl_download),
	.ioctl_index(ioctl_index),
	.ioctl_file_ext(ioctl_file_ext),
	.ioctl_wr(ioctl_wr),
	.ioctl_addr(ioctl_addr),
	.ioctl_dout(ioctl_data),
	.ioctl_upload_req(ezfl_save),
	.ioctl_upload_index(ezfl_idx),
	.ioctl_upload(ioctl_upload),
	.ioctl_din(ioctl_din),
	.ioctl_rd(ioctl_rd),
	.ioctl_wait(ioctl_req_wr|ioctl_req_rd|reset_wait)
);

// MGL `<file index="1">` arrives with ioctl_index=1 regardless of file
// extension. Use ioctl_file_ext directly to discriminate PRG vs REU.
// hps_io guarantees FILE_INFO settles ioctl_file_ext before the first
// ioctl_wr pulse — so at byte 0 write (where REU_ADDR is set), this
// comb signal is reliable. NOT latched: a latch fires AT the first
// ioctl_wr edge, which makes the byte-0 write see the OLD latch value
// (race), causing the .reu file to be mis-routed as PRG.
wire reu_by_ext = (ioctl_file_ext == ".REU" || ioctl_file_ext == ".reu");

wire load_prg   = ioctl_index == 'h01 && !reu_by_ext;
wire load_crt   = ioctl_index == 'h41 || ioctl_index == 5;
wire load_reu   = ioctl_index == 'h81
               || (ioctl_index == 'h01 && reu_by_ext);
wire load_tap   = ioctl_index == 'hC1;
wire load_flt   = ioctl_index == 7;
wire load_rom   = ioctl_index == 8;
wire load_c1581 = ioctl_index == 9;

wire game;
wire exrom;
wire io_rom;
wire cart_ce;
wire cart_we;
wire nmi;
wire cart_oe;
wire IOF_rd;
wire  [7:0] cart_data;
wire  [7:0] cart_wrdata;
wire [24:0] cart_addr;
wire cart_mem_req;

cartridge cartridge
(
	.clk32(clk_sys),
	.reset_n(reset_n),

	.cart_loading(ioctl_download && load_crt),
	.cart_id(cart_attached ? cart_id : status[52] ? 8'd99 : 8'd255),
	.cart_exrom(cart_exrom),
	.cart_game(cart_game),
	.cart_bank_laddr(cart_bank_laddr),
	.cart_bank_size(cart_bank_size),
	.cart_bank_num(cart_bank_num),
	.cart_bank_type(cart_bank_type),
	.cart_bank_raddr(ioctl_load_addr),
	.cart_bank_wr(cart_hdr_wr),
	.cart_boot(~status[38]),

	.exrom(exrom),
	.game(game),

	.romL(romL),
	.romH(romH),
	.UMAXromH(UMAXromH),
	.IOE(IOE),
	.IOF(IOF),
	.mem_write(ram_we),
	.mem_ce(ram_ce),
	.mem_ce_out(cart_ce),
	.mem_write_out(cart_we),
	.mem_in(sdram_data_eff),
	.mem_out(cart_wrdata),
	.mem_addr(cart_addr),
	.mem_req(cart_mem_req),
	.mem_cycle(io_cycle),
	.IO_rom(io_rom),
	.IO_rd(cart_oe),
	.IO_data(cart_data),
	.addr_in(c64_addr),
	.data_in(c64_data_out),
	.data_out(c64_data_in),

	.freeze_key(freeze_key),
	.mod_key(mod_key),
	.nmi(nmi),
	.nmi_ack(nmi_ack)
);

wire ezfl_save = status[61] | (status[62] & OSD_STATUS & ezfl_mod);
reg  ezfl_mod = 0;
reg  ezfl_idx = 0;
reg  ezfl_save_en = 0;
always @(posedge clk_sys) begin
	reg save_old = 0;
	reg ext_old = 0;

	if(cart_mem_req) ezfl_mod <= 1;
	if(ioctl_download && load_crt) ezfl_mod <= 0;
	if(ioctl_upload) {ezfl_mod, ezfl_save_en} <= 0;
	
	save_old <= ezfl_save;
	if(~save_old & ezfl_save) ezfl_idx <= ~status[61];
	
	ext_old <= ext_crt;
	if(~ext_old & ext_crt) ezfl_save_en <= 1;
end

wire        dma_req;
wire        dma_cycle;
wire [15:0] dma_addr;
wire  [7:0] dma_dout;
wire  [7:0] dma_din;
wire        dma_we;
wire        ext_cycle;

wire [24:0] reu_ram_addr;
wire  [7:0] reu_ram_dout;
wire        reu_ram_we;

wire  [7:0] reu_dout;
wire        reu_irq;

wire        reu_oe  = IOF && reu_cfg;
wire  [1:0] reu_cfg = status[54:53];

// Live REU register snapshots fed to the debug overlay's cap_reu module.
wire  [7:0] reu_dbg_cmd;
wire [15:0] reu_dbg_addr_c64;
wire [23:0] reu_dbg_addr_ram;
wire [15:0] reu_dbg_length;
wire [15:0] reu_dbg_cmd_count;

reu reu
(
	.clk(clk_sys),
	.reset(~reset_n),
	.cfg(reu_cfg),

	.dma_req(dma_req),

	.dma_cycle(dma_cycle),
	.dma_addr(dma_addr),
	.dma_dout(dma_dout),
	.dma_din(dma_din),
	.dma_we(dma_we),

	.ram_cycle(ext_cycle),
	.ram_addr(reu_ram_addr),
	.ram_dout(reu_ram_dout),
	.ram_din(sdram_data),
	.ram_we(reu_ram_we),

	// Phase 1: iof_fall_pulse is a 1-cycle pulse at the end of a $DFxx
	// access. By that cycle iof_*_latched hold the LAST observed values
	// during the access window (for writes cpuWe=1 was captured, for
	// reads cpuWe=0). reu.v's internal edge detector sees a clean
	// rising edge on cpu_cs with cpu_we settled — no turbo-mode
	// write→read misclassification.
	.cpu_addr(iof_addr_latched),
	.cpu_dout(iof_dout_latched),
	.cpu_din(reu_dout),
	.cpu_we(iof_we_latched),
	.cpu_cs(iof_fall_pulse),

	.reg_cmd      (reu_dbg_cmd),
	.reg_addr_c64 (reu_dbg_addr_c64),
	.reg_addr_ram (reu_dbg_addr_ram),
	.reg_length   (reu_dbg_length),
	.reg_cmd_count(reu_dbg_cmd_count),

	.irq(reu_irq)
);

reg ext_cycle_d;
always @(posedge clk_sys) ext_cycle_d <= ext_cycle;
wire reu_ram_ce = ~ext_cycle_d & ext_cycle & dma_req;

// rearrange joystick contacts for c64
wire [6:0] joyA_int = joy[8] ? 7'd0 : {joyA[6:4], joyA[0], joyA[1], joyA[2], joyA[3]};
wire [6:0] joyB_int = joy[8] ? 7'd0 : {joyB[6:4], joyB[0], joyB[1], joyB[2], joyB[3]};
wire [6:0] joyC_c64 = joy[8] ? 7'd0 : {joyC[6:4], joyC[0], joyC[1], joyC[2], joyC[3]};
wire [6:0] joyD_c64 = joy[8] ? 7'd0 : {joyD[6:4], joyD[0], joyD[1], joyD[2], joyD[3]};

// swap joysticks if requested
wire [6:0] joyA_c64 = status[3] ? joyB_int : joyA_int;
wire [6:0] joyB_c64 = status[3] ? joyA_int : joyB_int;

wire [7:0] paddle_1 = status[3] ? pd3 : pd1;
wire [7:0] paddle_2 = status[3] ? pd4 : pd2;
wire [7:0] paddle_3 = status[3] ? pd1 : pd3;
wire [7:0] paddle_4 = status[3] ? pd2 : pd4;

wire       paddle_1_btn = ~joy[8] & (status[3] ? joyC[7] : joyA[7]);
wire       paddle_2_btn = ~joy[8] & (status[3] ? joyD[7] : joyB[7]);
wire       paddle_3_btn = ~joy[8] & (status[3] ? joyA[7] : joyC[7]);
wire       paddle_4_btn = ~joy[8] & (status[3] ? joyB[7] : joyD[7]);

wire [1:0] pd12_mode = status[27:26];
wire [1:0] pd34_mode = status[29:28];

reg [24:0] ioctl_load_addr;
reg        ioctl_req_wr;
reg        ioctl_req_rd;

reg [15:0] cart_id;
reg [15:0] cart_bank_laddr;
reg [15:0] cart_bank_size;
reg [15:0] cart_bank_num;
reg  [7:0] cart_bank_type;
reg  [7:0] cart_exrom;
reg  [7:0] cart_game;
reg        cart_attached = 0;
reg  [3:0] cart_hdr_cnt;
reg        cart_hdr_wr;
reg [31:0] cart_blk_len;

reg        force_erase;
reg        erasing;

reg        inj_meminit = 0;

wire       io_cycle;
reg        io_cycle_ce;
reg        io_cycle_we;
reg [24:0] io_cycle_addr;
reg  [7:0] io_cycle_data;

localparam TAP_ADDR = 25'h0200000;
localparam REU_ADDR = 25'h1000000;
localparam CRT_ADDR = 25'h0100000;

wire cart_ezfl = cart_attached && (cart_id == 32 || cart_id ==33);
reg ext_crt = 0;

always @(posedge clk_sys) begin
	reg  [4:0] erase_to;
	reg        old_download;
	reg        erase_cram;
	reg        io_cycleD;
	reg        old_st0 = 0;
	reg        old_meminit;
	reg [15:0] inj_end;
	reg  [7:0] inj_meminit_data;
	reg  [2:0] rd_cyc;
	reg        ioctl_rd_en;

	old_download <= ioctl_download;
	io_cycleD <= io_cycle;
	cart_hdr_wr <= 0;
	
	if (~io_cycle & io_cycleD) begin
		io_cycle_ce <= 1;
		io_cycle_we <= 0;
		io_cycle_addr <= tap_play_addr + TAP_ADDR;
		if (ioctl_req_wr) begin
			ioctl_req_wr <= 0;
			io_cycle_we <= 1;
			io_cycle_addr <= ioctl_load_addr;
			ioctl_load_addr <= ioctl_load_addr + 1'b1;
			if (erasing) io_cycle_data <= {8{ioctl_load_addr[6]}};
			else if (inj_meminit) io_cycle_data <= inj_meminit_data;
			else io_cycle_data <= ioctl_data;
		end

		if(ioctl_req_rd) begin
			io_cycle_addr <= ioctl_load_addr;
			ioctl_rd_en <= 1;
		end
	end
	
	if (io_cycle) {io_cycle_ce, io_cycle_we, ioctl_rd_en} <= 0;

	if (ioctl_rd) begin
		if(ioctl_addr == 0) ioctl_load_addr <= CRT_ADDR;
		ioctl_req_rd <= 1;
	end

	rd_cyc <= {rd_cyc[1:0], io_cycle & io_cycle_ce & ioctl_rd_en};
	if(rd_cyc[2]) begin
		ioctl_din <= sdram_data;
		ioctl_req_rd <= 0;
		ioctl_load_addr <= ioctl_load_addr + 1'b1;
	end


	if (ioctl_wr) begin
		if (load_prg) begin
			// PRG header
			// Load address low-byte
			if      (ioctl_addr == 0) begin ioctl_load_addr[7:0]  <= ioctl_data; inj_end[7:0]  <= ioctl_data; end
			// Load address high-byte
			else if (ioctl_addr == 1) begin ioctl_load_addr[15:8] <= ioctl_data; inj_end[15:8] <= ioctl_data; end
			else begin ioctl_req_wr <= 1; inj_end <= inj_end + 1'b1; end
		end

		if (load_crt) begin
			if (ioctl_addr == 0) begin
				ioctl_load_addr <= CRT_ADDR;
				cart_blk_len <= 0;
				cart_hdr_cnt <= 0;
			end 

			if (ioctl_addr == 8'h16) cart_id[15:8]   <= ioctl_data;
			if (ioctl_addr == 8'h17) cart_id[7:0]    <= ioctl_data;
			if (ioctl_addr == 8'h18) cart_exrom[7:0] <= ioctl_data;
			if (ioctl_addr == 8'h19) cart_game[7:0]  <= ioctl_data;

			if (ioctl_addr >= 8'h40) begin
				if (cart_blk_len == 0 & cart_hdr_cnt == 0) begin
					cart_hdr_cnt <= 1;
					if (ioctl_load_addr[12:0] != 0) begin
						// align to 8KB boundary
						ioctl_load_addr[12:0] <= 0;
						ioctl_load_addr[24:13] <= ioctl_load_addr[24:13] + 1'b1;
					end
				end else if (cart_hdr_cnt != 0) begin
					cart_hdr_cnt <= cart_hdr_cnt + 1'b1;
					if (cart_hdr_cnt == 4)  cart_blk_len[31:24]  <= ioctl_data;
					if (cart_hdr_cnt == 5)  cart_blk_len[23:16]  <= ioctl_data;
					if (cart_hdr_cnt == 6)  cart_blk_len[15:8]   <= ioctl_data;
					if (cart_hdr_cnt == 7)  cart_blk_len[7:0]    <= ioctl_data;
					if (cart_hdr_cnt == 8)  cart_blk_len         <= cart_blk_len - 8'h10;
					if (cart_hdr_cnt == 9)  cart_bank_type       <= ioctl_data;
					if (cart_hdr_cnt == 10) cart_bank_num[15:8]  <= ioctl_data;
					if (cart_hdr_cnt == 11) cart_bank_num[7:0]   <= ioctl_data;
					if (cart_hdr_cnt == 12) cart_bank_laddr[15:8]<= ioctl_data;
					if (cart_hdr_cnt == 13) cart_bank_laddr[7:0] <= ioctl_data;
					if (cart_hdr_cnt == 14) cart_bank_size[15:8] <= ioctl_data;
					if (cart_hdr_cnt == 15) cart_bank_size[7:0]  <= ioctl_data;
					if (cart_hdr_cnt == 15) cart_hdr_wr <= 1;
				end
				else begin
					cart_blk_len <= cart_blk_len - 1'b1;
					ioctl_req_wr <= 1;
				end
			end
		end
		
		if (load_tap) begin
			if (ioctl_addr == 0)  ioctl_load_addr <= TAP_ADDR;
			if (ioctl_addr == 12) tap_version <= ioctl_data[1:0];
			ioctl_req_wr <= 1;
		end

		if (load_reu) begin
			if (ioctl_addr == 0) ioctl_load_addr <= REU_ADDR;
			ioctl_req_wr <= 1;
		end
	end
	
	if (old_download != ioctl_download && load_crt) begin
		cart_attached <= old_download;
		erase_cram <= 1;
		ext_crt <= ioctl_download && (ioctl_file_ext == ".CRT");
	end 

	// meminit for RAM injection
	if (old_download != ioctl_download && load_prg && !inj_meminit) begin
		inj_meminit <= 1;
		ioctl_load_addr <= 0;
	end

	if (inj_meminit) begin
		if (!ioctl_req_wr) begin
			// check if done
			if (ioctl_load_addr == 'h100) begin
				inj_meminit <= 0;
			end
			else begin
				ioctl_req_wr <= 1;
				
				// Initialize BASIC pointers to simulate the BASIC LOAD command
				case(ioctl_load_addr)
					// TXT (2B-2C)
					// Set these two bytes to $01, $08 just as they would be on reset (the BASIC LOAD command does not alter these)
					'h2B: inj_meminit_data <= 'h01;
					'h2C: inj_meminit_data <= 'h08;

					// SAVE_START (AC-AD)
					// Set these two bytes to zero just as they would be on reset (the BASIC LOAD command does not alter these)
					'hAC, 'hAD: inj_meminit_data <= 'h00;
					
					// VAR (2D-2E), ARY (2F-30), STR (31-32), LOAD_END (AE-AF)
					// Set these just as they would be with the BASIC LOAD command (essentially they are all set to the load end address)
					'h2D, 'h2F, 'h31, 'hAE: inj_meminit_data <= inj_end[7:0];
					'h2E, 'h30, 'h32, 'hAF: inj_meminit_data <= inj_end[15:8];
					
					default: begin
						ioctl_req_wr <= 0;
						
						// advance the address
						ioctl_load_addr <= ioctl_load_addr + 1'b1;
					end
				endcase
			end
		end
	end

	old_meminit <= inj_meminit;
	start_strk  <= old_meminit & ~inj_meminit;
	
	old_st0 <= status[17];
	if (~old_st0 & status[17]) cart_attached <= 0;
	
	if (!erasing && force_erase) begin
		erasing <= 1;
		ioctl_load_addr <= 0;
	end

	if (erasing && !ioctl_req_wr) begin
		erase_to <= erase_to + 1'b1;
		if (&erase_to) begin
			if (ioctl_load_addr < ({erase_cram, 16'hFFFF}))
				ioctl_req_wr <= 1;
			else begin
				erasing <= 0;
				erase_cram <= 0;
			end
		end
	end
end

reg        start_strk = 0;
reg        reset_keys = 0;
reg [10:0] key = 0;
always @(posedge clk_sys) begin
	reg  [3:0] act = 0;
	reg        joy_finish = 0;
	reg [17:0] joy_last = 0;
	reg [17:0] joy_key;
	int        to;

	reset_keys <= 0;

	joy_key =(joy[9:8] == 3) ?
				(joy[0] ? 18'h005 : joy[1] ? 18'h006 : joy[2] ? 18'h004 : joy[3] ? 18'h00C  :
				 joy[4] ? 18'h003 : joy[5] ? 18'h00B : joy[6] ? 18'h083 : joy[7] ? 18'h00A  : 18'h0):
				(joy[9]) ?
				(joy[0] ? 18'h016 : joy[1] ? 18'h01E : joy[2] ? 18'h026 : joy[3] ? 18'h025  :
			    joy[4] ? 18'h02E : joy[5] ? 18'h045 : joy[6] ? 18'h035 : joy[7] ? 18'h031  : 18'h0):
				(joy[0] ? 18'h174 : joy[1] ? 18'h16B : joy[2] ? 18'h172 : joy[3] ? 18'h175  : 
				 joy[4] ? 18'h05A : joy[5] ? 18'h029 : joy[6] ? 18'h076 : joy[7] ? 18'h2276 : 18'h0);
	
	if(~reset_n) {joy_finish, act} <= 0;

	if(joy[9:8]) begin
		joy_finish <= 1;
		if(!joy[7:0] && joy_last) begin
			joy_last <= 0;
			reset_keys <= 1;
		end
		else if(!joy_last[8:0] && joy_key) begin
			to <= to + 1'd1;
			if(joy_last[17:9] != joy_key[17:9]) begin
				joy_last[17:9] <= joy_key[17:9];
				key <= joy_key[17:9];
				key[9] <= 1;
				key[10] <= ~key[10];
			end
			else if(to > 640000 && joy_last[8:0] != joy_key[8:0]) begin
				joy_last[8:0] <= joy_key[8:0];
				key <= joy_key[8:0];
				key[9] <= 1;
				key[10] <= ~key[10];
			end
		end
		else begin
			to <= 0;
		end
	end
	else if(joy_finish) begin
		joy_last   <= 0;
		key        <= 0;
		key[10]    <= ps2_key[10];
		joy_finish <= 0;
		reset_keys <= 1;
	end
	else if(act) begin
		to <= to + 1;
		if(to > 1280000) begin
			to <= 0;
			act <= act + 1'd1;
			case(act)
				// PS/2 scan codes
				 1: key <= 'h2d;  // R
				 3: key <= 'h3c;  // U
				 5: key <= 'h31;  // N
				 7: key <= 'h5a;  // <RETURN>
				 9: key <= 'h00;
				10: act <= 0;
			endcase
			key[9]  <= act[0];
			key[10] <= (act >= 9) ? ps2_key[10] : ~key[10];
		end
	end
	else begin
		to <= 0;
		key <= {ps2_key[10], ps2_key[9] & disk_ready, ps2_key[8:0]};
	end
	if(start_strk & ~status[50]) begin
		act <= 1;
		key <= 0;
	end
end

assign SDRAM_CKE  = 1;

wire [7:0] sdram_data;
wire sdram_ready;  // Layer 1 page-mode controller — ready output unused
                   // until Layer 2 bus-arbiter backpressure lands.
// Step 6 Phase 6a (2026-05-20): "dout_r is fresh" handshake from sdram_pm.
// Wired through to fpga64_sid_iec for the future RDY-handshake gate that
// replaces the busy_counter + cpu_cyc_s fixed timing.
wire sdram_data_valid;
// Milestone A Option (b) (2026-05-26): SCPU SuperRAM HIT gate for sdram_pm.
// Driven by fpga64_sid_iec's scpu_fast_path_o output. Force '0' when this
// SDRAM access is driven by io_cycle (cart traffic / IO bus) or ext_cycle
// (REU DMA) because those don't touch SuperRAM and should always take the
// MISS path with auto-precharge (== Build B behaviour).
wire scpu_fast_path;
// 2026-05-28: sdram_pm.v restored to LKG 18167a5 (pre-829ee06 Build B-only
// MISS-only path) to eliminate Bug A — the HIT path's A10 auto-precharge
// bug. LKG sdram_pm doesn't have a `fast_path` input, so the port is
// removed below. sdram_fast_path wire kept as a stub so fpga64_sid_iec's
// scpu_fast_path_o output still has a sink (driven '0' since unused).
// 2026-05-30: Build-1 turbo bisect (aafa4a4 Build-C controller + fast_path)
// HW-FALSIFIED — the Build-C controller alone (arbiter unchanged) corrupts
// the Doom REU->SuperRAM transfer (BRK $00:000A). Reverted to Build B stub.
// See docs/turbo_build1_controller_falsified.md.
wire sdram_fast_path = 1'b0;

// ============================================================================
// iter-31 (2026-06-14): AUTHORITATIVE bank-$00 (bottom-64KB) on-chip BRAM.
// The real CMD SuperCPU's FAST tier is the 128KB SRAM (banks $00/$01); we run
// bank $00 in slow SDRAM (4-apart cpu_cyc cadence). Doom spends 38.8% of CPU
// SDRAM accesses in bank $00 (measured by BANKFRAC_OBSERVER, build 20520ae5).
// This BRAM *is* the bottom 64KB (NOT a cache of SDRAM => no fill, no coherency
// race => OUTSIDE the 6-dead-lever setup-time death class). One BRAM serves CPU
// + VIC + REU because all three resolve bank $00 through the single sdram_pm
// port via cart_addr/sdram_data (time-multiplexed bus): see c64.sv read path
// cartridge.mem_in -> data_out -> c64_data_in -> fpga64.ramDin -> buslogic
// dataToCpu/dataToVic. Classifier = (eff SDRAM addr [24:16]==0): cart ROM and
// SuperRAM are bit24=1 / [24:20]=00001 (cartridge.v get_bank, reu.v {1,addr}).
// The bank $01->$00 mirror already routes to cart_addr (bottom 64KB) so the
// alias is automatic.
//
// STAGED (Codex go-staged, memory/project_bank00_bram_lever_sized_go.md):
//   BANK00_BRAM=1 STEP 2-5  : BRAM is the read SOURCE, SDRAM still read at
//     4-apart (no arbiter change => not the death class). C64 boot + VIC + Doom
//     render clean <=> BRAM byte-faithful (CPU AND VIC eat bram_q).
//   STEP 6 (future, gated)  : drop SDRAM ce for bank $00 + k=2 fast-fire with a
//     HARD bank00_bram_access vs sdram_access arbiter split (the only
//     death-class-adjacent change).
// Default 0 => RBF bit-identical to shipped 3698680a (Quartus folds it away).
localparam BANK00_BRAM = 1'b1;  // 2026-09-05: A/B RESTORED to ON -- 31st-pass HW test (2x
// wolf3d_freeze_pc_locate.py runs) with BANK00_BRAM/FASTFIRE both OFF reproduced the
// IDENTICAL bank00 $0AD7/$0AF2/$0B0B freeze loop, decisively falsifying the BRAM
// changeover (36a8d12c6a) as the Wolf3D bank-$28 freeze root cause. Reverting the lever
// gave zero compat benefit and only cost speed, so restored to shipped default. See
// project_wolf3d_postreu_bank28_freeze_regression.md 31st pass. Next lead: REU/SuperRAM
// SDRAM aliasing (30th pass / project_reu_superram_share_sdram.md), not this lever.

// Effective SDRAM-port mux (mirrors the sdram_pm .addr/.ce/.we/.din mux below)
// so the BRAM sees the same write/read stream as the SDRAM.
wire [24:0] sdram_eff_addr = io_cycle ? (cart_mem_req ? cart_addr   : io_cycle_addr ) : ext_cycle ? reu_ram_addr : scpu_sdram_addr;
wire        sdram_eff_ce   = io_cycle ? (cart_mem_req ? cart_ce     : io_cycle_ce   ) : ext_cycle ? reu_ram_ce   : cart_ce;
wire        sdram_eff_we   = io_cycle ? (cart_mem_req ? cart_we     : io_cycle_we   ) : ext_cycle ? reu_ram_we   : cart_we;
wire  [7:0] sdram_eff_din  = io_cycle ? (cart_mem_req ? cart_wrdata : io_cycle_data ) : ext_cycle ? reu_ram_dout : cart_wrdata;
wire        is_bank00      = (sdram_eff_addr[24:16] == 9'b0);

// SIMM-detect cap (iter-33c, 2026-06-16): make SCPU CPU reads of SuperRAM banks
// $F0-$FE return a non-echoing sentinel so a bank-walk RAM-size probe TERMINATES.
// WHY: SuperCPU-aware software (SynthMark64, likely GEOS et al.) sizes SuperRAM by
// writing a ramp to bank:$0400 of ascending banks and reading it back, counting
// banks-until-fail with a single-byte counter and NO upper bound. Our SuperRAM
// echoes ALL 256 banks => the counter wraps $FF->$00 => "0 KB (0 BANKS)". Real HW
// reserves high banks ($F0-$FF) for bootmap ROM (non-echoing), so the probe stops.
// Capping $F0-$FE => probe stops at $F0 => reports 240 banks / 15360 KB.
// SAFE: doom.reu banks $F0-$FE are entirely empty (verified) and Doom's data lives
// in $00-$EF + the loader table in $FF (NOT capped), so no validated title is
// affected. Only the CPU/cartridge read (sdram_data_eff) is gated; VIC uses raw
// sdram_data and never reads these banks. Latency-matched via is_capped_q like the
// bank-$00 BRAM override. Gate on the SCPU CPU access (not io/ext DMA) so the REU
// doom.reu load and the loader's REU-DMA table read in $FF are untouched.
localparam SIMM_CAP      = 1'b1;
localparam [7:0] CAP_LO  = 8'hF0;   // first capped bank (probe stops here -> 240 banks)
localparam [7:0] CAP_HI  = 8'hFE;   // last capped bank ($FF kept for Doom loader table)
wire is_capped = SIMM_CAP & ~io_cycle & ~ext_cycle & sdram_eff_addr[24]
               & (sdram_eff_addr[23:16] >= CAP_LO) & (sdram_eff_addr[23:16] <= CAP_HI);

// iter-31 step 6: fast-fire bank-$00 READS 2-apart (BRAM matched latency). Must be
// kept consistent with fpga64_sid_iec.vhd BANK00_FASTFIRE. Default matches that
// constant. When 0, the override uses the step-2 ce-gated b00_sel (RBF-equivalent to
// the HW-validated step-2 build 36a8d12).
localparam BANK00_FASTFIRE = 1'b1;  // 2026-09-05: A/B RESTORED to ON alongside BANK00_BRAM
// (see note above) -- the BRAM-off A/B test decisively falsified the BRAM changeover as
// the Wolf3D freeze cause, so both levers are back to their shipped (4c9cd300) state:
// native bank-$00 k=2 fast-fire. (Kicks-intro flicker A/B FALSIFIED cadence-as-cause:
// uniform 4-apart eb49592e flickers identically.)

(* ramstyle = "M10K" *) reg [7:0] bank00_mem [0:65535];
reg [7:0] bram_q;       // CONTINUOUS read of BRAM at the live bus address (1-clk64 lat)
reg       is_bank00_q;  // bank-$00-ness of the address bram_q reflects (FASTFIRE select)
reg       is_capped_q;  // SIMM-cap-ness of the in-flight read (latency-matched to sdram_data)
reg       b00_sel;      // step-2 ce-gated bank-$00 READ select (used when FASTFIRE=0)
always @(posedge clk64) begin
	// write port (both modes): authoritative bottom-64KB store.
	if (sdram_eff_ce & sdram_eff_we & is_bank00) bank00_mem[sdram_eff_addr[15:0]] <= sdram_eff_din;
	// CONTINUOUS read: bram_q tracks the bus address EVERY clk64, decoupled from ce.
	// REQUIRED for fast bank-$00 reads (they pulse no cpu_cyc => no ramCE => no ce to
	// capture on). Byte-equivalent to the step-2 ce-gated read at the consume edge in
	// the 4-apart cadence (the bus addr is stable >=1 clk64 before the consumer latches).
	// Write-forwarded: a same-cycle write to the tracked address is visible to the very
	// next read of it immediately (matches VICE/real-SRAM semantics — no RAW staleness).
	bram_q      <= (sdram_eff_ce & sdram_eff_we & is_bank00) ? sdram_eff_din
	                                                          : bank00_mem[sdram_eff_addr[15:0]];
	// This was captured UNCONDITIONALLY from whatever requester currently owns the
	// shared sdram_eff_* bus, with no exclusion for io_cycle/ext_cycle DMA and no
	// exclusion for writes. So a REU write to bank $00 (e.g. the REU-to-bank00-to-
	// SuperRAM load pattern) sets is_bank00_q for one cycle, and the immediately-
	// following CPU/VIC access - whatever it actually targets - wrongly gets bram_q's
	// stale pre-write byte via b00_override. Mirror the SIMM_CAP/is_capped precedent
	// below, which already excludes io_cycle/ext_cycle for exactly this reason ("gate
	// on the SCPU CPU access, not io/ext DMA, so REU DMA is untouched") - that
	// exclusion was never applied here. NOTE (2026-08-27): this closes a real hazard
	// (matches VICE/real-SRAM read-after-write semantics) but HW-testing proved it is
	// NOT the cause of the Wolf3D bank-$28 freeze (project_wolf3d_postreu_bank28_freeze_
	// regression.md, 12th pass) - that freeze persists unchanged with this fix applied.
	// Leading theory there is now a separate CPU/VIC cross-requester race on this same
	// shared bram_q register, not yet fixed.
	is_bank00_q <= is_bank00 & ~io_cycle & ~ext_cycle;
	is_capped_q <= is_capped;
	// step-2 ce-gated select (only consulted when BANK00_FASTFIRE=0). Same io/ext
	// exclusion applied here for consistency, even though FASTFIRE=1 is shipped and this
	// path is currently dead — keeps the fallback mode correct if ever re-enabled.
	if (sdram_eff_ce) b00_sel <= is_bank00 & ~sdram_eff_we & ~io_cycle & ~ext_cycle;
end

// Diagnostic (Wolf3D bank-28 freeze, 13th pass, 2026-08-27): does a bank-$00
// access from ONE requester class land inside the window where a DIFFERENT
// class's bank-$00 access is still "in flight" (issued but not necessarily
// consumed yet)? bram_q/is_bank00_q are SINGLE registers shared by every
// requester that can touch bank $00. Four classes, mutually exclusive per
// sdram_eff_ce pulse: IO/cart (io_cycle), REU-DMA-hijack (cpu_has_bus='1' AND
// dma_cycle='1' — REU FETCH/STASH hijacks the CPU's OWN bus position for one
// cycle, per fpga64_sid_iec.vhd dma_active, so it is NOT distinguishable from
// a genuine CPU access by cpu_has_bus alone), genuine CPU (cpu_has_bus='1'
// AND dma_cycle='0'), and VIC (cpu_has_bus='0', the only remaining case —
// ext_cycle's own REU-image SDRAM port never touches bank $00, its address
// always has bit24 set). Counts the OPPORTUNITY for the race only — does not
// touch the actual read/data path.
//
// HW RESULT (2026-08-27): RC:0000 for the entire duration of a full Wolf3D
// freeze repro (t=30s through t=240s, i.e. well before AND deep inside the
// freeze) and RC:0000 across a full clean Lorenz-scpu pass. The
// cross-requester bank-$00 race hypothesis is RULED OUT as the freeze
// mechanism. See project_wolf3d_postreu_bank28_freeze_regression.md
// (13th-pass section) for the next hypothesis.
wire       is_bank00_ce = sdram_eff_ce & is_bank00;
wire [1:0] req_class = io_cycle                  ? 2'd3   // IO/cart
                      : (cpu_has_bus & dma_cycle) ? 2'd2   // REU-DMA hijack (masquerades as CPU)
                      : cpu_has_bus                ? 2'd1  // genuine CPU
                      :                              2'd0; // VIC
reg        pend_valid;
reg  [1:0] pend_class;
reg  [3:0] pend_ctr;
reg [15:0] vic_race_hits;   // name kept for the already-wired dbg_pool field; now a general cross-requester-class bank00 collision count
always @(posedge clk64) begin
	if (is_bank00_ce) begin
		if (pend_valid & (req_class != pend_class)) vic_race_hits <= vic_race_hits + 16'd1;
		pend_valid <= 1'b1;
		pend_class <= req_class;
		pend_ctr   <= 4'd6;
	end else if (pend_ctr != 4'd0) begin
		pend_ctr <= pend_ctr - 4'd1;
		if (pend_ctr == 4'd1) pend_valid <= 1'b0;
	end
end

// Override the CPU/VIC/REU-C64 read byte for bank-$00 reads with the BRAM value.
// FASTFIRE: select on the continuous is_bank00_q (the fast read pulses no ce so b00_sel
// would never assert for it). 4-apart: step-2 ce-gated b00_sel. BRAM is authoritative so
// whenever the override picks bram_q the value is correct; non-bank-$00 reads pick
// sdram_data unchanged.
wire b00_override = BANK00_FASTFIRE ? is_bank00_q : b00_sel;
// SIMM-cap sentinel = $00 (NOT $FF). The $FF variant (build 4a7b171b) was HW-
// FALSIFIED: it regressed Doom — the doom_loader reads a high-bank byte and got
// $FF instead of the $00 that empty banks $F0-$FE actually hold after a fresh
// doom.reu load, computed a bad pointer, and wedged striding through bank $FF
// (control 41944346 reached Doom's bank-$2C engine; the $FF build did not).
// $00 makes the cap TRANSPARENT to any reader that expects the real (zero) content
// of the empty high banks, while still terminating a write-then-read RAM-size probe
// (SynthMark64 writes ramp Y, reads back $00 != Y at Y=1) -> still 240 banks.
wire [7:0] sdram_data_eff = is_capped_q              ? 8'h00
                          : (BANK00_BRAM & b00_override) ? bram_q
                          : sdram_data;

sdram_pm sdram
(
	.sd_addr(SDRAM_A),
	.sd_data(SDRAM_DQ),
	.sd_ba(SDRAM_BA),
	.sd_cs(SDRAM_nCS),
	.sd_we(SDRAM_nWE),
	.sd_ras(SDRAM_nRAS),
	.sd_cas(SDRAM_nCAS),
	.sd_clk(SDRAM_CLK),
	.sd_dqm({SDRAM_DQMH,SDRAM_DQML}),

	.clk(clk64),
	.init(~pll_locked),
	.refresh(refresh),
	// Phase D: when SCPU is reading/writing a non-bank-$00 address during a
	// CPU slot, override cart_addr with the SuperRAM address {1, bank, addr16}.
	// In vanilla mode (supercpu_enable=0) scpu_sdram_addr collapses to
	// cart_addr, so the mux is bit-identical to the original. ce/we/din still
	// flow through cartridge passthrough (cart_we = ram_we and cart_wrdata =
	// c64_data_out when no romL/romH override), so SCPU writes land at the
	// SuperRAM address and SCPU reads return sdram_data unchanged.
	.addr( sdram_eff_addr ),
	.ce  ( sdram_eff_ce   ),
	.we  ( sdram_eff_we   ),
	.din ( sdram_eff_din  ),
	.dout( sdram_data ),
	.ready( sdram_ready ),
	.data_valid( sdram_data_valid )
	// .fast_path removed 2026-05-28 — LKG sdram_pm.v has no fast_path port
);

// Phase D SuperRAM address mux. Combinational so the SCPU CPU cycle's address
// is presented to SDRAM the same clk32 the cart_ce edge fires (registering
// here introduces a 1-cycle latency that breaks LDA-long bank transitions —
// see master fork's project_sdram_timing_fix.md).
//
// Tier 3 bank $00/$01 mirror (v345, 2026-05-15): bank $01 in native mode
// routes to cart_addr (bank-$00 SDRAM region) instead of {1,$01,c64_addr}.
// Real CMD SuperCPU has 128KB SRAM accessed via two virtual bank numbers
// $00/$01; kickstart MVN-copies KERNAL/BASIC/CHARGEN shadows from EPROM
// bank $F8 into $01:$A000-$BFFF/$E000-$FFFF. With the mirror those bytes
// also appear at $00:$A000-$BFFF/$E000-$FFFF (RAM under ROM), which is
// what software expects when it reads bank $01 long pointers. Without the
// mirror, $01:* reads/writes hit a separate 64KB SuperRAM SDRAM region
// that kickstart never initialised, leaving Wolf3D's recompiler-generated
// $01:* long stores invisible to the bank-$00 read path.
// Gate on !supercpu_emul because emu-mode 6510 cannot emit non-$00 banks;
// retain `bank != $00` precedence so bank $00 keeps its cart_addr path
// (cartridge ROM overrides etc). Combinational like before — no new SDRAM
// timing edge.
wire bank01_mirror_to_00 = supercpu_enable && cpu_has_bus
                          && (supercpu_bank == 8'h01)
                          && !supercpu_emul;

// Phase 3 (2026-05-26) simm_detect_active REVERTED 2026-05-27 — bisecting
// Doom-MGL-autoload-inject regression (HEAD pristine fails to stream;
// aafa4a4-CLEAN streams). The simm_remap_bank intercept is the only
// structural change between aafa4a4 and HEAD; reverting to confirm or
// rule out before deeper inject-path investigation.
wire [24:0] scpu_sdram_addr =
    (supercpu_enable && cpu_has_bus
     && (supercpu_bank != 8'h00) && !bank01_mirror_to_00)
        ? {1'b1, supercpu_bank, c64_addr}
        : cart_addr;

wire  [7:0] c64_data_out;
wire  [7:0] c64_data_in;
wire [15:0] c64_addr;
wire        c64_pause;
wire        refresh;
wire        ram_ce;
wire        ram_we;
wire        nmi_ack;
wire        freeze_key;
wire        mod_key;

wire        IOE;
wire        IOF;
// Phase 1: IOF falling-edge pulse + latched cpu inputs for reu.v.
// See fpga64_sid_iec.vhd for rationale.
wire        iof_we_latched;
wire [15:0] iof_addr_latched;
wire  [7:0] iof_dout_latched;
wire        iof_fall_pulse;
wire        romL;
wire        romH;
wire        UMAXromH;

wire [17:0] audio_l,audio_r;
wire  [7:0] r,g,b;

wire        ntsc = status[2];

// SuperCPU: OSD-toggled. Default off so the C64 core boots vanilla 6510.
// When on, the P65C816 wrapper takes over (Phase A) and subsequent phases
// (B/C/D) layer the $D07x register block, kickstart ROM, and SuperRAM.
wire        supercpu_enable = status[82];
wire  [7:0] supercpu_bank;     // bank byte (A23-A16) from 65C816; $00 in 6510 mode
wire        supercpu_emul;     // '1' = emulation mode (or 6510 active)
wire        cpu_has_bus;       // '1' during CYCLE_CPU0..CPUF (Phase D mux gate)

// Layered debug overlay port hops out of fpga64_sid_iec.
wire  [8:0] scpu_dbg_raster;
wire  [7:0] scpu_dbg_d018;
wire  [7:0] scpu_dbg_d016;
wire  [7:0] scpu_dbg_dd00;
wire  [7:0] scpu_dbg_d011;
wire [23:0] scpu_dbg_cpu_pc;
wire  [7:0] scpu_dbg_p;
wire  [7:0] scpu_dbg_dbr;
wire [23:0] scpu_dbg_dd00_pc;
wire  [7:0] scpu_dbg_dd00_count;
wire [23:0] scpu_dbg_dd00_pc_v0;
wire [23:0] scpu_dbg_dd00_pc_v1;
wire [23:0] scpu_dbg_dd00_pc_v2;
wire [23:0] scpu_dbg_dd00_pc_v3;
wire  [7:0] scpu_dbg_dd00_cnt_v0;
wire  [7:0] scpu_dbg_dd00_cnt_v1;
wire  [7:0] scpu_dbg_dd00_cnt_v2;
wire  [7:0] scpu_dbg_dd00_cnt_v3;
wire [23:0] scpu_dbg_d018_last_pc;
wire  [7:0] scpu_dbg_d018_count;
wire [23:0] scpu_dbg_d018_bad_pc;
wire  [7:0] scpu_dbg_d018_bad_count;
wire  [7:0] scpu_dbg_d018_bad_value;
wire [23:0] scpu_dbg_trace_pc0;
wire [23:0] scpu_dbg_trace_pc1;
wire [23:0] scpu_dbg_trace_pc2;
wire [23:0] scpu_dbg_trace_pc3;
wire  [7:0] scpu_dbg_trace_op0;
wire  [7:0] scpu_dbg_trace_op1;
wire  [7:0] scpu_dbg_trace_op2;
wire  [7:0] scpu_dbg_trace_op3;
wire        scpu_dbg_trace_frozen;
wire [23:0] scpu_dbg_trace_pc4;
wire [23:0] scpu_dbg_trace_pc5;
wire  [7:0] scpu_dbg_trace_op4;
wire  [7:0] scpu_dbg_trace_op5;
wire [23:0] scpu_dbg_scr_write_pc;
wire  [7:0] scpu_dbg_scr_write_count;
wire [23:0] scpu_dbg_trace_pc6;
wire [23:0] scpu_dbg_trace_pc7;
wire  [7:0] scpu_dbg_trace_op6;
wire  [7:0] scpu_dbg_trace_op7;
wire [15:0] scpu_dbg_scr_write_jsr_a;
wire [15:0] scpu_dbg_scr_write_jsr_b;
// v254: JSR ring (lower-16-bit PCs of last 4 JSR/JSL fetches)
wire [15:0] scpu_dbg_jsr_pc_t0;
wire [15:0] scpu_dbg_jsr_pc_t1;
wire [15:0] scpu_dbg_jsr_pc_t2;
wire [15:0] scpu_dbg_jsr_pc_t3;
// v255: JMP-indirect target ring + IRQ vector + IO port
wire [15:0] scpu_dbg_jmp_tgt_t0;
wire [15:0] scpu_dbg_jmp_tgt_t1;
wire [15:0] scpu_dbg_jmp_tgt_t2;
wire [15:0] scpu_dbg_jmp_tgt_t3;
wire  [7:0] scpu_dbg_mem_0314;
wire  [7:0] scpu_dbg_mem_0315;
wire  [7:0] scpu_dbg_mem_00;
wire  [7:0] scpu_dbg_mem_01;
wire [23:0] scpu_dbg_op_count;
wire  [7:0] scpu_dbg_cur_op;
wire  [7:0] scpu_dbg_wloop_lda_lo;
wire  [7:0] scpu_dbg_wloop_lda_hi;
wire  [7:0] scpu_dbg_wloop_sbc_lo;
wire  [7:0] scpu_dbg_wloop_sbc_hi;
wire  [7:0] scpu_dbg_wloop_ldx_lo;
wire  [7:0] scpu_dbg_wloop_ldx_hi;
wire  [7:0] scpu_dbg_wloop_val_2906;
wire  [7:0] scpu_dbg_wloop_val_4903;
wire  [7:0] scpu_dbg_wloop_val_f634;
wire  [7:0] scpu_dbg_wloop_sta1_lo;
wire  [7:0] scpu_dbg_wloop_sta1_hi;
wire  [7:0] scpu_dbg_wloop_sta2_lo;
wire  [7:0] scpu_dbg_wloop_sta2_hi;
wire  [7:0] scpu_dbg_wloop_sta3_lo;
wire  [7:0] scpu_dbg_wloop_sta3_hi;
wire  [7:0] scpu_dbg_wloop_inc_lo;
wire  [7:0] scpu_dbg_wloop_inc_hi;
wire  [7:0] scpu_dbg_wloop_lda1_lo;
wire  [7:0] scpu_dbg_wloop_lda1_hi;
wire  [7:0] scpu_dbg_wloop_lda2_lo;
wire  [7:0] scpu_dbg_wloop_lda2_hi;
wire  [7:0] scpu_dbg_wloop_adc_lo;
wire  [7:0] scpu_dbg_wloop_adc_hi;
wire  [7:0] scpu_dbg_wloop_rb0;
wire  [7:0] scpu_dbg_wloop_rb1;
wire  [7:0] scpu_dbg_wloop_rb2;
wire  [7:0] scpu_dbg_wloop_rb3;
wire  [7:0] scpu_dbg_wloop_rb4;
wire  [7:0] scpu_dbg_wloop_rb5;
wire  [7:0] scpu_dbg_wloop_rb6;
wire  [7:0] scpu_dbg_wloop_rb7;
wire  [7:0] scpu_dbg_wloop_rb8;
wire  [7:0] scpu_dbg_wloop_rb9;
wire  [7:0] scpu_dbg_wloop_rb10;
wire  [7:0] scpu_dbg_wloop_rb11;
wire  [7:0] scpu_dbg_wloop_rb12;
wire  [7:0] scpu_dbg_wloop_w2906_cnt;
wire  [7:0] scpu_dbg_wloop_w2906_val;
wire  [7:0] scpu_dbg_wloop_rb13;
wire  [7:0] scpu_dbg_wloop_rb14;
wire  [7:0] scpu_dbg_wloop_rb15;
wire  [7:0] scpu_dbg_wloop_rb16;
wire  [7:0] scpu_dbg_wloop_rb17;
wire  [7:0] scpu_dbg_wloop_rb18;
wire  [7:0] scpu_dbg_wloop_rb19;
wire  [7:0] scpu_dbg_wloop_rb20;
wire  [7:0] scpu_dbg_wloop_rb21;
wire  [7:0] scpu_dbg_wloop_rb22;
wire  [7:0] scpu_dbg_wloop_rb23;
wire  [7:0] scpu_dbg_wloop_rb24;
wire  [7:0] scpu_dbg_wloop_rb25;
wire  [7:0] scpu_dbg_wloop_rb26;
wire  [7:0] scpu_dbg_wloop_rb27;
wire  [7:0] scpu_dbg_wloop_rb28;
wire  [7:0] scpu_dbg_wloop_rb29;
wire  [7:0] scpu_dbg_wloop_rb30;
wire  [7:0] scpu_dbg_wloop_rb31;
wire  [7:0] scpu_dbg_wloop_rb32;
wire  [7:0] scpu_dbg_wloop_rb33;
wire  [7:0] scpu_dbg_wloop_rb34;
wire  [7:0] scpu_dbg_wloop_rb35;
wire  [7:0] scpu_dbg_wloop_rb36;
wire  [7:0] scpu_dbg_wloop_d292e;
wire  [7:0] scpu_dbg_wloop_d2930;
wire  [7:0] scpu_dbg_wloop_w292e_cnt;
wire  [7:0] scpu_dbg_wloop_w292e_val;
wire  [7:0] scpu_dbg_wloop_w2930_cnt;
wire  [7:0] scpu_dbg_wloop_w2930_val;
wire [23:0] scpu_dbg_wloop_w292e_pc;
wire [23:0] scpu_dbg_wloop_w2930_pc;
wire  [7:0] scpu_dbg_wloop_wb0;
wire  [7:0] scpu_dbg_wloop_wb1;
wire  [7:0] scpu_dbg_wloop_wb2;
wire  [7:0] scpu_dbg_wloop_wb3;
wire  [7:0] scpu_dbg_wloop_wb4;
wire  [7:0] scpu_dbg_wloop_wb5;
wire  [7:0] scpu_dbg_wloop_wb6;
wire  [7:0] scpu_dbg_wloop_wb7;
wire  [7:0] scpu_dbg_wloop_wb8;
wire  [7:0] scpu_dbg_wloop_wb9;
wire  [7:0] scpu_dbg_wloop_wb10;
wire  [7:0] scpu_dbg_wloop_wb11;
wire  [7:0] scpu_dbg_wloop_wb12;
wire  [7:0] scpu_dbg_wloop_wb13;
wire  [7:0] scpu_dbg_wloop_wb14;
wire  [7:0] scpu_dbg_wloop_wb15;
wire  [7:0] scpu_dbg_wloop_wb16;
wire  [7:0] scpu_dbg_wloop_wb17;
wire  [7:0] scpu_dbg_wloop_wb18;
wire  [7:0] scpu_dbg_wloop_wb19;
wire  [7:0] scpu_dbg_wloop_wb20;
wire  [7:0] scpu_dbg_wloop_wb21;
wire  [7:0] scpu_dbg_wloop_wb22;
wire  [7:0] scpu_dbg_wloop_wb23;
wire  [7:0] scpu_dbg_wloop_wb24;
wire  [7:0] scpu_dbg_wloop_wb25;
wire  [7:0] scpu_dbg_wloop_wb26;
wire  [7:0] scpu_dbg_wloop_wb27;
wire  [7:0] scpu_dbg_wloop_wb28;
wire  [7:0] scpu_dbg_wloop_wb29;
wire  [7:0] scpu_dbg_wloop_wb30;
wire  [7:0] scpu_dbg_wloop_wb31;
wire  [7:0] scpu_dbg_wloop_wb32;
wire  [7:0] scpu_dbg_wloop_wb33;
wire  [7:0] scpu_dbg_s89_cnt;
wire  [7:0] scpu_dbg_s89_addr0_lo;
wire  [7:0] scpu_dbg_s89_addr0_hi;
wire  [7:0] scpu_dbg_s89_val0;
wire  [7:0] scpu_dbg_s89_pc0_lo;
wire  [7:0] scpu_dbg_s89_pc0_hi;
wire  [7:0] scpu_dbg_s89_pc0_bk;
wire  [7:0] scpu_dbg_s89_addrL_lo;
wire  [7:0] scpu_dbg_s89_addrL_hi;
wire  [7:0] scpu_dbg_s89_valL;
wire  [7:0] scpu_dbg_s80005c_cnt;
wire  [7:0] scpu_dbg_s80005c_p0;
wire  [7:0] scpu_dbg_s80005c_pc1_lo;
wire  [7:0] scpu_dbg_s80005c_pc1_hi;
wire  [7:0] scpu_dbg_s80005c_pc2_lo;
wire  [7:0] scpu_dbg_s80005c_pc2_hi;
wire  [7:0] scpu_dbg_s0800_cnt;
wire  [7:0] scpu_dbg_s0800_val;
wire  [7:0] scpu_dbg_s0800_pc_lo;
wire  [7:0] scpu_dbg_s0800_pc_hi;
wire  [7:0] scpu_dbg_s0800_pc_bk;
wire  [7:0] scpu_dbg_s0800r_e0v;
wire  [7:0] scpu_dbg_s0800r_e0p;
wire  [7:0] scpu_dbg_s0800r_e1v;
wire  [7:0] scpu_dbg_s0800r_e1p;
wire  [7:0] scpu_dbg_s0800r_e2v;
wire  [7:0] scpu_dbg_s0800r_e2p;
wire  [7:0] scpu_dbg_s0800r_e3v;
wire  [7:0] scpu_dbg_s0800r_e3p;
wire  [7:0] scpu_dbg_s28da_cnt;
wire  [7:0] scpu_dbg_s28da_val;
wire  [7:0] scpu_dbg_s28da_pc_lo;
wire  [7:0] scpu_dbg_s28da_pc_hi;
wire  [7:0] scpu_dbg_s28da_pc_bk;
wire  [7:0] scpu_dbg_s390f_cnt;
wire  [7:0] scpu_dbg_s390f_val;
wire  [7:0] scpu_dbg_s390f_pc_lo;
wire  [7:0] scpu_dbg_s390f_pc_hi;
wire  [7:0] scpu_dbg_s390f_pc_bk;
wire  [7:0] scpu_dbg_s3527_cnt;
wire  [7:0] scpu_dbg_s3527_val;
wire  [7:0] scpu_dbg_s3527_pc_lo;
wire  [7:0] scpu_dbg_s3527_pc_hi;
wire  [7:0] scpu_dbg_s3527_pc_bk;
wire        scpu_dbg_scpu_iclr;
wire [15:0] scpu_dbg_irq_vec_count;
wire  [7:0] scpu_dbg_min_p;
wire [15:0] scpu_dbg_rti_count;
wire [15:0] scpu_dbg_nmi_vec_count;
wire [15:0] scpu_dbg_call_depth;
wire [3:0] scpu_dbg_call_depth_maxabs;
wire [15:0] scpu_dbg_vecfetch_addr;
wire [7:0] scpu_dbg_jmlvec_hi;
wire [7:0] scpu_dbg_jmlvec_bank;
wire [7:0] scpu_dbg_last_07b9;
wire [15:0] scpu_dbg_d019_wr_count;
wire [15:0] scpu_dbg_dc0d_rd_count;
wire [15:0] scpu_dbg_irq_fall_count;
wire [15:0] scpu_dbg_irq_cia1_fall_count;
wire  [4:0] scpu_dbg_cia1_imr;
wire  [7:0] scpu_dbg_cia1_cra;
// mb-probe-003: CIA1 Timer A + ICR internal taps
wire [15:0] scpu_dbg_cia1_timer_a;
wire [15:0] scpu_dbg_cia1_timer_a_latch;
wire  [4:0] scpu_dbg_cia1_icr;
wire  [4:0] scpu_dbg_cia2_imr;
wire  [7:0] scpu_dbg_cia2_cra;
wire  [7:0] scpu_dbg_cia2_pra;
wire  [7:0] scpu_dbg_cia2_prb;
wire  [7:0] scpu_dbg_cia2_ddra;
wire  [7:0] scpu_dbg_cia2_ddrb;
wire        scpu_dbg_irq_vic_lvl;
wire        scpu_dbg_irq_cia1_lvl;
wire        scpu_dbg_irq_n_lvl;
wire        scpu_dbg_irq_ext_lvl;
wire  [7:0] scpu_dbg_d019_last_val;
// v234: $D019 read-side + $D01A write-side probes
wire  [7:0] scpu_dbg_d019_last_read;
wire  [3:0] scpu_dbg_d019_seen_bits;
wire  [7:0] scpu_dbg_d01a_last_val;
// v235: sprite-control register write probes
wire  [7:0] scpu_dbg_d015_last_val;
wire [23:0] scpu_dbg_d015_last_pc;
wire  [7:0] scpu_dbg_d015_wr_count;
wire  [7:0] scpu_dbg_d017_last_val;
wire  [7:0] scpu_dbg_d01b_last_val;
wire  [7:0] scpu_dbg_d01c_last_val;
wire  [7:0] scpu_dbg_d01d_last_val;
// v236 sprite-position probe wires
wire  [7:0] scpu_dbg_d000_last_val;
wire  [7:0] scpu_dbg_d001_last_val;
wire [23:0] scpu_dbg_d001_last_pc;

wire  [7:0] scpu_dbg_d002_last_val;
wire  [7:0] scpu_dbg_d003_last_val;
wire  [7:0] scpu_dbg_d010_last_val;
// v238 I-flag edge probes (sampled at opcode_fetch only)
wire [23:0] scpu_dbg_p_set_pc;
wire [23:0] scpu_dbg_p_clr_pc;
wire [15:0] scpu_dbg_p_set_count;
wire [15:0] scpu_dbg_p_clr_count;
wire  [7:0] scpu_dbg_p_opfetch_min;
// v239 IRQ vector + stub + KERNAL-indirect + cpuIO snapshot
wire  [7:0] scpu_dbg_vec_lo;
wire  [7:0] scpu_dbg_vec_hi;
wire  [7:0] scpu_dbg_mem_314;
wire  [7:0] scpu_dbg_mem_315;
wire  [7:0] scpu_dbg_mem_62;
wire  [7:0] scpu_dbg_mem_63;
wire  [7:0] scpu_dbg_mem_64;
wire  [2:0] scpu_dbg_io_at_vec;
// v240 extended stub bytes + RTI PC
wire  [7:0] scpu_dbg_mem_65;
wire  [7:0] scpu_dbg_mem_66;
wire  [7:0] scpu_dbg_mem_67;
wire  [7:0] scpu_dbg_mem_68;
wire  [7:0] scpu_dbg_mem_69;
wire  [7:0] scpu_dbg_mem_6A;
wire  [7:0] scpu_dbg_mem_6B;
// v242: stub continuation $006C..$0073
wire  [7:0] scpu_dbg_mem_6C;
wire  [7:0] scpu_dbg_mem_6D;
wire  [7:0] scpu_dbg_mem_6E;
wire  [7:0] scpu_dbg_mem_6F;
wire  [7:0] scpu_dbg_mem_70;
wire  [7:0] scpu_dbg_mem_71;
wire  [7:0] scpu_dbg_mem_72;
wire  [7:0] scpu_dbg_mem_73;
// v243: extension + dispatch-target PC
wire  [7:0] scpu_dbg_mem_74;
wire  [7:0] scpu_dbg_mem_75;
wire  [7:0] scpu_dbg_mem_76;
wire  [7:0] scpu_dbg_mem_77;
wire  [7:0] scpu_dbg_mem_78;
wire [23:0] scpu_dbg_disp_target_pc;
// v244: dispatcher bytes + FLI verify + PC trace ring + write-PC
wire  [7:0] scpu_dbg_mem_3380, scpu_dbg_mem_3381, scpu_dbg_mem_3382, scpu_dbg_mem_3383;
wire  [7:0] scpu_dbg_mem_3384, scpu_dbg_mem_3385, scpu_dbg_mem_3386, scpu_dbg_mem_3387;
wire  [7:0] scpu_dbg_mem_3388, scpu_dbg_mem_3389, scpu_dbg_mem_338A, scpu_dbg_mem_338B;
wire  [7:0] scpu_dbg_mem_338C, scpu_dbg_mem_338D, scpu_dbg_mem_338E, scpu_dbg_mem_338F;
wire  [7:0] scpu_dbg_mem_9F09, scpu_dbg_mem_9F0A, scpu_dbg_mem_9F0B, scpu_dbg_mem_9F0C;
wire  [7:0] scpu_dbg_mem_9F0D, scpu_dbg_mem_9F0E, scpu_dbg_mem_9F0F, scpu_dbg_mem_9F10;
wire  [7:0] scpu_dbg_mem_9F11, scpu_dbg_mem_9F12, scpu_dbg_mem_9F13, scpu_dbg_mem_9F14;
wire  [7:0] scpu_dbg_mem_9F15, scpu_dbg_mem_9F16, scpu_dbg_mem_9F17, scpu_dbg_mem_9F18;
wire [23:0] scpu_dbg_disp2_target_pc;
wire [23:0] scpu_dbg_pc33_t0, scpu_dbg_pc33_t1, scpu_dbg_pc33_t2, scpu_dbg_pc33_t3;
wire [23:0] scpu_dbg_wr70_pc, scpu_dbg_wr71_pc;
wire [23:0] scpu_dbg_rti_pc;
// v241 RTI snapshot ring (2 PCs leading up to RTI)
wire [23:0] scpu_dbg_rti_h1;
wire [23:0] scpu_dbg_rti_h2;
// v245 dispatcher disasm $335D..$336C, $3300..$3307, $3100..$3107 + write values
wire  [7:0] scpu_dbg_mem_335D, scpu_dbg_mem_335E, scpu_dbg_mem_335F, scpu_dbg_mem_3360;
wire  [7:0] scpu_dbg_mem_3361, scpu_dbg_mem_3362, scpu_dbg_mem_3363, scpu_dbg_mem_3364;
wire  [7:0] scpu_dbg_mem_3365, scpu_dbg_mem_3366, scpu_dbg_mem_3367, scpu_dbg_mem_3368;
wire  [7:0] scpu_dbg_mem_3369, scpu_dbg_mem_336A, scpu_dbg_mem_336B, scpu_dbg_mem_336C;
wire  [7:0] scpu_dbg_mem_3300, scpu_dbg_mem_3301, scpu_dbg_mem_3302, scpu_dbg_mem_3303;
wire  [7:0] scpu_dbg_mem_3304, scpu_dbg_mem_3305, scpu_dbg_mem_3306, scpu_dbg_mem_3307;
wire  [7:0] scpu_dbg_mem_3100, scpu_dbg_mem_3101, scpu_dbg_mem_3102, scpu_dbg_mem_3103;
wire  [7:0] scpu_dbg_mem_3104, scpu_dbg_mem_3105, scpu_dbg_mem_3106, scpu_dbg_mem_3107;
wire  [7:0] scpu_dbg_wr70_val, scpu_dbg_wr71_val;
// v246 dispatch JMP bytes + entry counters
wire  [7:0] scpu_dbg_mem_79, scpu_dbg_mem_7A, scpu_dbg_mem_7B, scpu_dbg_mem_7C;
wire  [7:0] scpu_dbg_mem_7D, scpu_dbg_mem_7E, scpu_dbg_mem_7F;
wire [15:0] scpu_dbg_cnt_3200, scpu_dbg_cnt_3100;
// v259 DL gate variables ($40/$44/$5C)
wire  [7:0] scpu_dbg_mem_40, scpu_dbg_mem_44, scpu_dbg_mem_5C;
// v260 main/irq PC split + page counters + mem_45
wire [23:0] scpu_dbg_pc_main, scpu_dbg_pc_irq;
wire  [7:0] scpu_dbg_mem_45;
wire [15:0] scpu_dbg_cnt_pc_30, scpu_dbg_cnt_pc_97;
// v247 $5B + DF01 + bytes $0080-$008B
wire  [7:0] scpu_dbg_mem_5B, scpu_dbg_wr5B_val, scpu_dbg_wr_df01_val;
wire [23:0] scpu_dbg_wr5B_pc, scpu_dbg_wr_df01_pc;
wire [15:0] scpu_dbg_cnt_df01;
wire  [7:0] scpu_dbg_mem_80, scpu_dbg_mem_81, scpu_dbg_mem_82, scpu_dbg_mem_83;
wire  [7:0] scpu_dbg_mem_84, scpu_dbg_mem_85, scpu_dbg_mem_86, scpu_dbg_mem_87;
wire  [7:0] scpu_dbg_mem_88, scpu_dbg_mem_89, scpu_dbg_mem_8A, scpu_dbg_mem_8B;
// v249 IRQ dispatch ptr + JMP operand high + 4-deep P ring at IRQ entry
wire  [7:0] scpu_dbg_mem_8C, scpu_dbg_mem_02, scpu_dbg_mem_03;
wire [23:0] scpu_dbg_wr02_pc, scpu_dbg_wr03_pc;
wire  [7:0] scpu_dbg_wr02_val, scpu_dbg_wr03_val;
wire [15:0] scpu_dbg_cnt_wr02;       // v256
wire [15:0] scpu_dbg_cnt_wr02_chg;   // v257
// v258 — 4-deep value ring + register state at $0002 write
wire  [7:0] scpu_dbg_wr02_v0, scpu_dbg_wr02_v1, scpu_dbg_wr02_v2, scpu_dbg_wr02_v3;
wire  [7:0] scpu_dbg_wr02_y,  scpu_dbg_wr02_x;
// 2026-05-09 doom-wait probe — last cpu read in $00:$0700-$07FF
wire  [7:0] scpu_dbg_rd07xx_addr, scpu_dbg_rd07xx_data;
wire  [7:0] scpu_dbg_p_irq_t0, scpu_dbg_p_irq_t1, scpu_dbg_p_irq_t2, scpu_dbg_p_irq_t3;
// v262 — 4-deep ring of values written to $005C + counter
wire  [7:0] scpu_dbg_wr5C_v0, scpu_dbg_wr5C_v1, scpu_dbg_wr5C_v2, scpu_dbg_wr5C_v3;
wire [15:0] scpu_dbg_cnt_wr5C;
// v267 — $D012 raster-IRQ tail-chain timing probe
wire [15:0] scpu_dbg_d012_write_cycles;
wire  [7:0] scpu_dbg_d012_last_val;
wire  [8:0] scpu_dbg_raster_at_d012;
wire [23:0] scpu_dbg_d012_last_pc;
wire [15:0] scpu_dbg_d012_wr_count;
// v268 — IRQ rising-edge counters
wire [15:0] scpu_dbg_irq_vic_rise_count;
wire [15:0] scpu_dbg_irq_combined_rise_count;
// v269 — VIC-internal $D019 ack diagnostics
wire [15:0] scpu_dbg_vic_d019_wr_count;
wire [15:0] scpu_dbg_vic_resetraster_count;
// v270 — $D019 writer PC + sticky cpuDo OR
wire [23:0] scpu_dbg_d019_last_pc;
wire  [7:0] scpu_dbg_d019_seen_writes;
// v271 — $D019 ack-write counter + ack-write PC
wire [15:0] scpu_dbg_d019_ack_count;
wire [23:0] scpu_dbg_d019_ack_pc;
wire [15:0] scpu_dbg_cpu_sp;          // v280 doom triage: 16-bit SP
wire  [7:0] scpu_dbg_brk_vec_lo;      // v309 doom wedge: native BRK vec lo
wire  [7:0] scpu_dbg_brk_vec_hi;      // v309 doom wedge: native BRK vec hi
wire  [7:0] scpu_dbg_mem_1d02;        // v341 doom bitmap probe: $00:$1D02 last R/W
wire  [7:0] scpu_dbg_mem_1d04;        // v341 doom bitmap probe: $00:$1D04 last R/W
wire  [7:0] scpu_dbg_vic_di_or;       // v346 per-frame sticky OR of vicDi
// more-turbo iter-4d (2026-05-30): read-only cpu_cache hit-rate observer.
// HR = HITs in last completed 256-cacheable-read window (sat 255; HR/2.56 = %).
// HW = window-completion counter (wraps; advances => observer sees read traffic).
// Both are clk32-domain (no CDC sync needed for the formatter).
wire  [7:0] scpu_dbg_cache_hr;
wire  [7:0] scpu_dbg_cache_hw;

// Milestone B (2026-05-25): bridge-internal UART probes per
// docs/milestone_b_bridge_probe_design.md §B. These come out of
// fpga64_sid_iec/scpu_async_bridge in the clk_cpu domain. Today
// clk_cpu === clk_sys (see clk_cpu alias above) so no CDC is strictly
// required, but per the design doc we keep 2-FF sync chains so the
// build stays correct when clk_cpu=clk64 is revived (the same purpose
// for which this probe exists). Sync chains live in clk_sys domain and
// feed the dbg_pool / debug_uart_pool_fmt formatter.
wire  [3:0] scpu_dbg_bridge_fsm_state;
wire  [7:0] scpu_dbg_bridge_last_bus_di;
wire [15:0] scpu_dbg_bridge_req_count;
wire [15:0] scpu_dbg_bridge_ack_count;
wire  [7:0] scpu_dbg_bridge_vec_fetch_count;
// Milestone B v2 (2026-05-26): vblank-snapped bridge probes. The bridge
// drives these from clk_cpu-domain SNAPSHOT registers (held stable for a
// full frame), so the 2-FF sync below is safe for multi-bit values — the
// underlying values only change once per ~16-20 ms.
wire [15:0] scpu_dbg_bridge_wait_dwell_max;
wire  [7:0] scpu_dbg_bridge_activity_flags;
wire  [7:0] scpu_dbg_bridge_gap_max;

// 2-FF sync chains for the bridge probes. Each register is marked
// (* preserve *) so Quartus does NOT merge them into adjacent logic and
// preserves the metastability-hardening intent (per the design doc and
// the project's existing sync convention in scpu_async_bridge.vhd).
//
// Note (v2): the v1 sync of LIVE RQ/AK counters had multi-bit tearing
// (Codex flagged this 2026-05-26). v2 fixed it by snapshotting in clk_cpu
// before the value crosses; the 2-FF chain here now sees a frame-stable
// signal that's safe to sync per-bit independently.
(* preserve *) reg [3:0]  bridge_fsm_state_s1, bridge_fsm_state_s2;
(* preserve *) reg [7:0]  bridge_last_bus_di_s1, bridge_last_bus_di_s2;
(* preserve *) reg [15:0] bridge_req_count_s1, bridge_req_count_s2;
(* preserve *) reg [15:0] bridge_ack_count_s1, bridge_ack_count_s2;
(* preserve *) reg [7:0]  bridge_vec_fetch_count_s1, bridge_vec_fetch_count_s2;
(* preserve *) reg [15:0] bridge_wait_dwell_max_s1, bridge_wait_dwell_max_s2;
(* preserve *) reg [7:0]  bridge_activity_flags_s1, bridge_activity_flags_s2;
(* preserve *) reg [7:0]  bridge_gap_max_s1, bridge_gap_max_s2;

always @(posedge clk_sys) begin
	bridge_fsm_state_s1        <= scpu_dbg_bridge_fsm_state;
	bridge_fsm_state_s2        <= bridge_fsm_state_s1;
	bridge_last_bus_di_s1      <= scpu_dbg_bridge_last_bus_di;
	bridge_last_bus_di_s2      <= bridge_last_bus_di_s1;
	bridge_req_count_s1        <= scpu_dbg_bridge_req_count;
	bridge_req_count_s2        <= bridge_req_count_s1;
	bridge_ack_count_s1        <= scpu_dbg_bridge_ack_count;
	bridge_ack_count_s2        <= bridge_ack_count_s1;
	bridge_vec_fetch_count_s1  <= scpu_dbg_bridge_vec_fetch_count;
	bridge_vec_fetch_count_s2  <= bridge_vec_fetch_count_s1;
	bridge_wait_dwell_max_s1   <= scpu_dbg_bridge_wait_dwell_max;
	bridge_wait_dwell_max_s2   <= bridge_wait_dwell_max_s1;
	bridge_activity_flags_s1   <= scpu_dbg_bridge_activity_flags;
	bridge_activity_flags_s2   <= bridge_activity_flags_s1;
	bridge_gap_max_s1          <= scpu_dbg_bridge_gap_max;
	bridge_gap_max_s2          <= bridge_gap_max_s1;
end

// v347 per-frame saturating counters of CPU writes to bank-0 SDRAM bitmap
// regions. Latched on vsync rising edge. Answers: is Doom's CPU emitting
// any writes to where VIC reads its bitmap? bitmap_test PRGs proved the
// VIC + Tier-3 mirror path works, so if these counters stay 0 across all
// Doom frames, Doom's bitmap renderer is never reaching this path.
// (Always block lives later in the file — after vsync wire declaration.)
reg [7:0] bm1_writes_r   = '0;   // accumulator for $4000-$5FFF
reg [7:0] bm3_writes_r   = '0;   // accumulator for $C000-$DFFF
reg [7:0] bm1_writes_lat = '0;   // latched at vsync rising edge
reg [7:0] bm3_writes_lat = '0;
reg       vsync_prev_for_bmcount = 1'b0;

// ---------------------------------------------------------------------------
// Layered debug overlay (rtl/debug/) - pool struct + capture stubs.
// Only declared when DBG_OVERLAY is set; release builds collapse the tree.
// status[83] = runtime show/hide toggle (visibility, not gating).
// ---------------------------------------------------------------------------
`ifdef DBG_OVERLAY
dbg_pool_t dbg_pool;

// 2026-05-28: live IEC line states for the 1MHz LOAD"*",8,1 wedge probe.
// drive_iec_data bit (3) is the decisive one: if it reads 1 (drive released
// DATA) while the C64 spins at $ED5A, the 65816's $DD00 read is stale; if 0
// (drive holding DATA), it's a write-sequence / drive-side stall.
assign dbg_pool.iec_lines = {3'b000, drive_iec_clk, drive_iec_data,
                             c64_iec_atn, c64_iec_clk, c64_iec_data};

// 12th pass (2026-08-27): Wolf3D bank-28 freeze cross-requester race counter
// (bank00_mem always-block, near sdram_eff_addr/is_bank00 above).
assign dbg_pool.vic_race_hits = vic_race_hits;

// more-turbo iter-4d (2026-05-30): read-only cpu_cache hit-rate observer.
// Both bytes are clk32-domain registered counters from fpga64_sid_iec; the
// formatter latches them at vblank, so no extra CDC sync is required.
assign dbg_pool.cache_hr = scpu_dbg_cache_hr;
assign dbg_pool.cache_hw = scpu_dbg_cache_hw;

`ifdef DBG_CAP_REU
cap_reu u_cap_reu (
	.clk              (clk_sys),
	.rst              (~reset_n),
	.reu_reg_addr_c64 (reu_dbg_addr_c64),
	.reu_reg_addr_ram (reu_dbg_addr_ram),
	.reu_reg_length   (reu_dbg_length),
	.reu_reg_cmd      (reu_dbg_cmd),
	.reu_reg_cmd_count(reu_dbg_cmd_count),
	.o_c64_addr       (dbg_pool.reu_c64_addr),
	.o_reu_addr       (dbg_pool.reu_reu_addr),
	.o_length         (dbg_pool.reu_length),
	.o_cmd            (dbg_pool.reu_cmd),
	.o_fetch_count    (dbg_pool.reu_fetch_count)
);
`else
assign dbg_pool.reu_c64_addr    = '0;
assign dbg_pool.reu_reu_addr    = '0;
assign dbg_pool.reu_length      = '0;
assign dbg_pool.reu_cmd         = '0;
assign dbg_pool.reu_fetch_count = '0;
`endif

`ifdef DBG_CAP_VIC_WR
cap_vic_wr u_cap_vic_wr (
	.clk           (clk_sys),
	.rst           (~reset_n),
	.in_d018       (scpu_dbg_d018),
	.in_d016       (scpu_dbg_d016),
	.in_dd00       (scpu_dbg_dd00),
	.in_d011       (scpu_dbg_d011),
	.in_raster     (scpu_dbg_raster),
	.in_dd00_pc    (scpu_dbg_dd00_pc),
	.in_dd00_count (scpu_dbg_dd00_count),
	.in_dd00_pc_v0 (scpu_dbg_dd00_pc_v0),
	.in_dd00_pc_v1 (scpu_dbg_dd00_pc_v1),
	.in_dd00_pc_v2 (scpu_dbg_dd00_pc_v2),
	.in_dd00_pc_v3 (scpu_dbg_dd00_pc_v3),
	.in_dd00_cnt_v0(scpu_dbg_dd00_cnt_v0),
	.in_dd00_cnt_v1(scpu_dbg_dd00_cnt_v1),
	.in_dd00_cnt_v2(scpu_dbg_dd00_cnt_v2),
	.in_dd00_cnt_v3(scpu_dbg_dd00_cnt_v3),
	.in_d018_last_pc  (scpu_dbg_d018_last_pc),
	.in_d018_count    (scpu_dbg_d018_count),
	.in_d018_bad_pc   (scpu_dbg_d018_bad_pc),
	.in_d018_bad_count(scpu_dbg_d018_bad_count),
	.in_d018_bad_value(scpu_dbg_d018_bad_value),
	.in_trace_pc0     (scpu_dbg_trace_pc0),
	.in_trace_pc1     (scpu_dbg_trace_pc1),
	.in_trace_pc2     (scpu_dbg_trace_pc2),
	.in_trace_pc3     (scpu_dbg_trace_pc3),
	.in_trace_op0     (scpu_dbg_trace_op0),
	.in_trace_op1     (scpu_dbg_trace_op1),
	.in_trace_op2     (scpu_dbg_trace_op2),
	.in_trace_op3     (scpu_dbg_trace_op3),
	.in_trace_frozen  (scpu_dbg_trace_frozen),
	.in_trace_pc4     (scpu_dbg_trace_pc4),
	.in_trace_pc5     (scpu_dbg_trace_pc5),
	.in_trace_op4     (scpu_dbg_trace_op4),
	.in_trace_op5     (scpu_dbg_trace_op5),
	.in_scr_write_pc     (scpu_dbg_scr_write_pc),
	.in_scr_write_count  (scpu_dbg_scr_write_count),
	.in_trace_pc6     (scpu_dbg_trace_pc6),
	.in_trace_pc7     (scpu_dbg_trace_pc7),
	.in_trace_op6     (scpu_dbg_trace_op6),
	.in_trace_op7     (scpu_dbg_trace_op7),
	.in_scr_write_jsr_a (scpu_dbg_scr_write_jsr_a),
	.in_scr_write_jsr_b (scpu_dbg_scr_write_jsr_b),
	.in_jsr_pc_t0     (scpu_dbg_jsr_pc_t0),
	.in_jsr_pc_t1     (scpu_dbg_jsr_pc_t1),
	.in_jsr_pc_t2     (scpu_dbg_jsr_pc_t2),
	.in_jsr_pc_t3     (scpu_dbg_jsr_pc_t3),
	.in_jmp_tgt_t0    (scpu_dbg_jmp_tgt_t0),
	.in_jmp_tgt_t1    (scpu_dbg_jmp_tgt_t1),
	.in_jmp_tgt_t2    (scpu_dbg_jmp_tgt_t2),
	.in_jmp_tgt_t3    (scpu_dbg_jmp_tgt_t3),
	.in_mem_0314      (scpu_dbg_mem_0314),
	.in_mem_0315      (scpu_dbg_mem_0315),
	.in_mem_00        (scpu_dbg_mem_00),
	.in_mem_01        (scpu_dbg_mem_01),
	.in_op_count      (scpu_dbg_op_count),
	.in_cur_op        (scpu_dbg_cur_op),
	.in_wloop_lda_lo  (scpu_dbg_wloop_lda_lo),
	.in_wloop_lda_hi  (scpu_dbg_wloop_lda_hi),
	.in_wloop_sbc_lo  (scpu_dbg_wloop_sbc_lo),
	.in_wloop_sbc_hi  (scpu_dbg_wloop_sbc_hi),
	.in_wloop_ldx_lo  (scpu_dbg_wloop_ldx_lo),
	.in_wloop_ldx_hi  (scpu_dbg_wloop_ldx_hi),
	.in_wloop_val_2906 (scpu_dbg_wloop_val_2906),
	.in_wloop_val_4903 (scpu_dbg_wloop_val_4903),
	.in_wloop_val_f634 (scpu_dbg_wloop_val_f634),
	.in_wloop_sta1_lo (scpu_dbg_wloop_sta1_lo),
	.in_wloop_sta1_hi (scpu_dbg_wloop_sta1_hi),
	.in_wloop_sta2_lo (scpu_dbg_wloop_sta2_lo),
	.in_wloop_sta2_hi (scpu_dbg_wloop_sta2_hi),
	.in_wloop_sta3_lo (scpu_dbg_wloop_sta3_lo),
	.in_wloop_sta3_hi (scpu_dbg_wloop_sta3_hi),
	.in_wloop_inc_lo  (scpu_dbg_wloop_inc_lo),
	.in_wloop_inc_hi  (scpu_dbg_wloop_inc_hi),
	.in_wloop_lda1_lo (scpu_dbg_wloop_lda1_lo),
	.in_wloop_lda1_hi (scpu_dbg_wloop_lda1_hi),
	.in_wloop_lda2_lo (scpu_dbg_wloop_lda2_lo),
	.in_wloop_lda2_hi (scpu_dbg_wloop_lda2_hi),
	.in_wloop_adc_lo  (scpu_dbg_wloop_adc_lo),
	.in_wloop_adc_hi  (scpu_dbg_wloop_adc_hi),
	.in_wloop_rb0     (scpu_dbg_wloop_rb0),
	.in_wloop_rb1     (scpu_dbg_wloop_rb1),
	.in_wloop_rb2     (scpu_dbg_wloop_rb2),
	.in_wloop_rb3     (scpu_dbg_wloop_rb3),
	.in_wloop_rb4     (scpu_dbg_wloop_rb4),
	.in_wloop_rb5     (scpu_dbg_wloop_rb5),
	.in_wloop_rb6     (scpu_dbg_wloop_rb6),
	.in_wloop_rb7     (scpu_dbg_wloop_rb7),
	.in_wloop_rb8     (scpu_dbg_wloop_rb8),
	.in_wloop_rb9     (scpu_dbg_wloop_rb9),
	.in_wloop_rb10    (scpu_dbg_wloop_rb10),
	.in_wloop_rb11    (scpu_dbg_wloop_rb11),
	.in_wloop_rb12    (scpu_dbg_wloop_rb12),
	.in_wloop_w2906_cnt (scpu_dbg_wloop_w2906_cnt),
	.in_wloop_w2906_val (scpu_dbg_wloop_w2906_val),
	.in_wloop_rb13    (scpu_dbg_wloop_rb13),
	.in_wloop_rb14    (scpu_dbg_wloop_rb14),
	.in_wloop_rb15    (scpu_dbg_wloop_rb15),
	.in_wloop_rb16    (scpu_dbg_wloop_rb16),
	.in_wloop_rb17    (scpu_dbg_wloop_rb17),
	.in_wloop_rb18    (scpu_dbg_wloop_rb18),
	.in_wloop_rb19    (scpu_dbg_wloop_rb19),
	.in_wloop_rb20    (scpu_dbg_wloop_rb20),
	.in_wloop_rb21    (scpu_dbg_wloop_rb21),
	.in_wloop_rb22    (scpu_dbg_wloop_rb22),
	.in_wloop_rb23    (scpu_dbg_wloop_rb23),
	.in_wloop_rb24    (scpu_dbg_wloop_rb24),
	.in_wloop_rb25    (scpu_dbg_wloop_rb25),
	.in_wloop_rb26    (scpu_dbg_wloop_rb26),
	.in_wloop_rb27    (scpu_dbg_wloop_rb27),
	.in_wloop_rb28    (scpu_dbg_wloop_rb28),
	.in_wloop_rb29    (scpu_dbg_wloop_rb29),
	.in_wloop_rb30    (scpu_dbg_wloop_rb30),
	.in_wloop_rb31    (scpu_dbg_wloop_rb31),
	.in_wloop_rb32    (scpu_dbg_wloop_rb32),
	.in_wloop_rb33    (scpu_dbg_wloop_rb33),
	.in_wloop_rb34    (scpu_dbg_wloop_rb34),
	.in_wloop_rb35    (scpu_dbg_wloop_rb35),
	.in_wloop_rb36    (scpu_dbg_wloop_rb36),
	.in_wloop_d292e   (scpu_dbg_wloop_d292e),
	.in_wloop_d2930   (scpu_dbg_wloop_d2930),
	.in_wloop_w292e_cnt (scpu_dbg_wloop_w292e_cnt),
	.in_wloop_w292e_val (scpu_dbg_wloop_w292e_val),
	.in_wloop_w2930_cnt (scpu_dbg_wloop_w2930_cnt),
	.in_wloop_w2930_val (scpu_dbg_wloop_w2930_val),
	.in_wloop_w292e_pc (scpu_dbg_wloop_w292e_pc),
	.in_wloop_w2930_pc (scpu_dbg_wloop_w2930_pc),
	.in_wloop_wb0  (scpu_dbg_wloop_wb0),
	.in_wloop_wb1  (scpu_dbg_wloop_wb1),
	.in_wloop_wb2  (scpu_dbg_wloop_wb2),
	.in_wloop_wb3  (scpu_dbg_wloop_wb3),
	.in_wloop_wb4  (scpu_dbg_wloop_wb4),
	.in_wloop_wb5  (scpu_dbg_wloop_wb5),
	.in_wloop_wb6  (scpu_dbg_wloop_wb6),
	.in_wloop_wb7  (scpu_dbg_wloop_wb7),
	.in_wloop_wb8  (scpu_dbg_wloop_wb8),
	.in_wloop_wb9  (scpu_dbg_wloop_wb9),
	.in_wloop_wb10 (scpu_dbg_wloop_wb10),
	.in_wloop_wb11 (scpu_dbg_wloop_wb11),
	.in_wloop_wb12 (scpu_dbg_wloop_wb12),
	.in_wloop_wb13 (scpu_dbg_wloop_wb13),
	.in_wloop_wb14 (scpu_dbg_wloop_wb14),
	.in_wloop_wb15 (scpu_dbg_wloop_wb15),
	.in_wloop_wb16 (scpu_dbg_wloop_wb16),
	.in_wloop_wb17 (scpu_dbg_wloop_wb17),
	.in_wloop_wb18 (scpu_dbg_wloop_wb18),
	.in_wloop_wb19 (scpu_dbg_wloop_wb19),
	.in_wloop_wb20 (scpu_dbg_wloop_wb20),
	.in_wloop_wb21 (scpu_dbg_wloop_wb21),
	.in_wloop_wb22 (scpu_dbg_wloop_wb22),
	.in_wloop_wb23 (scpu_dbg_wloop_wb23),
	.in_wloop_wb24 (scpu_dbg_wloop_wb24),
	.in_wloop_wb25 (scpu_dbg_wloop_wb25),
	.in_wloop_wb26 (scpu_dbg_wloop_wb26),
	.in_wloop_wb27 (scpu_dbg_wloop_wb27),
	.in_wloop_wb28 (scpu_dbg_wloop_wb28),
	.in_wloop_wb29 (scpu_dbg_wloop_wb29),
	.in_wloop_wb30 (scpu_dbg_wloop_wb30),
	.in_wloop_wb31 (scpu_dbg_wloop_wb31),
	.in_wloop_wb32 (scpu_dbg_wloop_wb32),
	.in_wloop_wb33 (scpu_dbg_wloop_wb33),
	.in_s89_cnt      (scpu_dbg_s89_cnt),
	.in_s89_addr0_lo (scpu_dbg_s89_addr0_lo),
	.in_s89_addr0_hi (scpu_dbg_s89_addr0_hi),
	.in_s89_val0     (scpu_dbg_s89_val0),
	.in_s89_pc0_lo   (scpu_dbg_s89_pc0_lo),
	.in_s89_pc0_hi   (scpu_dbg_s89_pc0_hi),
	.in_s89_pc0_bk   (scpu_dbg_s89_pc0_bk),
	.in_s89_addrL_lo (scpu_dbg_s89_addrL_lo),
	.in_s89_addrL_hi (scpu_dbg_s89_addrL_hi),
	.in_s89_valL     (scpu_dbg_s89_valL),
	.in_s80005c_cnt  (scpu_dbg_s80005c_cnt),
	.in_s80005c_p0       (scpu_dbg_s80005c_p0),
	.in_s80005c_pc1_lo   (scpu_dbg_s80005c_pc1_lo),
	.in_s80005c_pc1_hi   (scpu_dbg_s80005c_pc1_hi),
	.in_s80005c_pc2_lo   (scpu_dbg_s80005c_pc2_lo),
	.in_s80005c_pc2_hi   (scpu_dbg_s80005c_pc2_hi),
	.in_s0800_cnt   (scpu_dbg_s0800_cnt),
	.in_s0800_val   (scpu_dbg_s0800_val),
	.in_s0800_pc_lo (scpu_dbg_s0800_pc_lo),
	.in_s0800_pc_hi (scpu_dbg_s0800_pc_hi),
	.in_s0800_pc_bk (scpu_dbg_s0800_pc_bk),
	.in_s0800r_e0v  (scpu_dbg_s0800r_e0v),
	.in_s0800r_e0p  (scpu_dbg_s0800r_e0p),
	.in_s0800r_e1v  (scpu_dbg_s0800r_e1v),
	.in_s0800r_e1p  (scpu_dbg_s0800r_e1p),
	.in_s0800r_e2v  (scpu_dbg_s0800r_e2v),
	.in_s0800r_e2p  (scpu_dbg_s0800r_e2p),
	.in_s0800r_e3v  (scpu_dbg_s0800r_e3v),
	.in_s0800r_e3p  (scpu_dbg_s0800r_e3p),
	.in_s28da_cnt   (scpu_dbg_s28da_cnt),
	.in_s28da_val   (scpu_dbg_s28da_val),
	.in_s28da_pc_lo (scpu_dbg_s28da_pc_lo),
	.in_s28da_pc_hi (scpu_dbg_s28da_pc_hi),
	.in_s28da_pc_bk (scpu_dbg_s28da_pc_bk),
	.in_s390f_cnt   (scpu_dbg_s390f_cnt),
	.in_s390f_val   (scpu_dbg_s390f_val),
	.in_s390f_pc_lo (scpu_dbg_s390f_pc_lo),
	.in_s390f_pc_hi (scpu_dbg_s390f_pc_hi),
	.in_s390f_pc_bk (scpu_dbg_s390f_pc_bk),
	.in_s3527_cnt   (scpu_dbg_s3527_cnt),
	.in_s3527_val   (scpu_dbg_s3527_val),
	.in_s3527_pc_lo (scpu_dbg_s3527_pc_lo),
	.in_s3527_pc_hi (scpu_dbg_s3527_pc_hi),
	.in_s3527_pc_bk (scpu_dbg_s3527_pc_bk),
	.o_d018        (dbg_pool.vic_d018),
	.o_d016        (dbg_pool.vic_d016),
	.o_dd00        (dbg_pool.vic_dd00),
	.o_d011        (dbg_pool.vic_d011),
	.o_raster      (dbg_pool.vic_raster),
	.o_dd00_pc     (dbg_pool.dd00_write_pc),
	.o_dd00_count  (dbg_pool.dd00_write_count),
	.o_dd00_pc_v0  (dbg_pool.dd00_pc_v0),
	.o_dd00_pc_v1  (dbg_pool.dd00_pc_v1),
	.o_dd00_pc_v2  (dbg_pool.dd00_pc_v2),
	.o_dd00_pc_v3  (dbg_pool.dd00_pc_v3),
	.o_dd00_cnt_v0 (dbg_pool.dd00_cnt_v0),
	.o_dd00_cnt_v1 (dbg_pool.dd00_cnt_v1),
	.o_dd00_cnt_v2 (dbg_pool.dd00_cnt_v2),
	.o_dd00_cnt_v3 (dbg_pool.dd00_cnt_v3),
	.o_d018_last_pc   (dbg_pool.d018_last_pc),
	.o_d018_count     (dbg_pool.d018_count),
	.o_d018_bad_pc    (dbg_pool.d018_bad_pc),
	.o_d018_bad_count (dbg_pool.d018_bad_count),
	.o_d018_bad_value (dbg_pool.d018_bad_value),
	.o_trace_pc0      (dbg_pool.trace_pc0),
	.o_trace_pc1      (dbg_pool.trace_pc1),
	.o_trace_pc2      (dbg_pool.trace_pc2),
	.o_trace_pc3      (dbg_pool.trace_pc3),
	.o_trace_op0      (dbg_pool.trace_op0),
	.o_trace_op1      (dbg_pool.trace_op1),
	.o_trace_op2      (dbg_pool.trace_op2),
	.o_trace_op3      (dbg_pool.trace_op3),
	.o_trace_frozen   (dbg_pool.trace_frozen),
	.o_trace_pc4      (dbg_pool.trace_pc4),
	.o_trace_pc5      (dbg_pool.trace_pc5),
	.o_trace_op4      (dbg_pool.trace_op4),
	.o_trace_op5      (dbg_pool.trace_op5),
	.o_scr_write_pc      (dbg_pool.scr_write_pc),
	.o_scr_write_count   (dbg_pool.scr_write_count),
	.o_trace_pc6      (dbg_pool.trace_pc6),
	.o_trace_pc7      (dbg_pool.trace_pc7),
	.o_trace_op6      (dbg_pool.trace_op6),
	.o_trace_op7      (dbg_pool.trace_op7),
	.o_scr_write_jsr_a (dbg_pool.scr_write_jsr_a),
	.o_scr_write_jsr_b (dbg_pool.scr_write_jsr_b),
	.o_jsr_pc_t0      (dbg_pool.jsr_pc_t0),
	.o_jsr_pc_t1      (dbg_pool.jsr_pc_t1),
	.o_jsr_pc_t2      (dbg_pool.jsr_pc_t2),
	.o_jsr_pc_t3      (dbg_pool.jsr_pc_t3),
	.o_jmp_tgt_t0     (dbg_pool.jmp_tgt_t0),
	.o_jmp_tgt_t1     (dbg_pool.jmp_tgt_t1),
	.o_jmp_tgt_t2     (dbg_pool.jmp_tgt_t2),
	.o_jmp_tgt_t3     (dbg_pool.jmp_tgt_t3),
	.o_mem_0314       (dbg_pool.mem_0314),
	.o_mem_0315       (dbg_pool.mem_0315),
	.o_mem_00         (dbg_pool.mem_00),
	.o_mem_01         (dbg_pool.mem_01),
	.o_op_count       (dbg_pool.op_count),
	.o_cur_op         (dbg_pool.cur_op),
	.o_wloop_lda_lo   (dbg_pool.wloop_lda_lo),
	.o_wloop_lda_hi   (dbg_pool.wloop_lda_hi),
	.o_wloop_sbc_lo   (dbg_pool.wloop_sbc_lo),
	.o_wloop_sbc_hi   (dbg_pool.wloop_sbc_hi),
	.o_wloop_ldx_lo   (dbg_pool.wloop_ldx_lo),
	.o_wloop_ldx_hi   (dbg_pool.wloop_ldx_hi),
	.o_wloop_val_2906 (dbg_pool.wloop_val_2906),
	.o_wloop_val_4903 (dbg_pool.wloop_val_4903),
	.o_wloop_val_f634 (dbg_pool.wloop_val_f634),
	.o_wloop_sta1_lo  (dbg_pool.wloop_sta1_lo),
	.o_wloop_sta1_hi  (dbg_pool.wloop_sta1_hi),
	.o_wloop_sta2_lo  (dbg_pool.wloop_sta2_lo),
	.o_wloop_sta2_hi  (dbg_pool.wloop_sta2_hi),
	.o_wloop_sta3_lo  (dbg_pool.wloop_sta3_lo),
	.o_wloop_sta3_hi  (dbg_pool.wloop_sta3_hi),
	.o_wloop_inc_lo   (dbg_pool.wloop_inc_lo),
	.o_wloop_inc_hi   (dbg_pool.wloop_inc_hi),
	.o_wloop_lda1_lo  (dbg_pool.wloop_lda1_lo),
	.o_wloop_lda1_hi  (dbg_pool.wloop_lda1_hi),
	.o_wloop_lda2_lo  (dbg_pool.wloop_lda2_lo),
	.o_wloop_lda2_hi  (dbg_pool.wloop_lda2_hi),
	.o_wloop_adc_lo   (dbg_pool.wloop_adc_lo),
	.o_wloop_adc_hi   (dbg_pool.wloop_adc_hi),
	.o_wloop_rb0      (dbg_pool.wloop_rb0),
	.o_wloop_rb1      (dbg_pool.wloop_rb1),
	.o_wloop_rb2      (dbg_pool.wloop_rb2),
	.o_wloop_rb3      (dbg_pool.wloop_rb3),
	.o_wloop_rb4      (dbg_pool.wloop_rb4),
	.o_wloop_rb5      (dbg_pool.wloop_rb5),
	.o_wloop_rb6      (dbg_pool.wloop_rb6),
	.o_wloop_rb7      (dbg_pool.wloop_rb7),
	.o_wloop_rb8      (dbg_pool.wloop_rb8),
	.o_wloop_rb9      (dbg_pool.wloop_rb9),
	.o_wloop_rb10     (dbg_pool.wloop_rb10),
	.o_wloop_rb11     (dbg_pool.wloop_rb11),
	.o_wloop_rb12     (dbg_pool.wloop_rb12),
	.o_wloop_w2906_cnt (dbg_pool.wloop_w2906_cnt),
	.o_wloop_w2906_val (dbg_pool.wloop_w2906_val),
	.o_wloop_rb13     (dbg_pool.wloop_rb13),
	.o_wloop_rb14     (dbg_pool.wloop_rb14),
	.o_wloop_rb15     (dbg_pool.wloop_rb15),
	.o_wloop_rb16     (dbg_pool.wloop_rb16),
	.o_wloop_rb17     (dbg_pool.wloop_rb17),
	.o_wloop_rb18     (dbg_pool.wloop_rb18),
	.o_wloop_rb19     (dbg_pool.wloop_rb19),
	.o_wloop_rb20     (dbg_pool.wloop_rb20),
	.o_wloop_rb21     (dbg_pool.wloop_rb21),
	.o_wloop_rb22     (dbg_pool.wloop_rb22),
	.o_wloop_rb23     (dbg_pool.wloop_rb23),
	.o_wloop_rb24     (dbg_pool.wloop_rb24),
	.o_wloop_rb25     (dbg_pool.wloop_rb25),
	.o_wloop_rb26     (dbg_pool.wloop_rb26),
	.o_wloop_rb27     (dbg_pool.wloop_rb27),
	.o_wloop_rb28     (dbg_pool.wloop_rb28),
	.o_wloop_rb29     (dbg_pool.wloop_rb29),
	.o_wloop_rb30     (dbg_pool.wloop_rb30),
	.o_wloop_rb31     (dbg_pool.wloop_rb31),
	.o_wloop_rb32     (dbg_pool.wloop_rb32),
	.o_wloop_rb33     (dbg_pool.wloop_rb33),
	.o_wloop_rb34     (dbg_pool.wloop_rb34),
	.o_wloop_rb35     (dbg_pool.wloop_rb35),
	.o_wloop_rb36     (dbg_pool.wloop_rb36),
	.o_wloop_d292e    (dbg_pool.wloop_d292e),
	.o_wloop_d2930    (dbg_pool.wloop_d2930),
	.o_wloop_w292e_cnt (dbg_pool.wloop_w292e_cnt),
	.o_wloop_w292e_val (dbg_pool.wloop_w292e_val),
	.o_wloop_w2930_cnt (dbg_pool.wloop_w2930_cnt),
	.o_wloop_w2930_val (dbg_pool.wloop_w2930_val),
	.o_wloop_w292e_pc (dbg_pool.wloop_w292e_pc),
	.o_wloop_w2930_pc (dbg_pool.wloop_w2930_pc),
	.o_wloop_wb0  (dbg_pool.wloop_wb0),
	.o_wloop_wb1  (dbg_pool.wloop_wb1),
	.o_wloop_wb2  (dbg_pool.wloop_wb2),
	.o_wloop_wb3  (dbg_pool.wloop_wb3),
	.o_wloop_wb4  (dbg_pool.wloop_wb4),
	.o_wloop_wb5  (dbg_pool.wloop_wb5),
	.o_wloop_wb6  (dbg_pool.wloop_wb6),
	.o_wloop_wb7  (dbg_pool.wloop_wb7),
	.o_wloop_wb8  (dbg_pool.wloop_wb8),
	.o_wloop_wb9  (dbg_pool.wloop_wb9),
	.o_wloop_wb10 (dbg_pool.wloop_wb10),
	.o_wloop_wb11 (dbg_pool.wloop_wb11),
	.o_wloop_wb12 (dbg_pool.wloop_wb12),
	.o_wloop_wb13 (dbg_pool.wloop_wb13),
	.o_wloop_wb14 (dbg_pool.wloop_wb14),
	.o_wloop_wb15 (dbg_pool.wloop_wb15),
	.o_wloop_wb16 (dbg_pool.wloop_wb16),
	.o_wloop_wb17 (dbg_pool.wloop_wb17),
	.o_wloop_wb18 (dbg_pool.wloop_wb18),
	.o_wloop_wb19 (dbg_pool.wloop_wb19),
	.o_wloop_wb20 (dbg_pool.wloop_wb20),
	.o_wloop_wb21 (dbg_pool.wloop_wb21),
	.o_wloop_wb22 (dbg_pool.wloop_wb22),
	.o_wloop_wb23 (dbg_pool.wloop_wb23),
	.o_wloop_wb24 (dbg_pool.wloop_wb24),
	.o_wloop_wb25 (dbg_pool.wloop_wb25),
	.o_wloop_wb26 (dbg_pool.wloop_wb26),
	.o_wloop_wb27 (dbg_pool.wloop_wb27),
	.o_wloop_wb28 (dbg_pool.wloop_wb28),
	.o_wloop_wb29 (dbg_pool.wloop_wb29),
	.o_wloop_wb30 (dbg_pool.wloop_wb30),
	.o_wloop_wb31 (dbg_pool.wloop_wb31),
	.o_wloop_wb32 (dbg_pool.wloop_wb32),
	.o_wloop_wb33 (dbg_pool.wloop_wb33),
	.o_s89_cnt      (dbg_pool.s89_cnt),
	.o_s89_addr0_lo (dbg_pool.s89_addr0_lo),
	.o_s89_addr0_hi (dbg_pool.s89_addr0_hi),
	.o_s89_val0     (dbg_pool.s89_val0),
	.o_s89_pc0_lo   (dbg_pool.s89_pc0_lo),
	.o_s89_pc0_hi   (dbg_pool.s89_pc0_hi),
	.o_s89_pc0_bk   (dbg_pool.s89_pc0_bk),
	.o_s89_addrL_lo (dbg_pool.s89_addrL_lo),
	.o_s89_addrL_hi (dbg_pool.s89_addrL_hi),
	.o_s89_valL     (dbg_pool.s89_valL),
	.o_s80005c_cnt  (dbg_pool.s80005c_cnt),
	.o_s80005c_p0       (dbg_pool.s80005c_p0),
	.o_s80005c_pc1_lo   (dbg_pool.s80005c_pc1_lo),
	.o_s80005c_pc1_hi   (dbg_pool.s80005c_pc1_hi),
	.o_s80005c_pc2_lo   (dbg_pool.s80005c_pc2_lo),
	.o_s80005c_pc2_hi   (dbg_pool.s80005c_pc2_hi),
	.o_s0800_cnt   (dbg_pool.s0800_cnt),
	.o_s0800_val   (dbg_pool.s0800_val),
	.o_s0800_pc_lo (dbg_pool.s0800_pc_lo),
	.o_s0800_pc_hi (dbg_pool.s0800_pc_hi),
	.o_s0800_pc_bk (dbg_pool.s0800_pc_bk),
	.o_s0800r_e0v  (dbg_pool.s0800r_e0v),
	.o_s0800r_e0p  (dbg_pool.s0800r_e0p),
	.o_s0800r_e1v  (dbg_pool.s0800r_e1v),
	.o_s0800r_e1p  (dbg_pool.s0800r_e1p),
	.o_s0800r_e2v  (dbg_pool.s0800r_e2v),
	.o_s0800r_e2p  (dbg_pool.s0800r_e2p),
	.o_s0800r_e3v  (dbg_pool.s0800r_e3v),
	.o_s0800r_e3p  (dbg_pool.s0800r_e3p),
	.o_s28da_cnt   (dbg_pool.s28da_cnt),
	.o_s28da_val   (dbg_pool.s28da_val),
	.o_s28da_pc_lo (dbg_pool.s28da_pc_lo),
	.o_s28da_pc_hi (dbg_pool.s28da_pc_hi),
	.o_s28da_pc_bk (dbg_pool.s28da_pc_bk),
	.o_s390f_cnt   (dbg_pool.s390f_cnt),
	.o_s390f_val   (dbg_pool.s390f_val),
	.o_s390f_pc_lo (dbg_pool.s390f_pc_lo),
	.o_s390f_pc_hi (dbg_pool.s390f_pc_hi),
	.o_s390f_pc_bk (dbg_pool.s390f_pc_bk),
	.o_s3527_cnt   (dbg_pool.s3527_cnt),
	.o_s3527_val   (dbg_pool.s3527_val),
	.o_s3527_pc_lo (dbg_pool.s3527_pc_lo),
	.o_s3527_pc_hi (dbg_pool.s3527_pc_hi),
	.o_s3527_pc_bk (dbg_pool.s3527_pc_bk)
);
`else
assign dbg_pool.vic_d018         = '0;
assign dbg_pool.vic_d016         = '0;
assign dbg_pool.vic_dd00         = '0;
assign dbg_pool.vic_d011         = '0;
assign dbg_pool.vic_raster       = '0;
assign dbg_pool.dd00_write_pc    = '0;
assign dbg_pool.dd00_write_count = '0;
assign dbg_pool.dd00_pc_v0       = '0;
assign dbg_pool.dd00_pc_v1       = '0;
assign dbg_pool.dd00_pc_v2       = '0;
assign dbg_pool.dd00_pc_v3       = '0;
assign dbg_pool.dd00_cnt_v0      = '0;
assign dbg_pool.dd00_cnt_v1      = '0;
assign dbg_pool.dd00_cnt_v2      = '0;
assign dbg_pool.dd00_cnt_v3      = '0;
assign dbg_pool.d018_last_pc     = '0;
assign dbg_pool.d018_count       = '0;
assign dbg_pool.d018_bad_pc      = '0;
assign dbg_pool.d018_bad_count   = '0;
assign dbg_pool.d018_bad_value   = '0;
assign dbg_pool.trace_pc0        = '0;
assign dbg_pool.trace_pc1        = '0;
assign dbg_pool.trace_pc2        = '0;
assign dbg_pool.trace_pc3        = '0;
assign dbg_pool.trace_op0        = '0;
assign dbg_pool.trace_op1        = '0;
assign dbg_pool.trace_op2        = '0;
assign dbg_pool.trace_op3        = '0;
assign dbg_pool.trace_frozen     = '0;
assign dbg_pool.trace_pc4        = '0;
assign dbg_pool.trace_pc5        = '0;
assign dbg_pool.trace_op4        = '0;
assign dbg_pool.trace_op5        = '0;
assign dbg_pool.scr_write_pc     = '0;
assign dbg_pool.scr_write_count  = '0;
assign dbg_pool.trace_pc6        = '0;
assign dbg_pool.trace_pc7        = '0;
assign dbg_pool.trace_op6        = '0;
assign dbg_pool.trace_op7        = '0;
assign dbg_pool.scr_write_jsr_a  = '0;
assign dbg_pool.scr_write_jsr_b  = '0;
assign dbg_pool.jsr_pc_t0        = '0;
assign dbg_pool.jsr_pc_t1        = '0;
assign dbg_pool.jsr_pc_t2        = '0;
assign dbg_pool.jsr_pc_t3        = '0;
assign dbg_pool.jmp_tgt_t0       = '0;
assign dbg_pool.jmp_tgt_t1       = '0;
assign dbg_pool.jmp_tgt_t2       = '0;
assign dbg_pool.jmp_tgt_t3       = '0;
assign dbg_pool.mem_0314         = '0;
assign dbg_pool.mem_0315         = '0;
assign dbg_pool.mem_00           = '0;
assign dbg_pool.mem_01           = '0;
assign dbg_pool.op_count         = '0;
assign dbg_pool.cur_op           = '0;
assign dbg_pool.wloop_lda_lo     = '0;
assign dbg_pool.wloop_lda_hi     = '0;
assign dbg_pool.wloop_sbc_lo     = '0;
assign dbg_pool.wloop_sbc_hi     = '0;
assign dbg_pool.wloop_ldx_lo     = '0;
assign dbg_pool.wloop_ldx_hi     = '0;
assign dbg_pool.wloop_val_2906   = '0;
assign dbg_pool.wloop_val_4903   = '0;
assign dbg_pool.wloop_val_f634   = '0;
assign dbg_pool.wloop_sta1_lo    = '0;
assign dbg_pool.wloop_sta1_hi    = '0;
assign dbg_pool.wloop_sta2_lo    = '0;
assign dbg_pool.wloop_sta2_hi    = '0;
assign dbg_pool.wloop_sta3_lo    = '0;
assign dbg_pool.wloop_sta3_hi    = '0;
assign dbg_pool.wloop_inc_lo     = '0;
assign dbg_pool.wloop_inc_hi     = '0;
assign dbg_pool.wloop_lda1_lo    = '0;
assign dbg_pool.wloop_lda1_hi    = '0;
assign dbg_pool.wloop_lda2_lo    = '0;
assign dbg_pool.wloop_lda2_hi    = '0;
assign dbg_pool.wloop_adc_lo     = '0;
assign dbg_pool.wloop_adc_hi     = '0;
assign dbg_pool.wloop_rb0        = '0;
assign dbg_pool.wloop_rb1        = '0;
assign dbg_pool.wloop_rb2        = '0;
assign dbg_pool.wloop_rb3        = '0;
assign dbg_pool.wloop_rb4        = '0;
assign dbg_pool.wloop_rb5        = '0;
assign dbg_pool.wloop_rb6        = '0;
assign dbg_pool.wloop_rb7        = '0;
assign dbg_pool.wloop_rb8        = '0;
assign dbg_pool.wloop_rb9        = '0;
assign dbg_pool.wloop_rb10       = '0;
assign dbg_pool.wloop_rb11       = '0;
assign dbg_pool.wloop_rb12       = '0;
assign dbg_pool.wloop_w2906_cnt  = '0;
assign dbg_pool.wloop_w2906_val  = '0;
assign dbg_pool.wloop_rb13       = '0;
assign dbg_pool.wloop_rb14       = '0;
assign dbg_pool.wloop_rb15       = '0;
assign dbg_pool.wloop_rb16       = '0;
assign dbg_pool.wloop_rb17       = '0;
assign dbg_pool.wloop_rb18       = '0;
assign dbg_pool.wloop_rb19       = '0;
assign dbg_pool.wloop_rb20       = '0;
assign dbg_pool.wloop_rb21       = '0;
assign dbg_pool.wloop_rb22       = '0;
assign dbg_pool.wloop_rb23       = '0;
assign dbg_pool.wloop_rb24       = '0;
assign dbg_pool.wloop_rb25       = '0;
assign dbg_pool.wloop_rb26       = '0;
assign dbg_pool.wloop_rb27       = '0;
assign dbg_pool.wloop_rb28       = '0;
assign dbg_pool.wloop_rb29       = '0;
assign dbg_pool.wloop_rb30       = '0;
assign dbg_pool.wloop_rb31       = '0;
assign dbg_pool.wloop_rb32       = '0;
assign dbg_pool.wloop_rb33       = '0;
assign dbg_pool.wloop_rb34       = '0;
assign dbg_pool.wloop_rb35       = '0;
assign dbg_pool.wloop_rb36       = '0;
assign dbg_pool.wloop_d292e      = '0;
assign dbg_pool.wloop_d2930      = '0;
assign dbg_pool.wloop_w292e_cnt  = '0;
assign dbg_pool.wloop_w292e_val  = '0;
assign dbg_pool.wloop_w2930_cnt  = '0;
assign dbg_pool.wloop_w2930_val  = '0;
assign dbg_pool.wloop_w292e_pc   = '0;
assign dbg_pool.wloop_w2930_pc   = '0;
assign dbg_pool.wloop_wb0        = '0;
assign dbg_pool.wloop_wb1        = '0;
assign dbg_pool.wloop_wb2        = '0;
assign dbg_pool.wloop_wb3        = '0;
assign dbg_pool.wloop_wb4        = '0;
assign dbg_pool.wloop_wb5        = '0;
assign dbg_pool.wloop_wb6        = '0;
assign dbg_pool.wloop_wb7        = '0;
assign dbg_pool.wloop_wb8        = '0;
assign dbg_pool.wloop_wb9        = '0;
assign dbg_pool.wloop_wb10       = '0;
assign dbg_pool.wloop_wb11       = '0;
assign dbg_pool.wloop_wb12       = '0;
assign dbg_pool.wloop_wb13       = '0;
assign dbg_pool.wloop_wb14       = '0;
assign dbg_pool.wloop_wb15       = '0;
assign dbg_pool.wloop_wb16       = '0;
assign dbg_pool.wloop_wb17       = '0;
assign dbg_pool.wloop_wb18       = '0;
assign dbg_pool.wloop_wb19       = '0;
assign dbg_pool.wloop_wb20       = '0;
assign dbg_pool.wloop_wb21       = '0;
assign dbg_pool.wloop_wb22       = '0;
assign dbg_pool.wloop_wb23       = '0;
assign dbg_pool.wloop_wb24       = '0;
assign dbg_pool.wloop_wb25       = '0;
assign dbg_pool.wloop_wb26       = '0;
assign dbg_pool.wloop_wb27       = '0;
assign dbg_pool.wloop_wb28       = '0;
assign dbg_pool.wloop_wb29       = '0;
assign dbg_pool.wloop_wb30       = '0;
assign dbg_pool.wloop_wb31       = '0;
assign dbg_pool.wloop_wb32       = '0;
assign dbg_pool.wloop_wb33       = '0;
assign dbg_pool.s89_cnt          = '0;
assign dbg_pool.s89_addr0_lo     = '0;
assign dbg_pool.s89_addr0_hi     = '0;
assign dbg_pool.s89_val0         = '0;
assign dbg_pool.s89_pc0_lo       = '0;
assign dbg_pool.s89_pc0_hi       = '0;
assign dbg_pool.s89_pc0_bk       = '0;
assign dbg_pool.s89_addrL_lo     = '0;
assign dbg_pool.s89_addrL_hi     = '0;
assign dbg_pool.s89_valL         = '0;
assign dbg_pool.s80005c_cnt      = '0;
assign dbg_pool.s80005c_p0       = '0;
assign dbg_pool.s80005c_pc1_lo   = '0;
assign dbg_pool.s80005c_pc1_hi   = '0;
assign dbg_pool.s80005c_pc2_lo   = '0;
assign dbg_pool.s80005c_pc2_hi   = '0;
assign dbg_pool.s0800_cnt   = '0;
assign dbg_pool.s0800_val   = '0;
assign dbg_pool.s0800_pc_lo = '0;
assign dbg_pool.s0800_pc_hi = '0;
assign dbg_pool.s0800_pc_bk = '0;
assign dbg_pool.s0800r_e0v   = '0;
assign dbg_pool.s0800r_e0p   = '0;
assign dbg_pool.s0800r_e1v   = '0;
assign dbg_pool.s0800r_e1p   = '0;
assign dbg_pool.s0800r_e2v   = '0;
assign dbg_pool.s0800r_e2p   = '0;
assign dbg_pool.s0800r_e3v   = '0;
assign dbg_pool.s0800r_e3p   = '0;
assign dbg_pool.s28da_cnt    = '0;
assign dbg_pool.s28da_val    = '0;
assign dbg_pool.s28da_pc_lo  = '0;
assign dbg_pool.s28da_pc_hi  = '0;
assign dbg_pool.s28da_pc_bk  = '0;
assign dbg_pool.s390f_cnt    = '0;
assign dbg_pool.s390f_val    = '0;
assign dbg_pool.s390f_pc_lo  = '0;
assign dbg_pool.s390f_pc_hi  = '0;
assign dbg_pool.s390f_pc_bk  = '0;
assign dbg_pool.s3527_cnt    = '0;
assign dbg_pool.s3527_val    = '0;
assign dbg_pool.s3527_pc_lo  = '0;
assign dbg_pool.s3527_pc_hi  = '0;
assign dbg_pool.s3527_pc_bk  = '0;
`endif

`ifdef DBG_CAP_CPU_STATE
cap_cpu_state u_cap_cpu_state (
	.clk           (clk_sys),
	.rst           (~reset_n),
	.in_pc         (scpu_dbg_cpu_pc),
	.in_p          (scpu_dbg_p),
	.in_dbr        (scpu_dbg_dbr),
	.in_supercpu_en(supercpu_enable),
	.in_emu_mode   (supercpu_emul),
	.in_dma_active (1'b0),                 // top-level dma_active not exposed; placeholder
	.in_ba         (1'b1),                 // ditto
	.o_pc          (dbg_pool.cpu_pc),
	.o_p           (dbg_pool.cpu_p),
	.o_dbr         (dbg_pool.cpu_dbr),
	.o_flags       (dbg_pool.cpu_flags)
);
`else
assign dbg_pool.cpu_pc    = '0;
assign dbg_pool.cpu_p     = '0;
assign dbg_pool.cpu_dbr   = '0;
assign dbg_pool.cpu_flags = '0;
`endif

// v228: direct pool wiring for I-flag diagnostics (no cap wrapper).
assign dbg_pool.scpu_iclr      = scpu_dbg_scpu_iclr;
assign dbg_pool.irq_vec_count  = scpu_dbg_irq_vec_count;
assign dbg_pool.min_p          = scpu_dbg_min_p;
assign dbg_pool.rti_count      = scpu_dbg_rti_count;
assign dbg_pool.nmi_vec_count  = scpu_dbg_nmi_vec_count;
assign dbg_pool.call_depth     = scpu_dbg_call_depth;
assign dbg_pool.call_depth_maxabs = scpu_dbg_call_depth_maxabs;
assign dbg_pool.vecfetch_addr  = scpu_dbg_vecfetch_addr;
assign dbg_pool.jmlvec_hi      = scpu_dbg_jmlvec_hi;
assign dbg_pool.jmlvec_bank    = scpu_dbg_jmlvec_bank;
assign dbg_pool.last_07b9      = scpu_dbg_last_07b9;
assign dbg_pool.d019_wr_count  = scpu_dbg_d019_wr_count;
assign dbg_pool.dc0d_rd_count  = scpu_dbg_dc0d_rd_count;
assign dbg_pool.irq_fall_count = scpu_dbg_irq_fall_count;
assign dbg_pool.irq_cia1_fall_count = scpu_dbg_irq_cia1_fall_count;
assign dbg_pool.cia1_imr = scpu_dbg_cia1_imr;
assign dbg_pool.cia1_cra = scpu_dbg_cia1_cra;
// mb-probe-003 — clk_sys-domain regs, no sync needed (mos6526 clk = clk_sys)
assign dbg_pool.cia1_timer_a       = scpu_dbg_cia1_timer_a;
assign dbg_pool.cia1_timer_a_latch = scpu_dbg_cia1_timer_a_latch;
assign dbg_pool.cia1_icr           = scpu_dbg_cia1_icr;
assign dbg_pool.cia2_imr  = scpu_dbg_cia2_imr;
assign dbg_pool.cia2_cra  = scpu_dbg_cia2_cra;
assign dbg_pool.cia2_pra  = scpu_dbg_cia2_pra;
assign dbg_pool.cia2_prb  = scpu_dbg_cia2_prb;
assign dbg_pool.cia2_ddra = scpu_dbg_cia2_ddra;
assign dbg_pool.cia2_ddrb = scpu_dbg_cia2_ddrb;
assign dbg_pool.irq_vic_lvl    = scpu_dbg_irq_vic_lvl;
assign dbg_pool.irq_cia1_lvl   = scpu_dbg_irq_cia1_lvl;
assign dbg_pool.irq_n_lvl      = scpu_dbg_irq_n_lvl;
assign dbg_pool.irq_ext_lvl    = scpu_dbg_irq_ext_lvl;
assign dbg_pool.d019_last_val  = scpu_dbg_d019_last_val;
// v234
assign dbg_pool.d019_last_read = scpu_dbg_d019_last_read;
assign dbg_pool.d019_seen_bits = scpu_dbg_d019_seen_bits;
assign dbg_pool.d01a_last_val  = scpu_dbg_d01a_last_val;
// v235 sprite-control writes
assign dbg_pool.d015_last_val  = scpu_dbg_d015_last_val;
assign dbg_pool.d015_last_pc   = scpu_dbg_d015_last_pc;
assign dbg_pool.d015_wr_count  = scpu_dbg_d015_wr_count;
assign dbg_pool.d017_last_val  = scpu_dbg_d017_last_val;
assign dbg_pool.d01b_last_val  = scpu_dbg_d01b_last_val;
assign dbg_pool.d01c_last_val  = scpu_dbg_d01c_last_val;
assign dbg_pool.d01d_last_val  = scpu_dbg_d01d_last_val;
// v236 sprite-position writes
assign dbg_pool.d000_last_val  = scpu_dbg_d000_last_val;
assign dbg_pool.d001_last_val  = scpu_dbg_d001_last_val;
assign dbg_pool.d001_last_pc   = scpu_dbg_d001_last_pc;
assign dbg_pool.d002_last_val  = scpu_dbg_d002_last_val;
assign dbg_pool.d003_last_val  = scpu_dbg_d003_last_val;
assign dbg_pool.d010_last_val  = scpu_dbg_d010_last_val;
// v238 I-flag edge probes
assign dbg_pool.p_set_pc       = scpu_dbg_p_set_pc;
assign dbg_pool.p_clr_pc       = scpu_dbg_p_clr_pc;
assign dbg_pool.p_set_count    = scpu_dbg_p_set_count;
assign dbg_pool.p_clr_count    = scpu_dbg_p_clr_count;
assign dbg_pool.p_opfetch_min  = scpu_dbg_p_opfetch_min;
// v239 IRQ vector + stub + KERNAL-indirect + cpuIO snapshot
assign dbg_pool.vec_lo         = scpu_dbg_vec_lo;
assign dbg_pool.vec_hi         = scpu_dbg_vec_hi;
assign dbg_pool.mem_314        = scpu_dbg_mem_314;
assign dbg_pool.mem_315        = scpu_dbg_mem_315;
assign dbg_pool.mem_62         = scpu_dbg_mem_62;
assign dbg_pool.mem_63         = scpu_dbg_mem_63;
assign dbg_pool.mem_64         = scpu_dbg_mem_64;
assign dbg_pool.io_at_vec      = scpu_dbg_io_at_vec;
// v240 extended stub bytes + RTI PC
assign dbg_pool.mem_65         = scpu_dbg_mem_65;
assign dbg_pool.mem_66         = scpu_dbg_mem_66;
assign dbg_pool.mem_67         = scpu_dbg_mem_67;
assign dbg_pool.mem_68         = scpu_dbg_mem_68;
assign dbg_pool.mem_69         = scpu_dbg_mem_69;
assign dbg_pool.mem_6A         = scpu_dbg_mem_6A;
assign dbg_pool.mem_6B         = scpu_dbg_mem_6B;
// v242 stub continuation
assign dbg_pool.mem_6C         = scpu_dbg_mem_6C;
assign dbg_pool.mem_6D         = scpu_dbg_mem_6D;
assign dbg_pool.mem_6E         = scpu_dbg_mem_6E;
assign dbg_pool.mem_6F         = scpu_dbg_mem_6F;
assign dbg_pool.mem_70         = scpu_dbg_mem_70;
assign dbg_pool.mem_71         = scpu_dbg_mem_71;
assign dbg_pool.mem_72         = scpu_dbg_mem_72;
assign dbg_pool.mem_73         = scpu_dbg_mem_73;
// v243 extension + dispatch-target PC
assign dbg_pool.mem_74         = scpu_dbg_mem_74;
assign dbg_pool.mem_75         = scpu_dbg_mem_75;
assign dbg_pool.mem_76         = scpu_dbg_mem_76;
assign dbg_pool.mem_77         = scpu_dbg_mem_77;
assign dbg_pool.mem_78         = scpu_dbg_mem_78;
assign dbg_pool.disp_target_pc = scpu_dbg_disp_target_pc;
// v244 dispatcher disasm + FLI verify + PC ring + write-PC
assign dbg_pool.mem_3380       = scpu_dbg_mem_3380;
assign dbg_pool.mem_3381       = scpu_dbg_mem_3381;
assign dbg_pool.mem_3382       = scpu_dbg_mem_3382;
assign dbg_pool.mem_3383       = scpu_dbg_mem_3383;
assign dbg_pool.mem_3384       = scpu_dbg_mem_3384;
assign dbg_pool.mem_3385       = scpu_dbg_mem_3385;
assign dbg_pool.mem_3386       = scpu_dbg_mem_3386;
assign dbg_pool.mem_3387       = scpu_dbg_mem_3387;
assign dbg_pool.mem_3388       = scpu_dbg_mem_3388;
assign dbg_pool.mem_3389       = scpu_dbg_mem_3389;
assign dbg_pool.mem_338A       = scpu_dbg_mem_338A;
assign dbg_pool.mem_338B       = scpu_dbg_mem_338B;
assign dbg_pool.mem_338C       = scpu_dbg_mem_338C;
assign dbg_pool.mem_338D       = scpu_dbg_mem_338D;
assign dbg_pool.mem_338E       = scpu_dbg_mem_338E;
assign dbg_pool.mem_338F       = scpu_dbg_mem_338F;
assign dbg_pool.mem_9F09       = scpu_dbg_mem_9F09;
assign dbg_pool.mem_9F0A       = scpu_dbg_mem_9F0A;
assign dbg_pool.mem_9F0B       = scpu_dbg_mem_9F0B;
assign dbg_pool.mem_9F0C       = scpu_dbg_mem_9F0C;
assign dbg_pool.mem_9F0D       = scpu_dbg_mem_9F0D;
assign dbg_pool.mem_9F0E       = scpu_dbg_mem_9F0E;
assign dbg_pool.mem_9F0F       = scpu_dbg_mem_9F0F;
assign dbg_pool.mem_9F10       = scpu_dbg_mem_9F10;
assign dbg_pool.mem_9F11       = scpu_dbg_mem_9F11;
assign dbg_pool.mem_9F12       = scpu_dbg_mem_9F12;
assign dbg_pool.mem_9F13       = scpu_dbg_mem_9F13;
assign dbg_pool.mem_9F14       = scpu_dbg_mem_9F14;
assign dbg_pool.mem_9F15       = scpu_dbg_mem_9F15;
assign dbg_pool.mem_9F16       = scpu_dbg_mem_9F16;
assign dbg_pool.mem_9F17       = scpu_dbg_mem_9F17;
assign dbg_pool.mem_9F18       = scpu_dbg_mem_9F18;
assign dbg_pool.disp2_target_pc = scpu_dbg_disp2_target_pc;
assign dbg_pool.pc33_t0        = scpu_dbg_pc33_t0;
assign dbg_pool.pc33_t1        = scpu_dbg_pc33_t1;
assign dbg_pool.pc33_t2        = scpu_dbg_pc33_t2;
assign dbg_pool.pc33_t3        = scpu_dbg_pc33_t3;
assign dbg_pool.wr70_pc        = scpu_dbg_wr70_pc;
assign dbg_pool.wr71_pc        = scpu_dbg_wr71_pc;
assign dbg_pool.rti_pc         = scpu_dbg_rti_pc;
// v241 RTI snapshot ring
assign dbg_pool.rti_h1         = scpu_dbg_rti_h1;
assign dbg_pool.rti_h2         = scpu_dbg_rti_h2;
// v245 dispatcher disasm $335D..$336C, $3300..$3307, $3100..$3107 + write values
assign dbg_pool.mem_335D       = scpu_dbg_mem_335D;
assign dbg_pool.mem_335E       = scpu_dbg_mem_335E;
assign dbg_pool.mem_335F       = scpu_dbg_mem_335F;
assign dbg_pool.mem_3360       = scpu_dbg_mem_3360;
assign dbg_pool.mem_3361       = scpu_dbg_mem_3361;
assign dbg_pool.mem_3362       = scpu_dbg_mem_3362;
assign dbg_pool.mem_3363       = scpu_dbg_mem_3363;
assign dbg_pool.mem_3364       = scpu_dbg_mem_3364;
assign dbg_pool.mem_3365       = scpu_dbg_mem_3365;
assign dbg_pool.mem_3366       = scpu_dbg_mem_3366;
assign dbg_pool.mem_3367       = scpu_dbg_mem_3367;
assign dbg_pool.mem_3368       = scpu_dbg_mem_3368;
assign dbg_pool.mem_3369       = scpu_dbg_mem_3369;
assign dbg_pool.mem_336A       = scpu_dbg_mem_336A;
assign dbg_pool.mem_336B       = scpu_dbg_mem_336B;
assign dbg_pool.mem_336C       = scpu_dbg_mem_336C;
assign dbg_pool.mem_3300       = scpu_dbg_mem_3300;
assign dbg_pool.mem_3301       = scpu_dbg_mem_3301;
assign dbg_pool.mem_3302       = scpu_dbg_mem_3302;
assign dbg_pool.mem_3303       = scpu_dbg_mem_3303;
assign dbg_pool.mem_3304       = scpu_dbg_mem_3304;
assign dbg_pool.mem_3305       = scpu_dbg_mem_3305;
assign dbg_pool.mem_3306       = scpu_dbg_mem_3306;
assign dbg_pool.mem_3307       = scpu_dbg_mem_3307;
assign dbg_pool.mem_3100       = scpu_dbg_mem_3100;
assign dbg_pool.mem_3101       = scpu_dbg_mem_3101;
assign dbg_pool.mem_3102       = scpu_dbg_mem_3102;
assign dbg_pool.mem_3103       = scpu_dbg_mem_3103;
assign dbg_pool.mem_3104       = scpu_dbg_mem_3104;
assign dbg_pool.mem_3105       = scpu_dbg_mem_3105;
assign dbg_pool.mem_3106       = scpu_dbg_mem_3106;
assign dbg_pool.mem_3107       = scpu_dbg_mem_3107;
assign dbg_pool.wr70_val       = scpu_dbg_wr70_val;
assign dbg_pool.wr71_val       = scpu_dbg_wr71_val;
// v246 dispatch JMP bytes + entry counters
assign dbg_pool.mem_79         = scpu_dbg_mem_79;
assign dbg_pool.mem_7A         = scpu_dbg_mem_7A;
assign dbg_pool.mem_7B         = scpu_dbg_mem_7B;
assign dbg_pool.mem_7C         = scpu_dbg_mem_7C;
assign dbg_pool.mem_7D         = scpu_dbg_mem_7D;
assign dbg_pool.mem_7E         = scpu_dbg_mem_7E;
assign dbg_pool.mem_7F         = scpu_dbg_mem_7F;
assign dbg_pool.cnt_3200       = scpu_dbg_cnt_3200;
assign dbg_pool.cnt_3100       = scpu_dbg_cnt_3100;
// v247 $5B + DF01 + bytes $0080-$008B
// v259 DL gate variables
assign dbg_pool.mem_40         = scpu_dbg_mem_40;
assign dbg_pool.mem_44         = scpu_dbg_mem_44;
assign dbg_pool.mem_5C         = scpu_dbg_mem_5C;
// v260 main/irq PC split + counters + mem_45
assign dbg_pool.pc_main        = scpu_dbg_pc_main;
assign dbg_pool.pc_irq         = scpu_dbg_pc_irq;
assign dbg_pool.mem_45         = scpu_dbg_mem_45;
assign dbg_pool.cnt_pc_30      = scpu_dbg_cnt_pc_30;
assign dbg_pool.cnt_pc_97      = scpu_dbg_cnt_pc_97;
assign dbg_pool.mem_5B         = scpu_dbg_mem_5B;
assign dbg_pool.wr5B_pc        = scpu_dbg_wr5B_pc;
assign dbg_pool.wr5B_val       = scpu_dbg_wr5B_val;
assign dbg_pool.wr_df01_pc     = scpu_dbg_wr_df01_pc;
assign dbg_pool.wr_df01_val    = scpu_dbg_wr_df01_val;
assign dbg_pool.cnt_df01       = scpu_dbg_cnt_df01;
assign dbg_pool.mem_80         = scpu_dbg_mem_80;
assign dbg_pool.mem_81         = scpu_dbg_mem_81;
assign dbg_pool.mem_82         = scpu_dbg_mem_82;
assign dbg_pool.mem_83         = scpu_dbg_mem_83;
assign dbg_pool.mem_84         = scpu_dbg_mem_84;
assign dbg_pool.mem_85         = scpu_dbg_mem_85;
assign dbg_pool.mem_86         = scpu_dbg_mem_86;
assign dbg_pool.mem_87         = scpu_dbg_mem_87;
assign dbg_pool.mem_88         = scpu_dbg_mem_88;
assign dbg_pool.mem_89         = scpu_dbg_mem_89;
assign dbg_pool.mem_8A         = scpu_dbg_mem_8A;
assign dbg_pool.mem_8B         = scpu_dbg_mem_8B;
// v249
assign dbg_pool.mem_8C         = scpu_dbg_mem_8C;
assign dbg_pool.mem_02         = scpu_dbg_mem_02;
assign dbg_pool.mem_03         = scpu_dbg_mem_03;
assign dbg_pool.wr02_pc        = scpu_dbg_wr02_pc;
assign dbg_pool.wr02_val       = scpu_dbg_wr02_val;
assign dbg_pool.wr03_pc        = scpu_dbg_wr03_pc;
assign dbg_pool.wr03_val       = scpu_dbg_wr03_val;
assign dbg_pool.cnt_wr02       = scpu_dbg_cnt_wr02;
assign dbg_pool.cnt_wr02_chg   = scpu_dbg_cnt_wr02_chg;     // v257
// v258
assign dbg_pool.wr02_v0        = scpu_dbg_wr02_v0;
assign dbg_pool.wr02_v1        = scpu_dbg_wr02_v1;
assign dbg_pool.wr02_v2        = scpu_dbg_wr02_v2;
assign dbg_pool.wr02_v3        = scpu_dbg_wr02_v3;
assign dbg_pool.wr02_y         = scpu_dbg_wr02_y;
assign dbg_pool.wr02_x         = scpu_dbg_wr02_x;
// 2026-05-09 doom-wait probe — see project_doom_wait_loop_at_41db9a.md
assign dbg_pool.rd07xx_addr    = scpu_dbg_rd07xx_addr;
assign dbg_pool.rd07xx_data    = scpu_dbg_rd07xx_data;
assign dbg_pool.p_irq_t0       = scpu_dbg_p_irq_t0;
assign dbg_pool.p_irq_t1       = scpu_dbg_p_irq_t1;
assign dbg_pool.p_irq_t2       = scpu_dbg_p_irq_t2;
assign dbg_pool.p_irq_t3       = scpu_dbg_p_irq_t3;
// v262: $005C write-ring + counter
assign dbg_pool.wr5C_v0        = scpu_dbg_wr5C_v0;
assign dbg_pool.wr5C_v1        = scpu_dbg_wr5C_v1;
assign dbg_pool.wr5C_v2        = scpu_dbg_wr5C_v2;
assign dbg_pool.wr5C_v3        = scpu_dbg_wr5C_v3;
assign dbg_pool.cnt_wr5C       = scpu_dbg_cnt_wr5C;
// v267: $D012 raster-IRQ tail-chain timing probe (Path B1)
assign dbg_pool.d012_write_cycles = scpu_dbg_d012_write_cycles;
assign dbg_pool.d012_last_val     = scpu_dbg_d012_last_val;
assign dbg_pool.raster_at_d012    = scpu_dbg_raster_at_d012;
assign dbg_pool.d012_last_pc      = scpu_dbg_d012_last_pc;
assign dbg_pool.d012_wr_count     = scpu_dbg_d012_wr_count;
// v268: IRQ rising-edge counters
assign dbg_pool.irq_vic_rise_count      = scpu_dbg_irq_vic_rise_count;
assign dbg_pool.irq_combined_rise_count = scpu_dbg_irq_combined_rise_count;
// v269: VIC-internal $D019 ack counters
assign dbg_pool.vic_d019_wr_count       = scpu_dbg_vic_d019_wr_count;
assign dbg_pool.vic_resetraster_count   = scpu_dbg_vic_resetraster_count;
// v270: $D019 writer PC + sticky cpuDo OR
assign dbg_pool.d019_last_pc            = scpu_dbg_d019_last_pc;
assign dbg_pool.d019_seen_writes        = scpu_dbg_d019_seen_writes;
// v271: $D019 ack-write counter + ack-write PC
assign dbg_pool.d019_ack_count          = scpu_dbg_d019_ack_count;
assign dbg_pool.d019_ack_pc             = scpu_dbg_d019_ack_pc;
assign dbg_pool.cpu_sp                  = scpu_dbg_cpu_sp;
// v309 doom wedge: native BRK vector lo/hi
assign dbg_pool.brk_vec_lo              = scpu_dbg_brk_vec_lo;
assign dbg_pool.brk_vec_hi              = scpu_dbg_brk_vec_hi;
// v341 doom bitmap probe: page-flip handshake bytes
assign dbg_pool.mem_1d02                = scpu_dbg_mem_1d02;
assign dbg_pool.mem_1d04                = scpu_dbg_mem_1d04;
// v355 (2026-05-19): repurpose B6 = IRQ source levels nibble for Wolf3D
// wedge debug. B6 hi-nibble = {irq_vic_lvl, irq_cia1_lvl, irq_n_lvl,
// irq_ext_lvl}. Each bit is the active-low source line: 1 = no IRQ,
// 0 = IRQ asserted. When wedged with IF frozen, B6:F0 means combined
// IRQ is high (sourceless wedge — unexpected); B6:80 means only
// irq_vic_lvl is high (CIA1+REU+CART all stuck); B6:E0 = REU stuck;
// B6:B0 = CIA1 stuck. Low nibble stays 0 for now.
assign dbg_pool.vic_di_or               = {scpu_dbg_irq_vic_lvl, scpu_dbg_irq_cia1_lvl, scpu_dbg_irq_n_lvl, scpu_dbg_irq_ext_lvl, 4'b0000};
// v347 per-frame CPU-write counters for bank-0 SDRAM bitmap regions
assign dbg_pool.bm1_writes              = bm1_writes_lat;
assign dbg_pool.bm3_writes              = bm3_writes_lat;
// Milestone B (2026-05-25): bridge-internal probes — drive the
// clk_sys-synced 2-FF snapshots into the dbg_pool so the UART formatter
// can render " FS:# DI:## RQ:#### AK:#### VF:##" each vblank.
assign dbg_pool.bridge_fsm_state        = bridge_fsm_state_s2;
assign dbg_pool.bridge_last_bus_di      = bridge_last_bus_di_s2;
assign dbg_pool.bridge_req_count        = bridge_req_count_s2;
assign dbg_pool.bridge_ack_count        = bridge_ack_count_s2;
assign dbg_pool.bridge_vec_fetch_count  = bridge_vec_fetch_count_s2;
// Milestone B v2 (2026-05-26): vblank-snapped bridge probes.
assign dbg_pool.bridge_wait_dwell_max   = bridge_wait_dwell_max_s2;
assign dbg_pool.bridge_activity_flags   = bridge_activity_flags_s2;
assign dbg_pool.bridge_gap_max          = bridge_gap_max_s2;

`ifdef DBG_CAP_FRAME
cap_frame u_cap_frame (
	.clk          (clk_sys),
	.rst          (~reset_n),
	.vsync        (vsync),
	.o_frame_count(dbg_pool.frame_count)
);
`else
assign dbg_pool.frame_count = '0;
`endif
`endif // DBG_OVERLAY

fpga64_sid_iec #(.SCPU_MCP_ACTIVE(MILESTONE_B ? 1'b1 : 1'b0)) fpga64
(
	.clk32(clk_sys),
	.clk_cpu(clk_cpu),
	.reset_n(reset_n),
	.pause(freeze),
	.pause_out(c64_pause),
	.bios(status[15:14]),
	
	.turbo_mode({status[47] & ~disk_access, status[46]}),
	.turbo_speed(status[49:48]),

	.ps2_key(key),
	.kbd_reset((~reset_n & ~status[1]) | reset_keys),
	.shift_mod(~status[60:59]),

	.ramAddr(c64_addr),
	.ramDout(c64_data_out),
	.ramDin(c64_data_in),
	.ramCE(ram_ce),
	.ramWE(ram_we),

	.vic_variant(status[35:34]),
	.ntscmode(ntsc),
	.hsync(hsync),
	.vsync(vsync),
	.r(r),
	.g(g),
	.b(b),

	.game(game),
	.exrom(exrom),
	.UMAXromH(UMAXromH),
	.irq_n(1),
	.nmi_n(~nmi),
	.nmi_ack(nmi_ack),
	.freeze_key(freeze_key),
	.tape_play(tape_play),
	.mod_key(mod_key),
	.roml(romL),
	.romh(romH),
	.ioe(IOE),
	.iof(IOF),
	.iof_we_o(iof_we_latched),
	.iof_addr_o(iof_addr_latched),
	.iof_dout_o(iof_dout_latched),
	.iof_fall_pulse_o(iof_fall_pulse),
	.io_rom(io_rom),
	.io_ext(cart_oe | reu_oe | opl_en),
	.io_data(cart_oe ? cart_data : reu_oe ? reu_dout : opl_dout),
	
	.dma_req(dma_req),
	.dma_cycle(dma_cycle),
	.dma_addr(dma_addr),
	.dma_dout(dma_dout),
	.dma_din(dma_din),
	.dma_we(dma_we),
	.irq_ext_n(~reu_irq),

	.cia_mode(status[45]),

	.joya({(pd12_mode && !joy[9:8]) ? joyA_c64[6:5] : 2'b00, joyA_c64[4:0] | {1'b0, pd12_mode[1] & paddle_2_btn, pd12_mode[1] & paddle_1_btn, 2'b00} | {pd12_mode[0] & mouse_btn[0], 3'b000, pd12_mode[0] & mouse_btn[1]}}),
	.joyb({(pd34_mode && !joy[9:8]) ? joyB_c64[6:5] : 2'b00, joyB_c64[4:0] | {1'b0, pd34_mode[1] & paddle_4_btn, pd34_mode[1] & paddle_3_btn, 2'b00} | {pd34_mode[0] & mouse_btn[0], 3'b000, pd34_mode[0] & mouse_btn[1]}}),

	.pot1(pd12_mode[1] ? paddle_1 : pd12_mode[0] ? mouse_x : {8{joyA_c64[5]}}),
	.pot2(pd12_mode[1] ? paddle_2 : pd12_mode[0] ? mouse_y : {8{joyA_c64[6]}}),
	.pot3(pd34_mode[1] ? paddle_3 : pd34_mode[0] ? mouse_x : {8{joyB_c64[5]}}),
	.pot4(pd34_mode[1] ? paddle_4 : pd34_mode[0] ? mouse_y : {8{joyB_c64[6]}}),

	.io_cycle(io_cycle),
	.ext_cycle(ext_cycle),
	.refresh(refresh),

	.sid_ld_clk(clk_sys),
	.sid_ld_addr(sid_ld_addr),
	.sid_ld_data(sid_ld_data),
	.sid_ld_wr(sid_ld_wr),
	.sid_mode(status[22:20]),
	.sid_filter(2'b11),
	.sid_ver({status[16],status[13]}),
	.sid_cfg({status[68:67],status[65:64]}),
	.sid_fc_off_l(status[66] ? (13'h600 - {status[72:70],7'd0}) : 13'd0),
	.sid_fc_off_r(status[69] ? (13'h600 - {status[75:73],7'd0}) : 13'd0),
	.sid_digifix(~status[37]),
	.audio_l(audio_l),
	.audio_r(audio_r),

	.iec_data_o(c64_iec_data),
	.iec_atn_o(c64_iec_atn),
	.iec_clk_o(c64_iec_clk),
	.iec_data_i(drive_iec_data),
	.iec_clk_i(drive_iec_clk),

	.pb_i(pb_i),
	.pb_o(pb_o),
	.pa2_i(pa2_i),
	.pa2_o(pa2_o),
	.pc2_n_o(pc2_n_o),
	.flag2_n_i(flag2_n_i),
	.sp2_i(sp2_i),
	.sp2_o(sp2_o),
	.sp1_i(sp1_i),
	.sp1_o(sp1_o),
	.cnt2_i(cnt2_i),
	.cnt2_o(cnt2_o),
	.cnt1_i(cnt1_i),
	.cnt1_o(cnt1_o),

	.c64rom_addr(ioctl_addr[13:0]),
	.c64rom_data(ioctl_data),
	.c64rom_wr(load_rom && !ioctl_addr[16:14] && ioctl_download && ioctl_wr),

	.cass_write(cass_write),
	.cass_motor(cass_motor),
	.cass_sense(~tape_adc_act & (use_tape ? cass_sense : cass_rtc)),
	.cass_read(tape_adc_act ? ~tape_adc : cass_read),

	.supercpu_en(supercpu_enable),
	.supercpu_bank(supercpu_bank),
	.emu_mode_816(supercpu_emul),
	.cpu_has_bus(cpu_has_bus),
	// Layer 2 backpressure (Step 1, 2026-05-20): wire SDRAM ready into the
	// arbiter so Step 2 can gate cpu_cyc on it.
	.sdram_ready(sdram_ready),
	// Step 6 Phase 6a (2026-05-20): "dout_r is fresh" handshake. Consumer
	// (RDY-handshake gate) lands in Phase 6b.
	.sdram_data_valid(sdram_data_valid),

	.dbg_raster_line(scpu_dbg_raster),
	.dbg_d018       (scpu_dbg_d018),
	.dbg_d016       (scpu_dbg_d016),
	.dbg_dd00       (scpu_dbg_dd00),
	.dbg_d011       (scpu_dbg_d011),
	.dbg_cpu_pc_24  (scpu_dbg_cpu_pc),
	.dbg_p          (scpu_dbg_p),
	.dbg_dbr        (scpu_dbg_dbr),
	.dbg_dd00_write_pc    (scpu_dbg_dd00_pc),
	.dbg_dd00_write_count (scpu_dbg_dd00_count),
	.dbg_dd00_pc_v0       (scpu_dbg_dd00_pc_v0),
	.dbg_dd00_pc_v1       (scpu_dbg_dd00_pc_v1),
	.dbg_dd00_pc_v2       (scpu_dbg_dd00_pc_v2),
	.dbg_dd00_pc_v3       (scpu_dbg_dd00_pc_v3),
	.dbg_dd00_cnt_v0      (scpu_dbg_dd00_cnt_v0),
	.dbg_dd00_cnt_v1      (scpu_dbg_dd00_cnt_v1),
	.dbg_dd00_cnt_v2      (scpu_dbg_dd00_cnt_v2),
	.dbg_dd00_cnt_v3      (scpu_dbg_dd00_cnt_v3),
	.dbg_d018_last_pc     (scpu_dbg_d018_last_pc),
	.dbg_d018_count       (scpu_dbg_d018_count),
	.dbg_d018_bad_pc      (scpu_dbg_d018_bad_pc),
	.dbg_d018_bad_count   (scpu_dbg_d018_bad_count),
	.dbg_d018_bad_value   (scpu_dbg_d018_bad_value),
	.dbg_trace_pc0        (scpu_dbg_trace_pc0),
	.dbg_trace_pc1        (scpu_dbg_trace_pc1),
	.dbg_trace_pc2        (scpu_dbg_trace_pc2),
	.dbg_trace_pc3        (scpu_dbg_trace_pc3),
	.dbg_trace_op0        (scpu_dbg_trace_op0),
	.dbg_trace_op1        (scpu_dbg_trace_op1),
	.dbg_trace_op2        (scpu_dbg_trace_op2),
	.dbg_trace_op3        (scpu_dbg_trace_op3),
	.dbg_trace_frozen     (scpu_dbg_trace_frozen),
	.dbg_trace_pc4        (scpu_dbg_trace_pc4),
	.dbg_trace_pc5        (scpu_dbg_trace_pc5),
	.dbg_trace_op4        (scpu_dbg_trace_op4),
	.dbg_trace_op5        (scpu_dbg_trace_op5),
	.dbg_scr_write_pc     (scpu_dbg_scr_write_pc),
	.dbg_scr_write_count  (scpu_dbg_scr_write_count),
	.dbg_trace_pc6        (scpu_dbg_trace_pc6),
	.dbg_trace_pc7        (scpu_dbg_trace_pc7),
	.dbg_trace_op6        (scpu_dbg_trace_op6),
	.dbg_trace_op7        (scpu_dbg_trace_op7),
	.dbg_scr_write_jsr_a  (scpu_dbg_scr_write_jsr_a),
	.dbg_scr_write_jsr_b  (scpu_dbg_scr_write_jsr_b),
	.dbg_jsr_pc_t0        (scpu_dbg_jsr_pc_t0),
	.dbg_jsr_pc_t1        (scpu_dbg_jsr_pc_t1),
	.dbg_jsr_pc_t2        (scpu_dbg_jsr_pc_t2),
	.dbg_jsr_pc_t3        (scpu_dbg_jsr_pc_t3),
	.dbg_jmp_tgt_t0       (scpu_dbg_jmp_tgt_t0),
	.dbg_jmp_tgt_t1       (scpu_dbg_jmp_tgt_t1),
	.dbg_jmp_tgt_t2       (scpu_dbg_jmp_tgt_t2),
	.dbg_jmp_tgt_t3       (scpu_dbg_jmp_tgt_t3),
	.dbg_mem_0314         (scpu_dbg_mem_0314),
	.dbg_mem_0315         (scpu_dbg_mem_0315),
	.dbg_mem_00           (scpu_dbg_mem_00),
	.dbg_mem_01           (scpu_dbg_mem_01),
	.dbg_op_count         (scpu_dbg_op_count),
	.dbg_cur_op           (scpu_dbg_cur_op),
	.dbg_wloop_lda_lo     (scpu_dbg_wloop_lda_lo),
	.dbg_wloop_lda_hi     (scpu_dbg_wloop_lda_hi),
	.dbg_wloop_sbc_lo     (scpu_dbg_wloop_sbc_lo),
	.dbg_wloop_sbc_hi     (scpu_dbg_wloop_sbc_hi),
	.dbg_wloop_ldx_lo     (scpu_dbg_wloop_ldx_lo),
	.dbg_wloop_ldx_hi     (scpu_dbg_wloop_ldx_hi),
	.dbg_wloop_val_2906   (scpu_dbg_wloop_val_2906),
	.dbg_wloop_val_4903   (scpu_dbg_wloop_val_4903),
	.dbg_wloop_val_f634   (scpu_dbg_wloop_val_f634),
	.dbg_wloop_sta1_lo    (scpu_dbg_wloop_sta1_lo),
	.dbg_wloop_sta1_hi    (scpu_dbg_wloop_sta1_hi),
	.dbg_wloop_sta2_lo    (scpu_dbg_wloop_sta2_lo),
	.dbg_wloop_sta2_hi    (scpu_dbg_wloop_sta2_hi),
	.dbg_wloop_sta3_lo    (scpu_dbg_wloop_sta3_lo),
	.dbg_wloop_sta3_hi    (scpu_dbg_wloop_sta3_hi),
	.dbg_wloop_inc_lo     (scpu_dbg_wloop_inc_lo),
	.dbg_wloop_inc_hi     (scpu_dbg_wloop_inc_hi),
	.dbg_wloop_lda1_lo    (scpu_dbg_wloop_lda1_lo),
	.dbg_wloop_lda1_hi    (scpu_dbg_wloop_lda1_hi),
	.dbg_wloop_lda2_lo    (scpu_dbg_wloop_lda2_lo),
	.dbg_wloop_lda2_hi    (scpu_dbg_wloop_lda2_hi),
	.dbg_wloop_adc_lo     (scpu_dbg_wloop_adc_lo),
	.dbg_wloop_adc_hi     (scpu_dbg_wloop_adc_hi),
	.dbg_wloop_rb0        (scpu_dbg_wloop_rb0),
	.dbg_wloop_rb1        (scpu_dbg_wloop_rb1),
	.dbg_wloop_rb2        (scpu_dbg_wloop_rb2),
	.dbg_wloop_rb3        (scpu_dbg_wloop_rb3),
	.dbg_wloop_rb4        (scpu_dbg_wloop_rb4),
	.dbg_wloop_rb5        (scpu_dbg_wloop_rb5),
	.dbg_wloop_rb6        (scpu_dbg_wloop_rb6),
	.dbg_wloop_rb7        (scpu_dbg_wloop_rb7),
	.dbg_wloop_rb8        (scpu_dbg_wloop_rb8),
	.dbg_wloop_rb9        (scpu_dbg_wloop_rb9),
	.dbg_wloop_rb10       (scpu_dbg_wloop_rb10),
	.dbg_wloop_rb11       (scpu_dbg_wloop_rb11),
	.dbg_wloop_rb12       (scpu_dbg_wloop_rb12),
	.dbg_wloop_w2906_cnt  (scpu_dbg_wloop_w2906_cnt),
	.dbg_wloop_w2906_val  (scpu_dbg_wloop_w2906_val),
	.dbg_wloop_rb13       (scpu_dbg_wloop_rb13),
	.dbg_wloop_rb14       (scpu_dbg_wloop_rb14),
	.dbg_wloop_rb15       (scpu_dbg_wloop_rb15),
	.dbg_wloop_rb16       (scpu_dbg_wloop_rb16),
	.dbg_wloop_rb17       (scpu_dbg_wloop_rb17),
	.dbg_wloop_rb18       (scpu_dbg_wloop_rb18),
	.dbg_wloop_rb19       (scpu_dbg_wloop_rb19),
	.dbg_wloop_rb20       (scpu_dbg_wloop_rb20),
	.dbg_wloop_rb21       (scpu_dbg_wloop_rb21),
	.dbg_wloop_rb22       (scpu_dbg_wloop_rb22),
	.dbg_wloop_rb23       (scpu_dbg_wloop_rb23),
	.dbg_wloop_rb24       (scpu_dbg_wloop_rb24),
	.dbg_wloop_rb25       (scpu_dbg_wloop_rb25),
	.dbg_wloop_rb26       (scpu_dbg_wloop_rb26),
	.dbg_wloop_rb27       (scpu_dbg_wloop_rb27),
	.dbg_wloop_rb28       (scpu_dbg_wloop_rb28),
	.dbg_wloop_rb29       (scpu_dbg_wloop_rb29),
	.dbg_wloop_rb30       (scpu_dbg_wloop_rb30),
	.dbg_wloop_rb31       (scpu_dbg_wloop_rb31),
	.dbg_wloop_rb32       (scpu_dbg_wloop_rb32),
	.dbg_wloop_rb33       (scpu_dbg_wloop_rb33),
	.dbg_wloop_rb34       (scpu_dbg_wloop_rb34),
	.dbg_wloop_rb35       (scpu_dbg_wloop_rb35),
	.dbg_wloop_rb36       (scpu_dbg_wloop_rb36),
	.dbg_wloop_d292e      (scpu_dbg_wloop_d292e),
	.dbg_wloop_d2930      (scpu_dbg_wloop_d2930),
	.dbg_wloop_w292e_cnt  (scpu_dbg_wloop_w292e_cnt),
	.dbg_wloop_w292e_val  (scpu_dbg_wloop_w292e_val),
	.dbg_wloop_w2930_cnt  (scpu_dbg_wloop_w2930_cnt),
	.dbg_wloop_w2930_val  (scpu_dbg_wloop_w2930_val),
	.dbg_wloop_w292e_pc   (scpu_dbg_wloop_w292e_pc),
	.dbg_wloop_w2930_pc   (scpu_dbg_wloop_w2930_pc),
	.dbg_wloop_wb0        (scpu_dbg_wloop_wb0),
	.dbg_wloop_wb1        (scpu_dbg_wloop_wb1),
	.dbg_wloop_wb2        (scpu_dbg_wloop_wb2),
	.dbg_wloop_wb3        (scpu_dbg_wloop_wb3),
	.dbg_wloop_wb4        (scpu_dbg_wloop_wb4),
	.dbg_wloop_wb5        (scpu_dbg_wloop_wb5),
	.dbg_wloop_wb6        (scpu_dbg_wloop_wb6),
	.dbg_wloop_wb7        (scpu_dbg_wloop_wb7),
	.dbg_wloop_wb8        (scpu_dbg_wloop_wb8),
	.dbg_wloop_wb9        (scpu_dbg_wloop_wb9),
	.dbg_wloop_wb10       (scpu_dbg_wloop_wb10),
	.dbg_wloop_wb11       (scpu_dbg_wloop_wb11),
	.dbg_wloop_wb12       (scpu_dbg_wloop_wb12),
	.dbg_wloop_wb13       (scpu_dbg_wloop_wb13),
	.dbg_wloop_wb14       (scpu_dbg_wloop_wb14),
	.dbg_wloop_wb15       (scpu_dbg_wloop_wb15),
	.dbg_wloop_wb16       (scpu_dbg_wloop_wb16),
	.dbg_wloop_wb17       (scpu_dbg_wloop_wb17),
	.dbg_wloop_wb18       (scpu_dbg_wloop_wb18),
	.dbg_wloop_wb19       (scpu_dbg_wloop_wb19),
	.dbg_wloop_wb20       (scpu_dbg_wloop_wb20),
	.dbg_wloop_wb21       (scpu_dbg_wloop_wb21),
	.dbg_wloop_wb22       (scpu_dbg_wloop_wb22),
	.dbg_wloop_wb23       (scpu_dbg_wloop_wb23),
	.dbg_wloop_wb24       (scpu_dbg_wloop_wb24),
	.dbg_wloop_wb25       (scpu_dbg_wloop_wb25),
	.dbg_wloop_wb26       (scpu_dbg_wloop_wb26),
	.dbg_wloop_wb27       (scpu_dbg_wloop_wb27),
	.dbg_wloop_wb28       (scpu_dbg_wloop_wb28),
	.dbg_wloop_wb29       (scpu_dbg_wloop_wb29),
	.dbg_wloop_wb30       (scpu_dbg_wloop_wb30),
	.dbg_wloop_wb31       (scpu_dbg_wloop_wb31),
	.dbg_wloop_wb32       (scpu_dbg_wloop_wb32),
	.dbg_wloop_wb33       (scpu_dbg_wloop_wb33),
	.dbg_s89_cnt          (scpu_dbg_s89_cnt),
	.dbg_s89_addr0_lo     (scpu_dbg_s89_addr0_lo),
	.dbg_s89_addr0_hi     (scpu_dbg_s89_addr0_hi),
	.dbg_s89_val0         (scpu_dbg_s89_val0),
	.dbg_s89_pc0_lo       (scpu_dbg_s89_pc0_lo),
	.dbg_s89_pc0_hi       (scpu_dbg_s89_pc0_hi),
	.dbg_s89_pc0_bk       (scpu_dbg_s89_pc0_bk),
	.dbg_s89_addrL_lo     (scpu_dbg_s89_addrL_lo),
	.dbg_s89_addrL_hi     (scpu_dbg_s89_addrL_hi),
	.dbg_s89_valL         (scpu_dbg_s89_valL),
	.dbg_s80005c_cnt      (scpu_dbg_s80005c_cnt),
	.dbg_s80005c_p0       (scpu_dbg_s80005c_p0),
	.dbg_s80005c_pc1_lo   (scpu_dbg_s80005c_pc1_lo),
	.dbg_s80005c_pc1_hi   (scpu_dbg_s80005c_pc1_hi),
	.dbg_s80005c_pc2_lo   (scpu_dbg_s80005c_pc2_lo),
	.dbg_s80005c_pc2_hi   (scpu_dbg_s80005c_pc2_hi),
	.dbg_s0800_cnt        (scpu_dbg_s0800_cnt),
	.dbg_s0800_val        (scpu_dbg_s0800_val),
	.dbg_s0800_pc_lo      (scpu_dbg_s0800_pc_lo),
	.dbg_s0800_pc_hi      (scpu_dbg_s0800_pc_hi),
	.dbg_s0800_pc_bk      (scpu_dbg_s0800_pc_bk),
	.dbg_s0800r_e0v       (scpu_dbg_s0800r_e0v),
	.dbg_s0800r_e0p       (scpu_dbg_s0800r_e0p),
	.dbg_s0800r_e1v       (scpu_dbg_s0800r_e1v),
	.dbg_s0800r_e1p       (scpu_dbg_s0800r_e1p),
	.dbg_s0800r_e2v       (scpu_dbg_s0800r_e2v),
	.dbg_s0800r_e2p       (scpu_dbg_s0800r_e2p),
	.dbg_s0800r_e3v       (scpu_dbg_s0800r_e3v),
	.dbg_s0800r_e3p       (scpu_dbg_s0800r_e3p),
	.dbg_s28da_cnt        (scpu_dbg_s28da_cnt),
	.dbg_s28da_val        (scpu_dbg_s28da_val),
	.dbg_s28da_pc_lo      (scpu_dbg_s28da_pc_lo),
	.dbg_s28da_pc_hi      (scpu_dbg_s28da_pc_hi),
	.dbg_s28da_pc_bk      (scpu_dbg_s28da_pc_bk),
	.dbg_s390f_cnt        (scpu_dbg_s390f_cnt),
	.dbg_s390f_val        (scpu_dbg_s390f_val),
	.dbg_s390f_pc_lo      (scpu_dbg_s390f_pc_lo),
	.dbg_s390f_pc_hi      (scpu_dbg_s390f_pc_hi),
	.dbg_s390f_pc_bk      (scpu_dbg_s390f_pc_bk),
	.dbg_s3527_cnt        (scpu_dbg_s3527_cnt),
	.dbg_s3527_val        (scpu_dbg_s3527_val),
	.dbg_s3527_pc_lo      (scpu_dbg_s3527_pc_lo),
	.dbg_s3527_pc_hi      (scpu_dbg_s3527_pc_hi),
	.dbg_s3527_pc_bk      (scpu_dbg_s3527_pc_bk),
	.dbg_scpu_iclr        (scpu_dbg_scpu_iclr),
	.dbg_irq_vec_count    (scpu_dbg_irq_vec_count),
	.dbg_min_p            (scpu_dbg_min_p),
	.dbg_rti_count        (scpu_dbg_rti_count),
	.dbg_nmi_vec_count    (scpu_dbg_nmi_vec_count),
	.dbg_call_depth       (scpu_dbg_call_depth),
	.dbg_call_depth_maxabs (scpu_dbg_call_depth_maxabs),
	.dbg_vecfetch_addr    (scpu_dbg_vecfetch_addr),
	.dbg_jmlvec_hi        (scpu_dbg_jmlvec_hi),
	.dbg_jmlvec_bank      (scpu_dbg_jmlvec_bank),
	.dbg_last_07b9        (scpu_dbg_last_07b9),
	.dbg_d019_wr_count    (scpu_dbg_d019_wr_count),
	.dbg_dc0d_rd_count    (scpu_dbg_dc0d_rd_count),
	.dbg_irq_fall_count   (scpu_dbg_irq_fall_count),
	.dbg_irq_cia1_fall_count (scpu_dbg_irq_cia1_fall_count),
	.dbg_cia1_imr           (scpu_dbg_cia1_imr),
	.dbg_cia1_cra           (scpu_dbg_cia1_cra),
	.dbg_cia1_timer_a       (scpu_dbg_cia1_timer_a),
	.dbg_cia1_timer_a_latch (scpu_dbg_cia1_timer_a_latch),
	.dbg_cia1_icr           (scpu_dbg_cia1_icr),
	.dbg_cia2_imr           (scpu_dbg_cia2_imr),
	.dbg_cia2_cra           (scpu_dbg_cia2_cra),
	.dbg_cia2_pra           (scpu_dbg_cia2_pra),
	.dbg_cia2_prb           (scpu_dbg_cia2_prb),
	.dbg_cia2_ddra          (scpu_dbg_cia2_ddra),
	.dbg_cia2_ddrb          (scpu_dbg_cia2_ddrb),
	.dbg_irq_vic_lvl      (scpu_dbg_irq_vic_lvl),
	.dbg_irq_cia1_lvl     (scpu_dbg_irq_cia1_lvl),
	.dbg_irq_n_lvl        (scpu_dbg_irq_n_lvl),
	.dbg_irq_ext_lvl      (scpu_dbg_irq_ext_lvl),
	.dbg_d019_last_val    (scpu_dbg_d019_last_val),
	.dbg_d019_last_read   (scpu_dbg_d019_last_read),
	.dbg_d019_seen_bits   (scpu_dbg_d019_seen_bits),
	.dbg_d01a_last_val    (scpu_dbg_d01a_last_val),
	.dbg_d015_last_val    (scpu_dbg_d015_last_val),
	.dbg_d015_last_pc     (scpu_dbg_d015_last_pc),
	.dbg_d015_wr_count    (scpu_dbg_d015_wr_count),
	.dbg_d017_last_val    (scpu_dbg_d017_last_val),
	.dbg_d01b_last_val    (scpu_dbg_d01b_last_val),
	.dbg_d01c_last_val    (scpu_dbg_d01c_last_val),
	.dbg_d01d_last_val    (scpu_dbg_d01d_last_val),
	.dbg_d000_last_val    (scpu_dbg_d000_last_val),
	.dbg_d001_last_val    (scpu_dbg_d001_last_val),
	.dbg_d001_last_pc     (scpu_dbg_d001_last_pc),
	.dbg_d002_last_val    (scpu_dbg_d002_last_val),
	.dbg_d003_last_val    (scpu_dbg_d003_last_val),
	.dbg_d010_last_val    (scpu_dbg_d010_last_val),
	.dbg_p_set_pc         (scpu_dbg_p_set_pc),
	.dbg_p_clr_pc         (scpu_dbg_p_clr_pc),
	.dbg_p_set_count      (scpu_dbg_p_set_count),
	.dbg_p_clr_count      (scpu_dbg_p_clr_count),
	.dbg_p_opfetch_min    (scpu_dbg_p_opfetch_min),
	.dbg_vec_lo           (scpu_dbg_vec_lo),
	.dbg_vec_hi           (scpu_dbg_vec_hi),
	.dbg_mem_314          (scpu_dbg_mem_314),
	.dbg_mem_315          (scpu_dbg_mem_315),
	.dbg_mem_62           (scpu_dbg_mem_62),
	.dbg_mem_63           (scpu_dbg_mem_63),
	.dbg_mem_64           (scpu_dbg_mem_64),
	.dbg_io_at_vec        (scpu_dbg_io_at_vec),
	.dbg_mem_65           (scpu_dbg_mem_65),
	.dbg_mem_66           (scpu_dbg_mem_66),
	.dbg_mem_67           (scpu_dbg_mem_67),
	.dbg_mem_68           (scpu_dbg_mem_68),
	.dbg_mem_69           (scpu_dbg_mem_69),
	.dbg_mem_6A           (scpu_dbg_mem_6A),
	.dbg_mem_6B           (scpu_dbg_mem_6B),
	.dbg_mem_6C           (scpu_dbg_mem_6C),
	.dbg_mem_6D           (scpu_dbg_mem_6D),
	.dbg_mem_6E           (scpu_dbg_mem_6E),
	.dbg_mem_6F           (scpu_dbg_mem_6F),
	.dbg_mem_70           (scpu_dbg_mem_70),
	.dbg_mem_71           (scpu_dbg_mem_71),
	.dbg_mem_72           (scpu_dbg_mem_72),
	.dbg_mem_73           (scpu_dbg_mem_73),
	.dbg_mem_74           (scpu_dbg_mem_74),
	.dbg_mem_75           (scpu_dbg_mem_75),
	.dbg_mem_76           (scpu_dbg_mem_76),
	.dbg_mem_77           (scpu_dbg_mem_77),
	.dbg_mem_78           (scpu_dbg_mem_78),
	.dbg_disp_target_pc   (scpu_dbg_disp_target_pc),
	.dbg_mem_3380         (scpu_dbg_mem_3380),
	.dbg_mem_3381         (scpu_dbg_mem_3381),
	.dbg_mem_3382         (scpu_dbg_mem_3382),
	.dbg_mem_3383         (scpu_dbg_mem_3383),
	.dbg_mem_3384         (scpu_dbg_mem_3384),
	.dbg_mem_3385         (scpu_dbg_mem_3385),
	.dbg_mem_3386         (scpu_dbg_mem_3386),
	.dbg_mem_3387         (scpu_dbg_mem_3387),
	.dbg_mem_3388         (scpu_dbg_mem_3388),
	.dbg_mem_3389         (scpu_dbg_mem_3389),
	.dbg_mem_338A         (scpu_dbg_mem_338A),
	.dbg_mem_338B         (scpu_dbg_mem_338B),
	.dbg_mem_338C         (scpu_dbg_mem_338C),
	.dbg_mem_338D         (scpu_dbg_mem_338D),
	.dbg_mem_338E         (scpu_dbg_mem_338E),
	.dbg_mem_338F         (scpu_dbg_mem_338F),
	.dbg_mem_9F09         (scpu_dbg_mem_9F09),
	.dbg_mem_9F0A         (scpu_dbg_mem_9F0A),
	.dbg_mem_9F0B         (scpu_dbg_mem_9F0B),
	.dbg_mem_9F0C         (scpu_dbg_mem_9F0C),
	.dbg_mem_9F0D         (scpu_dbg_mem_9F0D),
	.dbg_mem_9F0E         (scpu_dbg_mem_9F0E),
	.dbg_mem_9F0F         (scpu_dbg_mem_9F0F),
	.dbg_mem_9F10         (scpu_dbg_mem_9F10),
	.dbg_mem_9F11         (scpu_dbg_mem_9F11),
	.dbg_mem_9F12         (scpu_dbg_mem_9F12),
	.dbg_mem_9F13         (scpu_dbg_mem_9F13),
	.dbg_mem_9F14         (scpu_dbg_mem_9F14),
	.dbg_mem_9F15         (scpu_dbg_mem_9F15),
	.dbg_mem_9F16         (scpu_dbg_mem_9F16),
	.dbg_mem_9F17         (scpu_dbg_mem_9F17),
	.dbg_mem_9F18         (scpu_dbg_mem_9F18),
	.dbg_disp2_target_pc  (scpu_dbg_disp2_target_pc),
	.dbg_pc33_t0          (scpu_dbg_pc33_t0),
	.dbg_pc33_t1          (scpu_dbg_pc33_t1),
	.dbg_pc33_t2          (scpu_dbg_pc33_t2),
	.dbg_pc33_t3          (scpu_dbg_pc33_t3),
	.dbg_wr70_pc          (scpu_dbg_wr70_pc),
	.dbg_wr71_pc          (scpu_dbg_wr71_pc),
	.dbg_rti_pc           (scpu_dbg_rti_pc),
	.dbg_rti_h1           (scpu_dbg_rti_h1),
	.dbg_rti_h2           (scpu_dbg_rti_h2),
	// v245
	.dbg_mem_335D         (scpu_dbg_mem_335D),
	.dbg_mem_335E         (scpu_dbg_mem_335E),
	.dbg_mem_335F         (scpu_dbg_mem_335F),
	.dbg_mem_3360         (scpu_dbg_mem_3360),
	.dbg_mem_3361         (scpu_dbg_mem_3361),
	.dbg_mem_3362         (scpu_dbg_mem_3362),
	.dbg_mem_3363         (scpu_dbg_mem_3363),
	.dbg_mem_3364         (scpu_dbg_mem_3364),
	.dbg_mem_3365         (scpu_dbg_mem_3365),
	.dbg_mem_3366         (scpu_dbg_mem_3366),
	.dbg_mem_3367         (scpu_dbg_mem_3367),
	.dbg_mem_3368         (scpu_dbg_mem_3368),
	.dbg_mem_3369         (scpu_dbg_mem_3369),
	.dbg_mem_336A         (scpu_dbg_mem_336A),
	.dbg_mem_336B         (scpu_dbg_mem_336B),
	.dbg_mem_336C         (scpu_dbg_mem_336C),
	.dbg_mem_3300         (scpu_dbg_mem_3300),
	.dbg_mem_3301         (scpu_dbg_mem_3301),
	.dbg_mem_3302         (scpu_dbg_mem_3302),
	.dbg_mem_3303         (scpu_dbg_mem_3303),
	.dbg_mem_3304         (scpu_dbg_mem_3304),
	.dbg_mem_3305         (scpu_dbg_mem_3305),
	.dbg_mem_3306         (scpu_dbg_mem_3306),
	.dbg_mem_3307         (scpu_dbg_mem_3307),
	.dbg_mem_3100         (scpu_dbg_mem_3100),
	.dbg_mem_3101         (scpu_dbg_mem_3101),
	.dbg_mem_3102         (scpu_dbg_mem_3102),
	.dbg_mem_3103         (scpu_dbg_mem_3103),
	.dbg_mem_3104         (scpu_dbg_mem_3104),
	.dbg_mem_3105         (scpu_dbg_mem_3105),
	.dbg_mem_3106         (scpu_dbg_mem_3106),
	.dbg_mem_3107         (scpu_dbg_mem_3107),
	.dbg_wr70_val         (scpu_dbg_wr70_val),
	.dbg_wr71_val         (scpu_dbg_wr71_val),
	// v246
	.dbg_mem_79           (scpu_dbg_mem_79),
	.dbg_mem_7A           (scpu_dbg_mem_7A),
	.dbg_mem_7B           (scpu_dbg_mem_7B),
	.dbg_mem_7C           (scpu_dbg_mem_7C),
	.dbg_mem_7D           (scpu_dbg_mem_7D),
	.dbg_mem_7E           (scpu_dbg_mem_7E),
	.dbg_mem_7F           (scpu_dbg_mem_7F),
	.dbg_cnt_3200         (scpu_dbg_cnt_3200),
	.dbg_cnt_3100         (scpu_dbg_cnt_3100),
	// v247
	// v259 DL gate variables
	.dbg_mem_40           (scpu_dbg_mem_40),
	.dbg_mem_44           (scpu_dbg_mem_44),
	.dbg_mem_5C           (scpu_dbg_mem_5C),
	// v260 main/irq PC + counters + mem_45
	.dbg_pc_main          (scpu_dbg_pc_main),
	.dbg_pc_irq           (scpu_dbg_pc_irq),
	.dbg_mem_45           (scpu_dbg_mem_45),
	.dbg_cnt_pc_30        (scpu_dbg_cnt_pc_30),
	.dbg_cnt_pc_97        (scpu_dbg_cnt_pc_97),
	.dbg_mem_5B           (scpu_dbg_mem_5B),
	.dbg_wr5B_pc          (scpu_dbg_wr5B_pc),
	.dbg_wr5B_val         (scpu_dbg_wr5B_val),
	.dbg_wr_df01_pc       (scpu_dbg_wr_df01_pc),
	.dbg_wr_df01_val      (scpu_dbg_wr_df01_val),
	.dbg_cnt_df01         (scpu_dbg_cnt_df01),
	.dbg_mem_80           (scpu_dbg_mem_80),
	.dbg_mem_81           (scpu_dbg_mem_81),
	.dbg_mem_82           (scpu_dbg_mem_82),
	.dbg_mem_83           (scpu_dbg_mem_83),
	.dbg_mem_84           (scpu_dbg_mem_84),
	.dbg_mem_85           (scpu_dbg_mem_85),
	.dbg_mem_86           (scpu_dbg_mem_86),
	.dbg_mem_87           (scpu_dbg_mem_87),
	.dbg_mem_88           (scpu_dbg_mem_88),
	.dbg_mem_89           (scpu_dbg_mem_89),
	.dbg_mem_8A           (scpu_dbg_mem_8A),
	.dbg_mem_8B           (scpu_dbg_mem_8B),
	// v249
	.dbg_mem_8C           (scpu_dbg_mem_8C),
	.dbg_mem_02           (scpu_dbg_mem_02),
	.dbg_mem_03           (scpu_dbg_mem_03),
	.dbg_wr02_pc          (scpu_dbg_wr02_pc),
	.dbg_wr02_val         (scpu_dbg_wr02_val),
	.dbg_wr03_pc          (scpu_dbg_wr03_pc),
	.dbg_wr03_val         (scpu_dbg_wr03_val),
	.dbg_cnt_wr02         (scpu_dbg_cnt_wr02),
	.dbg_cnt_wr02_chg     (scpu_dbg_cnt_wr02_chg),
	.dbg_wr02_v0          (scpu_dbg_wr02_v0),
	.dbg_wr02_v1          (scpu_dbg_wr02_v1),
	.dbg_wr02_v2          (scpu_dbg_wr02_v2),
	.dbg_wr02_v3          (scpu_dbg_wr02_v3),
	.dbg_wr02_y           (scpu_dbg_wr02_y),
	.dbg_wr02_x           (scpu_dbg_wr02_x),
	// 2026-05-09 doom-wait probe
	.dbg_rd07xx_addr      (scpu_dbg_rd07xx_addr),
	.dbg_rd07xx_data      (scpu_dbg_rd07xx_data),
	.dbg_p_irq_t0         (scpu_dbg_p_irq_t0),
	.dbg_p_irq_t1         (scpu_dbg_p_irq_t1),
	.dbg_p_irq_t2         (scpu_dbg_p_irq_t2),
	.dbg_p_irq_t3         (scpu_dbg_p_irq_t3),
	.dbg_wr5C_v0          (scpu_dbg_wr5C_v0),
	.dbg_wr5C_v1          (scpu_dbg_wr5C_v1),
	.dbg_wr5C_v2          (scpu_dbg_wr5C_v2),
	.dbg_wr5C_v3          (scpu_dbg_wr5C_v3),
	.dbg_cnt_wr5C         (scpu_dbg_cnt_wr5C),
	.dbg_d012_write_cycles(scpu_dbg_d012_write_cycles),
	.dbg_d012_last_val    (scpu_dbg_d012_last_val),
	.dbg_raster_at_d012   (scpu_dbg_raster_at_d012),
	.dbg_d012_last_pc     (scpu_dbg_d012_last_pc),
	.dbg_d012_wr_count    (scpu_dbg_d012_wr_count),
	.dbg_irq_vic_rise_count     (scpu_dbg_irq_vic_rise_count),
	.dbg_irq_combined_rise_count(scpu_dbg_irq_combined_rise_count),
	.dbg_vic_d019_wr_count      (scpu_dbg_vic_d019_wr_count),
	.dbg_vic_resetraster_count  (scpu_dbg_vic_resetraster_count),
	.dbg_d019_last_pc           (scpu_dbg_d019_last_pc),
	.dbg_d019_seen_writes       (scpu_dbg_d019_seen_writes),
	.dbg_d019_ack_count         (scpu_dbg_d019_ack_count),
	.dbg_d019_ack_pc            (scpu_dbg_d019_ack_pc),
	.dbg_cpu_sp                 (scpu_dbg_cpu_sp),
	.dbg_brk_vec_lo             (scpu_dbg_brk_vec_lo),
	.dbg_brk_vec_hi             (scpu_dbg_brk_vec_hi),
	.dbg_mem_1d02               (scpu_dbg_mem_1d02),
	.dbg_mem_1d04               (scpu_dbg_mem_1d04),
	.dbg_vic_di_or              (scpu_dbg_vic_di_or),
	// Milestone B (2026-05-25): bridge-internal UART probes.
	.dbg_bridge_fsm_state       (scpu_dbg_bridge_fsm_state),
	.dbg_bridge_last_bus_di     (scpu_dbg_bridge_last_bus_di),
	.dbg_bridge_req_count       (scpu_dbg_bridge_req_count),
	.dbg_bridge_ack_count       (scpu_dbg_bridge_ack_count),
	.dbg_bridge_vec_fetch_count (scpu_dbg_bridge_vec_fetch_count),
	// Milestone B v2 (2026-05-26 — Codex Design 3): vblank-snapped probes.
	.dbg_bridge_wait_dwell_max  (scpu_dbg_bridge_wait_dwell_max),
	.dbg_bridge_activity_flags  (scpu_dbg_bridge_activity_flags),
	.dbg_bridge_gap_max         (scpu_dbg_bridge_gap_max),
	// Milestone A Option (b): SuperRAM-only HIT gate for sdram_pm.
	.scpu_fast_path_o           (scpu_fast_path),
	// more-turbo iter-4d (2026-05-30): read-only cpu_cache hit-rate observer.
	.dbg_cache_hr               (scpu_dbg_cache_hr),
	.dbg_cache_hw               (scpu_dbg_cache_hw)
);

wire [7:0] mouse_x;
wire [7:0] mouse_y;
wire [1:0] mouse_btn;

c1351 mouse
(
	.clk_sys(clk_sys),
	.reset(~reset_n),

	.ps2_mouse(ps2_mouse),
	
	.potX(mouse_x),
	.potY(mouse_y),
	.button(mouse_btn)
);

wire       c64_iec_clk;
wire       c64_iec_data;
wire       c64_iec_atn;

wire       drive_iec_clk  = drive_iec_clk_o  & ext_iec_clk;
wire       drive_iec_data = drive_iec_data_o & ext_iec_data;

wire [7:0] drive_par_i;
wire       drive_stb_i;
wire [7:0] drive_par_o;
wire       drive_stb_o;
wire       drive_iec_clk_o;
wire       drive_iec_data_o;
wire       drive_reset = ~reset_n | status[6] | (load_c1581 & ioctl_download);

wire [1:0] drive_led;
wire       disk_ready;

reg [1:0] drive_mounted = 0;
reg [1:0] old_img_mounted;

always @(posedge clk_sys) begin 
	old_img_mounted <= img_mounted;
	if(img_mounted[0]) drive_mounted[0] <= |img_size;
	if(img_mounted[1]) drive_mounted[1] <= |img_size;
end

wire mounted_0 = ~old_img_mounted[0] & img_mounted[0];
wire mounted_1 = ~old_img_mounted[1] & img_mounted[1];
wire img_readonly_wp = img_readonly | (mounted_0 & status[76]) | (mounted_1 & status[77]);

iec_drive iec_drive
(
	.clk(clk_sys),
	.reset({drive_reset | ((!status[56:55]) ? ~drive_mounted[1] : status[56]),
		     drive_reset | ((!status[58:57]) ? ~drive_mounted[0] : status[58])}),

	.ce(drive_ce),

	.iec_atn_i(c64_iec_atn),
	.iec_data_i(c64_iec_data & ext_iec_data),
	.iec_clk_i(c64_iec_clk & ext_iec_clk),
	.iec_data_o(drive_iec_data_o),
	.iec_clk_o(drive_iec_clk_o),

	.pause(c64_pause),

	.img_mounted(img_mounted),
	.img_size(img_size),
	.img_readonly(img_readonly_wp),
	.img_type(&ioctl_index[7:6] ? 2'b11 : 2'b01),
	.drive_rpm(status[80:78]),
	.drive_wobble(status[81]),

	.led(drive_led),
	.disk_ready(disk_ready),

	.par_data_i(drive_par_i),
	.par_stb_i(drive_stb_i),
	.par_data_o(drive_par_o),
	.par_stb_o(drive_stb_o),

	.clk_sys(clk_sys),

	.sd_lba(sd_lba),
	.sd_blk_cnt(sd_blk_cnt),
	.sd_rd(sd_rd),
	.sd_wr(sd_wr),
	.sd_ack(sd_ack),
	.sd_buff_addr(sd_buff_addr),
	.sd_buff_dout(sd_buff_dout),
	.sd_buff_din(sd_buff_din),
	.sd_buff_wr(sd_buff_wr),

	.rom_addr(load_rom ? (ioctl_addr[15:0] - 16'h4000) : {1'b1,ioctl_addr[14:0]}),
	.rom_data(ioctl_data),
	.rom_wr(((load_rom && ioctl_addr[16:14]) || load_c1581) && ioctl_download && ioctl_wr),
	.rom_std(status[14])
);

reg drive_ce;
always @(posedge clk_sys) begin
	int sum = 0;
	int msum;
	
	msum <= ntsc ? 32727264 : 31527954;

	drive_ce <= 0;
	sum = sum + 16000000;
	if(sum >= msum) begin
		sum = sum - msum;
		drive_ce <= 1;
	end
end

wire disk_parport = ~status[44];

reg disk_access;
always @(posedge clk_sys) begin
	reg c64_iec_clk_old, drive_iec_clk_old, drive_stb_i_old, drive_stb_o_old;
	integer to = 0;

	c64_iec_clk_old <= c64_iec_clk;
	drive_iec_clk_old <= drive_iec_clk;
	drive_stb_i_old <= drive_stb_i;
	drive_stb_o_old <= drive_stb_o;
	
	if(((c64_iec_clk_old != c64_iec_clk) || (drive_iec_clk_old != drive_iec_clk)) || 
		(disk_parport && ((drive_stb_i_old != drive_stb_i) || (drive_stb_o_old != drive_stb_o))))
	begin
		disk_access <= 1;
		to <= 16000000; // 0.5s
	end
	else if(to) to <= to - 1;
	else disk_access <= 0;
end

wire ext_iec_en   = status[25];
wire ext_iec_clk  = USER_IN[2] | ~ext_iec_en;
wire ext_iec_data = USER_IN[4] | ~ext_iec_en;

assign USER_OUT[2] = (c64_iec_clk & drive_iec_clk_o)  | ~ext_iec_en;
assign USER_OUT[3] = (reset_n & ~status[6]) | ~ext_iec_en;
assign USER_OUT[4] = (c64_iec_data & drive_iec_data_o) | ~ext_iec_en;
assign USER_OUT[5] = c64_iec_atn | ~ext_iec_en;
assign USER_OUT[6] = '1;


wire hsync;
wire vsync;
wire hblank;
wire vblank;
wire hsync_out;
wire vsync_out;

video_sync sync
(
	.clk32(clk_sys),
	.pause(c64_pause),
	.hsync(hsync),
	.vsync(vsync),
	.ntsc(ntsc),
	.wide(wide),
	.hsync_out(hsync_out),
	.vsync_out(vsync_out),
	.hblank(hblank),
	.vblank(vblank)
);

reg hq2x160;
always @(posedge clk_sys) begin
	reg old_vsync;

	old_vsync <= vsync_out;
	if (!old_vsync && vsync_out) begin
		hq2x160 <= (status[10:8] == 2);
	end
end

// v347 — bitmap-region write counters. Increment when a CPU write targets
// bank-0 SDRAM in the bitmap ranges; latch on vsync rising edge and reset
// the accumulator. See declaration above for full context.
`ifdef DBG_OVERLAY
wire write_to_bm1_v347   = (scpu_sdram_addr[24:16] == 9'h000) && (scpu_sdram_addr[15:13] == 3'b010);
wire write_to_bm3_v347   = (scpu_sdram_addr[24:16] == 9'h000) && (scpu_sdram_addr[15:13] == 3'b110);
wire cpu_sdram_write_v347= cart_we && cart_ce && !io_cycle && !ext_cycle;
always @(posedge clk_sys) begin
	vsync_prev_for_bmcount <= vsync;
	if (~vsync_prev_for_bmcount & vsync) begin
		bm1_writes_lat <= bm1_writes_r;
		bm3_writes_lat <= bm3_writes_r;
		bm1_writes_r   <= '0;
		bm3_writes_r   <= '0;
	end else begin
		if (cpu_sdram_write_v347 && write_to_bm1_v347 && (bm1_writes_r != 8'hFF))
			bm1_writes_r <= bm1_writes_r + 1'b1;
		if (cpu_sdram_write_v347 && write_to_bm3_v347 && (bm3_writes_r != 8'hFF))
			bm3_writes_r <= bm3_writes_r + 1'b1;
	end
end
`endif

reg ce_pix;
always @(posedge CLK_VIDEO) begin
	reg [2:0] div;
	reg       lores;

	div <= div + 1'b1;
	if(&div) lores <= ~lores;
	ce_pix <= (~lores | ~hq2x160) && !div;
end

wire scandoubler = status[10:8] || forced_scandoubler;

assign CLK_VIDEO = clk64;
assign VGA_SL    = (status[10:8] > 2) ? status[9:8] - 2'd2 : 2'd0;
assign VGA_F1    = 0;

reg [9:0] vcrop;
reg wide;
always @(posedge CLK_VIDEO) begin
	vcrop <= 0;
	wide <= 0;
	if(HDMI_WIDTH >= (HDMI_HEIGHT + HDMI_HEIGHT[11:1]) && !scandoubler) begin
		if(HDMI_HEIGHT == 480)  vcrop <= 240;
		if(HDMI_HEIGHT == 600)  begin vcrop <= 200; wide <= vcrop_en; end
		if(HDMI_HEIGHT == 720)  vcrop <= 240;
		if(HDMI_HEIGHT == 768)  vcrop <= 256; // NTSC mode has 250 visible lines only!
		if(HDMI_HEIGHT == 800)  begin vcrop <= 200; wide <= vcrop_en; end
		if(HDMI_HEIGHT == 1080) vcrop <= 10'd216;
		if(HDMI_HEIGHT == 1200) vcrop <= 240;
	end
	else if(HDMI_WIDTH >= 1440 && !scandoubler) begin
		// 1920x1440 and 2048x1536 are 4:3 resolutions and won't fit in the previous if statement ( width > height * 1.5 )
		if(HDMI_HEIGHT == 1440) vcrop <= 240;
		if(HDMI_HEIGHT == 1536) vcrop <= 256;
	end
end


wire [1:0] ar = status[5:4];
wire vcrop_en = status[32];
wire vga_de;
video_freak video_freak
(
	.*,
	.VGA_DE_IN(vga_de),
	.ARX((!ar) ? (wide ? 12'd340 : 12'd400) : (ar - 1'd1)),
	.ARY((!ar) ? 12'd300 : 12'd0),
	.CROP_SIZE(vcrop_en ? vcrop : 10'd0),
	.CROP_OFF(0),
	.SCALE(status[31:30])
);

wire freeze_sync;
reg freeze;
always @(posedge clk_sys) begin
	reg old_sync;
	
	old_sync <= freeze_sync;
	if(old_sync ^ freeze_sync) freeze <= OSD_STATUS & status[42];
end

assign HDMI_FREEZE = freeze;

// ---------------------------------------------------------------------------
// Debug overlay pixel injection.
// status[83] = runtime show/hide. Renderer's internal H/V counters drive
// the box geometry; commit 3 paints solid blue, commits 4-6 swap in the
// font cascade and live data fields.
// ---------------------------------------------------------------------------
wire [7:0] r_dbg, g_dbg, b_dbg;
`ifdef DBG_OVERLAY
// v220: Moved overlay to mid-screen (Y_LO=180) so it remains visible
// during DL gameplay. DL's open-top-border + DEN tricks effectively
// suppress the screenshot output above scanline ~62 in T65 mode (entire
// top is captured as black). Mid-screen positioning bypasses that.
// v235: extended overlay to 13 rows (78 px) for sprite-control probe row 12.
// v236: extended to 14 rows (84 px) for sprite-position probe row 13.
debug_overlay_renderer #(.Y_LO(174), .Y_HI(270)) u_dbg_overlay (
	.clk_pix(CLK_VIDEO),
	.ce_pix (ce_pix),
	.hblank (hblank),
	.vblank (vblank),
	.visible(status[83]),
	.pool   (dbg_pool),
	.r_in   (r),
	.g_in   (g),
	.b_in   (b),
	.r_out  (r_dbg),
	.g_out  (g_dbg),
	.b_out  (b_dbg)
);
`else
assign {r_dbg, g_dbg, b_dbg} = {r, g, b};
`endif

// ---------------------------------------------------------------------------
// Debug UART (DBG_UART): per-frame ASCII dump of dbg_pool fields.
// status[87] runtime gate; line emitted on each vblank rising edge.
// When DBG_UART is undef (e.g. C64_release.qsf), all wires below stay zero
// and the UART_TXD override block at the C64 functional-UART logic is also
// gated, so synthesis collapses this entire path.
// ---------------------------------------------------------------------------
// 2026-05-01: hardcode-on for v1 hardware verification. OSD bit O[87] is
// still wired so we can revert to status[87] later — for the first DL
// triage capture session, always-on matches the master branch behavior
// and avoids relying on OSD navigation working out-of-box.
wire       dbg_uart_en = 1'b1;       // was: status[87]
wire       dbg_uart_tx;
wire       dbg_uart_busy;
wire [7:0] dbg_uart_data;
wire       dbg_uart_send;

`ifdef DBG_UART
debug_uart_pool_fmt u_dbg_uart_fmt (
	.clk     (clk_sys),
	.reset   (~reset_n),
	.enable  (dbg_uart_en),
	.vblank  (vblank),
	.pool    (dbg_pool),
	.tx_data (dbg_uart_data),
	.tx_send (dbg_uart_send),
	.tx_busy (dbg_uart_busy)
);

debug_uart_tx #(.CLK_FREQ(32000000), .BAUD(115200)) u_dbg_uart_tx (
	.clk    (clk_sys),
	.reset  (~reset_n),
	.enable (dbg_uart_en),
	.data   (dbg_uart_data),
	.send   (dbg_uart_send),
	.tx     (dbg_uart_tx),
	.busy   (dbg_uart_busy)
);
`else
assign dbg_uart_tx   = 1'b1;
assign dbg_uart_busy = 1'b0;
assign dbg_uart_data = 8'h00;
assign dbg_uart_send = 1'b0;
`endif

video_mixer #(.GAMMA(1)) video_mixer
(
	.CLK_VIDEO(CLK_VIDEO),

	.hq2x(~status[10] & (status[9] ^ status[8])),
	.scandoubler(scandoubler),
	.gamma_bus(gamma_bus),

	.ce_pix(ce_pix),
	.R(r_dbg),
	.G(g_dbg),
	.B(b_dbg),
	.HSync(hsync_out),
	.VSync(vsync_out),
	.HBlank(hblank),
	.VBlank(vblank),

	.HDMI_FREEZE(HDMI_FREEZE),
	.freeze_sync(freeze_sync),

	.CE_PIXEL(CE_PIXEL),
	.VGA_R(VGA_R),
	.VGA_G(VGA_G),
	.VGA_B(VGA_B),
	.VGA_VS(VGA_VS),
	.VGA_HS(VGA_HS),
	.VGA_DE(vga_de)
);

wire        opl_en = status[12];
wire [15:0] opl_out;
wire  [7:0] opl_dout;
opl3 #(.OPLCLK(47291931)) opl_inst
(
	.clk(clk_sys),
	.clk_opl(clk48),
	.rst_n(reset_n & opl_en),

	.addr(c64_addr[4]),
	.dout(opl_dout),
	.we(ram_we & IOF & opl_en & c64_addr[6] & ~c64_addr[5]),
	.din(c64_data_out),

	.sample_l(opl_out)
);

reg ioe_we, iof_we;
always @(posedge clk_sys) begin
	reg old_ioe, old_iof;

	old_ioe <= IOE;
	ioe_we <= ~old_ioe & IOE & ram_we;

	old_iof <= IOF;
	iof_we <= ~old_iof & IOF & ram_we;
end

reg [11:0] sid_ld_addr = 0;
reg [15:0] sid_ld_data = 0;
reg        sid_ld_wr   = 0;
always @(posedge clk_sys) begin
	sid_ld_wr <= 0;
	if(ioctl_wr && load_flt && ioctl_addr < 6144) begin
		if(ioctl_addr[0]) begin
			sid_ld_data[15:8] <= ioctl_data;
			sid_ld_addr <= ioctl_addr[12:1];
			sid_ld_wr <= 1;
		end
		else begin
			sid_ld_data[7:0] <= ioctl_data;
		end
	end
end

//DigiMax
reg [8:0] dac_l, dac_r;
always @(posedge clk_sys) begin
	reg [8:0] dac[4];
	reg [3:0] act;

	if(!status[41:40] || ~reset_n) begin
		dac <= '{0,0,0,0};
		act <= 0;
	end
	else if((status[41] ? iof_we : ioe_we) && ~c64_addr[2]) begin
		dac[c64_addr[1:0]] <= c64_data_out;
		if(c64_data_out) act[c64_addr[1:0]] <= 1;
	end

	// guess mono/stereo/4-chan modes
	if(act<2) begin
		dac_l <= dac[0] + dac[0];
		dac_r <= dac[0] + dac[0];
	end
	else if(act<3) begin
		dac_l <= dac[1] + dac[1];
		dac_r <= dac[0] + dac[0];
	end
	else begin
		dac_l <= dac[1] + dac[2];
		dac_r <= dac[0] + dac[3];
	end
end

localparam [3:0] comp_f1 = 4;
localparam [3:0] comp_a1 = 2;
localparam       comp_x1 = ((32767 * (comp_f1 - 1)) / ((comp_f1 * comp_a1) - 1)) + 1; // +1 to make sure it won't overflow
localparam       comp_b1 = comp_x1 * comp_a1;

function [15:0] compr; input [15:0] inp;
	reg [15:0] v, v1;
	begin
		v  = inp[15] ? (~inp) + 1'd1 : inp;
		v1 = (v < comp_x1[15:0]) ? (v * comp_a1) : (((v - comp_x1[15:0])/comp_f1) + comp_b1[15:0]);
		v  = v1;
		compr = inp[15] ? ~(v-1'd1) : v;
	end
endfunction

reg [15:0] alo,aro;
always @(posedge clk_sys) begin
	reg [16:0] alm,arm;
	reg [15:0] cout;
	reg [15:0] cin;
	
	cin  <= opl_out - {{3{opl_out[15]}},opl_out[15:3]};
	cout <= compr(cin);

	alm <= {cout[15],cout} + {audio_l[17],audio_l[17:2]} + {2'b0,dac_l,6'd0} + {cass_snd, 9'd0};
	arm <= {cout[15],cout} + {audio_r[17],audio_r[17:2]} + {2'b0,dac_r,6'd0} + {cass_snd, 9'd0};
	alo <= ^alm[16:15] ? {alm[16], {15{alm[15]}}} : alm[15:0];
	aro <= ^arm[16:15] ? {arm[16], {15{arm[15]}}} : arm[15:0];
end

assign AUDIO_L = alo;
assign AUDIO_R = aro;
assign AUDIO_S = 1;
assign AUDIO_MIX = status[19:18];

//------------- TAP -------------------

wire       tap_download = ioctl_download & load_tap;
wire       tap_reset    = ~reset_n | tap_download | status[23] | !tap_last_addr | cass_finish | (cass_run & ((tap_last_addr - tap_play_addr) < 80));
wire       tap_loaded   = (tap_play_addr < tap_last_addr);                                    // ^^ auto-unload if motor stopped at the very end ^^
wire       tap_play_btn = status[7] | tape_play;
wire       tape_play;

reg [24:0] tap_play_addr;
reg [24:0] tap_last_addr;
reg  [1:0] tap_wrreq;
wire       tap_wrfull;
reg  [1:0] tap_version;
reg        tap_start;

always @(posedge clk_sys) begin
	reg io_cycleD;
	reg read_cyc;

	io_cycleD <= io_cycle;
	tap_wrreq <= tap_wrreq << 1;

	if(tap_reset) begin
		//C1530 module requires one more byte at the end due to fifo early check.
		tap_last_addr <= tap_download ? ioctl_addr+2'd2 : 25'd0;
		tap_play_addr <= 0;
		tap_start     <= ~status[39] & tap_download;
		read_cyc      <= 0;
	end
	else begin
		tap_start <= 0;
		if (~io_cycle & io_cycleD & ~tap_wrfull & tap_loaded) read_cyc <= 1;
		if (io_cycle & io_cycleD & read_cyc) begin
			tap_play_addr <= tap_play_addr + 1'd1;
			read_cyc <= 0;
			tap_wrreq[0] <= 1;
		end
	end
end

wire cass_write;
wire cass_motor;
wire cass_sense;
wire cass_read;
wire cass_run;
wire cass_finish;
wire cass_snd = cass_read & ~cass_run & status[11] & ~cass_finish;

c1530 c1530
(
	.clk32(clk_sys),
	.restart_tape(tap_reset),
	.wav_mode(0),
	.tap_version(tap_version),
	.host_tap_in(sdram_data),
	.host_tap_wrreq(tap_wrreq[1]),
	.tap_fifo_wrfull(tap_wrfull),
	.tap_fifo_error(cass_finish),
	.cass_read(cass_read),
	.cass_write(cass_write),
	.cass_motor(cass_motor),
	.cass_sense(cass_sense),
	.cass_run(cass_run),
	.osd_play_stop_toggle(tap_play_btn | tap_start),
	.ear_input(0)
);

reg use_tape;
always @(posedge clk_sys) begin
	integer to = 0;

	if(to) to <= to - 1;
	else use_tape <= status[36];

	if(tap_loaded | ~cass_sense) begin
		use_tape <= 1;
		to <= 128000000; //4s
	end
end

reg [26:0] act_cnt;
always @(posedge clk_sys) act_cnt <= act_cnt + (cass_sense ? 4'd1 : 4'd8);
wire tape_led = tap_loaded && (act_cnt[26] ? (~(~cass_sense & cass_motor) && act_cnt[25:18] > act_cnt[7:0]) : act_cnt[25:18] <= act_cnt[7:0]);

wire tape_adc, tape_adc_act;
ltc2308_tape #(.CLK_RATE(32000000)) ltc2308_tape
(
  .clk(clk_sys),
  .ADC_BUS(ADC_BUS),
  .dout(tape_adc),
  .active(tape_adc_act)
);

//------------- USER PORT -----------------

wire [7:0] pb_i, pb_o;
wire       pa2_i, pa2_o;
wire       pc2_n_o;
wire       flag2_n_i;
wire       sp2_i, sp2_o, sp1_o, sp1_i;
wire       cnt2_i, cnt2_o, cnt1_o, cnt1_i;

always_comb begin
	pa2_i       = 1;
	flag2_n_i   = 1;
	sp1_i       = 1;
	sp2_i       = 1;
	cnt1_i      = 1;
	cnt2_i      = 1;
	pb_i        = 8'hFF;
	UART_TXD    = 1;
	UART_RTS    = 0;
	UART_DTR    = 0;
	drive_par_i = 8'hFF;
	drive_stb_i = 1;
	USER_OUT[0] = 1;
	USER_OUT[1] = 1;

	if(disk_parport & disk_access) begin
		drive_par_i = pb_o;
		drive_stb_i = pc2_n_o;
		pb_i        = drive_par_o;
		flag2_n_i   = drive_stb_o;
	end
	else if(status[43]) begin
		UART_TXD  = pa2_o & uart_int;
		flag2_n_i = uart_rxd;
		sp2_i     = uart_rxd;
		pb_i[0]   = uart_rxd;
		UART_RTS  = ~pb_o[1] & uart_int;
		UART_DTR  = ~pb_o[2] & uart_int;
		pb_i[4]   = ~uart_dsr;
		pb_i[6]   = ~uart_cts;
		pb_i[7]   = ~uart_dsr;

		USER_OUT[1] = pa2_o | uart_int;

		if(~status[51]) begin
			UART_TXD = pa2_o & sp1_o & uart_int;
			pb_i[7]  = cnt2_o;
			cnt2_i   = pb_o[7];

			USER_OUT[1] = (pa2_o & sp1_o) | uart_int;
		end
	end
	else begin
		pb_i[5:0] = {!joyD_c64[6:4], !joyC_c64[6:4], pb_o[7] ? ~joyC_c64[3:0] : ~joyD_c64[3:0]};
	end

`ifdef DBG_UART
	// Debug UART override: when status[87]=1, take over UART_TXD for the
	// per-frame pool dump. Restores 8N1 idle-high when disabled.
	if (dbg_uart_en) begin
		UART_TXD = dbg_uart_tx;
	end
`endif
end

wire uart_int = ~status[33];

reg uart_rxd, uart_dsr, uart_cts;
always @(posedge clk_sys) begin
	reg rxd1, rxd2, dsr1, dsr2, cts1, cts2;

	rxd1 <= uart_int ? UART_RXD : USER_IN[0]; rxd2 <= rxd1; if(rxd1 == rxd2) uart_rxd <= rxd2;
	cts1 <= UART_CTS & uart_int; cts2 <= cts1; if(cts1 == cts2) uart_cts <= cts2;
	dsr1 <= UART_DSR & uart_int; dsr2 <= dsr1; if(dsr1 == dsr2) uart_dsr <= dsr2;
end

wire rtcF83_sda;
rtcF83 #(16000000, 0) rtcF83
(
	.clk(clk_sys),
	.ce(drive_ce),
	.reset(~reset_n | use_tape),
	.RTC(RTC),
	.scl_i(cass_write),
	.sda_i(cass_motor),
	.sda_o(rtcF83_sda)
);

reg use_rtc = 0;
always @(posedge clk_sys) begin
	reg [20:0] to = 0;

	if(to) to <= to - 1'd1;
	use_rtc <= |to;

	if(cass_write) to <= '1;
end

wire cass_rtc = ~(rtcF83_sda & use_rtc & cass_motor);

endmodule

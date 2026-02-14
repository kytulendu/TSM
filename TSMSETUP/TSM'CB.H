/*
; FILE          tsm'cb.h
; NAME          TSM Devices Control-Block Definitions
; PROJECT       TSM, SetUp program
; CREATE        FEB.09/88 -- VI S.prasit
;				21 Jun 1991 -- Add spec_select_thai_key - by Supoat
*/

struct scb_def {
	BYTE	start_handle;
	BYTE	vdo_prt_sync;
	BYTE	auto_load_prt; };

struct vcb_def {
	BYTE	ccrt_mode;		/* Current BIOS CRT mode				*/
	BYTE	ecrt_mode;		/* Enable CRT mode						*/
	WORD	mode_option;	/* Mode option							*/
	BYTE	video_mode;		/* Current video mode (Normal & Thai)	*/
	BYTE	font_mode;		/* Current font mode  (English& Thai)	*/
	BYTE	video_lock;		/* Video locking status (Lock & Unlock) */
	BYTE	font_lock;		/* Font locking status	(Lock & Unlock) */
	BYTE	check_blank;	/* Check blank mode status (On & Off)	*/
	BYTE	chk_blk_cnt;	/* Check blank character count			*/
	BYTE	chk_spe_cnt;	/* Check special character count		*/
	DWORD	chk_spe_ptr;	/* Check special character pointer		*/
	BYTE	chk_atb_cnt;	/* Check attribute count				*/
	DWORD	chk_atb_ptr;	/* Check attribute pointer				*/
	BYTE	chk_dbc_cnt;	/* Check define blank character count	*/
	DWORD	chk_dbc_ptr;	/* Check define blank character pointer */
	WORD	vc1_seg;		/* Virtual screen 1 segment				*/
	WORD	vc2_seg;		/* Virtual screen 2 segment				*/
	WORD	vc3_seg;		/* Virtual screen 3 segment				*/
	BYTE	disp_status;	/* Display status enable				*/
	WORD	thai_posn;		/* Thai key display position			*/
	WORD	numl_posn;		/* Num lock key display position		*/
	WORD	scrl_posn;		/* Scroll lock key display position		*/
	WORD	capl_posn;		/* Caps lock key display position		*/
	WORD	inst_posn;		/* Insert key display position			*/
	WORD	time_posn;		/* Timer key display position			*/
	BYTE	thai_attr;		/* Thai key display attribute			*/
	BYTE	numl_attr;		/* Num lock key display attribute		*/
	BYTE	scrl_attr;		/* Scroll lock key display attribute	*/
	BYTE	capl_attr;		/* Caps lock key display attribute		*/
	BYTE	inst_attr;		/* Insert key display attribute			*/
	BYTE	time_attr;		/* Timer key display attribute			*/
	BYTE	filler[22]; };	/* Reserve byte							*/

struct kcb_def {
	BYTE	thai_mode;				/*	Current KB input mode : ENG			*/
	BYTE	kb_lock_mode;			/*	lock status of kb input mode		*/
	BYTE	keypad_mode;			/*	Current keypad mode					*/
	WORD	enabled_kb_features;	/*	kb features enabled word			*/
									/*	 reserved key call disabled			*/
									/*	 graphic keypad enabled				*/
									/*	 thai numeric keypad enabled		*/
									/*	 kb click enabled.					*/
									/*	 extended keyboard enabled.			*/
									/*	 TSM menu disabled.					*/
	WORD	enabled_hot_keys;		/*	 kb hot keys enable word			*/
									/*	  all hot keys enabled				*/
	BYTE	video_CG_font_key;		/* Next video CG font					*/
	BYTE	toggle_refresh_mode_key; /* Toggle between normal &				*/
									/* thai refresh modes					*/
	BYTE	check_blank_mode_key;	/* toggle check blank mode				*/
	BYTE	keypad_mode_key;		/* toggle spec. keypad input mode.		*/
	BYTE	toggle_video_mode_key;	/* toggle between normal &				*/
									/* current video modes.					*/
	BYTE	reserved_key;			/* Reserved hot key						*/
	BYTE	TSM_menu_key;			/* TSM menu hot key.					*/
	DWORD	reserved_key_call_addr; /*	Store reserved key call addr here.	*/
	DWORD	TSM_menu_call_addr;		/*	Store TSM menu call addr here.		*/
	BYTE	current_kb_convert_tbl_no;
	WORD	current_kb_convert_tbl; /*	addr of table to					*/
									/*	be used for assigning THAI ASCII	*/
									/*	code to scan codes.					*/
	WORD	kb_layout_table;		/*	3-entry table containing			*/
	DWORD	kb_code_convert_table;	/*	 addr of kb code convert tables		*/
	WORD	click_duration;			/* duration value for KB click			*/
	WORD	click_tone;				/* tone value for KB click.				*/
	WORD	ext_buffer_size;
	WORD	ext_buffer_head;
	WORD	ext_buffer_tail;
	WORD	ext_buffer_start;
	WORD	ext_buffer_end;
	WORD	ext_buffer_cnt;
	BYTE	enbl_slct_thi_key;		/* enabled select thai keys */
	WORD	spec_select_thai_key;
	BYTE	filler[14]; };

struct pcb_def {
	WORD	drv_id;				/* Printer driver id #						*/
	WORD	drv_type;			/* Printer driver type						*/
	WORD	prn_num;			/* Printer number							*/
	DWORD	org_int17;			/* Original int 17h vector					*/
	DWORD	old_int17;			/* Old int 17h vector						*/
	DWORD	tpd_entry;			/* Thai printer driver entry point			*/
	DWORD	priv_entry;			/* Thai printer driver private entry point	*/
	BYTE	cut_sheet;			/* Cut sheet								*/
	BYTE	orientation;		/* Page Orientation							*/
	WORD	paper_len;			/* Paper length								*/
	BYTE	paper_sz;			/* Paper size								*/
	BYTE	bot_marg;			/* Bottom margin							*/
	BYTE	left_marg;			/* Left margin								*/
	BYTE	right_marg;			/* Right margin								*/
	BYTE	line_spc;			/* Line spacing								*/
	BYTE	int_line_spc;		/* Intra-line spacing						*/
	BYTE	font;				/* Font.									*/
	BYTE	chr_tbl;			/* Character table							*/
	BYTE	intl_chr_set;		/* International character set				*/
	WORD	style;				/* Print style								*/
	BYTE	color;				/* Color									*/
	BYTE	chr_style;			/* Character style							*/
	BYTE	just;				/* Justification							*/
	BYTE	tbl_prn;			/* Table printing mode						*/
	BYTE	bypa;				/* Bypass mode								*/
	BYTE	pos_adj;			/* Position adjustment status				*/
	BYTE	sec_pos_adj;		/* Secondary positional adjustment status	*/
	BYTE	a0_exp;				/* A0-expansion mode						*/
	BYTE	check_blank;		/* Check blank mode status					*/
	BYTE	chk_blk_cnt;		/* Check blank count						*/
	DWORD	chk_spe_ptr;		/* Ptr to special char check table			*/
	BYTE	mask_spc_tbl;		/* Special char check mask byte				*/
	BYTE	status_check;		/* Status pre-checking flag					*/
	BYTE	one_pass;			/* One pass printing flag						*/
	BYTE	filer0;
	WORD	filler1[7];
	WORD	avail1;				/* Available 1	*/
	WORD	avail2;				/* Available 2	*/
	BYTE	dl_font;			/* Download font status */
	BYTE	cg_code;			/* Thai CG code */
	BYTE	filler2[2]; };		/* Reserved		*/

struct {
	WORD	release;
	char	prtdrv[13]; }
 cfghead = { 0, "lq1050t.com" };

struct scb_def scb;
struct vcb_def
 vcb0 = {
	0, 0, 0x500, 0, 1, 0, 0,
	1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0,
	1, 0x4c, 0, 0, 0, 0, 0, 0x17 },
 vcb3 = {
	0, 0, 0x10, 1, 1, 1, 1,
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
	1, 0x4c, 0, 0, 0, 0, 0, 0x47 };
struct kcb_def kcb = {
	0, 0, 0, 0x1e, 0xffff,
	42, 54, 0x52, 0x4b, 0x4f, 0x51, 0x47,
	0, 0, 0, 0, 0, 0,
	40, 400, 32 };
struct pcb_def pcb = {
	/* id, type, num, org, old, tpd, pri, cut ,orin */
	0, 0, 0, 0, 0, 0, 0, 0, 0,
	/* len, size, bot, left, right */
	0xb00, 1, 0, 0, 136,
	/* line spc, inter spc */
	30, -1,
	/* font, char table, intl char set */
	 0, -1, -1,
	/* style, color, char style, just */
	 0, -1, -1, -1,
	/* tbl prn, bye pass, pos adj, 2nd pos adj */
	 0, -1, 1, -1,
	/* A0, check blank, blank cnt */
	 2, -1, 2,
	/* chk spc ptr, mask, status check */
	-1, -1, -1,
	/* one pass, filer0 */
	0,-1,
	/*	filer1[7] */
	-1, -1, -1, -1, -1, -1, -1,
	/* avail1, avail2, dl font, cg code */
	-1, -1, 1, 0,
	/* filer2[2] */
	-1, -1 };

/**/

/*
; FILE          tsmsetup.c
; PROJECT       TSM, SetUp program
; CREATE        FEB.09/88 -- VI S.prasit
; SYSTEM        MS-DOS 3.20
; REQUIRE       TSM, video functions in TSM/l
; USE           Microsoft C 5.1, execut
; MAKE          ... -Zp -AM tsmsetup.c tsmsetup.lib
; REMARK
;   1   no error checking
;   2   special case for printer
;   3   argument of printer driver
;       B0      24/9 pin
;       B1      136/80 columns
;       B15..w8 intra-line spacing
;   4   depends on TSM
;
; ** MAY.16/88 -- VI S.prasit
; - improve monitor type checking and display attributes
; - add kcb.enbl_slct_thi_key
; - add "You should run TSM ..." message on exit
; - correct pcb.right_margin assigned by put_cfg()
;
; ** 1.10 NOV.11/88 -- VI S.prasit
; - add menus, options:
;   - extended ASCII scan-code
;   - cut-sheet feeder
;   - printing margins
;   - table printing mode
; ** 1.10A DEC.21/89 -- Supoat
;   - change always set pcb.status_check=0 (OFF);
; ** 1.11 JUL.10/89 -- Vipas S.ps
; - change default vdo_spcs = 3
; - add prn-drivers: LQ-550, LQ-2550, Seikosha AI
; ** 1.12 May/90 -- Part-Time
; - add Tanawat Laser Printers list
; - add more printer options
; ** 1.12 May/90 -- Supoat
; - correct bug on set intra-line spacing on Tanawat Laser Printers
; ** 1.12 Aug/90 -- Supoat
; - change message
; ** 1.13 14/Nov/90 -- Supoat
; - change screen color
; - check vga monochrome color
; - improve logic of save .cfg operation
; - release 1.13 to OA for TSMLCD
; ** 1.13 23/Nov/90 -- Supoat
; - check LCD device from TSM 1.20C
; ** 1.20 DEC.17/90 -- Supoat S.
; - Change new logo
; - Add select Thai code printer
; ** 1.20 FEB.13/91 -- Supoat S.
; - Correct bug in find tsm.cfg on network with PATH
; ** 1.20 FEB.25/91 -- Supoat S.
; - Correct bug in find tsm.cfg on network with PATH (continue)
; ** 1.20 Mar.15/91 -- Supoat S.
; - Correct misspelling
; ** 1.20 Jun 21/91 -- Supoat S.
; - Add select tilde key as thai key
; ** 1.30 SEP.21/91 -- Supoat S.
; - Change version to 1.30
; ** 1.30 Nov 4/92 -- Supoat S.
; - Add LQ1170 printer
; ** 1.30C Oct 16/92 -- Supoat S.
; - Update printer list replace x000 with x050 model
; ** 1.30C Sep 7/93 -- Supoat S.
; - Add select Thai Sanyo printer code
*/

#include    <stdio.h>
#include    <dos.h>
#include    "stddf.h"
#include    "tsmsetup.h"    /* definitions used only by tsmsetup */
#include    "tsm'cb.h"      /* definitions used among TSM */

/*
   supoat change color
   000 = black
   001 = blue
   010 = green
   011 = cyan
   100 = red
   101 = magenta
   110 = brown
   111 = white
*/
WORD
 vdo_normal = 0x0e, /*0x0a,*/
 vdo_base   = 0x1f,
 vdo_paste  = 0x07, /*0x5f,*/
 vdo_light  = 0x16, /*0x60,*/
 vdo_flash  = 0x4f; /*0x4e*/
WORD
 vdo_spc0, vdo_chr, vdo_atr,
 key_font, key_mode, key_spc,
 kbd_line, kbd_num0, kbd_num1, kbd_beep, kbd_scn,
 prt_load, prt_syn, prt_cut,
 prt_sw;

const CHOICE
 tsm_mnu[] = {                          /* main menu */
    { 1, NULL, "1.การแสดงผลทางจอภาพ" },
    { 2, NULL, "2.การควบคุมจอภาพ" },
    { 3, NULL, "3.ลักษณะแป้นพิมพ์" },
    { 4, NULL, "4.ลักษณะเครื่องพิมพ์" },
    { 5, NULL, "5.การพิมพ์ภาษาไทย" } },
 *tsm_mnus[] = {
    &tsm_mnu[0], &tsm_mnu[1], &tsm_mnu[2], &tsm_mnu[3], &tsm_mnu[4], NULL },

 tsm_end[] = {                          /* end menu */
    { 0, NULL, "** ยกเลิก **" },
    { 1, NULL, "ไม่ต้องเก็บข้อมูล" },
    { 2, NULL, "เก็บข้อมูลก่อน" }, },
 *tsm_ends[] = {
    &tsm_end[0], &tsm_end[1], &tsm_end[2], NULL },

 vdo_mod[] = {                          /* video mode */
    { 0, NULL, "ปกติ (ไม่มีอักษรไทย)" },
    { 1, NULL, "ใช้อักษรไทยโดยไม่จัดระดับ" },
    { 2, NULL, "จัดตำแหน่งอัตโนมัติ" },
    { 3, NULL, "ไทยจัดระดับของไทยซอฟท์" } },
 *vdo_mods[] = {
    &vdo_mod[0], &vdo_mod[1], &vdo_mod[2], &vdo_mod[3], NULL },

 vdo_spc[] = {                          /* blank checking */
    { 0, NULL, "0" },
    { 1, NULL, "1" },
    { 2, NULL, "2" },
    { 3, NULL, "3" },
    { 4, NULL, "4" } },
 *vdo_spcs[] = { &vdo_spc[0], &vdo_spc[1], &vdo_spc[2], &vdo_spc[3], &vdo_spc[4], NULL },

 kbd_buf[] = {                          /* extended keyboard buffer */
    {   0, NULL, "  0" },
    {  16, NULL, " 16" },
    {  32, NULL, " 32" },
    {  48, NULL, " 48" },
    {  64, NULL, " 64" },
    {  80, NULL, " 80" },
    {  96, NULL, " 96" },
    { 112, NULL, "112" },
    { 128, NULL, "128" } },
 *kbd_bufs[] = {
    &kbd_buf[0], &kbd_buf[1], &kbd_buf[2],
    &kbd_buf[3], &kbd_buf[4], &kbd_buf[5],
    &kbd_buf[6], &kbd_buf[7], &kbd_buf[8], NULL },

 kbd_fky[] = {                          /* keyboard toggle-font key */
    { 1, NULL, "Alt" },
    { 2, NULL, "ScrollLock" },
    { 4, NULL, "Alt-Space" },
    { 8, NULL, "'~' Key" } },
 *kbd_fkys[] = {
    &kbd_fky[0], &kbd_fky[1], &kbd_fky[2], &kbd_fky[3], NULL },

 kbd_lay[] = {                          /* keybord Thai-font layout */
    { 0, NULL, "เกษมณี" },
    { 1, NULL, "ปัตทโชติ" } },
 *kbd_lays[] = { &kbd_lay[0], &kbd_lay[1], NULL },

 prt_drv[] = {                          /* printer driver *3*/
 /* argw field meaning
	example:- 0x1501
	high byte = default intra-line spaceing in n/180 or n/216
	low byte  = printer type
				bit 0 = 0	mean 9 pins printer
					  = 1	mean 24 pins printer
				bit 1 = 0	mean 80 columns printer
					  = 1	mean 132 columns printer
*/

    { 0x1501, "lq500t.com",  "LQ-500" },
    { 0x1501, "lq850t.com",  "LQ-850" },
    { 0x1503, "lq1000t.com", "LQ-1000" },
    { 0x1503, "lq1050t.com", "LQ-1050" },
    { 0x1503, "lq1170t.com", "LQ-1170" },
    { 0x1603, "lq1500t.com", "LQ-1500" },
    { 0x1603, "lq2550t.com", "LQ-2550" },
    { 0x1800, "lx80t.com",   "LX-80" },
    { 0x1800, "lx800t.com",  "LX-800" },
    { 0x1700, "ex800t.com",  "EX-800" },
    { 0x1702, "ex1000t.com", "EX-1000" },
    { 0x1800, "fx850t.com",  "FX-850" },
    { 0x1802, "fx1050t.com", "FX-1050" },
    { 0x1802, "seiko_t.com", "Seikosha AI" },
    { 0x1802, "epsonfxt.com","EPSON-FX Compatibles" },
    { 0x1503, "epsonlqt.com","EPSON-LQ Compatibles" },
/* bug: supoat change intra-line spacing from 6 to 15 */
    { 0x1501, "TSF1LJ2.com", "LaserJet(Soft Font)" },
    { 0x1501, "TNW1LJ2.com", "LaserJet(Catridge)" },
    { 0x1501, "TSF1PDJ.com", "DeskJet(Soft Font)" },
    /* BAYTSM */
    { 0x1802, "bp-5780t.com", "Seikosha BP-5780"},
    { 0x1603, "bp-7800t.com", "Seikosha BP-7800"},
    { 0x1503, "p-5300t.com" , "NEC P-5300"},
    { 0x1503, "p-6300t.com" , "NEC P-6300"},
    { 0x1503, "p-7300t.com" , "NEC P-7300"},
    { 0x1501, "TSF1IBM.com" , "IBM 4019/4029/4039"}

    },
 *prt_drvs[] = {
    &prt_drv[0], &prt_drv[1], &prt_drv[2], &prt_drv[3],
    &prt_drv[4], &prt_drv[5], &prt_drv[6], &prt_drv[7],
    &prt_drv[8], &prt_drv[9], &prt_drv[10], &prt_drv[11],
    &prt_drv[12], &prt_drv[13], &prt_drv[14], &prt_drv[15],
    &prt_drv[16], &prt_drv[17], &prt_drv[18],
    /* BAYTSM */
    &prt_drv[19],
    &prt_drv[20],
    &prt_drv[21],
    &prt_drv[22],
    &prt_drv[23],
    &prt_drv[24],

    NULL },

 prt_or[] = {  /* printing orientation */
    { 0, NULL, "ตั้ง" },  /* Default value */
    { 1, NULL, "นอน" } },
 *prt_ors[] = {
    &prt_or[0], &prt_or[1], NULL },

 prt_ppr[] = {                          /* paper size */
    { 1, NULL, "A4" }, /* Default value */
    { 2, NULL, "A5" },
    { 3, NULL, "Executive" },
    { 4, NULL, "B5" },
    { 5, NULL, "Letter" },
    { 6, NULL, "Half Letter" },
    { 7, NULL, "Legal" },
    { 9, NULL, "Monarch" },
    { 10, NULL, "COM10" },
    { 11, NULL, "DL" },
    { 12, NULL, "C5" } },
 *prt_pprs[] = {
    &prt_ppr[0], &prt_ppr[1], &prt_ppr[2], &prt_ppr[3],
    &prt_ppr[4], &prt_ppr[5], &prt_ppr[6], &prt_ppr[7],
    &prt_ppr[8], &prt_ppr[9], &prt_ppr[10], NULL },

 prt_fnt[] = {                          /* printer font */
    { 0, NULL, "Draft" },
    { 1, NULL, "Roman" },
    { 2, NULL, "Sans Serif" },
    { 3, NULL, "Courier" },
    { 4, NULL, "Prestige" },
    { 5, NULL, "Script" } },
 *prt_fnts[] = {
    &prt_fnt[0], &prt_fnt[1], &prt_fnt[2],
    &prt_fnt[3], &prt_fnt[4], &prt_fnt[5], NULL },

 prt_l09[] = {                          /* 9-pin line spacing */
    { 72, NULL, "33" },
    { 66, NULL, "36" },
    { 54, NULL, "44" },
    { 44, NULL, "54" },
    { 36, NULL, "66" },
    { 33, NULL, "72" } },
 *prt_l09s[] = {
    &prt_l09[0], &prt_l09[1], &prt_l09[2],
    &prt_l09[3], &prt_l09[4], &prt_l09[5], NULL },
 prt_l24[] = {                          /* 24-pin line spacing */
    { 66, NULL, "30" },
    { 60, NULL, "33" },
    { 55, NULL, "36" },
    { 45, NULL, "44" },
    { 44, NULL, "45" },
    { 36, NULL, "55" },
    { 33, NULL, "60" },
    { 30, NULL, "66" } },
 *prt_l24s[] = {
    &prt_l24[0], &prt_l24[1], &prt_l24[2], &prt_l24[3],
    &prt_l24[4], &prt_l24[5], &prt_l24[6], &prt_l24[7], NULL },

 prt_pit[] = {                          /* character pitch */
    { 10, NULL, "10" },
    { 12, NULL, "12" },
    { 15, NULL, "15" },
    { 17, NULL, "17" },
    { 20, NULL, "20" } },
 *prt_pits[] = {
    &prt_pit[0], &prt_pit[1], &prt_pit[2],
    &prt_pit[3], &prt_pit[4], NULL },

 prt_m01[] = {                          /* margin using 1 increment */
    {  0, NULL, " 0" },
    {  1, NULL, " 1" },
    {  2, NULL, " 2" },
    {  3, NULL, " 3" },
    {  4, NULL, " 4" },
    {  5, NULL, " 5" },
    {  6, NULL, " 6" },
    {  7, NULL, " 7" },
    {  8, NULL, " 8" },
    {  9, NULL, " 9" },
    { 10, NULL, "10" } },
 *prt_m01s[] = {
    &prt_m01[0], &prt_m01[1], &prt_m01[2], &prt_m01[3], &prt_m01[4],
    &prt_m01[5], &prt_m01[6], &prt_m01[7], &prt_m01[8], &prt_m01[9],
    &prt_m01[10], NULL },
 prt_m16[] = {                          /* margin using 10/16 increment */
    {  32, NULL, " 32" },
    {  34, NULL, " 34" },
    {  36, NULL, " 36" },
    {  39, NULL, " 39" },
    {  40, NULL, " 40" },
    {  48, NULL, " 48" },
    {  59, NULL, " 59" },
    {  60, NULL, " 60" },
    {  64, NULL, " 64" },
    {  67, NULL, " 67" },
    {  71, NULL, " 71" },
    {  72, NULL, " 72" },
    {  78, NULL, " 78" },
    {  80, NULL, " 80" },
    {  83, NULL, " 83" },
    {  86, NULL, " 86" },
    {  91, NULL, " 91" },
    {  96, NULL, " 96" },
    { 100, NULL, "100" },
    { 101, NULL, "101" },
    { 106, NULL, "106" },
    { 112, NULL, "112" },
    { 113, NULL, "113" },
    { 120, NULL, "120" },
    { 128, NULL, "128" },
    { 136, NULL, "136" } },
 *prt_m16s[] = {
    &prt_m16[0], &prt_m16[1], &prt_m16[2], &prt_m16[3], &prt_m16[4],
    &prt_m16[5], &prt_m16[6], &prt_m16[7], &prt_m16[8], &prt_m16[9],
    &prt_m16[10], &prt_m16[11], &prt_m16[12], &prt_m16[13], &prt_m16[14],
    &prt_m16[15], &prt_m16[16], &prt_m16[17], &prt_m16[18], &prt_m16[19],
    &prt_m16[20], &prt_m16[21], &prt_m16[22], &prt_m16[23], &prt_m16[24],
    &prt_m16[25], NULL },

 prt_vln[] = {                          /* printing vertical line */
    { 0, NULL, " ไม่มี" },
    { 1, NULL, " ล่าง" },
    { 2, NULL, "บน-ล่าง" } },
 *prt_vlns[] = { &prt_vln[0], &prt_vln[1], &prt_vln[2], NULL },

 prt_cod[] = {                          /* printer Thai code */
    { 1, NULL, "สมอ.สหวิริยา" },			/* Default value */
    { 2, NULL, "สมอ.988" },
    { 3, NULL, "สมอ.ไอบีเอ็ม" },
    { 4, NULL, "สมอ.ทั่วไป" },
    { 5, NULL, "สหวิริยาเก่า" },
    { 6, NULL, "เกษตร 1" },
    { 7, NULL, "เกษตร 2" },
    { 8, NULL, "ดาต้าแมท (DTM)" },
    { 9, NULL, "ซันโย" } },
 *prt_cods[] = {
    &prt_cod[0], &prt_cod[1], &prt_cod[2], &prt_cod[3],
    &prt_cod[4], &prt_cod[5], &prt_cod[6], &prt_cod[7], &prt_cod[8],NULL },

 prt_pass[] = {                        /* Print pass */
    { 0, NULL, "3 เที่ยว" },			/* Default value */
    { 1, NULL, "1 เที่ยว" } } ,
 *prt_passs[] = {
    &prt_pass[0], &prt_pass[1], NULL }; /* last */

CHOICES
 tsm_chs_m = { 0, 0x0536, 0x0b4c, tsm_mnus, "รายการหลัก" },
 tsm_chs_e = { 0, 0x053b, 0x094c, tsm_ends, "ข้อมูลมีการแก้ไข" },
 vdo_chs_m = { 1, 0x0831, 0x0d48, vdo_mods, "วิธีการแสดงผลทางจอภาพ" },
 vdo_chs_s = { 2, 0x0c31, 0x1235, vdo_spcs, "จำนวน blank สำหรับพิจารณา" },
 kbd_chs_b = { 8, 0x0836, 0x123c, kbd_bufs, "ขนาดเพิ่มเติมของที่เก็บข้อมูลจากแป้นพิมพ์" },
 kbd_chs_f = { 0, 0x0f36, 0x1443, kbd_fkys, "วิธีการกดแป้นพิมพ์เพื่อสลับชุดอักษร" },
 kbd_chs_l = { 0, 0x1136, 0x143f, kbd_lays, "ชุดอักษรบนแป้นพิมพ์" },
 prt_chs_vl = { 0, 0x0c2b, 0x1034, prt_vlns, "วิธีพิมพ์เชื่อมอักษรเส้นในแนวดิ่ง" },
 prt_chs_d = { 4, 0x082f, 0x1445, prt_drvs, "โปรแกรมควบคุมเครื่องพิมพ์" },
 prt_chs_f = { 0, 0x0c2f, 0x133c, prt_fnts, "แบบอักษรบนเครื่องพิมพ์" },
 prt_chs_l = { 7, 0x0d2f, 0x1434, prt_l24s, "จำนวนบรรทัดต่อหน้าขนาด 11 นิ้ว" },
 prt_chs_p = { 0, 0x0e2f, 0x1434, prt_pits, "จำนวนตัวอักษรต่อนิ้ว" },
 prt_chs_ml = { 0, 0x112f, 0x1634, prt_m01s, "ระยะกั้นกระดาษซ้าย" },
 prt_chs_mb = { 0, 0x112f, 0x1634, prt_m01s, "ระยะกั้นกระดาษล่าง" },
 prt_chs_mr = {12, 0x112f, 0x1635, prt_m16s, "ระยะกั้นกระดาษขวา" },
 prt_chs_ps = { 0, 0x0a2f, 0x103d, prt_pprs, "ขนาดกระดาษของเครื่องพิมพ์"},
 prt_chs_or = { 0, 0x0a2f, 0x0d34, prt_ors, "แนวการพิมพ์"},
 prt_chs_co = { 0, 0x0c2c, 0x163d, prt_cods, "ระหัสตัวอักษรไทยบนเครื่องพิมพ์" },
 prt_chs_pass = { 0, 0x122c, 0x1534, prt_passs, "จำนวนเที่ยวการพิมพ์บรรทัดภาษาไทย" },
 chs;                                       /* last choices */

int     chbeg, chend, chlast, chcol, chwid; /* location indices     */
int
 chtop      = -1,                           /* 1st argument in box  */
 now_l09    = 4,                            /*= prt_l09[4] == 66    */
 now_l24    = 7;                            /*= prt_l24[7] == 66    */

const ENTRY
 vdo_ent[] = {
    { 4,-1, 1, 1, 0x0918, &vdo_chs_m, "%-20s", T_SELECT },
    { 0, 0, 2, 2, 0x0c2a, &vdo_spc0, NULL, T_TOGGLE },
    { 1, 1, 3, 3, 0x0d2a, &vdo_chs_s, "%-s", T_SELECT },
    { 2, 2, 4, 4, 0x0e2a, &vdo_chr, NULL, T_TOGGLE },
    { 3, 3,-1, 0, 0x0f2a, &vdo_atr, NULL, T_TOGGLE } },
 *vdo_ents[] = {
    &vdo_ent[0], &vdo_ent[1], &vdo_ent[2],
    &vdo_ent[3], &vdo_ent[4], NULL },

 key_ent[] = {
    { 2,-1, 1, 1, 0x092a, &key_font, NULL, T_TOGGLE },
    { 0, 0, 2, 2, 0x0b2a, &key_mode, NULL, T_TOGGLE },
    { 1, 1,-1, 0, 0x0e2a, &key_spc, NULL, T_TOGGLE } },
 *key_ents[] = {
    &key_ent[0], &key_ent[1], &key_ent[2], NULL },

 kbd_ent[] = {
    { 7,-1, 2, 1, 0x0927, &kbd_chs_b, "%-3s", T_SELECT },
    { 0, 0, 3, 2, 0x0c1d, &kbd_num0, NULL, T_TOGGLE },
    { 1, 0, 3, 3, 0x0c2b, &kbd_num1, NULL, T_TOGGLE },
    { 2, 2, 5, 4, 0x0d2d, &kbd_line, NULL, T_TOGGLE },
    { 3, 3, 6, 5, 0x1013, &kbd_chs_f, "%-10s", T_SELECT },
    { 4, 3, 6, 6, 0x102f, &kbd_beep, NULL, T_TOGGLE },
    { 5, 4, 7, 7, 0x1217, &kbd_chs_l, "%-6s", T_SELECT },
    { 6, 6,-1, 0, 0x142f, &kbd_scn, NULL, T_TOGGLE } },
 *kbd_ents[] = {
    &kbd_ent[0], &kbd_ent[1], &kbd_ent[2], &kbd_ent[3],
    &kbd_ent[4], &kbd_ent[5], &kbd_ent[6], &kbd_ent[7], NULL },

 prt_ent[] = {
	{ 9,-1, 1, 1, 0x0917, &prt_chs_d, "%-20s", T_SELECT },
	{ 0, 0, 2, 2, 0x0b15, &prt_chs_ps, "%-11s", T_SELECT },
	{ 1, 1, 3, 3, 0x0b28, &prt_chs_or, "%-3s", T_SELECT },
	{ 2, 2, 4, 4, 0x0d20, &prt_chs_f, "%-11s", T_SELECT },
	{ 3, 3, 5, 5, 0x0e29, &prt_chs_l, "%-2s", T_SELECT },
	{ 4, 4, 8, 6, 0x0f29, &prt_chs_p, "%-2s", T_SELECT },
	{ 5, 5, 9, 7, 0x1210, &prt_chs_ml, "%-2s", T_SELECT },
	{ 6, 5, 9, 8, 0x121c, &prt_chs_mr, "%-3s", T_SELECT },
	{ 7, 5, 9, 9, 0x1229, &prt_chs_mb, "%-2s", T_SELECT },
	{ 8, 8, -1, 0, 0x1429, &prt_cut, NULL, T_TOGGLE }},
 *prt_ents[] = {
    &prt_ent[0], &prt_ent[1], &prt_ent[2], &prt_ent[3],
        &prt_ent[4], &prt_ent[5], &prt_ent[6], &prt_ent[7],
        &prt_ent[8], &prt_ent[9], NULL },

 prn_ent[] = {
	/* left, up, down, right directions */
    { 3,-1, 1, 1, 0x0924, &prt_load, NULL, T_TOGGLE },
    { 0, 0, 2, 2, 0x0c24, &prt_syn, NULL, T_TOGGLE },
    { 1, 1, 3, 3, 0x0e19, &prt_chs_vl, "%-6s", T_SELECT },
    { 2, 2, 4, 4, 0x1124, &prt_sw, NULL, T_TOGGLE },
    { 3, 3, 5, 5, 0x1318, &prt_chs_co, "%-14s", T_SELECT } ,
    { 4, 4,-1, 0, 0x151D, &prt_chs_pass, "%-9s", T_SELECT } },
 *prn_ents[] = { &prn_ent[0], &prn_ent[1], &prn_ent[2], &prn_ent[3],
				 &prn_ent[4], &prn_ent[5], NULL };

const ENTLST
 vdo_menu = { 0, vdo_ents },
 key_menu = { 0, key_ents },
 kbd_menu = { 0, kbd_ents },
 prt_menu = { 0, prt_ents },
 prn_menu = { 0, prn_ents };

struct {
    int     check;
    WORD    begrow, begcol, endrow, endcol; }
 wbuf;

char    *cfg_path, cfg_name[] = "TSM.CFG";
ENTLST  *menu_now;
WORD    latch_key = C_MENU;
WORD    last_key = C_MENU;
BYTE
 modify   = NO,
 modified = NO,
 buffer[80];
char    main_msg[] = "F1-รายการหลัก  F2-เก็บข้อมูล  ESC-สิ้นสุด";

/***************************************************************************/
/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void set_mono()
{
vdo_normal  = 7;
vdo_base    = 7;
vdo_flash   = 0x70;
vdo_paste   = 0x0f;
vdo_light   = 0x0f;
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void blankvdo(wid)
int wid;
{
fillvdo(SPC, wid, vdo_normal);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void pastevdo(wid)
int wid;
{
fillvdo(SPC, wid, vdo_paste);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void flashvdo(wid)
int wid;
{
fillvdo(SPC, wid, vdo_flash);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void putstr(what)
char *what;
{
REG rr;
char cc;

for(rr = 0; cc = what[rr]; rr++) putvdo(cc);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void sayloc(where, what)
WORD where;
char *what;
{
setloc(where);
putstr(what);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void iputs(begloc, what)
WORD begloc;
char *what;
{
REG r0, r1 = 0;
char cc;

setloc2(r0 = hibyte(begloc), lobyte(begloc));
while(cc = what[r1++]) {
    if(cc =='\n') {
        setloc2(++r0, lobyte(begloc));
        continue; }
    fillvdo(SPC, 1, vdo_base); putvdo(cc); }
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void gototxt(which)
int which;
{
WORD loc;

setloc2(which, 1);
if(which ==1) fillvdo(SPC, 78, vdo_light);
else blankvdo(78);
setloc2(which, 3);
}
#define message(m1, m2)     gototxt(1), putstr(m1), gototxt(2), putstr(m2)

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
fwhere(fname, dname, dlen)
char    *fname, *dname;
int     dlen;
{
FILE    *fp;
static const char
 open_mode[] = "r",
 path_brk[]  = "\\",
 token_brk[] = ";, \t";
static char
 *envp,
 envbuf[128],
 nambuf[128];

if((fp = fopen(fname, open_mode)) !=NULL) {
    fclose(fp);
/* bug: supoat correct bug when open file on network */
/* because map search path on lan will search files on PATH if files don't */
/* exist in current directory. so we should return only null string */
/*    getcwd(dname, dlen);*/                                            /*1*/
	*dname = 0;
    return(YES); }                                                      /*!*/

if((envp = getenv("TSM")) !=NULL) {
    strcpy(nambuf, envp);                                               /*1*/
    strcat(nambuf, path_brk);
    strcat(nambuf, fname);
    if((fp = fopen(nambuf, open_mode)) !=NULL) goto FWHERE_99; }

if((envp = getenv("PATH")) !=NULL)
 for(strcpy(envbuf, envp), envp = strtok(envbuf, token_brk);
  envp !=NULL; envp = strtok(NULL, token_brk)) {
    strcpy(nambuf, envp);                                               /*1*/
    strcat(nambuf, path_brk);
    strcat(nambuf, fname);
    if((fp = fopen(nambuf, open_mode)) !=NULL) goto FWHERE_99; }

strcpy(nambuf, path_brk);
strcat(nambuf, fname);
if((fp = fopen(nambuf, open_mode)) !=NULL) {
    envp = path_brk;
    goto FWHERE_99; }
return(NO);                                                             /*!*/

FWHERE_99:
fclose(fp);
strncpy(dname, envp, dlen);
dname[dlen] = EOS;
return(YES);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void get_lnow()
{
if(prt_chs_d.argv[prt_chs_d.chnow]->argw &1) {                          /*3*/
    prt_chs_l.argv  = prt_l24s;
    prt_chs_l.chnow = now_l24; }
else {
    prt_chs_l.argv  = prt_l09s;
    prt_chs_l.chnow = now_l09; }
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void set_lnow()
{
if(prt_chs_d.argv[prt_chs_d.chnow]->argw &1)                            /*3*/
 now_l24 = prt_chs_l.chnow;
else
 now_l09 = prt_chs_l.chnow;
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
#define not_equal(x, y)     ((x) !=(y))
#define get_chnow(x, arg, y, f)\
    for((x).chnow = 0;\
     (x).argv[(x).chnow +1] &&f((x).argv[(x).chnow]->arg, (y));\
     (x).chnow++) NOP;

void get_cfg()
{
FILE    *ff;
int     ii;
WORD    ww;

ww = fwhere(cfg_name, buffer, sizeof(buffer) -1);
if(buffer[0]) {
    if(buffer[ii = strlen(buffer) -1] =='\\') buffer[ii] = EOS;
    strcat(buffer, "\\");
    strcat(buffer, cfg_name);
    if((cfg_path = strdup(buffer)) ==NULL) {
        gototxt(2); putstr("ไม่สามารถขอหน่วยความจำได้\x07");
        exit(1); } }                                                    /*!*/
else cfg_path = cfg_name;

gototxt(2);
if(ww) {
    if((ff = fopen(cfg_path, "rb")) ==NULL) {
        sprintf(buffer, "ไม่สามารถเปิดแฟ้มข้อมูล (%s)", cfg_path);
        putstr(buffer);
        exit(1); }                                                      /*!*/
    sprintf(buffer, "อ่านแฟ้มข้อมูล %s ", cfg_path);
    putstr(buffer);
    fread(&cfghead, sizeof(cfghead), 1, ff);
    fread(&scb, sizeof(scb), 1, ff);
    fread(&vcb0, sizeof(vcb0), 1, ff);
    fread(&vcb3, sizeof(vcb3), 1, ff);
    fread(&kcb, sizeof(kcb), 1, ff);
    fread(&pcb, sizeof(pcb), 1, ff);
    fclose(ff); }

/* system control block */

prt_syn     = scb.vdo_prt_sync;
prt_load    = scb.auto_load_prt;

/* video control block */

if((ww = scb.start_handle) !=3)             /*= 3 or 0 */
 if(vcb0.video_mode) ww = 2;
 else
  if(vcb0.font_mode) ww = 1;
vdo_chs_m.chnow = ww;

vdo_atr     = (vcb0.mode_option &0x100) !=0;
vdo_chr     = (vcb0.mode_option &0x400) !=0;
vdo_spc0    = vcb0.check_blank;
get_chnow(vdo_chs_s, argw, vcb0.chk_blk_cnt, not_equal);

/* keyboard control block */

kbd_scn     = (kcb.enabled_kb_features &0x40) !=0;
kbd_beep    = (kcb.enabled_kb_features &0x08) !=0;
kbd_num1    = (kcb.enabled_kb_features &0x04) !=0;
kbd_line    = (kcb.enabled_kb_features &0x02) !=0;
kbd_num0    = (kcb.keypad_mode ==0);
get_chnow(kbd_chs_b, argw, kcb.ext_buffer_size, not_equal);
get_chnow(kbd_chs_l, argw, kcb.current_kb_convert_tbl_no, not_equal);
if((ww = kcb.enbl_slct_thi_key) ==0) ww = 1;
get_chnow(kbd_chs_f, argw, ww, not_equal);

key_font    = (kcb.enabled_hot_keys &0x1) !=0;
key_mode    = (kcb.enabled_hot_keys &0x2) !=0;
key_spc     = (kcb.enabled_hot_keys &0x4) !=0;

/* printer control block */

if(ww = (pcb.style &0x2000)) ww = pcb.font +1;
get_chnow(prt_chs_f, argw, ww, not_equal);
get_chnow(prt_chs_d, args, cfghead.prtdrv, strcmp);
prt_chs_l.argv = (prt_chs_d.argv[prt_chs_d.chnow]->argw &1)?            /*3*/
 prt_l24s: prt_l09s;
get_chnow(prt_chs_l, argw, pcb.line_spc, not_equal);
set_lnow();

switch(pcb.style &(~0x2000)) {
 case 0:    ww = 10; break;
 case 1:    ww = 12; break;
 case 4:    ww = 17; break;
 case 5:    ww = 20; break;
 case 0x800: ww = 15; }
get_chnow(prt_chs_p, argw, ww, not_equal);

if( pcb.one_pass != 1 )
  pcb.one_pass = 0;
if( (pcb.cg_code == 0xff) || (pcb.cg_code == 0x00) )
  pcb.cg_code = 1;
if(pcb.dl_font == 0xff)
  pcb.dl_font = 1;
if(pcb.cut_sheet == 0xff)
  pcb.cut_sheet = 1;
if(pcb.paper_sz == 0xff)
  pcb.paper_sz = 1;
if(pcb.orientation == 0xff)
  pcb.orientation = 0;
prt_sw  = pcb.dl_font;
prt_cut = pcb.cut_sheet;
get_chnow(prt_chs_ml, argw, pcb.left_marg, not_equal);
get_chnow(prt_chs_mr, argw, pcb.right_marg, not_equal);
get_chnow(prt_chs_mb, argw, pcb.bot_marg, not_equal);
get_chnow(prt_chs_vl, argw, pcb.tbl_prn, not_equal);
get_chnow(prt_chs_ps, argw, pcb.paper_sz, not_equal);
get_chnow(prt_chs_or, argw, pcb.orientation, not_equal);
get_chnow(prt_chs_co, argw, pcb.cg_code, not_equal);
get_chnow(prt_chs_pass, argw, pcb.one_pass, not_equal);

putstr("(กดปุ่มใดๆ เมื่อพร้อม) ");
getkbd(1);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void put_cfg()
{
FILE *ff;
WORD ww;
int i;

/* system control block */

scb.vdo_prt_sync    = prt_syn;
scb.auto_load_prt   = prt_load;
scb.start_handle    = 0;

/* video control block */

switch(ww = vdo_mod[vdo_chs_m.chnow].argw) {
 case 3:    scb.start_handle = 3;
 case 2:    vcb0.font_mode = vcb0.video_mode = 1; break;
 default:
    vcb0.video_mode = 0;
    vcb0.font_mode  = ww; }                 /*= 0 or 1 */
ww = (vdo_atr)? 0x0100: 0;
if(vdo_chr) ww |= 0x0400;
vcb0.mode_option    = ww;
vcb0.check_blank    = vdo_spc0;
vcb0.chk_blk_cnt    = vdo_spc[vdo_chs_s.chnow].argw;

/* keyboard control block */

ww = 0;
if(kbd_num1) { ww = 0x4; kbd_num0 = ON; }
if(kbd_line) ww |= 0x02;
if(kbd_beep) ww |= 0x08;
if(kbd_scn)  ww |= 0x40;
if(kcb.ext_buffer_size = kbd_buf[kbd_chs_b.chnow].argw) ww |= 0x10;
kcb.enabled_kb_features = ww;
kcb.current_kb_convert_tbl_no = kbd_lay[kbd_chs_l.chnow].argw;
kcb.enbl_slct_thi_key = kbd_fky[kbd_chs_f.chnow].argw;
if (kcb.enbl_slct_thi_key == 8)
	kcb.spec_select_thai_key = TILDE_KEY;
else
	kcb.spec_select_thai_key = 0;

ww = (kbd_line &&kbd_num0)? 0x8: 0;
if(key_font) ww |= 0x1;
if(key_mode) ww |= 0x2;
if(key_spc)  ww |= 0x4;
kcb.enabled_hot_keys = ww;
kcb.keypad_mode      = (!kbd_num0 &&kbd_line)? 1: 0;

/* printer control block */

pcb.cut_sheet       = prt_cut;
pcb.tbl_prn         = prt_chs_vl.argv[prt_chs_vl.chnow]->argw;
pcb.bot_marg        = prt_chs_mb.argv[prt_chs_mb.chnow]->argw;
pcb.left_marg       = prt_chs_ml.argv[prt_chs_ml.chnow]->argw;
pcb.right_marg      = prt_chs_mr.argv[prt_chs_mr.chnow]->argw;

pcb.paper_sz        = prt_chs_ps.argv[prt_chs_ps.chnow]->argw;
pcb.orientation     = prt_chs_or.argv[prt_chs_or.chnow]->argw;
pcb.drv_type        &= ~(2);
pcb.drv_type        |= 1;
pcb.dl_font				= prt_sw;
pcb.cg_code				= prt_chs_co.argv[prt_chs_co.chnow]->argw;
pcb.one_pass			= prt_chs_pass.argv[prt_chs_pass.chnow]->argw;
switch(prt_chs_d.chnow) {
 /* LaserJet(Soft font) */
 case 16:
          pcb.avail1 = 0x00c3;
          pcb.avail2 = 0x0eed;
          break;
 /* LaserJet(Catridge font) */
 case 17:
          pcb.avail1 = 0x03c3;
          pcb.avail2 = 0x1eed;
          break;
 /* DeskJet(Soft font) */
 case 18:
          pcb.avail1 = 0x00c1;
          pcb.avail2 = 0x2eed;
          break;
}
ww                  = prt_drv[prt_chs_d.chnow].argw;
pcb.int_line_spc    = hibyte(ww);
pcb.line_spc        = prt_chs_l.argv[prt_chs_l.chnow]->argw;
switch(prt_pit[prt_chs_p.chnow].argw) {
 case 10:   pcb.style = 0; break;
 case 12:   pcb.style = 1; break;
 case 17:   pcb.style = 4; break;
 case 20:   pcb.style = 5; break;
 case 15:   pcb.style = 0x800; }
if(pcb.font = prt_fnt[prt_chs_f.chnow].argw)    /*= 1,2,3,... */
 pcb.style |= 0x2000;
pcb.font--;                                     /*= 0,1,2,... */
strcpy(cfghead.prtdrv, prt_drv[prt_chs_d.chnow].args);

/* write configuration */

gototxt(2);
if((ff = fopen(cfg_path, "wb")) ==NULL) putstr("ไม่สามารถเก็บข้อมูลได้ ");
else {
    pcb.status_check = 0;
    fwrite(&cfghead, sizeof(cfghead), 1, ff);
    fwrite(&scb, sizeof(scb), 1, ff);
    fwrite(&vcb0, sizeof(vcb0), 1, ff);
    fwrite(&vcb3, sizeof(vcb3), 1, ff);
    fwrite(&kcb, sizeof(kcb), 1, ff);
    fwrite(&pcb, sizeof(pcb), 1, ff);
    fclose(ff);
    putstr("เก็บข้อมูลเรียบร้อย ");
    modify = NO;
    modified = YES; }
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void screen(which)
enum WINDOW which;
{
extern char
 menu_vdo[], tsm_logo[],
 menu_key[], menu_kbd[], menu_prt[], menu_prn[];
register rr;

if(wbuf.check) {
    for(rr = wbuf.begrow; rr <=wbuf.endrow; rr++) {
        setloc2(rr, wbuf.begcol);
        blankvdo(wbuf.endcol -wbuf.begcol +1); } /* clear last screen */
    wbuf.check = NO; }

switch(which) {
 case W_MAIN:
    setloc(0); blankvdo(1920);
    putstr(
     "––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––"
     "•");
    sayloc(0x014f, "••");
    sayloc(0x024f, "•"
     "––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––"
     "•");
    for(rr = 4; rr <23; rr++) {
        setloc2(rr, 79); putstr("••"); }
    sayloc(0x1700,
     "––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––");
    break;
 case W_LOGO:
    iputs(0x060c, tsm_logo);
    wbuf.begrow = 6;    wbuf.begcol = 12;
    wbuf.endrow = 14;   wbuf.endcol = 66;
    wbuf.check  = YES;
    break;
 case W_VDO:
    iputs(0x0504, menu_vdo);
    wbuf.begrow = 5;    wbuf.begcol = 4;
    wbuf.endrow = 17;   wbuf.endcol = 46;
    wbuf.check  = YES;
    menu_now    = &vdo_menu;
    break;
 case W_KEY:
    iputs(0x0504, menu_key);
    wbuf.begrow = 5;    wbuf.begcol = 4;
    wbuf.endrow = 16;   wbuf.endcol = 46;
    wbuf.check  = YES;
    menu_now    = &key_menu;
    break;
 case W_KBD:
    iputs(0x0504, menu_kbd);
    wbuf.begrow = 5;    wbuf.begcol = 4;
    wbuf.endrow = 22;   wbuf.endcol = 51;
    wbuf.check  = YES;
    menu_now    = &kbd_menu;
    break;
 case W_PRT:
    iputs(0x0504, menu_prt);
    wbuf.begrow = 5;    wbuf.begcol = 4;
    wbuf.endrow = 22;   wbuf.endcol = 45;
    wbuf.check  = YES;
    menu_now    = &prt_menu;
    break;
 case W_PRN:
    iputs(0x0504, menu_prn);
    wbuf.begrow = 5;    wbuf.begcol = 4;
    wbuf.endrow = 22;   wbuf.endcol = 40;
    wbuf.check  = YES;
    menu_now    = &prn_menu; }
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void    box(loc0, loc1)
WORD    loc0, loc1;
{
int ii;

if(loc0 ==loc1) {
    ii = chbeg -1;
    do {
        setloc2(ii, chcol -1);
        blankvdo(chwid +2); }
     while(ii++ <=chend);
    chtop = -1; }
else {
    chbeg = hibyte(loc0) +1;
    chend = hibyte(loc1) -1;
    chcol = lobyte(loc0) +1;
    chwid = lobyte(loc1) -chcol;
    for(ii = chbeg; ii <=chend; ii++) {
        setloc2(ii, chcol -1); putvdo(A_BARV);
        pastevdo(chwid);
        setloc2(ii, chcol +chwid); putvdo(A_BARV); }
    for(ii = chcol; ii <lobyte(loc1); ii++) {
        setloc2(chbeg -1, ii); putvdo(A_BARH);
        setloc2(chend +1, ii); putvdo(A_BARH); }
    setloc(loc0); putvdo(A_NW);
    setloc(loc1); putvdo(A_SE);
    setloc2(hibyte(loc0), lobyte(loc1)); putvdo(A_NE);
    setloc2(hibyte(loc1), lobyte(loc0)); putvdo(A_SW); }
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void    putchoices(now)
int     now;
{
int ii, i1;

if(chtop <0) {
    if((ii = chend -chbeg) >=now) {
        chtop = 0;
        chlast = chbeg +now; }
    else {
        chtop = now -ii;
        chlast = chend; }
    for(ii = chbeg, i1 = chtop;
     (ii <=chend) &&(chs.argv[i1] !=NULL);
     ii++, i1++) {
        setloc2(ii, chcol +1);
        putstr(chs.argv[i1]->text); } }
setloc2(chlast, chcol); pastevdo(chwid);
setloc2(chlast, chcol +1); putstr(chs.argv[chlast -chbeg +chtop]->text);

if(now >=chtop)
 if((ii = now -chtop) <=(chend -chbeg)) {       /* move selection */
    chlast = chbeg +ii;
    setloc2(chlast, chcol); flashvdo(chwid);
    setloc2(chlast, chcol +1); putstr(chs.argv[now]->text); }
 else {                                         /* scroll up */
    chlast = chend;
    setloc2(chend, chcol); flashvdo(chwid);
    setloc2(chend, chcol +1); putstr(chs.argv[now]->text);
    for(ii = chend -1, i1 = now -1; ii >=chbeg; ii--, i1--) {
        setloc2(ii, chcol); pastevdo(chwid);
        setloc2(ii, chcol +1); putstr(chs.argv[i1]->text); }
    chtop = i1 +1; }
else {                                          /* scroll down */
    chtop = now;
    chlast = chbeg;
    setloc2(chbeg, chcol); flashvdo(chwid);
    setloc2(chbeg, chcol +1); putstr(chs.argv[now]->text);
    for(ii = chbeg +1, i1 = now +1;
     (ii <=chend) &&(chs.argv[i1] !=NULL);
     ii++, i1++) {
        setloc2(ii, chcol); pastevdo(chwid);
        setloc2(ii, chcol +1); putstr(chs.argv[i1]->text); } }
/* setloc2(chlast, chcol); */
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void    schoice(who)
CHOICES *who;
{
static char
 msg[] = "ใช้ \x18\x19,Home,End เพื่อเลื่อนตำแหน่ง  และกด Space,Enter เพื่อเลือก";
WORD    ww;
int     ii;

chs = *who;
box(chs.begloc, chs.endloc);
message(chs.title, msg);
putchoices(chs.chnow);

while(YES) {
    switch(last_key = getkbd(1)) {
     case C_UP:     ii = chs.chnow -1; break;
     case C_DWN:    ii = chs.chnow +1; break;
     case C_HOME:   ii = 0; break;
     case C_END:    for(ii = 0; chs.argv[ii] !=NULL; ii++); ii--; break;
     case C_QUIT:
        chs = *who;
     case C_SPC:
     case C_ENTER:
        *who = chs;
        box(0, 0);
        return;                                                         /*!*/
     default: putvdo(BEL); continue; }
    if((ii <0) ||(chs.argv[ii] ==NULL)) { putvdo(BEL); continue; }
    chs.chnow = ii;
    putchoices(chs.chnow); }
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void    putent(who, how)
ENTRY   *who;
void    (*how)(WORD);
{
setloc(who->loc);
switch(who->type) {
 case T_TOGGLE:
    sprintf(buffer, (*(BYTE*)who->arg)? "Y": "N");
    (*how)(strlen(buffer));
    break;
 case T_SELECT:
    sprintf(buffer, who->pict, " ");
    (*how)(strlen(buffer));
    sprintf(buffer, who->pict,
     ((CHOICES*)who->arg)->argv[
     ((CHOICES*)who->arg)->chnow]->text); }
putstr(buffer);
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void    chk_chs1(who)
ENTRY   *who;
{
if(who->arg ==&prt_chs_l) get_lnow();                                   /*2*/
}

                    /*  Portrait  LandScape */
int laser_rm[][2] = {   0,        0,       /* 0 */
                        78,       113,     /* 1 */
                        0,        0,       /* 2 */
                        67,       101,     /* 3 */
                        0,        0,       /* 4 */
                        80,       106,     /* 5 */
                        0,        0,       /* 6 */
                        80,       136,     /* 7 */
                        -1,       -1,      /* 8 */
                        34,       71,      /* 9 */
                        36,       91,      /* 10 */
                        39,       83,      /* 11 */
                        59,       86,      /* 12 */
};
/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void    chk_chs2(who)
ENTRY   *who;
{
  int i, sz, or;

if((who->arg == &prt_chs_mr) ||(who->arg == &prt_chs_d) ||               /*2*/
	(who->arg == &prt_chs_ps) || (who->arg == &prt_chs_or))
{
 sz = prt_chs_ps.argv[prt_chs_ps.chnow]->argw;
 or = prt_chs_or.argv[prt_chs_or.chnow]->argw;
 if((prt_chs_d.chnow >= 16 && prt_chs_d.chnow <= 18) /* laser printer */
  && laser_rm[sz][or] != 0)
 {
  if(who->arg != &prt_chs_mr || prt_chs_mr.argv[prt_chs_mr.chnow]->argw > laser_rm[sz][or])
  {
   prt_chs_mr.chnow = laser_rm[sz][or];
   switch(laser_rm[sz][or])
   {
    case 34: i = 1; break;
    case 36: i = 2; break;
    case 39: i = 3; break;
    case 59: i = 6; break;
    case 67: i = 9; break;
    case 71: i = 10; break;
    case 78: i = 12; break;
    case 80: i = 13; break;
    case 83: i = 14; break;
    case 86: i = 15; break;
    case 91: i = 16; break;
    case 101: i = 19; break;
    case 106: i = 20; break;
    case 113: i = 22; break;
    case 136: i = 25; break;
   }
   prt_chs_mr.chnow = i;
   putent(&prt_ent[7], pastevdo);
   return;
  }
 }
 else if(who->arg != &prt_chs_mr ||
  ((prt_chs_d.argv[prt_chs_d.chnow]->argw &2) ==0)                      /*3*/
 &&(prt_chs_mr.argv[prt_chs_mr.chnow]->argw >80)) {
  prt_chs_mr.chnow = ((prt_chs_d.argv[prt_chs_d.chnow]->argw &2)==0) ? 13: 25;
  putent(&prt_ent[7], pastevdo);
  return; }
}
if(who->arg ==&prt_chs_d) {                                             /*2*/
    get_lnow();
    putent(&prt_ent[4], pastevdo);
    return; }                                                           /*!*/
set_lnow();
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
void    resume()
{
static char msg[] =
 "ใช้ \x1b\x18\x19\x1a,Home,End เพื่อเลื่อนตำแหน่ง  และกด Space,Enter เพื่อแก้ไข";
int     ii;
ENTRY   *ee;
ENTLST  menu;
BYTE    selected;

menu = *menu_now;
for(ii = 0; ee = menu.entv[ii]; ii++) putent(ee, pastevdo);
message(main_msg, msg);

while(YES) {
    ee = menu.entv[menu.entnow];
    putent(ee, flashvdo);
    selected = NO;
    switch(latch_key = getkbd(1)) {
     case C_BTAB:
     case C_LFT:    ii = ee->lft; break;
     case C_TAB:
     case C_RGT:    ii = ee->rgt; break;
     case C_UP:     ii = ee->up;  break;
     case C_DWN:    ii = ee->dwn; break;
     case C_HOME:   ii = 0; break;
     case C_END:
        for(ii = 0; menu.entv[ii] !=NULL; ii++); ii--; break;
     case C_ENTER:
     case C_SPC:
        ii = menu.entnow;
        selected = YES;
        break;
     default:
        *menu_now = menu;
        putvdo(BEL); return; }                                          /*!*/

    if(!selected) putent(ee, pastevdo);
    if(ii >=0) menu.entnow = ii;
    ee = menu.entv[menu.entnow];
    if(!selected) continue;

    switch(ee->type) {
/*
;    case T_TOGGLE:
;       if(*(BYTE*)ee->arg) *(BYTE*)ee->arg = OFF;
;       else {
;           for(ii = 0; (ee->argv)[ii]; ii++) {
;               *(BYTE*)(ee->argv)[ii]->arg = NO;
;               putent((ee->argv)[ii], pastevdo); }
;           *(BYTE*)ee->arg = ON; }
;       putent(ee, flashvdo);
;       break;
;    case T_INT:
;       ichoice(ee->arg);
;       setloc(ee->loc); sprintf(buffer, ee->pict, *(int*)ee->arg);
;       pastevdo(strlen(buffer)); putstr(buffer);
;       break;
*/
     case T_TOGGLE:
        *(BYTE*)ee->arg = (*(BYTE*)ee->arg)? OFF: ON;
        putent(ee, flashvdo);
        break;
     case T_SELECT:
        chk_chs1(ee);                                                   /*2*/
        schoice(ee->arg);
        putent(ee, flashvdo);
        chk_chs2(ee);                                                  /*2*/
        message(main_msg, msg); }
    modify = YES; }
}

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/
main()
{
WORD        kdata;
union REGS  regs;

static struct vdo_arg {
    unsigned char   vdo_handle;
    unsigned char   vdo_mode;
    unsigned short  vdo_option; }
 vdo_bak, vdo_t25 = { 3, 0, 0x18 };
extern void tsmvdo(int, struct vdo_arg*);

/* check if TSM exists */

regs.x.ax = 0xe700;                                                     /*4*/
regs.h.bh = 0;
int86(0x2f, &regs, &regs);
if(regs.h.al ==0) {
    putstr("TSM does not exist!\x7");
    exit(1); }                                                          /*!*/

/* find appropriate t25-vdo-mode */

int86(0x11, &regs, &regs);
vdo_t25.vdo_mode = ((regs.h.al &0x30) ==0x30)? 7: 3;
tsmvdo(0, &vdo_bak);
tsmvdo(1, &vdo_t25);

/* find monitor type */

regs.x.ax = 0x1a00;
int86(0x10, &regs, &regs);
if(regs.h.al !=0x1a) {
    regs.h.ah = 0x12;
    regs.h.bl = 0x10;
    int86(0x10, &regs, &regs);
    if((regs.h.bl ==0x10) ||(regs.h.bh !=0)) set_mono(); }
else switch(regs.h.bl) {
    case 1: case 5: case 7: case 11: set_mono(); }

/* check for VGA monochrome */
regs.x.ax = 0xe701;		/* get current vdo handle */
regs.x.bx = 0x0100;
int86(0x2f, &regs, &regs);
if(regs.h.cl & 0x80)	/* check emulate color pal bit */
	set_mono();
if(regs.h.al == 7)	/* check LCD device from TSM 1.20C */
	set_mono();

/* begin */

screen(W_MAIN);
screen(W_LOGO);
gototxt(1); putstr("โปรแกรมตั้งข้อมูลเริ่มต้นสำหรับ TSM");
get_cfg();

while(YES) {
    setcursor(OFF);
    if(kdata = latch_key) latch_key = 0;
    else kdata = getkbd(1);
    switch(kdata) {
     case C_SAVE:
        if(modify)
		{
			put_cfg();
			putstr("กดปุ่มใดๆ เพื่อทำงานต่อ");
			getkbd(1);
		}
        else putvdo(BEL);
        break;
     case C_QUIT:
        if(modify) {
            tsm_chs_e.chnow = 2;        /* reset default selection */
            schoice(&tsm_chs_e);
			if (last_key == C_QUIT)		/* supoat inmprove logic */
		        break;
            switch(chs.argv[chs.chnow]->argw) {
             case 2:
                put_cfg();
                putstr("(กดปุ่มใดๆ อีกครั้งหนึ่งเพื่อเลิกการทำงาน)");
                getkbd(1);
             case 1: goto MAIN_END;
             case 0: break; } }
        else goto MAIN_END;
        break;
     case C_MENU:
        schoice(&tsm_chs_m);
        switch(chs.argv[chs.chnow]->argw) {
         case 1: screen(W_VDO); break;
         case 2: screen(W_KEY); break;
         case 3: screen(W_KBD); break;
         case 4: screen(W_PRT); break;
         case 5: screen(W_PRN); break;
         default: break; } }
        resume(); }

MAIN_END:

tsmvdo(1, &vdo_bak);
setcursor(ON);
setloc(0x1700);
if(modified) putstr("You should run TSM again to reread configuration.");
exit(0);                                                                /*!*/
}

/**/


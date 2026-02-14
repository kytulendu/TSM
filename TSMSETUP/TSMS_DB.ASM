; FILE		tsms_db.asm
; PROJECT	TSM/l : SetUp Program
; RELATE	tsmsetup.c
; CREATE	MAR.12/88 -- VI S.prasit
; SYSTEM	MS-DOS 3.20
; USE		masm 5.0
; MAKE		/mx
;
; ** 1.1 NOV.15/88 -- VI S.prasit
; Rearrange and add 'menu_prn'
;
; ** 1.11 JUL.11/89 -- Vipas S.ps
; Adjust field width of prt_chs_d, prt_chs_f.
;
; ** 1.20 DEC.17/90 -- Supoat S.
; - Change new logo
; - Add select Thai code printer
;
; ** 1.30 SEP.21/90 -- Supoat S.
; - Change new message
;;

DOSSEG
.MODEL medium

NL	equ	0aH
EOS	equ	0

;*****************************************************************************
.DATA
PUBLIC _menu_vdo, _menu_key, _menu_kbd, _menu_prt, _menu_prn, _tsm_logo

_menu_vdo LABEL byte
	db	'òñññññññññññññññññññññññññññññññññññññññññô', NL
	db	'ï          1. °“√· ¥ßº≈∑“ß®Õ¿“æ           ï', NL
	db	'úñññññññññññññññññññññññññññññññññññññññññû', NL
	db	'ï                                         ï', NL
	db	'ï  1. «‘∏’°“√· ¥ßº≈   ~~~~~~~~~~~~~~~~~~~~  ï', NL
	db	'ï                                         ï', NL
	db	'ï  2. ‡¡◊ËÕ· ¥ßº≈«‘∏’®—¥µ”·ÀπËßÕ—µ‚π¡—µ‘ ®–æ‘®“√≥“  ï', NL
	db	'ï     1. ®”π«π blank ∑’Ëµ‘¥°—π           [~]  ï', NL
	db	'ï        Ô °”Àπ¥®”π«π blank         = ~   ï', NL
	db	'ï     2. µ—«Õ—°…√‡ Èπ°√Õ∫               [~]  ï', NL
	db	'ï     3. attribute ¢Õßµ—«Õ—°…√         [~]  ï', NL
	db	'ï                                         ï', NL
	db	'öñññññññññññññññññññññññññññññññññññññññññõ', NL
	db	EOS

_menu_key LABEL byte
	db	'òñññññññññññññññññññññññññññññññññññññññññô', NL
	db	'ï  2. °“√§«∫§ÿ¡°“√· ¥ßº≈∑“ß®Õ¿“æ®“°·ªÈπæ‘¡æÏ  ï', NL
	db	'úñññññññññññññññññññññññññññññññññññññññññû', NL
	db	'ï                                         ï', NL
	db	'ï  1.  —Ëß‡ª≈’Ë¬π™ÿ¥Õ—°…√∫π®Õ¿“æ‰¥È         [~]  ï', NL
	db	'ï                                         ï', NL
	db	'ï  2.  —Ëß‡ª≈’Ë¬π«‘∏’°“√· ¥ßº≈∫π®Õ¿“æ‰¥È    [~]  ï', NL
	db	'ï                                         ï', NL
	db	'ï  3.  —Ëß‡ª≈’Ë¬π°“√µ√«® Õ∫ blank ¢≥–         ï', NL
	db	'ï     · ¥ßº≈¥È«¬«‘∏’®—¥µ”·ÀπËßÕ—µ‚π¡—µ‘‰¥È    [~]  ï', NL
	db	'ï                                         ï', NL
	db	'öñññññññññññññññññññññññññññññññññññññññññõ', NL
	db	EOS

_menu_kbd LABEL byte
	db	'òññññññññññññññññññññññññññññññññññññññññññññññô', NL
	db	'ï          3. ≈—°…≥–·ªÈπæ‘¡æÏ (Keyboard)           ï', NL
	db	'úññññññññññññññññññññññññññññññññññññññññññññññû', NL
	db	'ï                                              ï', NL
	db	'ï  1. ‡æ‘Ë¡¢π“¥„ÀÈ keyboard buffer Õ’° ~~~ µ—«Õ—°…√  ï', NL
	db	'ï                                              ï', NL
	db	'ï  2. ·ªÈπ‡ √‘¡™ÿ¥µ—«‡≈¢ (Numeric Keypad)          ï', NL
	db	'ï     1. „™È™ÿ¥µ—«‡≈¢Õ“√∫‘§ [~], µ—«‡≈¢‰∑¬ [~]      ï', NL
	db	'ï     2. „ÀÈ‡ªÁπ™ÿ¥Õ—°…√‡ Èπ (Lining Keypad) [~]    ï', NL
	db	'ï                                              ï', NL
	db	'ï  3. °“√ ≈—∫·ªÈπæ‘¡æÏ√–À«Ë“ß™ÿ¥‰∑¬-Õ—ß°ƒ…            ï', NL
	db	'ï     1. «‘∏’ ≈—∫ ~~~~~~~~~~    2. ¡’ —≠≠“≥·®Èß [~]  ï', NL
	db	'ï                                              ï', NL
	db	'ï  4. „™È·ªÈπæ‘¡æÏ·∫∫  ~~~~~                       ï', NL
	db	'ï                                              ï', NL
	db	'ï  5. „ÀÈ Extended ASCII Scan-code ‡ªÁπ 00  [~]  ï', NL
	db	'ï                                              ï', NL
	db	'öññññññññññññññññññññññññññññññññññññññññññññññõ', NL
	db	EOS

_menu_prt LABEL byte
	db	'òññññññññññññññññññññññññññññññññññññññññô', NL
	db	'ï     4. ≈—°…≥–‡§√◊ËÕßæ‘¡æÏ (Printer)         ï', NL
	db	'úññññññññññññññññññññññññññññññññññññññññû', NL
	db	'ï                                        ï', NL
	db	'ï  1. ‡§√◊ËÕßæ‘¡æÏ√ÿËπ    ~~~~~~~~~~~~~~~~~~~  ï', NL
	db	'ï                                        ï', NL
	db	'ï  2. ¢π“¥°√–¥“… ~~~~~~~~~~~ ·π«æ‘¡æÏ ~~~  ï', NL
	db	'ï                                        ï',NL
	db	'ï  3. µ—«Õ—°…√·∫∫             ~~~~~~~~~~~  ï', NL
	db	'ï     1. ®”π«π∫√√∑—¥µËÕÀπÈ“           = ~~  ï', NL
	db	'ï     2. ®”π«πµ—«Õ—°…√µËÕπ‘È«           = ~~  ï', NL
	db	'ï                                        ï', NL
	db	'ï  4. √–¬–°—Èπ°√–¥“…                       ï', NL
	db	'ï     ´È“¬ = ~~,   ¢«“ = ~~~,   ≈Ë“ß = ~~  ï', NL
	db	'ï                                        ï', NL
	db	'ï  5. „™È Cut-Sheet Feeder           [~]  ï', NL
	db	'ï                                        ï',NL
	db	'öññññññññññññññññññññññññññññññññññññññññõ', NL
	db	EOS
_menu_prn LABEL byte
	db	'òñññññññññññññññññññññññññññññññññññô', NL
	db	'ï         5. °“√æ‘¡æÏ¿“…“‰∑¬          ï', NL
	db	'úñññññññññññññññññññññññññññññññññññû', NL
	db	'ï                                   ï', NL
	db	'ï  1. µ‘¥µ—Èß driver æ√ÈÕ¡ TSM     [~]  ï', NL
	db	'ï                                   ï', NL
	db	'ï  2. ®—¥µ”·ÀπËß‚¥¬µ√«®®”π«π blank    ï', NL
	db	'ï     ‡™Ëπ‡¥’¬«°—∫°“√· ¥ßº≈¢≥–π—Èπ  [~]  ï', NL
	db	'ï                                   ï', NL
	db	'ï  3. °“√æ‘¡æÏµËÕ‡ Èπ¥‘Ëß  ~~~~~~         ï', NL
	db	'ï                                   ï', NL
	db	'ï  4. „ÀÈ Download font ‡¡◊ËÕ          ï', NL
	db	'ï     µ‘¥µ—Èß Driver              [~]  ï', NL
	db	'ï                                   ï', NL
	db	'ï  5. √À— ‡§√◊ËÕßæ‘¡æÏ   ~~~~~~~~~~~~~~  ï', NL
	db	'ï                                   ï', NL
	db	'ï  6. «‘∏’æ‘¡æÏ∫√√∑—¥¿“…“‰∑¬  ~~~~~~~~~  ï', NL
	db	'öñññññññññññññññññññññññññññññññññññõ', NL
	db	EOS

_tsm_logo LABEL byte
	db	'òññññññññññññññññññññññññññññññññññññññññññññññññô', NL
	db	'ï                                                ï', NL
	db	'ï     ‚ª√·°√¡µ‘¥µ—Èß°“√∑”ß“π ”À√—∫ TSM ‡«Õ√Ï™—π 1.30D  ï', NL
	db	'ï                                                ï', NL
	db	'ï              ß«π≈‘¢ ‘∑∏‘Ï æ.». 2532, 2535          ï', NL
	db	'ï                                                ï', NL
	db	'ï                ∫√‘…—∑‰∑¬´Õø∑Ï ®”°—¥                ï', NL
	db	'ï                                                ï', NL
	db	'öññññññññññññññññññññññññññññññññññññññññññññññññõ', NL
	db	EOS

;
;*supoat* old logo
;_tsm_logo LABEL byte
;	db 'òñññññññññññññññññññññññññññññññññññññññññññññññññññññññô', NL
;	db 'ï   TTTTTTTTTTTTTTTT                   T h a i S o f t  ï', NL
;	db 'ï  TT   TTTT                       Thai System Manager  ï', NL
;	db 'ï      TTTT SSSSSSSS MMMMMM MMMMM                       ï', NL
;	db 'ï     TTTT SSSS   SSS MMM  MM  MMM                      ï', NL
;	db 'ï    TTTT    SSSS     MMM  MM  MMM                      ï', NL
;	db 'ï   TTTT SSS    SSSS  MMM  MM  MMM                      ï', NL
;	db 'ï TTTTT   SSSSSSSSS   MMM  MM  MMMM      Setup Utility  ï', NL
;	db 'öñññññññññññññññññññññññññññññññññññññññññññññññññññññññõ', NL

END

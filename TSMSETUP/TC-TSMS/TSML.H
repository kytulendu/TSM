/*
; FILE		tsml.h
; PROJECT	TSM/l : Thai System Manager /Library
; RELATE	cxlat.doc
; CREATE	DEC.08/87 -- VI S.prasit
; SYSTEM	MS-DOS 3.20
; REQUIRE	TSM, AT8708 char-set
; USE		msc 4.00
; REMARK
;	1	must be corresponding to tsml.equ
*/

struct tgets_arg {
    unsigned char	*buf, exit_method, filler;
    unsigned short int		/* corresponding keyboard data */
     accept, undo,
     chr_l, chr_r, wrd_l, wrd_r,
     all_l, all_r, del_l, del_r, clr_r; };
#define TGETS_ARG struct tgets_arg

#define ALL	1		/*1*/
#define ETC	4		/*1*/
#define TX1	3		/* Thai exception 1, forbid all	*1*/
#define TX2	2		/* Thai exception 2, forbid UV	*1*/
#define FV1	5		/* forevowel			*1*/
#define FV2	6		/* forevowel, tall		*1*/
#define BV1	7		/* /				*1*/
#define BV2	8		/*  backvowel			*1*/
#define BV3	9		/* \				*1*/
#define UV1	10		/* / undervowel			*1*/
#define UV2	11		/* \				*1*/
#define OV1	12		/* / overvowel			*1*/
#define OV2	13		/* \				*1*/
#define TA1	14		/* tonal accent			*1*/
#define TA2	15		/* MI_8				*1*/
#define UAC	16		/* underaccent, PINTU		*1*/
#define OA1	17		/* overaccent, NIKAHIT		*1*/
#define OA2	18		/* overaccent, TUNTKHAT		*1*/

/**/

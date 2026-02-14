/*
; FILE          tsmsetup.h
; PROJECT       TSM, SetUp program
; CREATE        FEB.09/88 -- VI S.prasit
*/

extern char *strdup(char*), *strtok(), *getenv();
extern WORD setcursor(int), getkbd(int);
extern void
 setloc(WORD), setloc2(WORD, WORD),
 putvdo(char), fillvdo(char, WORD, int);

#define C_SAVE	0x3c00
#define C_QUIT	0x011b
#define C_MENU	0x3b00
#define C_LFT	0x4b00
#define C_RGT	0x4d00
#define C_UP	0x4800
#define C_DWN	0x5000
#define C_HOME	0x4700
#define C_END	0x4f00
#define C_TAB	0x0f09
#define C_BTAB	0x0f00
#define C_ENTER 0x1c0d
#define C_SPC	0x3920
#define C_PGUP	0x4900		/* page up key   */
#define C_PGDWN 0x5100		/* page down key */

#define A_BARV		'\x95'	/* '\xb3' */
#define A_BARH		'\x96'	/* '\xc4' */
#define A_NE		'\x99'	/* '\xbf' */
#define A_SE		'\x9b'	/* '\xd9' */
#define A_SW		'\x9a'	/* '\xc0' */
#define A_NW		'\x98'	/* '\xda' */

#define TILDE_KEY	0x2960	/* for special thai key */

enum	ENTTYPE { T_TOGGLE, T_INT, T_SELECT };
enum	WINDOW	{ W_MAIN, W_LOGO, W_VDO, W_KEY, W_KBD, W_PRT, W_PRN };

struct choice {
	WORD argw;
	char *args;
	char *text; };
#define CHOICE		struct choice

struct choices {
	int             chnow;
	WORD            begloc, endloc;
	const CHOICE    **argv;
	char            *title; };
#define CHOICES		struct choices

struct entry_arg {
	int				lft, up, dwn, rgt;	/* neighbor indices */
	WORD			loc;				/* row.col			*/
	void			*arg;				/* data buffer		*/
	char			*pict;				/* entry format		*/
	enum ENTTYPE	type; };			/* type of entry	*/
#define ENTRY	struct entry_arg

struct entry_list {
	int             entnow;
	const ENTRY     **entv; };
#define ENTLST	struct entry_list

/**/

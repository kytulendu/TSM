typedef  unsigned char   UCHAR;
typedef  unsigned short  USHORT;
#define  BLACK         0X00
#define  BLUE          0x01
#define  GREEN         0x02
#define  CYAN  	       0x03
#define  RED	       0x04
#define  MAGENTA       0x05
#define  BROWN         0x06
#define  WHITE         0x07
#define  GRAY          0x08
#define  LIGHT_BLUE    0x09
#define  LIGHT_GREEN   0x0A
#define  LIGHT_CYAN    0x0B
#define  LIGHT_RED     0x0C
#define  LIGHT_MAGENTA 0x0D
#define  YELLOW        0x0E
#define  LIGHT_WHITE   0x0F
#define  NORMAL_ATTR   0x07
#define  INTENS_ATTR   0x0F
#define  REVERSE_ATTR  0x70
#define  MONO_MONITOR  0x00
#define  COLOR_MONITOR 0x01
#define	 MAX_COL			80
#define  MAX_ROW			25
#define  SPACE				32
#define  MONOSEG			0xB000
#define  COLORSEG			0xB800
#define	 FALSE				0
#define  TRUE				1
#define  LEFT				0
#define	 RIGHT				1
#define  UP					2
#define  DOWN				3
#define  BELL				0x07
#define	 KINS				0x52
#define	 KDEL				0x53
#define	 KEND				0x4F
#define	 KLEFT				0x4B
#define	 KRIGHT				0x4D
#define  KHOME				0x47
#define  KUP				0x48
#define  KDOWN				0x50
#define  KBSPC				0x08
#define  KESC				0x1B
#define	 CR					0x0D
#define  BKG_CHAR			0xB1
#define  MARK				0x10
#define  MAX_PATH			64
#define  IGNORE  			0
#define  RETRY   			1
#define  ABORT   			2
#define  NOT_SUPPORT		0
#define  TGA				1
#define  MCGA				2
#define  VGA                3
#define  EGA                4
#define  EGAP               5
#define  TGAP               6
#define  LCD                7
#define	 CFG_PS09			1
#define	 CFG_PS24			2
#define	 CFG_PL09			3
#define	 CFG_PL24			4
#define	 CFG_LJ				5
#define	 CFG_DJ				6
#define  mkcolor(foreg,backg)       ((backg << 4) + foreg)

typedef  struct {
		 unsigned char  ch;
		 unsigned char  attr;
		 } VIDEO_MEM;

typedef  struct {
		 char id;
		 char *name;
		 char *sfile;
		 char *tfile;
		 char cfgid;
		 char select;
		 } DRV;

typedef enum {
		Clogo,
		Cbkg,
		Cshad,
		Cerr,
		Cproc,
		Cmenu,
		Cmenulist,
		Cmenubar,
		Cmenuhead,
		Cinput,
		Cwin,
		Cwinhead,
		Cwintext,
        Cmark,
        Chghlight,
		Cconfirm
		} COLOR;

static char mattr[] = { REVERSE_ATTR,
						REVERSE_ATTR,
						NORMAL_ATTR,
						REVERSE_ATTR,
						REVERSE_ATTR,
						NORMAL_ATTR,
						NORMAL_ATTR,
						REVERSE_ATTR,
						INTENS_ATTR,
						INTENS_ATTR,
						REVERSE_ATTR,
						REVERSE_ATTR,
						REVERSE_ATTR,
                        NORMAL_ATTR,
                        INTENS_ATTR,
						REVERSE_ATTR
						};

static char cattr[] = { mkcolor (LIGHT_WHITE,MAGENTA),     /* ThaiSoft logo      */
						mkcolor (LIGHT_WHITE,BLUE),		/* Program Background */
						mkcolor (WHITE,BLACK),			/* Window Shadow	  */
						mkcolor (LIGHT_WHITE,RED),		/* Error Window       */
						mkcolor (LIGHT_WHITE,CYAN),		/* Install Window     */
						mkcolor (LIGHT_WHITE,BLUE),		/* Menu Window        */
						mkcolor (YELLOW,BLUE),			/* Menu List  		  */
						mkcolor (YELLOW,WHITE),			/* Menu bar 		  */
						mkcolor (LIGHT_WHITE,BLUE),		/* Menu Header 		  */
						mkcolor (LIGHT_WHITE,BLUE),		/* Input Bar     	  */
                        mkcolor (LIGHT_WHITE,WHITE),    /* Main Window        */
                        mkcolor (YELLOW,WHITE),         /* Main Window Header */
						mkcolor (GRAY,WHITE),			/* Main Window text   */
                        mkcolor (LIGHT_WHITE,BLUE),     /* Marker             */
                        mkcolor (LIGHT_WHITE,BLUE),      /* Hightlight         */
                        mkcolor (LIGHT_WHITE,GREEN)      /* Confirm         */
						};

FILE	*xfopen( char *fname, char *fmode ,int id);
int		xfclose( FILE *fp );
int		xfread( FILE *fp_in, void *buffer, int count );
int		xfwrite( FILE *fp_out, void *buffer, int count );
long	xfsize( FILE *fp );
void	*xmalloc( unsigned int size );
int		xfree( void *mp );
void	xexit(int errorcode);
int		xfcopy( FILE *fp_in,FILE *fp_out );
void	setvmode (int mode);
UCHAR	setattr (UCHAR fore,UCHAR back,UCHAR mono);
void	writefch (USHORT x,USHORT y,UCHAR ch,UCHAR attr);
void	writefattr(USHORT x,USHORT y,UCHAR attr);
void	write_rep_avert(USHORT x,USHORT y,UCHAR attr,USHORT count);
void	write_rep_ahorz(USHORT x,USHORT y,UCHAR attr,USHORT count);
void	write_rep_vert(USHORT x,USHORT y,UCHAR ch,UCHAR attr,USHORT count);
void	write_rep_horz (USHORT x,USHORT y,UCHAR ch,UCHAR attr,USHORT count);
void	writefstr (USHORT x,USHORT y,char *s,UCHAR attr,UCHAR updcur);
void	writefstrmid (USHORT sx,USHORT y,USHORT ex,char *s,UCHAR attr);
void	clear_window(USHORT sx,USHORT sy,USHORT ex,USHORT ey,UCHAR attr);
void	create_window(USHORT sx,USHORT sy,USHORT ex,USHORT ey,UCHAR attr,UCHAR wtype,UCHAR shad);
void	setcursor(unsigned int shape);
void	disablecursor (void);
void	enablecursor (void);
void	initvideo(void);
void	trimstr(char *s);
int		get_key(void);
USHORT  send_dialog (int sx,int sy,int ex,int ey,int symsg,int stepy,char *msg,int attr,char getkey,char redraw);
void	getinput(char *s,const char* defmsg,const char* valid,int maxlen,int attr);
void	paintscreen ();
void 	putmark (USHORT x,USHORT y,int mark);
int 	DRV_Select (DRV *Driver,int numdrv,char *Winheader,char *Menuheader,char *Winmsg[]);
void	fpmerge (char *dir,char *fname);
void	filecopy (char* sfilenm,char* tfilenm,int id);
void	PRD_Install (void);
int		scan_exist_dir (char *tdir,int create);
void 	TSM_Getpath (void);
int  	error_win(char *msg);
int 	handler(int errval,int ax,int bp,int si);
void    setcurdir (void);
extern int     CheckVideo( void );
extern int     CheckMonitor( void );
extern int     CheckTSM( void );
extern void    SetModeTSM( int mode );
extern void    SetFontTSM( int font );

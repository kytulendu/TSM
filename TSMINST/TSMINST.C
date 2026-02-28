/*---------------------------------------------*
    TSM Install Program
	Copyright (c) by ThaiSoft Co,.Ltd
	Create	15 Jan 1991 - Suwit
	Modify	26 Mar 1991 - Supoat: add option /BW to select mono mode
            19 Dec 1992 - Supoat: for TSM 1.30D update printer list
*----------------------------------------------*/

#include <io.h>
#include <mem.h>
#include <conio.h>
#include <dos.h>
#include <dir.h>
#include <alloc.h>
#include <string.h>
#include <stdio.h>
#include <ctype.h>
#include <process.h>
#include <stdlib.h>

#include "tsminst.h"

static   char	sdir[MAX_PATH+1];
static   char   tdir[MAX_PATH+1];
char     monitor;
char     hideflag = FALSE;
char     usebwflag = FALSE;
char	 *color;
USHORT 	shortcur,tallcur,hidecur;
USHORT 	last_x, last_y;
static  char curdir [MAX_PATH];
static  const char defsource[] = "A:\\";
static  const char deftarget[] = "C:\\TSM";
static  char* doc_util[] = {"NV.COM","TSMUSR.DOC","DBF_KU.EXE","WK1_KU.EXE","TXT_KU.EXE",NULL};
static  char* Cpylabel1 [] = {"TSM.CFG","TSMSETUP.EXE","TSM123.COM",NULL};
static  char* Cpylabel2 [] = {"TSMPS09.CFG","TSMPS24.CFG","TSMPL09.CFG","TSMPL24.CFG",NULL};
static  char* Cpylabel3 [] = {"TSMLJ2.CFG","THAIC030.SFP","THAIC050.SFP","THAIC150.SFP",
							  "THAIE042.SFP","THAIL050.SFP","THAIL150.SFP","THAIP050.SFP",
							  "THAIP150.SFP","THAIP250.SFP","THAIP350.SFP",NULL};
static  char* Cpylabel4 [] = {"TSMDJ.CFG","THAIC050.DJP","THAIP050.DJP","THAIE042.DJP",
							  "THAIP350.DJP","THAIP250.DJP",NULL};
static  DRV Video[]  = 		{ {1,"TGA II,III,IV","TSMTGA.EXE","TSMTGA.EXE",0,FALSE},
							  {1,"MCGA","TSMMCGA.EXE","TSMMCGA.EXE",0,FALSE},
							  {1,"VGA","TSMVGA.EXE","TSMVGA.EXE",0,FALSE},
							  {1,"EGA","TSMEGA.EXE","TSMEGA.EXE",0,FALSE},
							  {1,"TGA Plus","TSMTGAP.EXE","TSMTGAP.EXE",0,FALSE},
							  {1,"VGA LCD","TSMLCD.EXE","TSMLCD.EXE",0,FALSE},
							  {1,"Hercules (IRC)","TSMIRC.EXE","TSMIRC.EXE",0,FALSE}
							};
#define	 VDONUM			(int) (sizeof(Video)/sizeof(DRV))

static char *DRVCFG[] = {"TSM.CFG",
						 "TSMPS09.CFG",
						 "TSMPS24.CFG",
						 "TSMPL09.CFG",
						 "TSMPL24.CFG",
						 "TSMLJ2.CFG",
						 "TSMDJ.CFG"
						 };

static DRV Printer[] =	{ 
						  {2,"LQ-500","lq500t.com","lq500t.com",CFG_PS24,FALSE},
						  {2,"LQ-850","lq850t.com","lq850t.com",CFG_PS24,FALSE},
						  {2,"LQ-1000","lq1000t.com","lq1000t.com",CFG_PL24,FALSE},
						  {2,"LQ-1050","lq1050t.com","lq1050t.com",CFG_PL24,FALSE},
						  {2,"LQ-1170","lq1170t.com","lq1170t.com",CFG_PL24,FALSE},
						  {2,"LQ-1500","lq1500t.com","lq1500t.com",CFG_PL24,FALSE},
						  {2,"LQ-2550","lq2550t.com","lq2550t.com",CFG_PL24,FALSE},
						  {2,"LX-80","lx80t.com","lx80t.com",CFG_PS09,FALSE},
						  {2,"LX-800","lx800t.com","lx800t.com",CFG_PS09,FALSE},
						  {2,"EX-800","ex800t.com","ex800t.com",CFG_PS09,FALSE},
						  {2,"EX-1000","ex1000t.com","ex1000t.com",CFG_PL09,FALSE},
						  {2,"FX-850","fx850t.com","fx850t.com",CFG_PS09,FALSE},
						  {2,"FX-1050","fx1050t.com","fx1050t.com",CFG_PL09,FALSE},
						  {2,"Epson FX Compatible","epsonfxt.com","epsonfxt.com",CFG_PL09,FALSE},
						  {2,"Epson LQ Compatible","epsonlqt.com","epsonlqt.com",CFG_PL24,FALSE},
						  {2,"Seikosha AI","seiko_t.com","seiko_t.com",CFG_PL24,FALSE},
						  {3,"Laserjet Series II","TSF1LJ2.com","TSF1LJ2.com",CFG_LJ,FALSE},
						  {4,"Deskjet","TSF1PDJ.com","TSF1PDJ.com",CFG_DJ,FALSE},
						  {2,"NEC P5300","p-5300t.com","p-5300t.com",CFG_PL24,FALSE},
						  {2,"NEC P6300","p-6300t.com","p-6300t.com",CFG_PL24,FALSE},
						  {2,"NEC P7300","p-7300t.com","p-7300t.com",CFG_PL24,FALSE},
						  {2,"SEIKOSHA BP7800","bp-7800t.com","bp-7800t.com",CFG_PL24,FALSE},
						  {2,"SEIKOSHA BP5780","bp-5780t.com","bp-5780t.com",CFG_PL24,FALSE},
						  {3,"IBM LASER 4019","TSF1IBM.com","TSF1IBM.com",CFG_LJ,FALSE},
						  {3,"IBM LASER 4029","TSF1IBM.com","TSF1IBM.com",CFG_LJ,FALSE},
						  {3,"IBM LASER 4039","TSF1IBM.com","TSF1IBM.com",CFG_LJ,FALSE}
						};
#define  PRDNUM         (int) (sizeof(Printer)/sizeof(DRV))

static  DRV CGmap[]  ={	{1,"Sahaviriya TISI code","","",1,TRUE},
								{2,"TISI 988-2533 code","","",2,TRUE},
								{3,"IBM TISI code","","",3,TRUE},
								{4,"Gerneral TISI code","","",4,TRUE},
								{5,"Sahaviriya code (old)","","",5,TRUE},
								{6,"KU-1 code","","",6,TRUE},
								{7,"KU-2 code","","",7,TRUE},
								{8,"DTM code","","",8,TRUE},
								{9,"SANYO code","","",9,TRUE}
							};

//id is the type of printer
#define	 CGMNUM			(int) (sizeof(CGmap)/sizeof(DRV))

static  char* label[] = {NULL,
						 "SYSTEM",        // id=1
						 "EPSON",         // id=2
						 "HP LASERJET",   // id=3
						 "HP DESKJET"};   // id=4
VIDEO_MEM far *videobuf;
static char *err_msg[] = {
    "Write protect",
    "Unknown unit",
    "Drive not ready",
    "Unknown command",
    "Data error (CRC)",
    "Bad request",
    "Seek error",
    "Unknown media type",
    "Sector not found",
    "Printer out of paper",
    "Write fault",
    "Read fault",
    "General failure",
    "Reserved",
    "Reserved",
    "Invalid disk change"
};

static char *VDO_msg[]  = 	 {"Select TSM Video Driver",
                              "~\x18~  ~\x19~      - Move highlight",
                              "~SPACE BAR~ - Toggle select items",
                              "~ENTER~     - Finish selcct items",NULL
							  };
static char *PRD_msg[]  = 	 {"Select TSM Printer Driver",
                              "~\x18~  ~\x19~      - Move highlight",
                              "~SPACE BAR~ - Toggle select items",
                              "~ENTER~     - Finish selcct items",NULL
							  };
static char *VDO_actmsg[] =  {"Select Active Video Driver",
                              "~\x18~  ~\x19~      - Move highlight",
                              "~ENTER~     - Finish selcct item",NULL
							  };
static char *PRD_actmsg[] =  {"Select Active Printer Driver",
                              "~\x18~  ~\x19~      - Move highlight",
                              "~ENTER~     - Finish selcct item",NULL
							  };

static char *CGM_actmsg[] =  {"Select Thai Printer Code",
                              "~\x18~  ~\x19~      - Move highlight",
                              "~ENTER~     - Finish selcct item",NULL
							  };
static char *TSM_endmsg[] = {"                 TSM Installation Complete."," ",
							 "NOTE: you should modify your AUTOEXEC.BAT file to make sure",
                             "      the TSM directory appears on your path."," ",NULL
							 };

/*---------------
  eXtened fopen
 ---------------*/
int  ferr_dialog (char *err_msg)
{
    return (send_dialog (9,20,71,22,0,0,err_msg,color[Cerr],TRUE,TRUE));
}

FILE	*xfopen( char *fname, char *fmode ,int id)
{
FILE	*fp;
char    buffer[MAX_COL];
    sprintf (buffer,"Please insert TSM %s Disk in \r%s\rpress any key to continue.",label[id],sdir);
	while  ( ( fp = fopen ( fname, fmode ) ) == NULL )
		if (id > 0)
            send_dialog (9,19,71,23,20,1,buffer,color[Cerr],TRUE,TRUE);
		else
			ferr_dialog ("Can't open file on target directory.");
	return ( fp );
}

/*---------------
  eXtened fclose
 ---------------*/

int	xfclose( FILE *fp )
{
	if ( fclose( fp ) == EOF )
		{
		ferr_dialog("Error : Closing file failed.");
		return (FALSE);
		}
	return( TRUE );
}

/*---------------
  eXtened fread
 ---------------*/

int	xfread( FILE *fp_in, void *buffer, int count )
{
	if ( ( fread( buffer, sizeof( char ), count, fp_in ) )
	      != count )
	{
		ferr_dialog("Error : Reading file failed.");
		xexit (1);
	}

	return( TRUE );
}

/*---------------
  eXtened fwrite
 ---------------*/

int	xfwrite( FILE *fp_out, void *buffer, int count )
{
	if ( ( fwrite( buffer, sizeof( char ), count, fp_out ) )
	      != count )
	{
		ferr_dialog("Error : Writing file failed or Disk full.");
		xexit (1);
	}

	return( TRUE );
}

/*---------------
  eXtened fsize
 ---------------*/

long xfsize( FILE *fp )
{
	long	flength;

	flength = filelength( fileno ( fp ) );

	if ( flength == -1L )
	{
		ferr_dialog("Error : Finding file length failed.");
		xexit (1);
	}

	return( flength );
}

/*---------------
  eXtened malloc
 ---------------*/

void	*xmalloc( unsigned int size )
{
	void	*mp;

	if ( ( mp = malloc( size ) ) == NULL )
	{
		ferr_dialog("Error : can't allocate memory.");
		xexit (1);
	}

	return( mp );
}

/*---------------
  eXtened free
 ---------------*/

int	xfree( void *mp )
{
	free( mp );
	return( TRUE );
}

/*---------------
  eXtened exit
 ---------------*/

void	xexit(int errorcode)
{
	setvmode (3);
	gotoxy (1,25);
	ferr_dialog("Install not completed.");
	(void)exit( errorcode );
}

/*---------------
  eXtened fcopy
 ---------------*/

int	xfcopy( FILE *fp_in,FILE	*fp_out )
{
#define COPY_BUFFER_SIZE 1024*8
	char *buffer;
	long	l;
	int	rw_byte;

	buffer = xmalloc( COPY_BUFFER_SIZE );

	/* copy file */
	for ( l = xfsize( fp_in ); l > 0; l -= rw_byte )
	{
		rw_byte = ( l >= COPY_BUFFER_SIZE ) ? COPY_BUFFER_SIZE : (int)l;

		xfread( fp_in, buffer, rw_byte );
		xfwrite( fp_out, buffer, rw_byte );
	}

	return( xfree( buffer ) );
}

void setvmode (int mode)
{
	_AX = mode;
	geninterrupt (0x10);
}

UCHAR setattr (UCHAR fore,UCHAR back,UCHAR mono)
{
 UCHAR  attr;
    if (monitor == MONO_MONITOR)
		 attr = mono;
	else
		 attr = (fore << 4) + back;
	return (attr);
}

void writefch (USHORT x,USHORT y,UCHAR ch,UCHAR attr)
{
int pos;
	pos = (y-1)*MAX_COL+x-1;
	videobuf[pos].ch   = ch;
	videobuf[pos].attr = attr;
}

void writefattr(USHORT x,USHORT y,UCHAR attr)
{
int pos;
	pos = (y-1)*MAX_COL+x-1;
	videobuf[pos].attr = attr;
}

void write_rep_avert(USHORT x,USHORT y,UCHAR attr,USHORT count)
{
	while (count-- > 0)
		writefattr(x,y++,attr);
}

void write_rep_ahorz(USHORT x,USHORT y,UCHAR attr,USHORT count)
{
	while (count-- > 0)
		writefattr(x++,y,attr);
}

void write_rep_vert(USHORT x,USHORT y,UCHAR ch,UCHAR attr,USHORT count)
{
	while (count-- > 0)
		writefch(x,y++,ch,attr);
}

void write_rep_horz (USHORT x,USHORT y,UCHAR ch,UCHAR attr,USHORT count)
{
	while (count-- > 0)
		writefch(x++,y,ch,attr);
}

void writefstr (USHORT x,USHORT y,char *s,UCHAR attr,UCHAR updcur)
{
int highlight = FALSE;
	while (*s != 0)
		{
         if (*s == '~')
            {
             s++;
             highlight = !highlight;
            }
         else
            {
             if (highlight)
                 writefch (x++,y,*s++,color[Chghlight]);
             else
                 writefch (x++,y,*s++,attr);
             if (x>MAX_COL) { x=1;y++;}
             last_x = x;
             last_y = y;
             if (updcur) gotoxy(x,y);
            }
		}
}

void writefstrmid (USHORT sx,USHORT y,USHORT ex,char *s,UCHAR attr)
{
	   writefstr(sx+(ex-sx-strlen(s))/2,y,s,attr,FALSE);
}

static	UCHAR	cornerlu[] = {0xDA,0xD5,0xD6,0xC9};
static	UCHAR	cornerld[] = {0xC0,0xD4,0xD3,0xC8};
static	UCHAR	cornerrd[] = {0xD9,0xBE,0xBD,0xBC};
static	UCHAR	cornerru[] = {0xBF,0xB8,0xB7,0xBB};
static	UCHAR	vertedge[] = {0xB3,0xB3,0xBA,0xBA};
static	UCHAR	horzedge[] = {0xC4,0xCD,0xC4,0xCD};


void clear_window(USHORT sx,USHORT sy,USHORT ex,USHORT ey,UCHAR attr)
{
USHORT i;
	for (i=sy;i<=ey;i++)
		write_rep_horz(sx,i,SPACE,attr,ex-sx+1);
}

void create_window(USHORT sx,USHORT sy,USHORT ex,USHORT ey,UCHAR attr,UCHAR wtype,UCHAR shad)
{
	clear_window(sx,sy,ex,ey,attr);
	writefch(sx,sy,*(cornerlu+wtype),attr);
	writefch(ex,sy,*(cornerru+wtype),attr);
	writefch(ex,ey,*(cornerrd+wtype),attr);
	writefch(sx,ey,*(cornerld+wtype),attr);
	write_rep_horz(sx+1,sy,*(horzedge+wtype),attr,ex-sx-1);
	write_rep_horz(sx+1,ey,*(horzedge+wtype),attr,ex-sx-1);
	write_rep_vert(sx,sy+1,*(vertedge+wtype),attr,ey-sy-1);
	write_rep_vert(ex,sy+1,*(vertedge+wtype),attr,ey-sy-1);
	if (shad)
	{
		write_rep_avert(ex+1,sy+1,color[Cshad],ey-sy+1);
		write_rep_avert(ex+2,sy+1,color[Cshad],ey-sy+1);
		write_rep_ahorz(sx+2,ey+1,color[Cshad],ex-sx);
	}
}

void setcursor(unsigned int shape)
{
 union REGS reg;

	 reg.h.ah = 1;
	 reg.x.cx = shape;
	 int86(0X10, &reg, &reg);
}

void disablecursor (void)
{
    hideflag = TRUE;
	setcursor(hidecur);
}

void enablecursor (void)
{
    hideflag = FALSE;
	setcursor (shortcur);
}


void initvideo(void)
{
char activepage;
char videomode;
    
    _AH = 0x0F;
    geninterrupt (0x10);            /* get video mode */
    videomode = _AL;
    activepage = _BH;
    if (activepage)
        {
         _AX = 0x0500;
         geninterrupt (0x10);
        }
    if (videomode != 7)
        {
             setvmode (3);
             videobuf = MK_FP(COLORSEG,0);
             shortcur = 0x0607;
             tallcur  = 0x0507;
             hidecur  = 0x0E00;
        }
     else
        {
             videobuf = MK_FP(MONOSEG,0);
             shortcur = 0x0A0C;
             tallcur  = 0x090C;
             hidecur  = 0x0E00;
        }
    monitor = CheckMonitor();
    if ( (monitor == MONO_MONITOR) || (usebwflag) )
		 color = mattr;
	else
		 color = cattr;
    if (CheckTSM())
		{
            SetModeTSM (0);    /* Set English 25 lines mode */
            SetFontTSM (0);    /* Set English Font */
		}
}

void trimstr(char *s)
{
char count;
char *tmp = s;
char len;
	if ((len = strlen(s)) > 0)
	{
		count = 0; 							/* Trim Front of String */
		while (*tmp++ == SPACE) count++;
		if (count>0)
		{
			memmove(s,s+count,len-count);
			memset(s+len-count,0,count);
		}
		if  ((len = strlen(s)) > 0)
			{
			tmp = s+len;count = 0;          /* Trim End of String */
			while (*(--tmp) == SPACE) count++;
			if (count>0)
				memset(s+len-count,0,count);
			}
	}
}

int get_key(void)
{
int ch,confch;
char *confirm = "Exit to DOS ? (Y/N) ";
USHORT oldcurx,oldcury;
char oldcurstat;
do {
	ch = getch();
    if (ch == KESC)
     {
       oldcurstat = hideflag;
       enablecursor();
       oldcurx = wherex();oldcury = wherey();
       writefstr(MAX_COL-strlen(confirm),MAX_ROW,confirm,color[Clogo],TRUE);
       do {
        confch = toupper(getch());
       } while (confch != 'Y' && confch != 'N');
       if (oldcurstat) disablecursor();
       gotoxy(oldcurx,oldcury);
       if (confch == 'N')
            write_rep_horz(MAX_COL-strlen(confirm),MAX_ROW,SPACE,color[Clogo],strlen(confirm));
       else
           {
           setvmode (3);
           create_window (10,11,70,13,color[Cerr],3,TRUE);
           writefstrmid (10,12,70,"User Break. Install not complete !!!",color[Cerr]);
           gotoxy(1,MAX_ROW);
           setcurdir();
           exit(1);
          }
     }
   } while (ch == KESC);
    return (ch);
}

void clear_dialog (int sx,int sy,int ex,int ey)
{
USHORT  i;
	for (i=sy;i<=ey+1;i++)
		write_rep_horz (sx,i,BKG_CHAR,color[Cbkg],ex-sx+3);
}

USHORT send_dialog (int sx,int sy,int ex,int ey,int symsg,int stepy,char *msg,int attr,char getkey,char redraw)
{
USHORT  i,ch,len;
char    *tmp,onelineflag;
    create_window(sx,sy,ex,ey,attr,3,TRUE);
    onelineflag = TRUE;
    tmp = msg;len = strlen(msg);
    for (i=0;i<len;i++)
    {
       if (i==len-1)
            {
            if (onelineflag)
                writefstrmid(sx,(sy+ey)/2,ex,tmp,attr);
            else
                writefstrmid(sx,symsg,ex,tmp,attr);
            }
       else
       if (msg[i] == '\r')		//new line character
            {
            msg[i] = NULL;onelineflag = FALSE;
            writefstrmid(sx,symsg,ex,tmp,attr);
            symsg+=stepy;
            msg[i] = '\r';
            tmp = msg+i+1;
            }
    }
	if (getkey) ch = toupper(get_key());
	if (redraw)
	for (i=sy;i<=ey+1;i++)
		write_rep_horz (sx,i,BKG_CHAR,color[Cbkg],ex-sx+3);
	return (ch);
}

void getinput(char *s,const char* defmsg,const char* valid,int maxlen,int attr)
{
int		startx,starty,i;
char	ch,insflag;
int		pos,len;
char	*tmp;
char	change,first;

	startx = wherex();
	starty = wherey();
	if (startx+maxlen > MAX_COL) maxlen = MAX_COL-startx;
	tmp = malloc(maxlen+1);
	memset(tmp,SPACE,maxlen);
	*(tmp+maxlen)=0;
	writefstr(startx,starty,tmp,attr,FALSE);
	memset(s,0,maxlen+1);
	pos = len = strlen(defmsg);
	memcpy(s,defmsg,len);
	insflag = first = TRUE;
	setcursor(tallcur);
	writefstr(startx,starty,strupr(s),attr,TRUE);
	while ((ch = get_key()) != CR)
		{
		change = FALSE;
		if (!ch)
			{
				switch (ch = get_key())
					{
					case KHOME :pos=0;break;
					case KEND  :pos=len;break;
					case KINS  :insflag=!insflag;
								if (insflag) setcursor(tallcur);
								else setcursor(shortcur); break;
					case KDEL  :if (pos<len)
								{
									memmove(&s[pos],&s[pos+1],len-pos);
									len--;change = TRUE;
								};
								break;
					case KLEFT :if (pos>0) --pos;break;
					case KRIGHT:if (pos<len) ++pos;break;
					}
			 }
			else
				switch (ch) {
					case KBSPC :
					if (pos>0)
					 {
						memcpy(&s[pos-1],&s[pos],len-pos+1);
						pos--;len--;change = TRUE;
					 }
					 break;
					default :

					if (strlen(valid)!=0)
					{
						if (memchr(valid,ch,strlen(valid))==NULL)
						{
							putch (BELL);
							break;
						}
					}
					if (first)
						{
							memset(s,0,maxlen+1);
							len = pos = 0;
							change = TRUE;
						}
					if (len < maxlen)
						{
						if (insflag)
							{
							memmove(&s[pos + 1], &s[pos], len - pos + 1);
							len++;
							}
						s[pos++] = ch;
						if (pos>len) len++;
                        change = TRUE;
						}
					 else
						if (pos<maxlen && !insflag)
							{ s[pos++]=ch;change = TRUE; }
				 }   /* switch */
			s[len]=0;
			if (change)
			{
				writefstr(startx,starty,tmp,attr,FALSE);
				writefstr(startx,starty,strupr(s),attr,TRUE);
			}
			first = FALSE;
			gotoxy(startx+pos,starty);
		}
	free(tmp);
	trimstr(s);
}


void paintscreen ()
{
int i;
static char *logo = "TSM 1.30D Install program                                      ThaiSoft Co.,Ltd.";
static char *comment = " Press ESC to exit ...";
	writefstr(1,1,logo,color[Clogo],FALSE);
	for (i=MAX_COL;i<MAX_COL*MAX_ROW;i++)
		{
			videobuf[i].ch = BKG_CHAR;
			videobuf[i].attr =  color[Cbkg];
		}
	write_rep_horz(1,MAX_ROW,SPACE,color[Clogo],MAX_COL);
	writefstr(1,MAX_ROW,comment,color[Clogo],FALSE);
}

void putmark (USHORT x,USHORT y,int mark)
{
	if (mark)
		writefch(x,y,MARK,color[Cmark]);
	else
		writefch(x,y,SPACE,color[Cmark]);
}


int DRV_Select (DRV *Driver,int numdrv,char *Winheader,char *Menuheader,char *Winmsg[])
{
USHORT i,index,start;
char  ch;
int   drvsel = 0;
#define MENU_LENGTH	10
#define ULXWIN      7
#define LRXWIN      71
#define ULYWIN      3
#define LRYWIN		17
#define ULXMENU     42
#define LRXMENU     67
#define ULYMENU     5
#define LRYMENU     16
#define MENU_WIDTH  LRXMENU-ULXMENU-3
UCHAR	buffer [MAX_COL];
	paintscreen();
	create_window (ULXWIN,ULYWIN,LRXWIN,LRYWIN,color[Cwin],3,TRUE);
	writefstrmid (ULXWIN,ULYWIN,LRXWIN,Winheader,color[Cwinhead]);
	create_window (ULXMENU,ULYMENU,LRXMENU,LRYMENU,color[Cmenu],0,FALSE);
	writefstrmid (ULXMENU,ULYMENU,LRXMENU,Menuheader,color[Cmenuhead]);
	i= index = start = 0;
	while (Winmsg[i] != NULL)
		writefstr (ULXWIN+3,ULYWIN+1+i*2,Winmsg[i++],color[Cwintext],FALSE);
	i=0;
	while (i<MENU_LENGTH && i<numdrv)
		{
		if (Driver[i].select)
			{
			putmark(ULXMENU+1,ULYMENU+1+i,Driver[i].select);
			drvsel++;
			}
		writefstr (ULXMENU+2,ULYMENU+1+i++,Driver[i].name,color[Cmenulist],FALSE);
		}
	write_rep_ahorz (ULXMENU+2,ULYMENU+1,color[Cmenubar],MENU_WIDTH);
    sprintf (buffer,"~%d~ Driver(s) Selected.",drvsel);
	writefstr (ULXWIN+4,ULYWIN+12,buffer,color[Cwintext],FALSE);
    while ((ch = get_key()) != CR)
	{
		if (!ch)
		 {
			switch (ch = get_key())
				{
				case KUP   :
					if (index > 0)
					  {
						write_rep_ahorz (ULXMENU+2,ULYMENU+1+index-start,color[Cmenulist],MENU_WIDTH);
						if (--index < start)
							{
							start--;
							movetext (ULXMENU+1,ULYMENU+1,LRXMENU-1,LRYMENU-2,ULXMENU+1,ULYMENU+2);
							write_rep_horz (ULXMENU+1,ULYMENU+1,SPACE,color[Cmenulist],MENU_WIDTH+1);
							writefstr (ULXMENU+2,ULYMENU+1,Driver[index].name,color[Cmenulist],FALSE);
							putmark (ULXMENU+1,ULYMENU+1+index-start,Driver[index].select);
							}
						}
						break;
				case KDOWN :
					if (index < numdrv-1)
					{
						write_rep_ahorz (ULXMENU+2,ULYMENU+1+index-start,color[Cmenulist],MENU_WIDTH);
						if (++index >= start+MENU_LENGTH)
							{
							start++;
							movetext (ULXMENU+1,ULYMENU+2,LRXMENU-1,LRYMENU-1,ULXMENU+1,ULYMENU+1);
							write_rep_horz (ULXMENU+1,ULYMENU+MENU_LENGTH,SPACE,color[Cmenulist],MENU_WIDTH+1);
							writefstr (ULXMENU+2,ULYMENU+MENU_LENGTH,Driver[index].name,color[Cmenulist],FALSE);
							putmark (ULXMENU+1,ULYMENU+1+index-start,Driver[index].select);
							}
					}
					break;
				}
			}
		else
			switch (ch) {
                case SPACE :
					Driver[index].select = !Driver[index].select;
					if (Driver[index].select) drvsel++; else drvsel--;
					putmark (ULXMENU+1,ULYMENU+1+index-start,Driver[index].select);
					break;
			}
		write_rep_ahorz (ULXMENU+2,ULYMENU+1+index-start,color[Cmenubar],MENU_WIDTH);
        sprintf (buffer,"~%d~ Driver(s) Selected. ",drvsel);
		writefstr (ULXWIN+4,ULYWIN+12,buffer,color[Cwintext],FALSE);
	}
	return(drvsel);
}

int DRV_Active (DRV *Driver,int numdrv,int drvsel,int defsel,char *Winheader,char *Menuheader,char *Winmsg[])
{
int   i,j,start,index,activesel,confirm_flag;
char  ch;
int   *indexptr;
	create_window (ULXWIN,ULYWIN,LRXWIN,LRYWIN,color[Cwin],3,TRUE);
	writefstrmid (ULXWIN,ULYWIN,LRXWIN,Winheader,color[Cwinhead]);
	create_window (ULXMENU,ULYMENU,LRXMENU,LRYMENU,color[Cmenu],0,FALSE);
	writefstrmid (ULXMENU,ULYMENU,LRXMENU,Menuheader,color[Cmenuhead]);
	indexptr = malloc (drvsel*sizeof(int));
	i = 0;
	while (Winmsg[i] != NULL)
		writefstr (ULXWIN+3,ULYWIN+1+i*2,Winmsg[i++],color[Cwintext],FALSE);
    i = j = index = start = 0;
	while (i<numdrv)
		{
		if (Driver[i].select)
			{
            if (j < MENU_LENGTH)
                writefstr (ULXMENU+2,ULYMENU+1+j,Driver[i].name,color[Cmenulist],FALSE);
            if (defsel == i) index = j;
            indexptr[j++] = i;
			}
			i++;
		}
    if (index >= MENU_LENGTH) index = 0;
    write_rep_ahorz (ULXMENU+2,ULYMENU+1+index,color[Cmenubar],MENU_WIDTH);
   confirm_flag = 0;
	while (confirm_flag == 0)
	{
		ch = toupper(get_key());
		if (ch==CR)
		{
			const char defconfirm[] = "N";
			char	confirm[] = "N";

			putmark (ULXMENU+1,ULYMENU+1+index-start,1);
		   send_dialog (10,20,70,22,0,0,"Do you want to change above select item ? [Y/N] ",color[Cconfirm],FALSE,FALSE);
			gotoxy(last_x,last_y);
			getinput(confirm,defconfirm,"YNyn",1,color[Cinput]);
			disablecursor();
		   clear_dialog (10,20,70,22);
			if (confirm[0]==toupper('N'))
				confirm_flag = 1;
			else
				putmark (ULXMENU+1,ULYMENU+1+index-start,0);
		}
		if (!ch)
		 {
			switch (ch = get_key())
				{
				case KUP   :
					if (index > 0)
					  {
						write_rep_ahorz (ULXMENU+2,ULYMENU+1+index-start,color[Cmenulist],MENU_WIDTH);
						if (--index < start)
							{
							start--;
							movetext (ULXMENU+1,ULYMENU+1,LRXMENU-1,LRYMENU-2,ULXMENU+1,ULYMENU+2);
							write_rep_horz (ULXMENU+1,ULYMENU+1,SPACE,color[Cmenulist],MENU_WIDTH+1);
							writefstr (ULXMENU+2,ULYMENU+1,Driver[indexptr[index]].name,color[Cmenulist],FALSE);
							}
						}
						break;
				case KDOWN :
					if (index < drvsel-1)
					{
						write_rep_ahorz (ULXMENU+2,ULYMENU+1+index-start,color[Cmenulist],MENU_WIDTH);
						if (++index >= start+MENU_LENGTH)
							{
							start++;
							movetext (ULXMENU+1,ULYMENU+2,LRXMENU-1,LRYMENU-1,ULXMENU+1,ULYMENU+1);
							write_rep_horz (ULXMENU+1,ULYMENU+MENU_LENGTH,SPACE,color[Cmenulist],MENU_WIDTH+1);
							writefstr (ULXMENU+2,ULYMENU+MENU_LENGTH,Driver[indexptr[index]].name,color[Cmenulist],FALSE);
							}
					}
					break;
				}
			}
		write_rep_ahorz (ULXMENU+2,ULYMENU+1+index-start,color[Cmenubar],MENU_WIDTH);
	}
	activesel = indexptr[index];
	free(indexptr);
	return (activesel);
}

void fpmerge (char *dir,char *fname)
{
	dir +=strlen(dir);
	if (*(dir-1) != '\\') *dir++ ='\\';
	memcpy (dir,fname,strlen(fname));
}

void setcurdir (void)
{
	setdisk(*curdir-'A');
	chdir(curdir);
}

void filecopy (char* sfilenm,char* tfilenm,int id)
{
FILE *fp_in,*fp_out;
char *sptr,*tptr;
char msg[MAX_COL];
int  done;
	sptr  = malloc (MAX_PATH+1);
	tptr  = malloc (MAX_PATH+1);
	memset (sptr,0,MAX_PATH+1);
	memcpy (sptr,tfilenm,strlen(tfilenm));
    sprintf(msg,"Copying %s to %s",strupr(sptr),tdir);
	memcpy (sptr,sdir,MAX_PATH+1);
	memcpy (tptr,tdir,MAX_PATH+1);
	fpmerge(sptr,sfilenm);
    fpmerge(tptr,tfilenm);
    send_dialog (10,10,69,14,0,0,msg,color[Cproc],FALSE,FALSE);
	fp_in = xfopen(sptr,"rb",id);
	fp_out= xfopen(tptr,"wb",0);
	xfcopy (fp_in,fp_out);
	xfclose(fp_in);
	xfclose(fp_out);
 	free (sptr);
 	free (tptr);
}

void filedelete(char *pathname,char* filename)
{
char *ptr;
	ptr = malloc (MAX_PATH+1);
	memcpy (ptr,pathname,MAX_PATH+1);
	fpmerge(ptr,filename);
	remove(ptr);
	free(ptr);
}


void fileren (char *sdir,char *sfilenm,char *tdir,char *tfilenm)
{
char *sptr,*tptr;
	sptr = malloc (MAX_PATH+1);
	tptr = malloc (MAX_PATH+1);
	memcpy (sptr,sdir,MAX_PATH+1);
	memcpy (tptr,tdir,MAX_PATH+1);
	fpmerge(sptr,sfilenm);
	fpmerge(tptr,tfilenm);
	rename (sptr,tptr);
	free(sptr);
	free(tptr);
}

void changeconfig (int active,int cg_code)
{
char *buffer;
FILE *fptr;
fpos_t filepos;
int  len;
#define  PRTNAME_OFFSET      0x002
#define  CG_OFFSET           0x12C

	buffer = malloc (MAX_PATH+1);
	memcpy (buffer,tdir,MAX_PATH+1);
	fpmerge(buffer,"TSM.CFG");
	fptr = xfopen(buffer,"r+b",0);
	fseek(fptr,PRTNAME_OFFSET,SEEK_SET);
	memset(buffer,0,MAX_PATH+1);
	len = strlen(Printer[active].tfile);
	memcpy(buffer,Printer[active].tfile,len);
	xfwrite(fptr,buffer,12);
	fseek(fptr,CG_OFFSET,SEEK_SET);
	xfwrite(fptr,&cg_code,1); // low byte
	xfclose(fptr);
	free(buffer);
}

void PRD_Install (void)
{
int  i,j,id,drvsel;
char **ptr;
int  printflg,active,cg_id;
#define LQ_1050         4
#define SIC_CODE         0

	id = 2;printflg = FALSE;
	paintscreen();
    Printer[LQ_1050].select = TRUE; /* Set default printer = LQ 1050 */
	drvsel = DRV_Select(Printer,PRDNUM," Printer Driver Install "," Printer Model ",PRD_msg);
	  for (i=0;i<PRDNUM;i++)
		{
		 if (Printer[i].select)
		 {
			filecopy (Printer[i].sfile,Printer[i].tfile,Printer[i].id);
			printflg = TRUE;id = Printer[i].id;
			active = i;
		 }
		 if (((id != Printer[i+1].id) || (i==PRDNUM-1)) && printflg)
		 {
			switch (id) {
				case 2: ptr = Cpylabel2;break;
				case 3: ptr = Cpylabel3;break;
				case 4: ptr = Cpylabel4;break;
				};
			j=0;
			while (ptr[j] != NULL)
				filecopy (ptr[j++],ptr[j],1);
			printflg = FALSE;
		 }
	 }
	if (drvsel > 0)
		{
		if (drvsel>1)
            active = DRV_Active(Printer,PRDNUM,drvsel,LQ_1050," Select Printer Driver Active "," Printer Model ",PRD_actmsg);
		for (i=0;i<sizeof(DRVCFG)/sizeof(char*);i++)
			if (i != Printer[active].cfgid)
				filedelete(tdir,DRVCFG[i]);
		fileren(tdir,DRVCFG[Printer[active].cfgid],tdir,"TSM.CFG");
		cg_id = DRV_Active(CGmap,CGMNUM,CGMNUM,SIC_CODE," Select Thai Printer Code "," Thai Printer Code ",CGM_actmsg);
		changeconfig(active,CGmap[cg_id].id);
		}
	 paintscreen();
     send_dialog(15,8,65,14,10,2,"Printer Driver Install Completely.\r press any key to continue.",color[Cproc],TRUE,TRUE);
}

int scan_exist_dir (char *tdir,int create)
{
char  drive,curdrive;
char  *path,*ptr,*curpath;
int   retcode,tlen;
char  tmppath[MAX_PATH+1];

	curdrive = getdisk();
	tlen = strlen(tdir);
	if (*(tdir+1) != ':' || (tdir[tlen-1] == '\\' && tlen>3))
	{
		ferr_dialog ("Illegal full pathname !!!");
		return (FALSE);
	}
	drive = *tdir;
	setdisk(drive-'A');
	if (drive != getdisk()+'A')
		{
		setdisk(curdrive);
		ferr_dialog("Drive not exist !!!");
		return(FALSE);
		}
	if (*(tdir+2) != '\\')
		{
			curpath = malloc(MAX_PATH);
			retcode = getcurdir(drive-'A'+1,curpath);
			if (retcode)
				{
				ferr_dialog("Can't get current directory");
				free(curpath);
            setdisk(curdrive);
				return (FALSE);
				}
			memcpy(tmppath,tdir,MAX_PATH+1);
			tdir[2] = '\\';
			tlen = strlen(curpath);
			if (tlen>0)
			{
				memcpy(tdir+3,curpath,tlen);
				if (strlen(tmppath)-2>0)
				{
					tdir[tlen+3] = '\\';
					memcpy(tdir+tlen+4,tmppath+2,strlen(tmppath)-2);
				}
			}
			else
				memcpy(tdir+tlen+3,tmppath+2,strlen(tmppath)-2);
			free(curpath);
		}
	if (chdir(tdir))
		if (create)
		{
         send_dialog (9,20,71,22,0,0,"Directory not exist. Create (Y/N) Y",color[Cerr],FALSE,FALSE);
         enablecursor();
         gotoxy(56,21);
		 do {
         retcode = toupper(get_key());
         writefch(56,21,retcode,color[Cerr]);
         } while (retcode != 'Y' && retcode != 'N' && retcode != CR);
         send_dialog (9,20,71,22,0,0,NULL,color[Cerr],FALSE,TRUE);
         disablecursor();
		 if (retcode == 'N') return (FALSE);
		 chdir("\\");
		 path = malloc(MAX_PATH+1);
		 memcpy(path,tdir,MAX_PATH+1);
		 ptr = strtok(path+2,"\\");
		 while (ptr != NULL)
			{
			 if (chdir(ptr))
				{
					if (mkdir(ptr))
					 {
						ferr_dialog("Unable to create directory !!!");
						return(FALSE);
					 }
					chdir(ptr);
				}
			 ptr = strtok(NULL,"\\");
			}
		 free(path);
		}
	else
		{
			ferr_dialog("Source directory not exist !!!");
       	setcurdir();
			return (FALSE);
		}
	setcurdir();
	return (TRUE);
}

void TSM_Getpath (void)
{
const char defconfirm[] = "N";
char	confirm[] = "N";

	paintscreen();
	do {
	getcwd(curdir,MAX_PATH);
	create_window (8,4,72,10,color[Cwin],3,TRUE);
	writefstrmid(8,4,72," Select Install Path ",color[Cwinhead]);
	writefstr(10,6,"Source Directory : ",color[Cwintext],TRUE);
	enablecursor();
	getinput(sdir,defsource,"",40,color[Cinput]);
	writefstr(10,8,"Target Directory : ",color[Cwintext],TRUE);
	getinput(tdir,deftarget,"",40,color[Cinput]);
   send_dialog (10,16,70,18,0,0,"Do you want to change the path name ? [Y/N] ",color[Cconfirm],FALSE,FALSE);
	gotoxy(last_x,last_y);
	getinput(confirm,defconfirm,"YNyn",1,color[Cinput]);
	disablecursor();
   clear_dialog (10,16,70,18);
	} while ((confirm[0]!='N') || !scan_exist_dir(tdir,TRUE) || !scan_exist_dir(sdir,FALSE));
   send_dialog (10,20,70,22,0,0,"Press any key to start installation.",color[Cproc],TRUE,TRUE);
	disablecursor();
}

int error_win(char *msg)
{
   int retval;

   send_dialog (10,20,70,22,0,0,msg,color[Cerr],FALSE,FALSE);
   putch (BELL);
   while(TRUE)
   {
	   retval= toupper(get_key());
	   if (retval == 'A')
       {
		   retval = ABORT;
		   break;
       }
	   if (retval == 'R')
       {
		   retval = RETRY;break;
       }
	   if (retval == 'I')
       {
		   retval = IGNORE;break;
       }
   }
   send_dialog (10,20,70,22,0,0,NULL,color[Cerr],FALSE,TRUE);
   return(retval);
}

/*
pragma warn -par reduces warnings which occur
due to the non use of the parameters errval,
bp and si to the handler.
*/
#pragma warn -par

int handler(int errval,int ax,int bp,int si)
{
   static char msg[80];
   unsigned di;
   int drive;
   int errorno;
   int retval;

   di= _DI;

   if (ax < 0)
   {
      /* report the error */
      error_win("Device error");
      /* and return to the program directly requesting abort */
      hardretn(ABORT);
   }
/* otherwise it was a disk error */
   drive = ax & 0x00FF;
   errorno = di & 0x00FF;
/* report which error it was */
   sprintf(msg, "%s on drive %c (A)bort, (R)etry, (I)gnore",
           err_msg[errorno], 'A' + drive);
/*
return to the program via dos interrupt 0x23 with abort, retry,
or ignore as input by the user.
*/
   if ((retval = error_win(msg)) == ABORT)
		setvmode (3);
   hardresume(retval);
   return ABORT;
}

void VDO_Install (void)
{
int videotype,drvsel,i;
char buffer [MAX_COL];
int deftype,active;

    videotype = CheckVideo();
	if (videotype != NOT_SUPPORT || videotype != EGAP)
		{
		deftype = (videotype > EGAP) ? videotype-2 : videotype-1;
        Video[deftype].select = TRUE;
		}
	drvsel = DRV_Select(Video,VDONUM," Video Driver Install "," Video Adapter Type ",VDO_msg);
	if (drvsel)
	{
		for (i=0;i<VDONUM;i++)
			 if (Video[i].select)
				{
				if (drvsel>1)
					filecopy (Video[i].sfile,Video[i].tfile,Video[i].id);
				else
					filecopy (Video[i].sfile,"TSM.EXE",Video[i].id);
				}
		i=0;
		while (Cpylabel1[i] != NULL)
			filecopy (Cpylabel1[i++],Cpylabel1[i],1);
		if (drvsel > 1)
			{
            active = DRV_Active(Video,VDONUM,drvsel,deftype," Select Video Driver Active "," Video Adapter Type ",VDO_actmsg);
			filecopy (Video[active].sfile,"TSM.EXE",Video[active].id);
			}
	}
	paintscreen();
    send_dialog(15,8,65,14,10,2,"Video Driver Install Completely.\r press any key to install printer driver.",color[Cproc],TRUE,TRUE);
}

void DOC_Install (void)
{
int  i;

	paintscreen();
	create_window (8,4,72,8,color[Cwin],3,TRUE);
	writefstrmid(8,4,72," Install document and utilities files ",color[Cwinhead]);
	writefstrmid(8,6,72,"Copy TSM document files and file convert code utilities",color[Cwintext]);
   i=0;
	while (doc_util[i] != NULL)
			filecopy (doc_util[i++],doc_util[i],4); /* 4 = Use HP DESKJET DISK */

	paintscreen();
   send_dialog(8,8,72,14,10,2,"Document and utilities files Driver Install Completely.\r press any key to continue.",color[Cproc],TRUE,TRUE);
	disablecursor();
}

void TSM_endinstall()
{
int i=0;
char buffer[MAX_COL+1];
    setvmode (3);
	create_window(5,6,75,16,color[Clogo],0,TRUE);
	while (TSM_endmsg[i] != NULL)
		writefstr(11,8+i++,TSM_endmsg[i],color[Clogo],FALSE);
    sprintf(buffer,"      PATH = %s",tdir);
    writefstr(11,8+i,buffer,color[Clogo],FALSE);
	enablecursor();
    gotoxy(1,25);
}

extern unsigned _stklen = 10000U;

int	main( int argc,char *argv[] )
{
	/* check for overwrite monochrome */
	if ( argc > 1 )
	{
		if (strcmpi( argv[1], "/BW" )==0)
			usebwflag = TRUE;
	}

	harderr(handler);
	initvideo ();
	TSM_Getpath();
	VDO_Install();
	PRD_Install();
	DOC_Install();
	TSM_endinstall();
	return(0);
}

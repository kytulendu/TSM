/* ******************************************************* */
/*                                                         */
/*        VBTHAI: Thai Video Bitmap Interface Unit         */
/*                                                         */
/*        Copyright (C) 1993 ThaiSoft Co.,Ltd.             */
/*                                                         */
/*        Version 1.0 By Supoat Satirapiputkun             */
/*                                                         */
/* ******************************************************* */

#include "vbthai.h"

static char copyright[]= "VBTHAI: Thai Video Bitmap Interface Unit "
                         "Copyright (C) 1993 ThaiSoft Co.,Ltd. "
                         "Version 1.0 May 1993";

int VBMode             =  ThaiVGAMode; /* Video Bitmap mode                 */
int MaxRow             =  24;
int CurFSize           =  0;
int CurFStyle          =  0;
int CurUwidth          =  0;
int CurBG              =  ColorBlue;
int CurFG              =  ColorWhite;  /* Current foreground & background   */
int CurPosY            =  0;           /* Current row 0-24                  */
unsigned int CurPosUx  =  0;           /* Current column unit position      */
int TextBGColor        =  ColorBlue;
int TextFGColor        =  ColorWhite;  /* Default text foreground & background*/

extern void far pascal WriteVBChar(unsigned int Ux, int Y, char Ch, int FSize, int FStyle, int Uwidth);
extern void far pascal ClearVBEOL(unsigned int Ux, int Y);
extern void far pascal SetVBColor(int Fg, int Bg);
extern void far pascal SetVBMode(int Mode);
extern int  far pascal DetectVBMode(void);
extern void far pascal ExitVBMode(void);

/*-------------------------------------------------------------*/
/*  SW screen column resolution unit  = 4080*8 dot unit        */
/*  VGA screen column resolution unit =    640 dot unit        */
/*  and VGA memory 1 byte             =      8 dot unit        */
/*  so, X column of sw                = 640*X/(4080*8) VGA dot */
/*                                    = X/51           VGA dot */
/*                                                             */
/* HGC screen column resolution unit  =  720 dot unit          */
/* and VGA memory 1 byte              =    8 dot unit          */
/* so, X column of sw                 = 720*X/(4080*8) HGC dot */
/*                                    = 3*X/136        HGC dot */
/*-------------------------------------------------------------*/

static int far U2Dwidth(int UnitWidth)
{
    int DotWidth;

    if (VBMode == ThaiHGCMode) DotWidth = (3 * UnitWidth)/136;
    else DotWidth = UnitWidth/51;

    return DotWidth;
}

static int far D2Uwidth(int DotWidth)
{
    int UnitWidth;

    if (VBMode == ThaiHGCMode) UnitWidth = (DotWidth * 136)/3;
    else UnitWidth = DotWidth*51;

    return UnitWidth;
}

static int far GetThaiUwidth(char Ch)
{
    static char vowel[] = {'Ñ','Ô','Õ','Ö','×','Ø','Ù','Ú','ç','è','é','ê','ë','ì','í'};
    int Uwidth;
    int i;

    for (i = 0; vowel[i] != 0; i++)
    {
        if (Ch == vowel[i])
        {
            Uwidth = 0;
            return Uwidth;
        }
    }

    switch (CurFSize)
    {
    case FSizeCPI_10:   Uwidth = UnitSizeCPI_10;
        break;

    case FSizeCPI_12:   Uwidth = UnitSizeCPI_12;
        break;

    case FSizeCPI_17:   Uwidth = UnitSizeCPI_17;
        break;

    case FSizeCPI_20:   Uwidth = UnitSizeCPI_20;
        break;

    case FSizeCPI_15:   Uwidth = UnitSizeCPI_15;
        break;

    default: Uwidth = 0;
    }

    if ((CurFStyle && FStyleEnlarge) > 0) Uwidth = Uwidth * 2;

    return Uwidth;
}

static void far WriteThaiChar(unsigned int Ux, int Row, char Ch, int FSize,int FStyle,int Uwidth)
{
    SetVBColor(CurFG, CurBG);
    WriteVBChar(Ux, Row * CharHeight, Ch, FSize, FStyle, Uwidth);
}

int far GetThaiStrWidth(char far *S)
{
    int i;
    unsigned int Ux;

    Ux = 0;
    for (i = 0; S[i] != 0; i++)
        Ux = Ux + GetThaiUwidth(S[i]);

    return U2Dwidth(Ux);
}

void far SetThaiMode(void)
{
    VBMode = DetectVBMode();
    if ((VBMode == ThaiHGCMode) || (VBMode == ThaiMCGAMode))/*  if monochrome */
    {
        TextBGColor = ColorBlack;
        TextFGColor = ColorWhite;
    }
    else
    {
        TextBGColor = ColorBlue;
        TextFGColor = ColorWhite;
    }

    if ((VBMode == ThaiHGCMode) || (VBMode == ThaiEGAMode))/*  if 350 scan line*/
    {
        MaxRow = 17;
    }
    else
    {
        MaxRow = 24;
    }

    SetVBMode(VBMode);

    CurPosY = 0;
    CurPosUx = 0;
    CurFStyle = FStyleNormal;
    CurFSize = FSizeCPI_10;
    CurFG = TextFGColor;
    CurBG = TextBGColor;
    SetVBColor(CurFG, CurBG);
}

void far ExitThaiMode(void)
{
    ExitVBMode();
}

void far SetThaiColor(int Fg, int Bg)
{
    CurFG = Fg;
    CurBG = Bg;
}

void far SetThaiFSize(int FSize)
{
    CurFSize = FSize;
}

void far SetThaiFStyle(int FStyle)
{
    CurFStyle = FStyle;
}

void far ClearThaiEOL(int Col, int Row)
{
    SetVBColor(CurFG, CurBG);
    ClearVBEOL(Col * UnitSizeCPI_10, Row * CharHeight);
}

void far WriteThaiStrXY(int Col, int Row, char far *S)
{
    int i;
    unsigned int Ux;

    CurPosUx = Col * UnitSizeCPI_10;
    if (S[1] == 0) /* string lenght = 1 byte */
    {
        WriteThaiChar(CurPosUx, Row, S[0], CurFSize, CurFStyle, CurUwidth);
        Ux = GetThaiUwidth(S[0]);
    }
    else
    {
        for (i = 0; S[i] != 0; i++)
        {
            if (i == 0)
                Ux = 0;
            else
                Ux = GetThaiUwidth(S[i]);

            if (i > 0)
                CurPosUx += Ux;
            WriteThaiChar(CurPosUx, Row, S[i], CurFSize, CurFStyle, CurUwidth);
        }
    }

    CurPosUx += Ux;
}

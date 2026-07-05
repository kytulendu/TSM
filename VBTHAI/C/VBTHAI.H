/* ******************************************************* */
/*                                                         */
/*        VBTHAI: Thai Video Bitmap Interface Unit         */
/*                                                         */
/*        Copyright (C) 1993 ThaiSoft Co.,Ltd.             */
/*                                                         */
/*        Version 1.0 By Supoat Satirapiputkun             */
/*                                                         */
/* ******************************************************* */

#define CharHeight   19         /*  19 scan line height for all VGA & HGC */

#define ThaiHGCMode  0          /* Adpater type, default = ThaiVGAMode */
#define ThaiEGAMode  1
#define ThaiMCGAMode 2
#define ThaiVGAMode  3

#define FSizeCPI_10  0          /* Character per inch selection */
#define FSizeCPI_12  1          /* 10 cpi = 80 characters per row on screen */
#define FSizeCPI_17  2          /* 12 cpi = 96 characters per row on screen */
#define FSizeCPI_20  3          /* default = 10 cpi */
#define FSizeCPI_15  4

#define FStyleNormal      0x0000    /* Style attribute on screen */
#define FStyleReverse     0x0800    /* Most of these could not use */
#define FStyleDUnderLine  0x0400
#define FStyleSuperScript 0x0200
#define FStyleSubScript   0x0100
#define FStyleUnderline   0x0080
#define FStyleItalic      0x0040
#define FStyleEnlarge     0x0020
#define FStyleEmphaSize   0x0010
#define FStyleBold        0x0008
#define FStyleCondense    0x0004
#define FStyleQuality     0x0002
#define FStyleElite       0x0001

#define ColorBlack          0      /* Color for foreground & background */
#define ColorBlue           1
#define ColorGreen          2
#define ColorCyan           3
#define ColorRed            4
#define ColorMagenta        5
#define ColorBrown          6
#define ColorWhite          7
#define ColorGray           8
#define ColorLightBlue      9
#define ColorLightGreen     10
#define ColorLightCyan      11
#define ColorLightRed       12
#define ColorLightMagenta   13
#define ColorYellow         14
#define ColorIntensityWhite 15

#define UnitSizeCPI_10 408         /* Fine unit messure (internal use) */
#define UnitSizeCPI_12 340
#define UnitSizeCPI_17 240
#define UnitSizeCPI_20 204
#define UnitSizeCPI_15 272
#define UnitSizePerInch 4080


int far GetThaiStrWidth(char far *S);
void far SetThaiMode(void);
void far ExitThaiMode(void);
void far SetThaiColor(int Fg,int Bg);
void far SetThaiFSize(int FSize);
void far SetThaiFStyle(int FStyle);
void far ClearThaiEOL(int Col, int Row);
void far WriteThaiStrXY(int Col, int Row, char far *S);

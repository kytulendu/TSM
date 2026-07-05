/* ******************************************************* */
/*                                                         */
/*        VBTHAI: Thai Video Bitmap Interface Unit         */
/*                                                         */
/*        Copyright (C) 1993 ThaiSoft Co.,Ltd.             */
/*                                                         */
/*        Version 1.0 By Supoat Satirapiputkun             */
/*                                                         */
/* ******************************************************* */

/* Test VBTHAI unit; runing on VGA adapter */

#include <stdio.h>
#include <conio.h>
#include "vbthai.h"

void main(void)
{
	int i,x,y;

   /* Set Thai Graphic Mode */
	SetThaiMode();

   /* Clear all rows with blue background */
   SetThaiColor(ColorLightCyan,ColorBlue);
	for (i=0;i<25;i++)
		 ClearThaiEOL(0,i);

   /* Write normal Thai Text at skip column on each rows */
   SetThaiFSize(FSizeCPI_10);           /* Set 80 char per row   */
   SetThaiFStyle(FStyleNormal);
	for (i=0;i<25;i++)
		     WriteThaiStrXY(0,i,"áÊ´§¢éÍ¤ÇÒÁÀÒÉÒä·ÂàµçÁ 80 ¤ÍÅÑÁ¹ì áÊ´§¢éÍ¤ÇÒÁÀÒÉÒä·ÂàµçÁ 80 ¤ÍÅÑÁ¹ì áÊ´§¢éÍ¤ÇÒÁÀÒÉÒä·ÂàµçÁ");

   getch(); /* Wait key */

   /* Clear all rows with blue background */
   SetThaiColor(ColorLightCyan,ColorBlue);
	for (i=0;i<25;i++)
		 ClearThaiEOL(0,i);

   /* Write enlarge Thai Text at skip column on each rows */
   SetThaiFSize(FSizeCPI_10);
   SetThaiFStyle(FStyleNormal);
   WriteThaiStrXY(0,0,"µÑÇÍÑ¡ÉÃ¢¹Ò´ 10 µÑÇµèÍ¹ÔéÇ");

   SetThaiFSize(FSizeCPI_12);
   SetThaiFStyle(FStyleNormal);
   WriteThaiStrXY(0,2,"µÑÇÍÑ¡ÉÃ¢¹Ò´ 12 µÑÇµèÍ¹ÔéÇ");

   SetThaiFSize(FSizeCPI_15);
   SetThaiFStyle(FStyleNormal);
   WriteThaiStrXY(0,4,"µÑÇÍÑ¡ÉÃ¢¹Ò´ 15 µÑÇµèÍ¹ÔéÇ");

   SetThaiFSize(FSizeCPI_17);
   SetThaiFStyle(FStyleNormal);
   WriteThaiStrXY(0,6,"µÑÇÍÑ¡ÉÃ¢¹Ò´ 17 µÑÇµèÍ¹ÔéÇ");

   SetThaiFSize(FSizeCPI_20);
   SetThaiFStyle(FStyleNormal);
   WriteThaiStrXY(0,8,"µÑÇÍÑ¡ÉÃ¢¹Ò´ 20 µÑÇµèÍ¹ÔéÇ");

   SetThaiFSize(FSizeCPI_10);
   SetThaiFStyle(FStyleEnlarge+FStyleReverse); /* double size */
   WriteThaiStrXY(0,10,"¡ÅÑºÊÕ");

   SetThaiFStyle(FStyleEnlarge+FStyleUnderline); /* double size */
   WriteThaiStrXY(0,12,"¢Õ´àÊé¹ãµé");

   SetThaiFStyle(FStyleEnlarge+FStyleDUnderLine); /* double size */
   WriteThaiStrXY(0,14,"¢Õ´àÊé¹ãµéÊÍ§àÊé¹");

   getch(); /* Wait key */

   /* Clear all rows with blue background */
   SetThaiColor(ColorLightCyan,ColorBlue);
	for (i=0;i<25;i++)
		 ClearThaiEOL(0,i);

   /* Write enlarge Thai Text at skip column on each rows */
   SetThaiFSize(FSizeCPI_10);
   SetThaiFStyle(FStyleEnlarge); /* double size */
	for (i=0;i<25;i++)
   {
       SetThaiColor(i % 16, (i+4) % 16);   /* Random color */
		 WriteThaiStrXY(i,i,"à»Å×èÂ¹ÊÕµèÒ§æ");
   }
   getch(); /* Wait key */

   /* Clear all rows with blue background */
   SetThaiColor(ColorLightCyan,ColorBlue);
	for (i=0;i<25;i++)
		 ClearThaiEOL(0,i);

   SetThaiFSize(FSizeCPI_10);
   SetThaiFStyle(FStyleNormal);
   SetThaiColor(ColorYellow,ColorBlack);
   x=4;y=4;
   WriteThaiStrXY(x  ,y  ,"˜–––––––––––––––––––––––––––––™");
   WriteThaiStrXY(x  ,y+1,"•                             •");
   WriteThaiStrXY(x  ,y+2,"•                             •");
   WriteThaiStrXY(x  ,y+3,"•                             •");
   WriteThaiStrXY(x  ,y+4,"š–––––––––––––––––––––––––––––›");
   WriteThaiStrXY(x+1,y+1, "µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº");
   WriteThaiStrXY(x+1,y+2, "µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº");
   WriteThaiStrXY(x+1,y+3, "µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡ÃÍº");

   SetThaiFSize(FSizeCPI_10);
   SetThaiFStyle(FStyleNormal);
   SetThaiColor(ColorRed,ColorGreen);
   x=30;y=12;
   WriteThaiStrXY(x  ,y  ,"˜––––––––––––––––––––––––––––––™");
   WriteThaiStrXY(x  ,y+1,"•                              •");
   WriteThaiStrXY(x  ,y+2,"•                              •");
   WriteThaiStrXY(x  ,y+3,"•                              •");
   WriteThaiStrXY(x  ,y+4,"š––––––––––––––––––––––––––––––›");
   SetThaiFStyle(FStyleEnlarge);
   WriteThaiStrXY(x+1,y+1, "µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡Ã");
   WriteThaiStrXY(x+1,y+2, "µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡Ã");
   WriteThaiStrXY(x+1,y+3, "µÕ¡ÃÍº µÕ¡ÃÍº µÕ¡Ã");
   getch(); /* Wait key */


	ExitThaiMode();
}

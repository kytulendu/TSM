/*
	PTHAI.C	Test Thai printing
*/

#include <stdio.h>
#include <fcntl.h>

/* Esc D set tab command */
#define TAB1	"\x1B\x44\x05\x00\x09"
#define TAB2	"\x1B\x44\x0B\x00\x09"	/* 0A, 0D not allow */
#define TAB3	"\x1B\x44\x24\x00\x09"

pctrlf(count,s)
int	count;
char *s;
{
	int	i;
	for (i=0;i<count;i++)
		putchar(*s++);
}

main()
{

	pctrlf(4,"\x1B\x33\x34\n");
	printf("12345678901234567890123456789012345678901234567890123456789012345678901234567890\n");
	printf("+++++++++1+++++++++2+++++++++3+++++++++4+++++++++5+++++++++6+++++++++7+++++++++8\n");

	pctrlf(5,TAB2);
	printf("à»ç¹Á¹ØÉÂìÊØ´»ÃÐàÊÃÔ°àÅÔÈ¤Ø³¤èÒ");
	pctrlf(5,TAB3);
	printf("¡ÇèÒºÃÃ´Ò½Ù§ÊÑµÇìà´ÃÑ¨©Ò¹");
	printf("\n");

	pctrlf(5,TAB1);
	printf("¨§½èÒ¿Ñ¹¾Ñ²¹ÒÇÔªÒ¡ÒÃ");
	pctrlf(5,TAB3);
	printf("ÍÂèÒÅéÒ§¼ÅÒ­Äåà¢è¹¦èÒºÕ±Òã¤Ã");
	printf("\n");

	pctrlf(5,TAB1);
	printf("äÁè¶×Íâ·Éâ¡Ã¸áªè§«Ñ´ÎÖ´ÎÑ´´èÒ");
	pctrlf(5,TAB3);
	printf("ËÑ´ÍÀÑÂàËÁ×Í¹¡ÕÌÒÍÑª¬ÒÊÑÂ");
	printf("\n");

	pctrlf(5,TAB1);
	printf("»¯ÔºÑµÔ»ÃÐ¾ÄµÔ¡®¡ÓË¹´ã¨");
	pctrlf(5,TAB3);
	printf("¾Ù´¨ÒãËé ¨êÐæ ¨ëÒ ¹èÒ¿Ñ§àÍÂÏ");
	printf("\n");
	printf("+++++++++1+++++++++2+++++++++3+++++++++4+++++++++5+++++++++6+++++++++7+++++++++8\n");
	printf("\n");
	return(0);
}



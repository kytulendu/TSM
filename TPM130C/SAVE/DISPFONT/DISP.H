/* ------------------------------------;
 *                                     ;            
 *-------------------------------------*/
typedef  unsigned int   USHORT;
typedef  unsigned char  UCHAR;

/* CHARACTER SET *
 * ==============*/
typedef  struct   _HD_CHARSET  {
         UCHAR     fml_no;              /*  family number          */
		 UCHAR     attr_b;              /*  attribute              */
		 UCHAR     cdrng_strt;          /*  code range start       */
		 UCHAR     cdrng_end;           /*  code range end         */
		 USHORT    ndx_addrno;          /*  index table address no. LSB */
		 UCHAR 	   char_height;		   /*  character height       */
		 UCHAR 	   bline_post;		   /*  base line position     */
		 USHORT	   reserve1;			   /*  reserved               */
		 USHORT	   chset_nme;           /*  character set name LSB */
		 }HD_CHARSET;

/*  INDEX TABLE #  *
 *=================*/
typedef  struct  _NDX_TBL  {
         UCHAR    lft_spac;            /*  left space          */
		 UCHAR    body_wid;            /*  body width          */                               
		 UCHAR    right_spac;          /*  right space         */
		 USHORT   pattn_addr;          /*  pattern address LSB */
		 }NDX_TBL;

/*  DATA AREA  *
 *=============*/

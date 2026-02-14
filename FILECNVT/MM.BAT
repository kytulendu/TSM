bc /m dbf_ku.prj
bc /m wk1_ku.prj
bc /m txt_ku.prj
bc /m dbf_dtm.prj
bc /m wk1_dtm.prj
bc /m txt_dtm.prj
bc /m dbf_t08.prj
bc /m wk1_t08.prj
bc /m txt_t08.prj

tdstrip dbf_ku.exe
tdstrip wk1_ku.exe
tdstrip txt_ku.exe
tdstrip dbf_dtm.exe
tdstrip wk1_dtm.exe
tdstrip txt_dtm.exe
tdstrip dbf_t08.exe
tdstrip wk1_t08.exe
tdstrip txt_t08.exe

pklite -e  dbf_ku.exe
pklite -e  wk1_ku.exe
pklite -e  txt_ku.exe
pklite -e  dbf_dtm.exe
pklite -e  wk1_dtm.exe
pklite -e  txt_dtm.exe
pklite -e  dbf_t08.exe
pklite -e  wk1_t08.exe
pklite -e  txt_t08.exe

dir *.exe

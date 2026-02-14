tasm /la /c /i..\ ..\lq1050tb,lq1050tb;
tasm /la /c /i..\ ..\lq1050tc,lq1050tc;
tasm /la /c /i..\ ..\lq1050tj,lq1050tj;
copy ..\lq1050tp.inc print17t.inc
copy ..\lq1050t.inc tpd-p.inc
tasm /la /c /i..\ print17t, lq1050tp;

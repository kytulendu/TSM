tasm /zi/i..\ ..\lq1050tb,lq1050tb;
tasm /zi/i..\ ..\lq1050tc,lq1050tc;
tasm /zi/i..\ ..\lq1050tj,lq1050tj;
copy ..\lq1050tp.inc print17t.inc
copy ..\lq1050t.inc tpd-p.inc
tasm /zi/i..\ print17t, lq1050tp;
tlink /v lq1050tb lq1050tc lq1050tj lq1050tp, lq1050t;
tdstrip lq1050t.exe lq1050x.com

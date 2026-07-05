cl -c vbci.c
del vbthai.lib
lib vbthai.lib +vbthai.obj+vbci.obj;

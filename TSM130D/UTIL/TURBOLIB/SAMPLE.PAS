{~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; FILE          sample.pas
; PURPOSE       test 'tinput' procedure
; RELATE
;       global.df,      beep.t25,
;       keyxlat.t25,    thaimode.t25,
;       getkey.t25,     cursor.t25,
;       tinput.t25,     textmode.t25
;
; UPDATE        1.02 SEP.29/87 -- VI S.prasit + Supoat
; SYSTEM        MS-DOS 3.10
; USE           Turbo Pascal 3.01a
; REQUIRE       thaikey4, tgaxface
;
; This program is intentionally written to demonstrate 'tinput' procedure.
; It asks user for some parameters to perform the procedure in each
; condition and then simply write it again for verification.
; The repetition continues until user fills input with blank entirely.
; For detail about editing operation, refer to 'tinput.t25'.
}
{$I global.df    : common environment    }
{$I beep.t25     : required by getkey    }
{$I keyxlat.t25  : default keyxlat.bin   }
{$I thaimode.t25 : Thai mode switcher    }
{$I textmode.t25 : text mode switcher    }
{$I getkey.t25   : required by tinput    }
{$I cursor.t25   : required by tinput    }
{$I tinput.t25   : WHAT WE'RE INTERESTED }

CONST ss :_STRING = 'สหวิริยา โอเอ กรุ๊ฟ (Sahaviriya OA Group)';
VAR
 begx, begy :integer;
 wid, len   :byte;

begin {main}
__thaimode;
writeln('** ทดสอบการรับข้อมูลภาษาไทย **'); writeln;
while(length(ss) >0) do begin
    write('?- ตำแหน่งคอลัมน์                   :');     readln(begx);
    write('?- ตำแหน่งบรรทัด                   :');      readln(begy);
    write('?- ความกว้างของ field ในการรับข้อมูล :');    readln(wid);
    write('?- จำนวนตัวอักษรสูงสุดในการรับข้อมูล    :'); readln(len);
    clrscr;
    gotoxy(begx, begy); __tinput(wid, len, ss);
    writeln(^P, ss, ^Q) end;
__textmode
end.

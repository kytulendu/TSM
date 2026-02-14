{$I global.df    : common environment    }
{$I beep.t25     : required by getkey    }
{$I keyxlat.t25  : default keyxlat.bin   }
{$I thaimode.t25 : Thai mode switcher    }
{$I textmode.t25 : text mode switcher    }
{$I getkey.t25   : required by tinput    }
{$I cursor.t25   : required by tinput    }
{$I tinput.t25   : WHAT WE'RE INTERESTED }

type
  Transaction = record
                  Name    : string[30];
                  Address : string[40];
                  Item    : string[10]
                end;
var
  Test : Transaction;

{$V-}
begin {main}
    __thaimode;
    while(True) do begin
       clrscr;
       Test.Name    := '';
       Test.Address := '';
       Test.Item    := '';

       writeln('** การทดสอบการรับข้อมูลภาษาไทย **');
       writeln;
       write  ('ชื่อ      :');   __tinput(30, 30, Test.Name);
       write  ('ที่อยู่     :'); __tinput(40, 40, Test.Address);
       write  ('รายการ  :');     __tinput(10, 10, Test.Item);
       writeln;

       writeln('** ข้อมูลส่งกลับ **');
       writeln('ชื่อ      :',   Test.Name);
       writeln('ที่อยู่     :', Test.Address);
       writeln('รายการ  :',     Test.Item);
       writeln;
       write  ('** Hit any key to continue **');
       readln;

    end;
end.

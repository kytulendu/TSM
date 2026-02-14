{$I global.df    : common environment    }
{$I thaimode.t25 : Thai mode switcher    }
{$I textmode.t25 : text mode switcher    }

begin {main}
    while(True) do begin
       __thaimode;
       writeln('** การทดสอบการรับข้อมูลภาษาไทย **');
       readln;

       __textmode;
       writeln('** การทดสอบการรับข้อมูลภาษาไทย **');
       readln;
    end;
end.

                     CONSTRAINTS OF TSM
              
ข้อจำกัดของ TSM
          เป็นส่วนที่จะกล่าวถึงข้อจำกัดต่างๆ ของ TSM ว่า มีสิ่งที่ต้องกำหนด  
อะไรบ้างที่เกี่ยวข้องกับ TSM   และ TSM มีความสามารถในการทำงานเพียงไร
ซึ่งความสามารถนี้  ในเตรื่องคอมพิวเตอร์แต่ละชนิดจะมีข้อจำกัดต่างกัน
          ในที่นี้จะกล่าวแยกข้อจำกัดของ TSM แต่ละชนิด  โดยแบ่งได้เป็น
     1. ข้อจำกัดของ TSMVGA ( CONSTRAINTS OF TSMVGA )
     2. ข้อจำกัดของ TSMEGA ( CONSTRAINTS OF TSMEGA )
     3. ข้อจำกัดของ TSMTGA ( CONSTRAINTS OF TAMTGA )
          นอกจากนี้ยังกล่าวถึงลักษณะทั่วไปของ SOFTWARE หรือ ระบบที่ไม่ควร
ใช้กับ TSM   ทั้งนี้ก็เพื่อว่าผู้ใช้จะสามารถใช้ TSM ได้อย่างถูกต้อง
               I. CONSTRAINTS ON TSMVGA
          1. สามารถใช้ได้กับจอภาพดังต่อไปนี้
               - MCGA ( MICROCOMPUTER GRAPHIC ADAPTER ) บน 
                 PS/2 ( PERSONAL SYSTEM/2 ) MODEL 30
               - VGA บน PS/2 MODEL 50,60,70,80,55,50z,30/286
               - IBM VGA
               - VGA COMPATIBLE 100% ในระดับ REGISTER LEBEL 
                 และ BIOS LEVEL
               - PS/2 MONITER 8503,8512,8513,8514
               - PS/2 COMPATIBLE MONITER
               - MULISYNC MONITER ( ANALOG )
          2. ไม่สามารถใช้ได้กั6จอภาพ LCD (LIQUID CRYSTAL DISPLAY)
หรือ PLASMA เพราะใน MODE THAI 25 LINES ( ไทยจัดระดับของสหวิริยาฯ ) 

ใช้ RESOLUTION เป็น 640*500 ซึ่งมากกว่าปกติถึง 20 เส้น คือปกติจะใช้ 
RESOLUTION เป็น 640*480 
             ส่วนจอภาพแบบ ANALOG สามารถรับได้  เพราะว่าใช้ 
RESOLUTION  มากกว่าปกติเพียงเล็กน้อย
          3. ใน MODE THAI 25 LINES ( ไทยจัดระดับของสหวิริยาฯ ) ใน
TEXT MODE สีมีเพียง 8 สี  เพราะ 8 สีที่เหลือใช้ในการสร้างตัวหนังสือไทย
  หมายเหตุ:  ถ้าใช้จอ 8053 ( จอ MONOCHROME ) จะได้ ATTRIBUTE หรือ
            สีครบ
          4. ใช้ได้เฉพาะ CURSOR BLOCK เท่านั้น ใน THAI MODE
               
               II. CONSTRAINTS ON TSMEGA 
          1. สามารถใช้ได้กับจอ EGA บางรุ่นเท่านั้น  จึงจำต้องมีการทดสอบ 
ก่อน  
             จอ EGA ที่สามารถใช้ได้  ได้แก่
               - EGA บน ACER 915
               - ACER EGA
          2. ใช้ได้กับจอภาพ MULISYNC
          3. ไม่สามารถใช้ได้กับ IBM EGA มิฉะนั้จะเกิด SNOW บนจอภาพใน 
MODE THAI 25 LINES คือ บนจอภาพจะมีลักษณะเป็นจุดๆ และสั่น
          4. ไม่สามารถใช้ได้กับจอภาพ LCD (LIQUID CRYSTAL DISPLAY)
เพราะว่าจอภาพ LCD นี้ ใช้ RESOLUTION 640*400  ซึ่งมากกว่าปกติ 50 เส้น
          5. ใน MODE THAI 25 LINES ( ไทยจัดระดับของสหวิริยาฯ ) ใน
TEXT MODE จะมีสีเพียง 8 สี เพราะอีก 8 สีที่เหลือใช้ในการสร้างตัวหนังสือไทย
          6. ใช้ได้เฉพาะ CURSOR BLOCK เท่านั้น ใน THAI MODE


               III. CONSTRAINT ON TSMTGA 
          1. สามารถใช้ได้เฉพาะกับ  TGA2,TGA3,TGA4,TGA+,TGA4 
VERSION 2 เท่านั้น  แต่ TGA2 ไม่สามารถสั่งเปลี่ยน CHARACTER GEN ใน 
TEXT MODE ได้ คือ ไม่สามารถเปลี่ยน MODE ระหว่าง TEXT MODE กับ 
GRAPHIC MODE ได้  ซึ่งวิธีการสั่งเปลี่ยน MODE นั้น  ทำได้โดยการกด Alt 
และ Shift พร้อมๆ กัน แต่สำหรับ TGA2 จะสั่งเปลี่ยน MODE ไม่ได้
             นอกจากนั้น TGA2 จะต้องใช้กับเครื่องที่มีความเร็วน้อยกว่า    
10 MHz.
          2. ไม่สามารถขีดเส้นใต้ ( ATTRIBUTE UNDERLINE ) ได้ ใน 
THAI MODE ยกเว้น TGA4 VERSION 2 ที่สามารถขีดเส้นใต้ ใน THAI MODE ได้
          3. ขนาดของ CURSOR จะไม่เต็ม ROW 

    ลักษณะโดยทั่วไปของ SOFTWARE หรือระบบที่ไม่ควรใช้กับ TSM ดังนี้ คือ
          1. SOFTWARE ที่แสดงผลใน GRAPHIC DISPLAY MODE
          2. SOFTWARE ที่มีลักษณะเป็น DRIVER พฤติกรรมเดียวกับ TSM คือ 
มีการจัดการกับ KEYBOARD และ PRINTER คล้ายกับที่ TSM จัดการ เพราะฉะนั้น 
ถ้านำ SOFTWARE นี้ ไปใช้กับ TSM   ก็จะเป็นการทำงานที่ซํ้าซ้อนกัน
          3. โปรแกรมที่มีการจัดการ I/O ( INPUT & OUTPUT ) กับ 
HARDWARE โดยตรง ซึ่งเกี่ยวข้องกับ KEYBOARD และ DISPLAY
          4. WORD-PROCESSOR หรือ SPREAD-SHEET PACKAGE ซึ่งเกี่ยว  
ข้องกับการจัดย่อหน้า หรือการทำ MULTIPLE COLUMN คือการจัด COLUMN คล้าย
ในหนังสือพิมพ์
          5. ระบบที่มีการ RUN DOS ภายใต้ OS/2 ( OPERATING        
SYSTEM/2 )
          6. ลักษณะงานที่เป็น 7-BIT DATA PROCESSING

          7. ระบบที่ใช้ 8-BIT ASCII ( FONT ) ชุดอื่นๆ
   หมายเหตุ: มาตรฐานของ ASCII จะกำหนดความหมายของรหัสค่าต่างๆ ไว้
            เพียง 128 ค่าแรกเท่านั้น  ซึ่งจะเห็นได้ว่ามา๖รฐานรหัสของสมอ.
            ก็เพิ่มเติมจาก ASCII และยังคงไม่ได้กำหนดส่วนที่เหลือไว้ทั้งหมด
          8. ระบบงานที่ใช้ MOUSE DEVICE             
              
                 SYSTEM ENVIRONMRNT FOR TSM
          1. TSM สามารถใช้ได้กับเครื่องคอมพิวเตอร์ในตระกูล PC  
( PERSONAL COMPUTER ) หรือ PS/2 ( PERSONAL SYSTEM/2 ) หรือ MS
( MICROSOFT ) ซึ่งมีหน่วยความจำขนาด 512 Kbyte เป็นอย่างน้อย  การที่  
กำหนดว่าให้ใช้ได้กับเครื่องคอมพิวเตอร์ชนิดใดนั้นก็เพื่อต้องการตัดปัญหาเรื่อง FILE
SYSTEM    นอกจากนี้ยังต้องใช้กับ DOS 3.10 ขึ้นไปเท่านั้น
          2. สำหรับรหัสภาษาไทย  TSM จะใช้กับรหัสภาษาไทยของ สมอ.
( สำนักงานมาตรฐานผลิตภัณฑ์อุตสาหกรรม ) เท่านั้น  หรืออาจจะใช้รหัสอักษร
ภาษาไทยที่สหวิริยาฯ ได้กำหนดเพิ่มเติมจากมาตรฐานของ สมอ.  ทั้งนี้ก็เพราะ
ต้องการตัดปัญหาเรื่อง DATA ซึ่งมีหลายรหัส
          3. TSM สามารถใช้ได้กับ VIDEO ADAPTER  ดังต่อไปนี้
               - MCGA ( MICROCOMPUTER GRAPHIC ADAPTER ) 
               - TGA2,TGA3,TGA4,TGA+
               - EGA+ 
               - VGA
          4. TSM ต้องการ PRINTER ที่มี CODE TISI ซึ่งก็คือ สมอ.
             ( TISI=THAI INDUSTRIAL STANDARD INSTITUTE )
          5. ต้องการ TSM PACKAGE และแฟ้มข้อมูล ( FILE ) ที่จำเป็นจะ
ต้องมีอยู่ใน TSM PACKAGE  ได้แก่

            1. TSM.COM ซึ่งได้ RENAME มาจาก TSMVGA.COM
            2. TSM.CFG มีไว้สำหรับเก็บ CONFIGURATION DATA ของ TSM
            3. TSMSETUP.EXE เป็น UTILITY สำหรับกำหนดค่าตั้งต้นของ 
               TSM ซึ่งมีลักษณะการ INTERFACE เป็นแบบ MENU DRIVEN 
               TSMSETUP จะสร้าง TSM.CFG ซึ่งเป็น CONFIGURATION 
               FILE ขึ้นสำหรับระบบ APPLICATION ต่างๆ
            4. (PRN)T.COM     (PRN) หมายถึง ชื่อรุ่นของ PRINTER ที่
               กำลังใช้อยู่    เป็น THAI PRINTER DRIVER ที่เป็น
               OPTIONAL
            5. TISCON.SYS เป็น SCREEN DRIVER ซึ่งปรับปรุงมาจาก 
               ANSI.SYS   และTISCON.SYS นี้ สามารถทำงานร่วมกับ 
               TSM ได้ดีกว่า ANSI.SYS
            6. CHKTSMV.EXE เป็น UTILITY สำหรับตรวจสอบ DISPLAY
               นอกจากนี้ ยังสามารถใช้ช่วยในระบบที่อาจจะมี DISPLAY 
               หลายๆ แบบ เช่น LAN ( LOCAL AREA NETWORK )
            7. DOCUMENT FILE เพิ่มเติม
  










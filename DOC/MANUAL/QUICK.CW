                       QUICK REFERENCE
          การเลือกใช้ TSM มีรูปแบบคำสั่งที่ COMMAND LINE ของ DOS คือ
TSM [ SWITCH ]  ซึ่ง SWITCH เป็น OPTION ต่างๆ ดังนี้ 
          TSM/D  - DEACTIVATE : ใช้สำหรับ REMOVE TSM ซึ่งSTAY 
                   RESIDENT อยู่ ออกจาก MEMORY  ข้อควรระวังในการ
                   ใช้ OPTION นี้คือ การสั่ง REMOVE จะต้องระวังลำดับ 
                   ของโปรแกรม TSR ต่างๆที่มีอยู่ใน MEMORY ขณะนั้นด้วย
          TSM/E  - ENGLISH TEXT : ใช้กำหนดให้ DISPLAY MODE เป็น
                   แบบปกติ
          TSM/I  - IGNORE . CFG : ให้ใช้ PARAMETER ตั้งต้น ซึ่งเป็นค่า 
                   DEFAULT ของ TSM.EXE เอง โดยไม่ต้องอ่านค่าจาก 
                   TSM.CFG
          TSM/R  - REFRESH : ใช้กำหนดให้ DISPLAY MODE เป็นแบบปกติ 
                   โดยใช้ชุดอักษรไทย
          TSM/W  - WAIT : ให้ TSM หยุดรอก่อนที่จะอ่าน PARAMETER จาก 
                   TSM.CFG  OPTION นี้ มีประโยชน์ในกรณีที่ TSM.EXE
                   และ TSM.CFG ไม่ได้รวมอยู่ในแผ่นเดียวกัน
                                 
          ตามปกติถ้าไม่กำหนด OPTION ใดๆ  TSM จะกำหนดค่าตั้งต้น  โดย
อ่านจาก CONFIGURATION FILE คือ TSM.CFG ซึ่งอยู่ใน CURRENT DIRECTORY
ในกรณีที่ไม่พบ  ผู้ใช้อาจกำหนดให้ TSM ค้นหาจาก DEFAULT DIRECTORYได้  
โดยกำหนด DOS ENVIRONMENT ดังนี้
          SET TSM = [ DRIVE :] PATH
          การสั่งเรียก TSM ครั้งต่อๆไป  หลังจากครั้งแรก  สามารถกระทำได้
เพื่อ RESET PARAMETER  ต่างๆใหม่  ซึ่งขึ้นอยู่กับว่าผู้ใช้กำหนด SWITCH 

OPTION และ TSM.CFG ที่พบในขณะนั้นเป็นเช่นใด  อย่างไรก็ตาม  TSM จะไม่
สามารถเปลี่ยนตัว PRINTER DRIVER เป็นรุ่นอื่นๆได้  ด้วยวิธีดังกล่าวนี้

               
                       USER INTERFACE
          1. ผู้ใช้สามารถสร้างหรือเปลี่ยนแปลง PARAMETER ตั้งต้นสำหรับTSM 
ได้  โดยใช้ MENU UTILITY PROGRAM คือ TSMSETUP.EXE
          2. HOT-KEY ต่างๆ ได้แก่
ALT-SHIFT (L)    ใช้กับ TEXT DISPLAY MODE เพื่อสลับชุดตัวอักษรระหว่าง 
                 US ( CODE PAGE 437 ) และ ไทย ( สมอ.ของสหวิริยา
                 : AT-8708 )            
ALT-SHIFT (R)    ใช้สลับ DISPLAY MODE ระหว่างแบบ US ( 437 )  และ
                 แบบที่กำหนดไว้ใน CONFIGURATION ของ FILE ทั้งนี้ผู้ใช้
                 ยังสามารถเลือก HOT-KEY นี้ เป็นอย่างอื่นตามความถนัด
                 ได้อีกด้วย
ALT-INS          ใช้สลับให้มีหรือไม่มีการจัดวรรคตอนอัตโนมัติ  ในขณะที่เป็น
                 การแสดงผลแบบ REFRESH MODE
ALT-LEFT         ใช้สลับ NUMERIC KEYPAD LAYOUT  ระหว่างชุดตัวเลข
                 ( อารบิค , ไทย )  กับชุดอักษรเส้น
                                                           
          

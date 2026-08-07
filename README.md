# Thai System Manager for DOS

Thai System Manager for DOS is a Thai driver originally developed by Sahaviriya Infotech Computer (SIC) or later Sahaviriya OA Co.,Ltd. (now known as SVOA) for bundled with their computer, software and Thai card products.
Later the software division spin off to a company as ThaiSoft Co., Ltd. to focus on software.

This software allows text mode DOS software to support Thai language.

It support various graphic cards such as TGA (Thai Graphic Adaptor from Sahaviriya), TGA Plus, iRC Monochrome Graphic Card (Thai Standard), EGA, MCGA, VGA and VGA LCD.

The source code is from [Backup of ThaiSoft's Thai System Manager for DOS development directory at archive.org](https://archive.org/details/thai-system-manager-for-dos-collections).

Include changes from TSM 1.30D1 and special build for Bank of Ayudhya.

## Compiling

Required

* Borland C++ 3.0
* Microsoft C 6.0
* Microsoft Macro Assembler 5.1
* EXE2BIN

Put it to root, something like `D:\TSM`

Run `DEVENV.BAT` to setup the environment.

Source code use TIS-620 character encoding, tab size 8 for assembly, tab size 2 for C.

## Directory Information

### DOC

Documentations in plain text and [Sahaviriya Word](https://archive.org/details/sahaviriya-word) format.

### FILECNVT

Convert dBASE III Plus (.dbf), Lotus 1-2-3 (.wk1), word processor and plain text files using old Thai character encoding to TIS-620 (SMO).

Supported character encoding:
* Kaset (KU)
* TIS-08 (T08)
* Datamate (DTM)
* Loxley (LY)

Compile using `MM.BAT`.

Note: Borland C++ .PRJ project file can be convert to makefile using PRJ2MAK utility.

### NV

Note Viewer v1.0

Compile using `M.BAT`.

### PRODUCT

Store compiled software.

### TPM130C

Thai Printer Driver v1.30C

Thai System Manager for DOS printer driver.

        M.BAT       Make ThaiSoft TSM
        MALL.BAT    Make all TSM products
        MDE.BAT     Make Development TSM
        MSIC.BAT    Make Sahaviriya TSM
        MTSM.BAT    Make ThaiSoft TSM

### TSM123

Thai System Manager for 1-2-3 v1.0

For use with Lotus 1-2-3 Release 2.3 Thai Edition.

Compile using `BUILD.BAT`.

### TSM130D

Thai System Manager for DOS v1.30D1

        1.BAT       Link TSMVGA
        L.BAT       Link all TSM
        M.BAT       Make ThaiSoft TSM
        MALL.BAT    Make all TSM products
        MDE.BAT     Make Development TSM
        MSIC.BAT    Make Sahaviriya TSM
        MTSM.BAT    Make ThaiSoft TSM
        V.BAT       Link TSMLCD and TSMVGA

The linking process use Microsoft EXEPACK, if you want to use other executable packer like [UPX](https://github.com/upx/upx), simply remove `/exepack` link option from `TSM.MAK`.

### TSMINST

Thai System Manager for DOS installer.

Compile using `M.BAT` or `MDEBUG.BAT`.

### TSMSETUP

Thai System Manager for DOS setup.

Compile using `M.BAT`.

### VBTHAI

Thai Video Bitmap Interface Unit v1.03

Thai graphic library for Turbo C and Turbo Pascal.

### WSERIAL

Executable serializer and encryptor.

Compile using `M.BAT`

Serial begin with 110013 is for 5.25" floppy and 110014 is for 3.5" floppy.

To finalize the program for distribution, first make master executables for serialize by run `MBUILD.BAT`. The master executables will be injected with `LOADER.COM`, `SHIELD1.COM`, `SHIELD2.COM`, `SHIELD3.COM` and `SHIELD4.COM`. Result executables files will be in `PRODUCT\MASTER\`.

Then copy master executables to a floppy disk or hard drive in root directory (`A:\` or `C:\`), the program currently support drive A to G. After that, change directory to `WSERIAL\LICENSE\` and run `wserial a: 130D_35` to serialize and encrypt the executables.
Where the `.LST` contain list of executables to serialize and encrypt, `.MSG` contain message to display and `.SER` contain serial number that will increase each time it successfully serialize and encrypt the executables.

Note: The current wserial program is to be use with executable packed with Microsoft EXEPACK only.

## Developers

List of developer names from source code.

* Chantana Jintharathorn
* Chuchart Chaiboonruang
* Sak Wongthanakarn
* Supoat Satirapiputkun
* Suwit
* Taweesak Kijkanjanarat
* VI S.prasit (Vipas S.ps or Vipas VI)

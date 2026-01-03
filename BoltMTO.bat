@echo off
setlocal enabledelayedexpansion

:: Check if a file was provided via drag and drop
if "%~1"=="" (
    echo Error: Please drag and drop a text file onto this script.
    pause
    exit /b
)

set "input=%~1"
set "output=%~dpn1.csv"
set "active=0"
set "descValue="

:: Delete existing output file if it exists
echo "BOLT DESCRIPTION","N.S.(INS)","LENGTH(MM)","ITEM CODE","QTY FAB","QTY EREC" > "!output!"

:: Process the file line by line
for /f "usebackq delims=" %%L in ("%input%") do (
    set "line=%%L"
    
    :: Trim leading spaces for "BOLT DESCRIPTION" check
    for /f "tokens=*" %%A in ("!line!") do set "t_line=%%A"
    
    if /i "!t_line:~0,16!"=="BOLT DESCRIPTION" (
        set "active=1"
    ) else if "!active!"=="1" (
        :: Extract character 58 to 70 (Index 57, length 13)
        set "length_raw=!line:~57,13!"
        set "length_trim=!length_raw: =!"
        
        :: Check if length_trim is a number
        set "isNum=1"
        if "!length_trim!"=="" (
            set "isNum=0"
        ) else (
            echo(!length_trim!| findstr /r "^[0-9][0-9]*$" >nul || set "isNum=0"
        )

        if "!isNum!"=="1" (
            :: If descValue is already populated, a new record has started; save previous record
            if defined lengthValue (
				set "descValue=!descValue:"=""!"
				set "descValue=!descValue:  = !"
				set "descValue=!descValue:  = !"
				set "descValue=!descValue:  = !"
				set "descValue=!descValue:  = !"
				set "descValue=!descValue:  = !"
				set "descValue=!descValue:  = !"
				set "descValue=!descValue:, =,!"
				set "descValue=!descValue: ,=,!"
				for /f "tokens=*" %%x in ("!descValue!") do set "descValue=%%x"
                echo "!descValue!","!sizeValue!","!lengthValue!","!itemcodeValue!","!qFabValue!","!qErecValue!" >> "%output%"
            )
            
            :: Store new variables based on fixed width
            set "descValue=!line:~0,44!"
            set "sizeValue=!line:~44,13!"
			set "sizeValue=!sizeValue: =!"""
            set "lengthValue=!line:~57,13!"
            set "itemcodeValue=!line:~70,30!"
            set "qFabValue=!line:~100,8!"
            set "qErecValue=!line:~108!"
            
            :: Trim variables (Leading and Trailing)
            for %%V in (descValue sizeValue lengthValue itemcodeValue qFabValue qErecValue) do (
                for /f "tokens=*" %%T in ("!var_%%V!") do set "val=%%T"
                for /l %%i in (1,1,30) do if "!val:~-1!"==" " set "val=!val:~0,-1!"
                set "var_%%V=!val!"
            )
        ) else (
            :: If not a number and we have an active record, append chars 1-44 to descValue
            if defined lengthValue (
                set "extra=!line:~0,44!"
                set "descValue=!descValue! !extra!"
            )
        )
    )
)

:: Output the final record
if defined lengthValue (
	set "descValue=!descValue:"=""!"
	set "descValue=!descValue:  = !"
	set "descValue=!descValue:  = !"
	set "descValue=!descValue:  = !"
	set "descValue=!descValue:  = !"
	set "descValue=!descValue:  = !"
	set "descValue=!descValue:  = !"
	set "descValue=!descValue:, =,!"
	set "descValue=!descValue: ,=,!"
	for /f "tokens=*" %%x in ("!descValue!") do set "descValue=%%x"
    echo "!descValue!","!sizeValue!","!lengthValue!","!itemcodeValue!","!qFabValue!","!qErecValue!" >> "%output%"
)

echo Processing complete. Output saved to: "%output%"
pause
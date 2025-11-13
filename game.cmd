@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ==============================================================
::  Text Game with Rank System - Windows CMD
::  Features: Menu, Play, Difficulty, Scoring, Rank, Profile, Save/Load
::  Save file: game_save.dat (in the same directory)
:: ==============================================================
:: --------------------------------------------------------------
::  Phan ca nhan - Tai lieu thiet ke tong quan
:: --------------------------------------------------------------
::  Usercase chi tiet
::    UC01 - Dang nhap:
::      * Tac nhan: Nguoi choi
::      * Muc tieu: Truy cap vao game voi ho so da luu.
::      * Dong chay chinh: Nguoi choi mo game -> nhap ten -> he thong tai thong tin -> hien menu.
::      * Ngoai le: Ten rong => he thong gan mac dinh "Player" va tiep tuc.
::    UC02 - Dang ky:
::      * Tac nhan: Nguoi choi moi
::      * Muc tieu: Tao ho so moi va luu thong tin ban dau.
::      * Dong chay chinh: He thong thay khong co file luu -> yeu cau nhap ten -> tao profile -> luu file.
::      * Ngoai le: Bo trong ten => he thong gan mac dinh "Player" va tiep tuc.
::    UC03 - Xem ket qua:
::      * Tac nhan: Nguoi choi
::      * Muc tieu: Theo doi diem, rank va so lieu tran dau.
::      * Dong chay chinh: Nguoi choi chon "Ho so" -> he thong nap du lieu -> hien thi thong tin.
::      * Ngoai le: File luu thieu truong => he thong gan gia tri mac dinh 0 hoac "Unranked".
::    UC04 - Cap nhat ket qua tran dau:
::      * Tac nhan: Nguoi choi
::      * Muc tieu: Cap nhat diem, streak, rank sau moi tran.
::      * Dong chay chinh: Nguoi choi choi -> he thong tinh diem -> cap nhat thong so -> luu file.
::      * Ngoai le: Thoat giua tran => diem khong doi, streak ve 0.
::
::  Bieu do lop (khai quat bang ASCII)
::    +--------------------+           +----------------------+
::    | PlayerProfile      |<>---------| RankCalculator       |
::    |--------------------|           |----------------------|
::    | - playerName       |           | + computeRank(total) |
::    | - totalScore       |           +----------------------+
::    | - gamesPlayed      |
::    | - winStreak        |           +----------------------+
::    | - bestScore        |<>---------| GameSession          |
::    |--------------------|           |----------------------|
::    | + load()           |           | - range              |
::    | + save()           |           | - tries              |
::    | + reset()          |           | - baseScore          |
::    +--------------------+           | - answer             |
::                                    |----------------------|
::                                    | + playRound()        |
::                                    | + updateProfile()    |
::                                    +----------------------+
::    Chu thich: Quan he <> la hop thanh (composition) trong khuon kho script.
::
::  Bieu do tuan tu (dang nhap/dang ky)
::    Nguoi choi -> game.cmd : Khoi dong
::    game.cmd -> SaveFile : Kiem tra ton tai
::    alt Co file
::      SaveFile -> game.cmd : Doc du lieu
::      game.cmd -> PlayerProfile : Cap nhat bien
::    else Khong co file
::      game.cmd -> Nguoi choi : Yeu cau nhap ten
::      Nguoi choi -> game.cmd : Cung cap ten
::      game.cmd -> PlayerProfile : Tao du lieu
::      game.cmd -> SaveFile : Ghi file moi
::    end
::    game.cmd -> Menu : Hien thi menu chinh
::
::  Bieu do tuan tu (cap nhat ket qua tran dau)
::    Nguoi choi -> GameSession : Bat dau van choi
::    loop Moi luot doan
::      Nguoi choi -> GameSession : Nhap so
::      GameSession -> Random : So sanh
::      alt Doan dung
::        GameSession -> PlayerProfile : Tang diem, streak
::        PlayerProfile -> RankCalculator : Tinh rank moi
::      else Doan sai
::        GameSession -> Nguoi choi : Thong bao cao/thap
::      end
::    end
::    GameSession -> PlayerProfile : Cap nhat tong quan
::    PlayerProfile -> SaveFile : Luu file
::    GameSession -> Menu : Tra ve menu chinh
::
::  So do thuc the quan he (ER)
::    [PlayerProfile]---(1)-----<luu>-----(1)[SaveFile]
::    [PlayerProfile]---(1)-----<so huu>---(n)[GameSession]
::    [GameSession]-----(n)-----<tinh toan>-(1)[RankCalculator]
::    Thuoc tinh:
::      PlayerProfile(playerName, totalScore, gamesPlayed, winStreak, bestScore, rank)
::      SaveFile(path, lastWrite)
::      GameSession(range, tries, baseScore, answer, attempts, scoreThisGame, won)
::      RankCalculator(ranksThresholds)
::
::  Ghi chu
::    - Tai lieu tren phu hop voi cac thanh phan: giao dien/logic dang nhap, dang ky,
::      giao dien ket qua, server logic (xu ly dang nhap/dang ky va cap nhat ket qua).
::    - Viet duoi dang comment de bao ton tinh hoat dong cua script .cmd.
::
::  Use Case Diagram (ASCII)
::          +-----------------------------------+
::          |           He thong Game           |
::          |                                   |
::          |   (UC01) Dang nhap                |
::          |   (UC02) Dang ky                  |
::          |   (UC03) Xem ket qua              |
::          |   (UC04) Cap nhat ket qua tran    |
::          +-----------------------------------+
::                    ^           ^
::                    |           |
::            +-------+           +--------+
::            | Nguoi choi hien tai        |
::            +---------------------------+
::
::  Class Diagram (ASCII)
::    +-----------------------------------------------------------+
::    |                       PlayerProfile                       |
::    |-----------------------------------------------------------|
::    | - playerName : string                                     |
::    | - totalScore : int                                        |
::    | - gamesPlayed : int                                       |
::    | - winStreak : int                                         |
::    | - bestScore : int                                         |
::    | - rank : string                                           |
::    |-----------------------------------------------------------|
::    | + load(path)                                              |
::    | + save(path)                                              |
::    | + reset()                                                 |
::    +-------------------------^---------------------------------+
::                              |
::    +-------------------------+---------------------------------+
::    |                       GameSession                         |
::    |-----------------------------------------------------------|
::    | - range : int                                             |
::    | - tries : int                                             |
::    | - baseScore : int                                         |
::    | - answer : int                                            |
::    | - attempts : int                                          |
::    | - won : bool                                              |
::    |-----------------------------------------------------------|
::    | + playRound()                                             |
::    | + updateProfile(profile)                                  |
::    +-------------------------^---------------------------------+
::                              |
::    +-------------------------+---------------------------------+
::    |                      RankCalculator                       |
::    |-----------------------------------------------------------|
::    | - thresholds : map<int,string>                             |
::    |-----------------------------------------------------------|
::    | + computeRank(totalScore) : string                        |
::    +-----------------------------------------------------------+
::
::  Sequence Diagram - Dang nhap / Dang ky
::    Tham so:
::      - Input chinh: tenNguoiChoi, thongTinDaLuu
::      - Trang thai ngoai le: thieu file luu, ten rong
::    Swimlane: Nguoi choi | Giao dien CMD | Module Luu Tru | Xu ly Ho So
::
::    Nguoi choi     Giao dien CMD (game.cmd)   Module Luu Tru     Xu ly Ho So (PlayerProfile)
::        |                    |                     |                          |
::        |  Chay file .cmd    |                     |                          |
::        |------------------->|                     |                          |
::        |                    | Kiem tra ton tai    |                          |
::        |                    |-------------------->|  Co file?                |
::        |                    |<--------------------|  Tra ve bool              |
::   alt  |                    |                     |                          |
::  Co    |                    |  Doc du lieu thô    |                          |
::        |                    |-------------------->|  Tra ve key/value        |
::        |                    |                     |----------+-------------->|
::        |                    |                     |          | Cap nhat bien |
::        |                    |                     |<---------+ (validate)    |
::        |                    | Kiem tra truong thieu (if)      |               |
::        |                    |-------------------------------->| Gan gia tri   |
::   else |                    |                     |                          |
::  Khong |                    | Hien prompt nhap ten|                          |
::        |<-------------------|                     |                          |
::        |  Nhap ten          |                     |                          |
::        |------------------->|                     |                          |
::        |                    | Validate ten (rong?)|                          |
::        |                    |----[ten rong]------>|                          |
::        |                    |<---[gan "Player"]---|                          |
::        |                    | Tao profile mac dinh|------------------------->|
::        |                    | Ghi file moi        |--------------------->    |
::   end  |                    |                     |                          |
::        |                    | Khoi tao menu chinh |                          |
::        |<-------------------|                     |                          |
::        |                    |                     |                          |
::  Ghi chu chi tiet:
::    1. Kiem tra file su dung lenh `if exist`.
::    2. Khi doc file, moi dong duoc tach bang `delims==` va gan vao bien moi truong.
::    3. Xu ly ho so dam bao cac bien `PLAYER_NAME`, `TOTAL_SCORE`, ... khong rong (fall back).
::    4. Sau khi dang ky, ho so moi duoc luu ngay de dam bao lan khoi dong tiep theo dung thong tin.

::  Sequence Diagram - Cap nhat ket qua tran dau
::    Tham so chi tiet:
::      - RANGE, TRIES, BASE (chon tu menu)
::      - Bien trang thai: attempts, answer, winStreak, totalScore
::      - Ngoai le: Nhap sai dinh dang, Quit, het luot
::    Swimlane: Nguoi choi | Module GameSession | Module Ho So | Module Rank
::
::    Nguoi choi     Module GameSession (`:PlayGame`)   Module Ho So (Profile)   Module Rank (`ComputeRank`)
::        |                         |                           |                          |
::        | Chon do kho             | set RANGE/TRIES/BASE      |                          |
::        |------------------------>|-------------------------->|                          |
::        |                         | Random answer             |                          |
::        |                         | (set ANSWER)              |                          |
::        | Bat dau vong doan       |                           |                          |
::        |------------------------>| attempts=0, won=false     |                          |
::   loop | Lap lai toi da TRIES    |                           |                          |
::        | Nhap gia tri            |                           |                          |
::        |------------------------>| Validate chu so           |                          |
::        |                         |----[khong hop le]-------->|                          |
::        |                         |<---Thong bao loi----------|                          |
::        |                         |----[Quit (Q)]---------------------------------------->|
::        |                         | set won=false; break loop |                          |
::        |                         |----[Xac nhan hop le]-------------------------------> |
::        |                         | So sanh voi ANSWER        |                          |
::        |                         |----[= ANSWER]------------>|                          |
::   alt  |                         |                           |                          |
::  Thang |                         | Tinh bonusAttempts        |                          |
::        |                         | scoreThisGame = BASE +... |                          |
::        |                         |-------------------------->| Cap nhat TOTAL_SCORE     |
::        |                         |                           | set WIN_STREAK+=1        |
::        |                         |                           | set BEST_SCORE max       |
::        |                         |                           |------------------------->|
::        |                         |                           |      Rank moi            |
::        |                         |                           |<-------------------------|
::        |                         | Hien thong bao thang      |                          |
::        |<------------------------|                           |                          |
::   else |                         | attempts++                |                          |
::  Sai   |                         | Thong bao cao/thap        |                          |
::        |<------------------------|                           |                          |
::   end  |                         |                           |                          |
::   loop break khi attempts=TRIES hoac won=true hoac Quit
::   after loop:
::        |                         |----[won=false]----------->| Reset WIN_STREAK=0       |
::        |                         |                           |                          |
::        |                         | Ghi file `SaveProfile`    |------------------------->|
::        |                         |                           |  Flush du lieu           |
::        |                         |<--------------------------|                          |
::        |                         | Tra ve menu chinh         |                          |
::        |<------------------------|                           |                          |
::
::  Ghi chu bo sung:
::    - Moi cu phap `set /p` duoc bao boi vong lap de tranh dau vao rong.
::    - Viec cap nhat rank thong qua goi `:ComputeRank totalScore var` tao rank moi trong bien tam R.
::    - Sau moi ket thuc tran, file save duoc ghi de dam bao tinh nhat quan giua client va "server" (module luu tru).
::    - Truong hop nhap "Q" coi nhu huy tran: so lieu tran khong tang diem, WinStreak ve 0, du lieu van duoc ghi.
::
::  ER Diagram (ASCII)
::               +--------------------+
::               |   PlayerProfile    |
::               |--------------------|
::               | playerName (PK)    |
::               | totalScore         |
::               | gamesPlayed        |
::               | winStreak          |
::               | bestScore          |
::               | rank               |
::               +---------+----------+
::                         |
::               1         | 1
::                         v
::               +--------------------+
::               |     SaveFile       |
::               |--------------------|
::               | path (PK)          |
::               | lastWrite          |
::               +--------------------+
::                         ^
::                         |1
::                         |
::                        n|
::               +---------+----------+
::               |    GameSession     |
::               |--------------------|
::               | sessionId (PK)     |
::               | range              |
::               | tries              |
::               | baseScore          |
::               | answer             |
::               | attempts           |
::               | scoreThisGame      |
::               | won                |
::               +---------+----------+
::                         |
::                         |n
::                         v
::               +--------------------+
::               |  RankCalculator    |
::               |--------------------|
::               | thresholds         |
::               +--------------------+
::
:: Colors: 0 = Black, A = Green, B = Aqua, C = Red, E = Yellow, F = White
color 0A

set "SAVE_FILE=game_save.dat"
set "PLAYER_NAME="
set "TOTAL_SCORE=0"
set "GAMES_PLAYED=0"
set "WIN_STREAK=0"
set "BEST_SCORE=0"
set "RANK=Unranked"

:: -------------- Load Save (if exists) --------------
if exist "%SAVE_FILE%" (
	call :LoadSave
) else (
	call :SetupPlayer
	call :SaveProfile
)

:MainMenu
cls
call :ComputeRank !TOTAL_SCORE! RANK

set "TITLE_COLOR=0B"
set "MENU_COLOR=0F"
set "HL_COLOR=0E"

color 0A

echo ==============================================================
call :C !TITLE_COLOR! " GAME CMD - MINIGAME + RANK SYSTEM "
call :C !MENU_COLOR!  " Xin chao, !PLAYER_NAME!  |  Rank: !RANK!  |  Diem: !TOTAL_SCORE! "
echo --------------------------------------------------------------
call :C !MENU_COLOR!  " 1) Choi game"
call :C !MENU_COLOR!  " 2) Ho so"
call :C !MENU_COLOR!  " 3) Huong dan / Giai thich rank"
call :C !MENU_COLOR!  " 4) Dat lai du lieu"
call :C !MENU_COLOR!  " 5) Thoat"
echo --------------------------------------------------------------
set "choice="
set /p choice="Nhap lua chon [1-5]: "
if "%choice%"=="1" goto PlayMenu
if "%choice%"=="2" goto Profile
if "%choice%"=="3" goto Help
if "%choice%"=="4" goto Reset
if "%choice%"=="5" goto Exit

echo.
call :C 0C "Lua chon khong hop le. Nhan phim bat ky de thu lai..."
pause >nul
goto MainMenu

:PlayMenu
cls
call :C 0B " CHON DO KHO "
echo --------------------------------------------------------------
call :C 0F " 1) De (1-10)  | So luot: 5 | Diem co ban: 50"
call :C 0F " 2) Vua (1-50) | So luot: 7 | Diem co ban: 100"
call :C 0F " 3) Kho (1-100) | So luot: 10 | Diem co ban: 150"
echo --------------------------------------------------------------
set "d=">
set /p d="Nhap [1-3] hoac Enter de quay lai: "
if "%d%"=="" goto MainMenu
if "%d%"=="1" (
	set "RANGE=10"
	set "TRIES=5"
	set "BASE=50"
) else if "%d%"=="2" (
	set "RANGE=50"
	set "TRIES=7"
	set "BASE=100"
) else if "%d%"=="3" (
	set "RANGE=100"
	set "TRIES=10"
	set "BASE=150"
) else (
	call :C 0C "Lua chon khong hop le."
	ping -n 2 127.0.0.1 >nul
	goto PlayMenu
)

call :PlayGame !RANGE! !TRIES! !BASE!

call :SaveProfile
call :C 0E "Nhan phim bat ky de ve menu..."
pause >nul
goto MainMenu

:PlayGame
:: %1 RANGE, %2 TRIES, %3 BASE SCORE
set "RANGE=%~1"
set "TRIES=%~2"
set "BASE=%~3"

:: Random answer in [1..RANGE]
set /a ANSWER=(%random% %% !RANGE!) + 1
set /a attempts=0
set "won=false"

cls
call :C 0B " DOAN SO - PHAM VI 1-!RANGE! "
call :C 0F " Ban co !TRIES! luot. Chuc may man!"

echo.
:GuessLoop
if !attempts! geq !TRIES! goto GameOver
set /a left=!TRIES! - !attempts!
set "g="
set /p g="Nhap so du doan (hoac Q de bo qua): "
if /I "%g%"=="Q" goto GameOver
for /f "delims=0123456789" %%A in ("%g%") do (
	call :C 0C "Vui long nhap mot so hop le."
	goto GuessLoop
)
if "%g%"=="" (
	call :C 0C "Vui long nhap mot so."
	goto GuessLoop
)
set /a attempts+=1
if %g%==!ANSWER! goto Win
if %g% lss !ANSWER! (
	call :C 0E "Lon hon!  (Con !left! luot)"
) else (
	call :C 0E "Nho hon!  (Con !left! luot)"
)
goto GuessLoop

:Win
set "won=true"
set /a bonusAttempts=!TRIES! - !attempts!
set /a streakBonus=(!WIN_STREAK! * 10)
set /a scoreThisGame=!BASE! + (!bonusAttempts! * 5) + !streakBonus!
set /a TOTAL_SCORE+=!scoreThisGame!
set /a GAMES_PLAYED+=1
set /a WIN_STREAK+=1
if !scoreThisGame! gtr !BEST_SCORE! set /a BEST_SCORE=!scoreThisGame!
cls
call :C 0A " CHUC MUNG! Ban da doan dung so !ANSWER! "
call :C 0F " Diem van nay: !scoreThisGame!  |  Thuong luot con lai: !bonusAttempts!x5  |  Thuong streak: !streakBonus!"
call :ComputeRank !TOTAL_SCORE! R
call :C 0B " Tong diem: !TOTAL_SCORE!  |  Rank hien tai: !R!  | Streak: !WIN_STREAK!"
exit /b 0

:GameOver
set /a GAMES_PLAYED+=1
set "WIN_STREAK=0"
cls
call :C 0C " THUA CUOC! So dung la: !ANSWER! "
call :C 0F " Khong co diem duoc cong o van nay. Co len lan sau!"
exit /b 0

:Profile
cls
call :ComputeRank !TOTAL_SCORE! RANK
call :C 0B " HO SO NGUOI CHOI "
echo --------------------------------------------------------------
call :C 0F " Ten: !PLAYER_NAME!"
call :C 0F " Tong diem: !TOTAL_SCORE!"
call :C 0F " So van da choi: !GAMES_PLAYED!"
call :C 0F " Streak hien tai: !WIN_STREAK!"
call :C 0F " Diem cao nhat (1 van): !BEST_SCORE!"
call :C 0F " Rank: !RANK!"
echo --------------------------------------------------------------
call :C 0E "Nhan phim bat ky de quay lai..."
pause >nul
goto MainMenu

:Help
cls
call :C 0B " HUONG DAN & HE THONG RANK "
echo --------------------------------------------------------------
call :C 0F " Cach choi: Doan mot so ngau nhien trong khoang duoc chi dinh."
call :C 0F " Ban co so luot nhat dinh. Doan dung thi thang, sai het luot thi thua."
call :C 0F " Diem: Diem co ban theo do kho + thuong so luot con lai + thuong streak."
call :C 0F " Streak: Moi tran thang lien tiep tang 1, moi thua thi ve 0."

echo.
call :C 0E " Rank duoc tinh theo tong diem (tich luy):"
call :C 0F "  - Bronze:   0  - 499"
call :C 0F "  - Silver:   500 - 1,499"
call :C 0F "  - Gold:     1,500 - 3,499"
call :C 0F "  - Platinum: 3,500 - 6,999"
call :C 0F "  - Diamond:  7,000 - 14,999"
call :C 0F "  - Master:   15,000+"

echo.
call :C 0E " Meo nho:"
call :C 0F "  - Chon do kho phu hop de toi uu diem/luot."
call :C 0F "  - Giu streak de nhan thuong diem tang dan (+10 moi tran)."
call :C 0F "  - Co the nhap 'Q' trong luc choi de bo qua van do."

echo --------------------------------------------------------------
call :C 0E "Nhan phim bat ky de quay lai..."
pause >nul
goto MainMenu

:Reset
cls
call :C 0C " CANH BAO: Dat lai se xoa tong diem va lich su!"
set "cfm="
set /p cfm="Nhap 'YES' de xac nhan: "
if /I not "%cfm%"=="YES" goto MainMenu
set "TOTAL_SCORE=0"
set "GAMES_PLAYED=0"
set "WIN_STREAK=0"
set "BEST_SCORE=0"
set "RANK=Unranked"
if exist "%SAVE_FILE%" del /q "%SAVE_FILE%" >nul 2>&1
call :SaveProfile
call :C 0A "Da dat lai du lieu."
ping -n 2 127.0.0.1 >nul
goto MainMenu

:Exit
cls
call :SaveProfile
call :C 0A "Tam biet, !PLAYER_NAME!!"
endlocal
exit /b 0

:: ------------------- Subroutines -------------------
:SetupPlayer
cls
call :C 0B " THIET LAP NGUOI CHOI "
set "name="
set /p name="Nhap ten cua ban: "
if "%name%"=="" set "name=Player"
set "PLAYER_NAME=%name%"
exit /b 0

:SaveProfile
(
	echo PLAYER_NAME=!PLAYER_NAME!
	echo TOTAL_SCORE=!TOTAL_SCORE!
	echo GAMES_PLAYED=!GAMES_PLAYED!
	echo WIN_STREAK=!WIN_STREAK!
	echo BEST_SCORE=!BEST_SCORE!
) > "%SAVE_FILE%"
exit /b 0

:LoadSave
for /f "usebackq tokens=1,2 delims==" %%A in ("%SAVE_FILE%") do (
	if /I "%%~A"=="PLAYER_NAME" set "PLAYER_NAME=%%~B"
	if /I "%%~A"=="TOTAL_SCORE" set "TOTAL_SCORE=%%~B"
	if /I "%%~A"=="GAMES_PLAYED" set "GAMES_PLAYED=%%~B"
	if /I "%%~A"=="WIN_STREAK" set "WIN_STREAK=%%~B"
	if /I "%%~A"=="BEST_SCORE" set "BEST_SCORE=%%~B"
)
if "%PLAYER_NAME%"=="" set "PLAYER_NAME=Player"
if "%TOTAL_SCORE%"=="" set "TOTAL_SCORE=0"
if "%GAMES_PLAYED%"=="" set "GAMES_PLAYED=0"
if "%WIN_STREAK%"=="" set "WIN_STREAK=0"
if "%BEST_SCORE%"=="" set "BEST_SCORE=0"
exit /b 0

:ComputeRank
:: %1 totalScore, %2 -> var name to set
set /a __ts=%~1
set "__r=Unranked"
if %__ts% geq 15000 (
	set "__r=Master"
) else if %__ts% geq 7000 (
	set "__r=Diamond"
) else if %__ts% geq 3500 (
	set "__r=Platinum"
) else if %__ts% geq 1500 (
	set "__r=Gold"
) else if %__ts% geq 500 (
	set "__r=Silver"
) else if %__ts% geq 0 (
	set "__r=Bronze"
)
for /f "tokens=1* delims==" %%A in ("%~2=%__r%") do set "%%A=%%B"
exit /b 0

:C
:: Colored echo helper: :C <color> "message"
:: Uses 'powershell -NoProfile' to set color inline when available; fallback to echo
set "__c=%~1"
set "__m=%~2"
>nul 2>&1 powershell -NoProfile -Command "Write-Host %__m% -ForegroundColor White" && (
	rem Map hex bg/fg to PS foreground quickly
	for /f "tokens=1,2 delims= " %%i in ("%__c% %__m%") do (
		rem no-op, PS used above for color; print plain as fallback
	)
) || (
	echo %~2
)
exit /b 0




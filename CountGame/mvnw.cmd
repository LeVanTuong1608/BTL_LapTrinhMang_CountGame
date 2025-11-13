@REM ----------------------------------------------------------------------------
@REM Licensed to the Apache Software Foundation (ASF) under one
@REM or more contributor license agreements.  See the NOTICE file
@REM distributed with this work for additional information
@REM regarding copyright ownership.  The ASF licenses this file
@REM to you under the Apache License, Version 2.0 (the
@REM "License"); you may not use this file except in compliance
@REM with the License.  You may obtain a copy of the License at
@REM
@REM    https://www.apache.org/licenses/LICENSE-2.0
@REM
@REM Unless required by applicable law or agreed to in writing,
@REM software distributed under the License is distributed on an
@REM "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
@REM KIND, either express or implied.  See the License for the
@REM specific language governing permissions and limitations
@REM under the License.
@REM ----------------------------------------------------------------------------

@REM ----------------------------------------------------------------------------
@REM Maven Start Up Batch script
@REM
@REM Required ENV vars:
@REM JAVA_HOME - location of a JDK home dir
@REM
@REM Optional ENV vars
@REM M2_HOME - location of maven2's installed home dir
@REM MAVEN_BATCH_ECHO - set to 'on' to enable the echoing of the batch commands
@REM MAVEN_BATCH_PAUSE - set to 'on' to wait for a keystroke before ending
@REM MAVEN_OPTS - parameters passed to the Java VM when running Maven
@REM     e.g. to debug Maven itself, use
@REM set MAVEN_OPTS=-Xdebug -Xrunjdwp:transport=dt_socket,server=y,suspend=y,address=8000
@REM MAVEN_SKIP_RC - flag to disable loading of mavenrc files
@REM ----------------------------------------------------------------------------

@REM Begin all REM lines with '@' in case MAVEN_BATCH_ECHO is 'on'
@echo off
@REM set title of command window
title %0
@REM enable echoing by setting MAVEN_BATCH_ECHO to 'on'
@if "%MAVEN_BATCH_ECHO%" == "on"  echo %MAVEN_BATCH_ECHO%

@REM set %HOME% to equivalent of $HOME
if "%HOME%" == "" (set "HOME=%HOMEDRIVE%%HOMEPATH%")

@REM Execute a user defined script before this one
if not "%MAVEN_SKIP_RC%" == "" goto skipRcPre
@REM check for pre script, once with legacy .bat ending and once with .cmd ending
if exist "%USERPROFILE%\mavenrc_pre.bat" call "%USERPROFILE%\mavenrc_pre.bat" %*
if exist "%USERPROFILE%\mavenrc_pre.cmd" call "%USERPROFILE%\mavenrc_pre.cmd" %*
:skipRcPre

@setlocal

set ERROR_CODE=0

@REM To isolate internal variables from possible post scripts, we use another setlocal
@setlocal

@REM ==== START VALIDATION ====
if not "%JAVA_HOME%" == "" goto OkJHome

echo.
echo Error: JAVA_HOME not found in your environment. >&2
echo Please set the JAVA_HOME variable in your environment to match the >&2
echo location of your Java installation. >&2
echo.
goto error

:OkJHome
if exist "%JAVA_HOME%\bin\java.exe" goto init

echo.
echo Error: JAVA_HOME is set to an invalid directory. >&2
echo JAVA_HOME = "%JAVA_HOME%" >&2
echo Please set the JAVA_HOME variable in your environment to match the >&2
echo location of your Java installation. >&2
echo.
goto error

@REM ==== END VALIDATION ====

:init

@REM Find the project base dir, i.e. the directory that contains the folder ".mvn".
@REM Fallback to current working directory if not found.

set MAVEN_PROJECTBASEDIR=%MAVEN_BASEDIR%
IF NOT "%MAVEN_PROJECTBASEDIR%"=="" goto endDetectBaseDir

set EXEC_DIR=%CD%
set WDIR=%EXEC_DIR%
:findBaseDir
IF EXIST "%WDIR%"\.mvn goto baseDirFound
cd ..
IF "%WDIR%"=="%CD%" goto baseDirNotFound
set WDIR=%CD%
goto findBaseDir

:baseDirFound
set MAVEN_PROJECTBASEDIR=%WDIR%
cd "%EXEC_DIR%"
goto endDetectBaseDir

:baseDirNotFound
set MAVEN_PROJECTBASEDIR=%EXEC_DIR%
cd "%EXEC_DIR%"

:endDetectBaseDir

IF NOT EXIST "%MAVEN_PROJECTBASEDIR%\.mvn\jvm.config" goto endReadAdditionalConfig

@setlocal EnableExtensions EnableDelayedExpansion
for /F "usebackq delims=" %%a in ("%MAVEN_PROJECTBASEDIR%\.mvn\jvm.config") do set JVM_CONFIG_MAVEN_PROPS=!JVM_CONFIG_MAVEN_PROPS! %%a
@endlocal & set JVM_CONFIG_MAVEN_PROPS=%JVM_CONFIG_MAVEN_PROPS%

:endReadAdditionalConfig

SET MAVEN_JAVA_EXE="%JAVA_HOME%\bin\java.exe"
set WRAPPER_JAR="%MAVEN_PROJECTBASEDIR%\.mvn\wrapper\maven-wrapper.jar"
set WRAPPER_LAUNCHER=org.apache.maven.wrapper.MavenWrapperMain

set DOWNLOAD_URL="https://repo.maven.apache.org/maven2/org/apache/maven/wrapper/maven-wrapper/3.1.0/maven-wrapper-3.1.0.jar"

FOR /F "usebackq tokens=1,2 delims==" %%A IN ("%MAVEN_PROJECTBASEDIR%\.mvn\wrapper\maven-wrapper.properties") DO (
    IF "%%A"=="wrapperUrl" SET DOWNLOAD_URL=%%B
)

@REM Extension to allow automatically downloading the maven-wrapper.jar from Maven-central
@REM This allows using the maven wrapper in projects that prohibit checking in binary data.
if exist %WRAPPER_JAR% (
    if "%MVNW_VERBOSE%" == "true" (
        echo Found %WRAPPER_JAR%
    )
) else (
    if not "%MVNW_REPOURL%" == "" (
        SET DOWNLOAD_URL="%MVNW_REPOURL%/org/apache/maven/wrapper/maven-wrapper/3.1.0/maven-wrapper-3.1.0.jar"
    )
    if "%MVNW_VERBOSE%" == "true" (
        echo Couldn't find %WRAPPER_JAR%, downloading it ...
        echo Downloading from: %DOWNLOAD_URL%
    )

    powershell -Command "&{"^
		"$webclient = new-object System.Net.WebClient;"^
		"if (-not ([string]::IsNullOrEmpty('%MVNW_USERNAME%') -and [string]::IsNullOrEmpty('%MVNW_PASSWORD%'))) {"^
		"$webclient.Credentials = new-object System.Net.NetworkCredential('%MVNW_USERNAME%', '%MVNW_PASSWORD%');"^
		"}"^
		"[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $webclient.DownloadFile('%DOWNLOAD_URL%', '%WRAPPER_JAR%')"^
		"}"
    if "%MVNW_VERBOSE%" == "true" (
        echo Finished downloading %WRAPPER_JAR%
    )
)
@REM End of extension

@REM Provide a "standardized" way to retrieve the CLI args that will
@REM work with both Windows and non-Windows executions.
set MAVEN_CMD_LINE_ARGS=%*

%MAVEN_JAVA_EXE% ^
  %JVM_CONFIG_MAVEN_PROPS% ^
  %MAVEN_OPTS% ^
  %MAVEN_DEBUG_OPTS% ^
  -classpath %WRAPPER_JAR% ^
  "-Dmaven.multiModuleProjectDirectory=%MAVEN_PROJECTBASEDIR%" ^
  %WRAPPER_LAUNCHER% %MAVEN_CONFIG% %*
if ERRORLEVEL 1 goto error
goto end

:error
set ERROR_CODE=1

:end
@endlocal & set ERROR_CODE=%ERROR_CODE%

if not "%MAVEN_SKIP_RC%"=="" goto skipRcPost
@REM check for post script, once with legacy .bat ending and once with .cmd ending
if exist "%USERPROFILE%\mavenrc_post.bat" call "%USERPROFILE%\mavenrc_post.bat"
if exist "%USERPROFILE%\mavenrc_post.cmd" call "%USERPROFILE%\mavenrc_post.cmd"
:skipRcPost

@REM pause the script if MAVEN_BATCH_PAUSE is set to 'on'
if "%MAVEN_BATCH_PAUSE%"=="on" pause

if "%MAVEN_TERMINATE_CMD%"=="on" exit %ERROR_CODE%

cmd /C exit /B %ERROR_CODE%

/*
🚀 Tổng quan về lớp ServerProcessing
Mỗi khi có một client mới kết nối đến server, ServerCtr (lớp controller chính của server) sẽ tạo ra một đối tượng ServerProcessing mới. Luồng này sẽ chịu trách nhiệm:

Lắng nghe liên tục: Nhận dữ liệu (được bọc trong ObjectWrapper) từ client đó.

Quản lý trạng thái: Theo dõi trạng thái của client (như username, isOnline, inGame).

Liên kết đối thủ: Lưu trữ tham chiếu đến ServerProcessing của đối thủ (enemy).

Xử lý logic: Thực thi các hành động dựa trên yêu cầu của client (đăng nhập, mời chơi, trả lời câu hỏi, v.v.).

Giao tiếp: Gửi dữ liệu phản hồi trở lại cho client của mình và cả client của đối thủ.

🌟 Các thành phần chính
mySocket, ois, oos: Các đối tượng cơ bản của Java Socket để đọc/ghi dữ liệu qua mạng.

serverCtr: Tham chiếu đến Server Controller chính, dùng để truy cập danh sách tất cả các luồng xử lý khác (ví dụ: để tìm đối thủ, cập nhật danh sách chờ).

username: Tên tài khoản của client mà luồng này đang quản lý.

enemy: Rất quan trọng. Đây là tham chiếu trực tiếp đến luồng ServerProcessing của đối thủ. Khi this.sendData(...) là gửi cho mình, thì enemy.sendData(...) là gửi cho đối thủ.

isOnline, inGame: Các cờ (flag) boolean để theo dõi trạng thái. isOnline là "đang kết nối", inGame là "đang trong trận đấu".

imageQuizGameCtr: Rất quan trọng. Đây là đối tượng Controller của ván game. Đối tượng này được chia sẻ giữa hai người chơi. Người mời (isInviter) sẽ tạo ra nó và gán cho cả mình và đối thủ (enemy.imageQuizGameCtr = imageQuizGameCtr).

isInviter: Cờ xác định ai là người mời chơi. Chỉ người mời mới có quyền bắt đầu ván đấu.

timer, timeTask: Các đối tượng để đếm ngược thời gian cho mỗi câu hỏi.

playAgainResponse, playAgainProcessing: Các biến để xử lý logic "Chơi lại" sau khi ván đấu kết thúc.

playerDAO, matchDAO: Các đối tượng DAO (Data Access Object) để tương tác với cơ sở dữ liệu (lấy thông tin người chơi, lưu kết quả trận đấu).

💡 Luồng logic chính (Phương thức run())
Đây là trái tim của lớp, nơi mọi yêu cầu từ client được xử lý.

Vòng lặp while (isRunning): Luồng sẽ chạy mãi mãi, chờ đợi dữ liệu từ client qua ois.readObject().

ObjectWrapper: Tất cả dữ liệu trao đổi đều được gói trong ObjectWrapper. Thuộc tính performative của nó (một hằng số kiểu int) quyết định client muốn làm gì.

switch (data.getPerformative()): Một switch-case khổng lồ để rẽ nhánh logic:

REGISTER_USER, LOGIN_USER: Xử lý đăng ký/đăng nhập. Đáng chú ý ở LOGIN_USER:

Nó duyệt qua serverCtr.getMyProcess() để kiểm tra xem có ai đang đăng nhập bằng tài khoản này không (accountInUse).

Nếu không, nó gọi playerDAO.checkLogin để kiểm tra với database.

LOGIN_SUCCESSFUL: Client báo đã đăng nhập thành công. Server cập nhật trạng thái this.username, isOnline = true và yêu cầu serverCtr gửi danh sách chờ mới cho tất cả mọi người.

SEND_PLAY_REQUEST: Client (A) gửi lời mời chơi đến một người khác (B).

Server tìm luồng xử lý (B) trong danh sách.

Nó gán this.enemy = B và B.enemy = this.

Nó set this.isInviter = true (A là người mời) và B.isInviter = false.

Nó gửi RECEIVE_PLAY_REQUEST (kèm theo tên của A) cho B.

ACCEPTED_PLAY_REQUEST: Client (B) đã đồng ý lời mời.

Server set inGame = true cho cả hai.

Gửi SERVER_SET_GAME_READY cho cả hai để chuyển sang màn hình chờ game.

START_IMAGE_QUIZ_GAME: Client (A, người mời) nhấn nút "Start Game".

Chỉ isInviter mới có thể thực thi.

Tạo một đối tượng ImageQuizGameCtr mới.

Chia sẻ controller này cho cả hai: this.imageQuizGameCtr = ... và enemy.imageQuizGameCtr = this.imageQuizGameCtr.

Gọi startImageQuizRound() để bắt đầu vòng 1.

SUBMIT_ANSWER: Client gửi câu trả lời (một số Integer).

Nó kiểm tra wasFirstAnswer. Nếu đây là câu trả lời đầu tiên trong round (từ A hoặc B):

Nó ngay lập tức gửi SERVER_DISABLE_INPUT cho cả hai client để vô hiệu hóa các nút trả lời.

Nó gọi processImageQuizRound() để xử lý kết quả ngay lập lức, không cần chờ người kia.

CLIENT_PLAY_AGAIN_RESPONSE: Xử lý logic khi game kết thúc và client chọn "Có" hoặc "Không".

Nếu chọn "Có": Server đợi phản hồi của người kia.

Ai chọn "Có" đầu tiên sẽ trở thành isInviter cho ván mới.

Nếu cả hai đều chọn "Có", server tạo ImageQuizGameCtr mới và bắt đầu game mới.

Nếu một người chọn "Không", server báo cho người kia biết (SERVER_OPPONENT_DECLINED_PLAY_AGAIN).

CLIENT_LEAVE_GAME: Xử lý khi client chủ động rời game (AFK).

Dừng tất cả timer.

Cập nhật DB: Trừ điểm người AFK (playerDAO.updateAfk), cộng điểm cho người ở lại (playerDAO.updatePointsOnly).

Lưu kết quả trận đấu (matchDAO.updateMatchResult).

Gửi người rời trận về màn hình chính.

Gửi người ở lại đến màn hình kết quả (SERVER_OPPPONENT_LEFT_SHOW_RESULT).

BACK_TO_MAIN_FORM: Client thoát khỏi màn hình kết quả về lại sảnh chờ. Server dọn dẹp toàn bộ: enemy = null, inGame = false, imageQuizGameCtr = null.

GET_HISTORY, GET_RANKING: Lấy dữ liệu lịch sử/xếp hạng từ DAO và gửi về client.

🛠 Các phương thức phụ trợ
sendData(Object obj): Gửi một đối tượng (thường là ObjectWrapper) đến client của luồng này.

stopAllTimers(): Hủy các Timer và TimerTask đang chạy để tránh xử lý vòng đấu khi không cần thiết (ví dụ: khi hết game, hoặc có người AFK).

startImageQuizRound(): (Đoạn code bạn cung cấp bị thiếu phần thân của hàm này). Về lý thuyết, hàm này sẽ:

Lấy dữ liệu vòng đấu (ảnh, câu hỏi, các lựa chọn) từ imageQuizGameCtr.

Gói dữ liệu này vào ObjectWrapper.

Gửi ObjectWrapper này cho cả this và enemy.

Khởi động timer đếm ngược cho cả hai người chơi.

💔 Xử lý lỗi và ngắt kết nối (catch và finally)
Nếu có bất kỳ lỗi nào xảy ra (thường là IOException hoặc ClassNotFoundException khi client đột ngột ngắt kết nối), luồng sẽ nhảy vào khối catch.

Khối finally đảm bảo rằng dù thế nào đi nữa:

Trạng thái được set isOnline = false.

serverCtr được thông báo để cập nhật danh sách chờ.

Luồng này được xóa khỏi serverCtr.

Nếu đang trong trận (inGame), nó sẽ thông báo cho đối thủ (enemy) biết là "đối thủ đã ngắt kết nối" (SERVER_DISCONNECTED_CLIENT_ERROR).
*/


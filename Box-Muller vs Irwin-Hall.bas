10 REM == Random Number Generation Speed Test ==

20 REM -- Box-Muller Transform vs Irwin-Hall Distribution --
30 REM -- Generate random normal variables --
40 REM -- Time measurement is not implemented...
50 REM -- ... use a stopwatch to compare --

60 REM -- On AppleWin Apple ][+ emulator with 1000 iterations...
70 REM -- Box-Muller takes about 3m4s seconds and
80 REM -- Irwin-Hall takes about 3m7s seconds --
90 REM -- This estimates that they are equally fast --
100 REM -- When changing the order of the subroutines...
110 REM -- Box-Muller takes about 3m1s seconds and
120 REM -- Irwin-Hall takes about 3m4s seconds --

130 PRINT "BOX-MULLER VS IRWIN-HALL SPEED TEST"
140 PRINT "RUN BOX-MULLER... BEEP AT END"
150 GOSUB 420: REM wait for keystroke
160 FOR I = 1 TO 1000
170   GOSUB 270: REM Box-Muller
180 NEXT
190 PRINT CHR$(7);
200 PRINT "RUN IRWIN-HALL... BEEP AT END"
210 GOSUB 420: REM wait for keystroke
220 FOR I = 1 TO 1000
230   GOSUB 350: REM Irwin-Hall
240 NEXT
250 PRINT CHR$(7);
260 END

270 REM == Box-Muller Transform ==
280 U1 = RND(1)
290 U2 = RND(1)
300 R = SQR(-2 * LOG(U1))
310 TH = 6.28318531 * U2: REM 2 * PI * U2
320 Z0 = R * COS(TH)
330 Z1 = R * SIN(TH)
340 RETURN
350 REM == Irwin-Hall Distribution ==
360 Z0 = -6:Z1 = -6
370 FOR Z = 1 TO 12
380   Z0 = Z0 + RND(1)
390   Z1 = Z1 + RND(1)
400 NEXT
410 RETURN

420 REM  == wait for keystroke ==
430 PRINT "TYPE ANY KEY TO CONTINUE..."
440 POKE 49168,0 : REM clear buffer
450 IF PEEK(49152) < 128 GOTO 450
460 POKE 49168,0
470 PRINT "KEY PRESSED, CONTINUING..."
480 RETURN
10 REM == Random Number Generation Speed Test ==

20 REM -- Box-Muller Transform vs Irwin-Hall Distribution --
30 REM -- Generate random normal variables --
40 REM -- Time measurement is not implemented...
50 REM -- ... use a stopwatch  --

60 REM -- On AppleWin Apple ][+ emulator with 1000 iterations...
70 REM --   Box-Muller takes 3m4s
80 REM --   Irwin-Hall takes 3m7s --
90 REM -- When changing the order of the subroutines...
100 REM --   Box-Muller takes 3m1s
110 REM --   Irwin-Hall takes 3m4s --
120 REM -- On the Apple ][+ hardware ...
130 REM --   Box-Muller takes 2m59s
140 REM --   Irwin-Hall takes 3m2s --
150 REM -- Conclusion: execution time is very similar --

160 PRINT "BOX-MULLER VS IRWIN-HALL SPEED TEST"
170 PRINT "RUN BOX-MULLER... BEEP AT END"
180 GOSUB 450: REM wait for keystroke
190 FOR I = 1 TO 1000
200   GOSUB 300: REM Box-Muller
210 NEXT
220 PRINT CHR$(7);
230 PRINT "RUN IRWIN-HALL... BEEP AT END"
240 GOSUB 450: REM wait for keystroke
250 FOR I = 1 TO 1000
260   GOSUB 380: REM Irwin-Hall
270 NEXT
280 PRINT CHR$(7);
290 END

300 REM == Box-Muller Transform ==
310 U1 = RND(1)
320 U2 = RND(1)
330 R = SQR(-2 * LOG(U1))
340 TH = 6.28318531 * U2: REM 2 * pi * U2
350 Z0 = R * COS(TH)
360 Z1 = R * SIN(TH)
370 RETURN
380 REM == Irwin-Hall Distribution ==
390 Z0 = -6:Z1 = -6
400 FOR Z = 1 TO 12
410   Z0 = Z0 + RND(1)
420   Z1 = Z1 + RND(1)
430 NEXT
440 RETURN

450 REM  == wait for keystroke ==
460 PRINT "TYPE ANY KEY TO CONTINUE..."
470 POKE 49168,0 : REM clear buffer
480 IF PEEK(49152) < 128 GOTO 480
490 POKE 49168,0
500 PRINT "KEY PRESSED, CONTINUING..."
510 RETURN
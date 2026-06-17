10 LOMEM: 16384 : REM top of HGR
20 HGR : HCOLOR=7
30 HOME : VTAB 21
40 GOSUB 800: REM draw axes
50 GOSUB 80: REM generate samples
60 GOSUB 1210: REM save data to disk
70 END

80 REM == Hyperparameters ==
90 KN% = 2: REM # of classes
100 DIM KN%(KN% - 1): REM # of samples for each class
110 KN%(0) = 10
120 KN%(1) = 15

130 REM -- Generators --
140 REM -- class --> mu-X0, mu-X1, sig-X0, sig-X1, rho --
150 DIM GE(KN% - 1,5)
160 REM -- CLASS 0 --
170 GE(0,0) = 100: REM mu-X0
180 GE(0,1) = 50: REM mu-X1
190 GE(0,2) = 30: REM sig-X0
200 GE(0,3) = 10: REM sig-X1
210 GE(0,4) = 0.5: REM rho
220 GE(0,5) = SQR(1 - GE(0,4) ^ 2): REM frequently used
230 REM -- CLASS 1 --
240 GE(1,0) = 200
250 GE(1,1) = 100
260 GE(1,2) = 50
270 GE(1,3) = 25
280 GE(1,4) = -0.5
290 GE(1,5) = SQR(1 - GE(1,4) ^ 2)
300 REM == End hyperparameters ==

310 NS = 0: REM total # of samples
320 FOR I = 0 TO KN% - 1
330   NS = NS + KN%(I)
340 NEXT
350 REM -- data table --
360 REM -- # --> X0, X1, Y-HAT, Y --
370 DIM DS%(NS - 1,3)
380 REM -- remaining samples count --
390 DIM RK%(KN% - 1)
400 FOR I = 0 TO KN% - 1
410   RK%(I) = KN%(I)
420 NEXT
430 DIM P%(2,1) : REM random points

440 REM == generate samples ==
450 FOR I = 0 TO NS - 1
460   REM -- adaptive quota sampling --
470   REM -- pick class based on remaining samples --
480   P% = RND(1) * (NS - I)
490   CS = 0: J =0
500   CS = CS + RK%(J)
510   K = J: J = J + 1
520   IF P% >= CS GOTO 500
530   RK%(J-1) = RK%(J-1) - 1
540   REM -- generate random normal Z0, Z1 --
550   GOSUB 1130
560   REM -- generate sample from Z0, Z1 --
570   REM X0 = mu-X0 + sig-X0 * Z0
580   X0% = GE(K,0) + GE(K,2) * Z0
590   REM X1 = mu-X1 + rho * sig-X1 * Z0 + sqr(1 - rho^2) * sig-X1 * Z1
600   X1% = GE(K,1) + GE(K,4) * GE(K,3) * Z0 + GE(K,5) * GE(K,3) * Z1
610   DS%(I,0) = X0%
620   DS%(I,1) = X1%
630   DS%(I,2) = K
640   PRINT I + 1; TAB(5); "SAMPLE "; KN%(K) - RK%(K);
650   PRINT TAB(16); "IN CLASS "; K;
660   PRINT " AT ("; X0%; ","; X1%; ")"
670   ON K + 1 GOSUB 980,1050: REM plot sample
680 NEXT

690 REM == count samples of each class ==
700 DIM CT%(KN% - 1)
710 FOR I = 0 TO NS - 1
720   K = DS%(I,2)
730   CT%(K) = CT%(K) + 1
740 NEXT
750 PRINT "TOTAL SAMPLES FOR EACH CLASS:"
760 FOR I = 0 TO KN% - 1
770   PRINT CT%(I); TAB(5); "SAMPLES IN CLASS "; I
780 NEXT
790 RETURN

800 REM  == draw axes with tick marks ==
810 HPLOT 0,159 TO 279,159
820 HPLOT 0,159 TO 0,0
830 J = 0
840 FOR I = 159 TO 0 STEP -10
850   HPLOT 0,I TO 1,I
860   IF J / 5 = INT(J / 5) THEN HPLOT 0,I TO 2,I
870   IF J / 10 = INT(J / 10) THEN HPLOT 0,I TO 3,I
880   J = J + 1
890 NEXT I
900 J = 0
910 FOR I = 0 TO 279 STEP 10
920   HPLOT I,159 TO I,158
930   IF J / 5 = INT(J / 5) THEN HPLOT I,159 TO I,157
940   IF J / 10 = INT(J / 10) THEN HPLOT I,159 TO I,156
950   J = J + 1
960 NEXT I
970 RETURN

980 REM == draw + at X0, X1 ==
990 X1% = 159 - X1%
1000 IF X0% < 1 OR X0% > 270 THEN RETURN
1010 IF X1% < 1 OR X1% > 150 THEN RETURN
1020 HPLOT X0% - 1,X1% TO X0% + 1,X1%
1030 HPLOT X0%,X1% - 1 TO X0%,X1% + 1
1040 RETURN
1050 REM == draw box at X0, X1 ==
1060 X1% = 159 - X1%
1070 IF X0% < 1 OR X0% > 270 THEN RETURN
1080 IF X1% < 1 OR X1% > 150 THEN RETURN
1090 HPLOT X0% - 1,X1% - 1 TO X0% + 1,X1% - 1
1100 HPLOT X0% - 1,X1%: HPLOT X0% + 1,X1%
1110 HPLOT X0% - 1,X1% + 1 TO X0% + 1,X1% + 1
1120 RETURN

1130 REM == Box-Muller Transform ==
1140 U1 = RND(1)
1150 U2 = RND(1)
1160 R = SQR(-2 * LOG(U1))
1170 TH = 6.28318531 * U2: REM 2 * PI * U2
1180 Z0 = R * COS(TH)
1190 Z1 = R * SIN(TH)
1200 RETURN

1210 REM == save data to disk ==
1220 PRINT "SAVING DATA TO DISK... "
1230 D$ = CHR$(4)
1240 PRINT D$;"OPEN DATA"
1250 PRINT D$;"DELETE DATA"
1260 PRINT D$;"OPEN DATA"
1270 PRINT D$;"WRITE DATA"
1280 PRINT NS
1290 FOR I = 0 TO NS - 1
1300   FOR J = 0 TO 2
1310     PRINT DS%(I,J)
1320   NEXT J
1330 NEXT I
1340 PRINT D$;"CLOSE DATA"
1350 PRINT "DATA SAVED."
1360 RETURN

1370 REM == view data from disk == 
1380 D$ = CHR$(4)
1390 PRINT D$;"OPEN DATA"
1400 PRINT D$;"READ DATA"
1410 INPUT NS
1420 PRINT NS
1430 FOR I = 0 TO NS - 1
1440   FOR J = 0 TO 2
1450     INPUT V
1460     PRINT V;
1470   NEXT J
1480   PRINT
1490 NEXT I
1500 PRINT D$;"CLOSE DATA"
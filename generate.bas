10 LOMEM: 16400 : REM 16 bytes over HGR
20 HGR : HCOLOR=7
30 DEF FN H(Z) = (Z >= 0) * (Z < 280): REM X in range
40 DEF FN V(Z) = (Z >= 0) * (Z < 160): REM Y in range
50 HOME : VTAB 21
60 D$ = CHR$(4)
70 PRINT "GENERATING DATA..."
80 GOSUB 850: REM draw axes
90 GOSUB 130: REM generate samples
100 GOSUB 1240: REM save data to disk
110 PRINT D$;"RUN K-MEANS"
120 END

130 REM == Hyperparameters ==
140 KN% = 2: REM # of classes
150 DIM KN%(KN% - 1): REM # of samples for each class
160 KN%(0) = 25
170 KN%(1) = 50
180 REM -- Generators --
190 REM -- class --> mu-X0, mu-X1, sig-X0, sig-X1, rho --
200 DIM GE(KN% - 1,5)
210 REM -- CLASS 0 --
220 GE(0,0) = 100: REM mu-X0
230 GE(0,1) = 50: REM mu-X1
240 GE(0,2) = 30: REM sig-X0
250 GE(0,3) = 10: REM sig-X1
260 GE(0,4) = 0.5: REM rho
270 GE(0,5) = SQR(1 - GE(0,4) ^ 2): REM frequently used
280 REM -- CLASS 1 --
290 GE(1,0) = 200
300 GE(1,1) = 100
310 GE(1,2) = 50
320 GE(1,3) = 25
330 GE(1,4) = -0.5
340 GE(1,5) = SQR(1 - GE(1,4) ^ 2)
350 REM == End hyperparameters ==

360 NS% = 0: REM total # of samples
370 FOR I = 0 TO KN% - 1
380   NS% = NS% + KN%(I)
390 NEXT
400 REM -- data table --
410 REM -- # --> X0, X1, Y-HAT, Y --
420 DIM DS%(NS% - 1,3)
430 REM -- remaining samples count --
440 DIM RK%(KN% - 1)
450 FOR I = 0 TO KN% - 1
460   RK%(I) = KN%(I)
470 NEXT
480 DIM P%(2,1) : REM random points

490 REM == generate samples ==
500 FOR I = 0 TO NS% - 1
510   REM -- adaptive quota sampling --
520   REM -- pick class based on remaining samples --
530   P% = RND(1) * (NS% - I)
540   CS = 0: J =0
550   CS = CS + RK%(J)
560   K = J: J = J + 1
570   IF P% >= CS GOTO 550
580   RK%(J-1) = RK%(J-1) - 1
590   REM -- generate random normal Z0, Z1 --
600   GOSUB 1160
610   REM -- generate sample from Z0, Z1 --
620   REM X0 = mu-X0 + sig-X0 * Z0
630   X0% = GE(K,0) + GE(K,2) * Z0
640   REM X1 = mu-X1 + rho * sig-X1 * Z0 + sqr(1 - rho^2) * sig-X1 * Z1
650   X1% = GE(K,1) + GE(K,4) * GE(K,3) * Z0 + GE(K,5) * GE(K,3) * Z1
660   DS%(I,0) = X0%
670   DS%(I,1) = X1%
680   DS%(I,2) = K
690   PRINT I + 1; TAB(5); "SAMPLE "; KN%(K) - RK%(K);
700   PRINT TAB(16); "IN CLASS "; K;
710   PRINT " AT ("; X0%; ","; X1%; ")"
720   ON K + 1 GOSUB 1030,1090: REM plot sample
730 NEXT

740 REM == count samples of each class ==
750 DIM CT%(KN% - 1)
760 FOR I = 0 TO NS% - 1
770   K = DS%(I,2)
780   CT%(K) = CT%(K) + 1
790 NEXT
800 PRINT "TOTAL SAMPLES FOR EACH CLASS:"
810 FOR I = 0 TO KN% - 1
820   PRINT CT%(I); TAB(5); "SAMPLES IN CLASS "; I
830 NEXT
840 RETURN

850 REM  == draw axes with tick marks ==
860 HPLOT 0,159 TO 279,159
870 HPLOT 0,159 TO 0,0
880 J = 0
890 FOR I = 159 TO 0 STEP -10
900   HPLOT 0,I TO 1,I
910   IF J / 5 = INT(J / 5) THEN HPLOT 0,I TO 2,I
920   IF J / 10 = INT(J / 10) THEN HPLOT 0,I TO 3,I
930   J = J + 1
940 NEXT I
950 J = 0
960 FOR I = 0 TO 279 STEP 10
970   HPLOT I,159 TO I,158
980   IF J / 5 = INT(J / 5) THEN HPLOT I,159 TO I,157
990   IF J / 10 = INT(J / 10) THEN HPLOT I,159 TO I,156
1000   J = J + 1
1010 NEXT I
1020 RETURN

1030 REM == draw + at X0, X1 ==
1040 X1% = 159 - X1%
1050 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1060 HPLOT X0% - 1,X1% TO X0% + 1,X1%
1070 HPLOT X0%,X1% - 1 TO X0%,X1% + 1
1080 RETURN
1090 REM == draw box at X0, X1 ==
1100 X1% = 159 - X1%
1110 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1120 HPLOT X0% - 1,X1% - 1 TO X0% + 1,X1% - 1
1130 HPLOT X0% - 1,X1%: HPLOT X0% + 1,X1%
1140 HPLOT X0% - 1,X1% + 1 TO X0% + 1,X1% + 1
1150 RETURN

1160 REM == Box-Muller Transform ==
1170 U1 = 1 - RND(1)
1180 U2 = RND(1)
1190 R = SQR(-2 * LOG(U1))
1200 TH = 6.28318531 * U2: REM 2 * pi * U2
1210 Z0 = R * COS(TH)
1220 Z1 = R * SIN(TH)
1230 RETURN

1240 REM == save data to disk ==
1250 PRINT "SAVING DATA TO DISK... "
1260 PRINT D$;"OPEN DATA"
1270 PRINT D$;"DELETE DATA"
1280 PRINT D$;"OPEN DATA"
1290 PRINT D$;"WRITE DATA"
1300 PRINT NS%
1310 FOR I = 0 TO NS% - 1
1320   FOR J = 0 TO 2
1330     PRINT DS%(I,J)
1340   NEXT J
1350 NEXT I
1360 PRINT D$;"CLOSE DATA"
1370 PRINT "DATA SAVED. YAY!"
1380 RETURN

1390 REM == view data from disk (not executed) == 
1400 D$ = CHR$(4)
1410 PRINT D$;"OPEN DATA"
1420 PRINT D$;"READ DATA"
1430 INPUT NS%
1440 PRINT NS%
1450 FOR I = 0 TO NS% - 1
1460   FOR J = 0 TO 2
1470     INPUT V
1480     PRINT V;
1490   NEXT J
1500   PRINT
1510 NEXT I
1520 PRINT D$;"CLOSE DATA"
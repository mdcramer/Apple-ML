10 LOMEM: 16384 : REM top of HGR
20  HOME : VTAB 21
30  GOSUB 2420 : REM Run multiple k-means
40  END

50 REM == Hyperparameters ==
60 KN% = 2: REM # of classes
70 DIM KN%(KN% - 1): REM # of samples for each class
80 KN%(0) = 5
90 KN%(1) = 5

100 REM -- Generators --
110 REM -- class --> mu-X0, mu-X1, sig-X0, sig-X1, rho --
120 DIM GE(KN% - 1,5)
130 REM -- CLASS 0 --
140 GE(0,0) = 100: REM mu-X0
150 GE(0,1) = 50: REM mu-X1
160 GE(0,2) = 30: REM sig-X0
170 GE(0,3) = 10: REM sig-X1
180 GE(0,4) = 0.5: REM rho
190 GE(0,5) = SQR(1 - GE(0,4) ^ 2): REM frequently used
200 REM -- CLASS 1 --
210 GE(1,0) = 200
220 GE(1,1) = 100
230 GE(1,2) = 50
240 GE(1,3) = 25
250 GE(1,4) = -0.5
260 GE(1,5) = SQR(1 - GE(1,4) ^ 2)
270 REM == End hyperparameters ==

280 NS = 0: REM total # of samples
290 FOR I = 0 TO KN% - 1
300   NS = NS + KN%(I)
310 NEXT
320 REM -- data table --
330 REM -- # --> X0, X1, Y-HAT, Y --
340 DIM DS%(NS - 1,3)
350 REM -- remaining samples count --
360 DIM RK%(KN% - 1)
370 FOR I = 0 TO KN% - 1
380   RK%(I) = KN%(I)
390 NEXT
400 DIM P%(2,1) : REM random points

410 REM  == K-means data tables ==
420 REM  -- distance from each sample to each centroid --
430 DIM DI(NS - 1,KN% - 1)
440 REM  -- centroid K --> mu-XO, mu-X1, n --
450 DIM KM(KN% - 1,2)
460 REM  -- centroid K --> old mu-X0, old mu-X1 --
470 DIM KO(KN% - 1,1)
480 REM == generate samples ==
490 FOR I = 0 TO NS - 1
500   REM -- adaptive quota sampling --
510   REM -- pick class based on remaining samples --
520   P% = RND(1) * (NS - I)
530   CS = 0: J =0
540   CS = CS + RK%(J)
550   K = J: J = J + 1
560   IF P% >= CS GOTO 540
570   RK%(J-1) = RK%(J-1) - 1
580   REM -- generate random normal Z0, Z1 --
590   GOSUB 1240
600   REM -- generate sample from Z0, Z1 --
610   REM X0 = mu-X0 + sig-X0 * Z0
620   X0% = GE(K,0) + GE(K,2) * Z0
630   REM X1 = mu-X1 + rho * sig-X1 * Z0 + sqr(1 - rho^2) * sig-X1 * Z1
640   X1% = GE(K,1) + GE(K,4) * GE(K,3) * Z0 + GE(K,5) * GE(K,3) * Z1
650   DS%(I,0) = X0%
660   DS%(I,1) = X1%
670   DS%(I,2) = K
680   PRINT I + 1; TAB(5); "SAMPLE "; KN%(K) - RK%(K);
690   PRINT TAB(16); "IN CLASS "; K;
700   PRINT " AT ("; X0%; ","; X1%; ")"
710   ON K + 1 GOSUB 1090,1160: REM plot sample
720 NEXT

730 REM == count samples of each class ==
740 DIM CT%(KN% - 1)
750 FOR I = 0 TO NS - 1
760   K = DS%(I,2)
770   CT%(K) = CT%(K) + 1
780 NEXT
790 PRINT "TOTAL SAMPLES FOR EACH CLASS:"
800 FOR I = 0 TO KN% - 1
810   PRINT CT%(I); TAB(5); "SAMPLES IN CLASS "; I
820 NEXT
830 RETURN

840 REM  == wait for keystroke ==
850 PRINT "TYPE ANY KEY TO CONTINUE..."
860 POKE 49168,0 : REM clear buffer
870 IF PEEK(49152) < 128 GOTO 870
880 POKE 49168,0
890 RETURN

900 REM  == draw axes with tick marks ==
910 HGR : HCOLOR=7
920 HPLOT 0,159 TO 279,159
930 HPLOT 0,159 TO 0,0
940 J = 0
950 FOR I = 159 TO 0 STEP -10
960   HPLOT 0,I TO 1,I
970   IF J / 5 = INT(J / 5) THEN HPLOT 0,I TO 2,I
980   IF J / 10 = INT(J / 10) THEN HPLOT 0,I TO 3,I
990   J = J + 1
1000 NEXT I
1010 J = 0
1020 FOR I = 0 TO 279 STEP 10
1030   HPLOT I,159 TO I,158
1040   IF J / 5 = INT(J / 5) THEN HPLOT I,159 TO I,157
1050   IF J / 10 = INT(J / 10) THEN HPLOT I,159 TO I,156
1060   J = J + 1
1070 NEXT I
1080 RETURN

1090 REM == draw + at X0, X1 ==
1100 X1% = 159 - X1%
1110 IF X0% < 1 OR X0% > 270 THEN RETURN
1120 IF X1% < 1 OR X1% > 150 THEN RETURN
1130 HPLOT X0% - 1,X1% TO X0% + 1,X1%
1140 HPLOT X0%,X1% - 1 TO X0%,X1% + 1
1150 RETURN
1160 REM == draw box at X0, X1 ==
1170 X1% = 159 - X1%
1180 IF X0% < 1 OR X0% > 270 THEN RETURN
1190 IF X1% < 1 OR X1% > 150 THEN RETURN
1200 HPLOT X0% - 1,X1% - 1 TO X0% + 1,X1% - 1
1210 HPLOT X0% - 1,X1%: HPLOT X0% + 1,X1%
1220 HPLOT X0% - 1,X1% + 1 TO X0% + 1,X1% + 1
1230 RETURN

1240 REM == Box-Muller Transform ==
1250 U1 = RND(1)
1260 U2 = RND(1)
1270 R = SQR(-2 * LOG(U1))
1280 TH = 6.28318531 * U2: REM 2 * PI * U2
1290 Z0 = R * COS(TH)
1300 Z1 = R * SIN(TH)
1310 RETURN

1320 REM  == K-means ==
1330 PRINT "RUN K-MEANS"
1340 KI% = 0: REM iteration count
1350 REM  -- clear predictions --
1360 FOR I = 0 TO NS - 1
1370   DS%(I,3) = 0
1380 NEXT
1390 REM  -- initialize centroids --
1400 FOR I = 0 TO KN% - 1
1410   J = INT(RND(1) * NS)
1420   IF DS%(J,3) = 1 GOTO 1410
1430   KM(I,0) = DS%(J,0)
1440   KM(I,1) = DS%(J,1)
1450   DS%(J,3) = 1
1460 NEXT
1470 KI% = KI% + 1
1480 REM  -- draw lines between centroids --
1490 FOR I = 1 TO KN% - 1
1500   HPLOT KM(I-1,0), 159-KM(I-1,1) TO KM(I,0), 159-KM(I,1)
1510 NEXT
1520 GOSUB 2110: REM draw decision boundaries
1530 REM  -- compute assignments --
1540 FOR I = 0 TO NS - 1
1550   PRINT "POINT ";I;" AT ";DS%(I,0);",";DS%(I,1);" ";
1560   FOR J = 0 TO KN% - 1
1570     DI(I,J) = (DS%(I,0)-KM(J,0))^2 + (DS%(I,1)-KM(J,1))^2
1580     REM IF J >0 AND (DI(I,J) < DI(I,DS%(I,3))) THEN DS%(I,3) = J
1590   NEXT J
1600   DS%(I,3) = 0
1610   FOR J = 0 TO KN% - 1
1620    IF DI(I,J) < DI(I,DS%(I,3)) THEN DS%(I,3) = J
1630   NEXT J
1640   PRINT " -> ";DS%(I,3);" Y^=";DS%(I,2)
1650 NEXT I
1660 REM  -- compute accuracy --
1670 CT = 0
1680 FOR I = 0 TO NS - 1
1690   IF DS%(I,2) = DS%(I,3) THEN CT = CT + 1
1700 NEXT
1710 A = CT / NS
1720 IF A < 0.5 THEN A = 1 - A
1730 A = INT(A*10000+0.5)/100
1740 PRINT "ACCURACY = "; A;"%"
1750 REM  -- compute new centroids --
1760 FOR J = 0 TO KN% - 1
1770   KO(J,0) = KM(J,0)
1780   KO(J,1) = KM(J,1)
1790   KM(J,0) = 0: KM(J,1) = 0:KM(J,2) = 0
1800 NEXT
1810 FOR I = 0 TO NS - 1
1820   Y = DS%(I,3)
1830   KM(Y,0) = KM(Y,0) + DS%(I,0)
1840   KM(Y,1) = KM(Y,1) + DS%(I,1)
1850   KM(Y,2) = KM(Y,2) + 1
1860 NEXT
1870 FOR I = 0 TO KN% - 1
1880   KM(I,0) = KM(I,0) / KM(I,2)
1890   KM(I,1) = KM(I,1) / KM(I,2)
1900 NEXT
1910 REM  -- determine convergence --
1920 DI = 0
1930 FOR I = 0 TO KN% - 1
1940   DI = DI + (KM(I,0) - KO(I,0)) ^ 2 + (KM(I,1) - KO(I,1)) ^ 2
1950 NEXT
1960 IF DI > 0.01 THEN GOTO 1470: REM repeat if not converged
1970 PRINT "K-MEANS CONVERGED!"
1980 REM  -- clear graphics and redraw with decision boundaries --
1990 GOSUB 900: REM draw axes
2000 GOSUB 2040: REM draw samples
2010 GOSUB 2110: REM draw decision boundaries
2020 RETURN
2030 REM  -- draw samples --
2040 FOR I = 0 TO NS - 1
2050   X0% = DS%(I,0)
2060   X1% = DS%(I,1)
2070   K = DS%(I,2)
2080   ON K + 1 GOSUB 1090,1160
2090 NEXT
2100 RETURN
2110 REM  -- draw decision boundaries --
2120 FOR I = 1 TO KN% - 1
2130   M = 1E6
2140   IF KM(I - 1,1) - KM(I,1) <> 0 THEN M = -1 * (KM(I - 1,0) - KM(I,0)) / (KM(I - 1,1) - KM(I,1))
2150   P%(0,0) = (KM(I,0) - KM(I - 1,0)) / 2 + KM(I - 1,0)
2160   P%(0,1) = (KM(I,1) - KM(I - 1,1)) / 2 + KM(I - 1,1)
2170   GOSUB 2200
2180 NEXT
2190 RETURN
2200 REM  -- draw line from slope and point --
2210 NX = 1 : REM number of intersections
2220 IF ABS(M) > 1E5 THEN GOSUB 2360 : GOTO 2330 : REM vertical line
2230 P%(NX,1) = M * (10 - P%(0,0)) + P%(0,1)
2240 IF P%(NX,1) > 10 AND P%(NX,1) < 149 THEN P%(NX,0) = 10 : NX = NX + 1
2250 P%(NX,1) = M * (269 - P%(0,0)) + P%(0,1)
2260 IF P%(NX,1) > 10 AND P%(NX,1) < 149 THEN P%(NX,0) = 269 : NX = NX + 1
2270 IF NX = 3 THEN GOTO 2330
2280 IF M <> 0 THEN P%(NX,0) = (10 - P%(0,1)) / M + P%(0,0)
2290 IF M <> 0 AND P%(NX,0) > 10 AND P%(NX,0) < 269 THEN P%(NX,1) = 10 : NX = NX + 1
2300 IF NX = 3 THEN GOTO 2330
2310 IF M <> 0 THEN P%(NX,0) = (149 - P%(0,1)) / M + P%(0,0)
2320 IF M <> 0 AND P%(NX,0) > 10 AND P%(NX,0) < 269 THEN P%(NX,1) = 149 : NX = NX + 1
2330 REM  -- DRAW LINE --
2340 IF NX = 3 THEN HPLOT P%(1,0),159 - P%(1,1) TO P%(2,0),159 - P%(2,1)
2350 RETURN
2360 REM  -- vertical line --
2370 P%(1,0) = P%(0,0)
2380 P%(2,0) = P%(0,0)
2390 P%(1,1) = 10
2400 P%(2,1) = 269
2410 RETURN

2420 REM == Run multiple k-means ==
2430 NI = 5: REM # of iterations
2440 DIM IT(NI,1): REM store results
2450 GOSUB 900 : REM draw axes
2460 GOSUB 50 : REM generate data
2470 FOR L = 1 TO NI
2480   GOSUB 900
2490   GOSUB 2040: REM draw samples
2500   GOSUB 1320: REM run k-means
2510   IT(L,0) = A
2520   IT(L,1) = KI%
2530   PRINT "RUN "; L; ": ACC = "; A; "% IN "; KI%; " ITERS"
2540 NEXT L
2550 TEXT
2560 PRINT: PRINT "SUMMARY OF K-MEANS RUNS:"
2570 FOR L = 1 TO NI
2580  PRINT "RUN "; L; ": ACC = "; IT(L,0); "% IN "; IT(L,1); " ITERS"
2590 NEXT L
2600 RETURN
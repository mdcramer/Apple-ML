10 LOMEM: 16384 : REM top of HGR
20 HOME : VTAB 21
30 NI% = 5: REM # of iterations
40 DEF FN H(Z) = (Z >= 0) * (Z < 280): REM X in range
50 DEF FN V(Z) = (Z >= 0) * (Z < 160): REM Y in range
60 GOSUB 1680: REM Load data from disk
70 GOSUB 1080 : REM Run multiple k-means
80 END

90 REM  == K-means ==
100 PRINT "RUN K-MEANS"
110 KI% = 0: REM iteration count
120 AM = 0: REM max accuracy
130 REM  -- clear predictions --
140 FOR I = 0 TO NS% - 1
150   DS%(I,3) = 0
160 NEXT
170 REM  -- initialize centroids --
180 FOR I = 0 TO KN% - 1
190   J = INT(RND(1) * NS%)
200   IF DS%(J,3) = 1 GOTO 190
210   KM(I,0) = DS%(J,0)
220   KM(I,1) = DS%(J,1)
230   DS%(J,3) = 1
240 NEXT
250 KI% = KI% + 1: REM next iteration starts here
260 REM  -- draw lines between centroids --
270 HCOLOR = 2
280 FOR I = 1 TO KN% - 1
290   XA = KM(I - 1,0): YA = 159 -KM(I - 1,1)
300   XB = KM(I,0): YB = 159 -KM(I,1)
310   IF FN H(XA) * FN H(XB) * FN V(YA) * FN V(YB) THEN HPLOT XA, YA TO XB, YB
320 NEXT
330 GOSUB 830: REM draw decision boundaries
340 REM  -- compute assignments --
350 FOR I = 0 TO NS% - 1
360   DS%(I,3) = 0
370   PRINT "POINT ";I;" AT ";DS%(I,0);",";DS%(I,1);" ";
380   FOR J = 0 TO KN% - 1
390     DI(I,J) = (DS%(I,0)-KM(J,0))^2 + (DS%(I,1)-KM(J,1))^2
400     IF DI(I,J) < DI(I,DS%(I,3)) THEN DS%(I,3) = J
410   NEXT J
420   PRINT " -> ";DS%(I,3);" Y^=";DS%(I,2)
430 NEXT I
440 REM  -- compute accuracy --
450 CT = 0
460 FOR I = 0 TO NS% - 1
470   IF DS%(I,2) = DS%(I,3) THEN CT = CT + 1
480 NEXT
490 A = CT / NS%
500 IF A < 0.5 THEN A = 1 - A
510 A = INT(A*10000+0.5)/100
520 IF A > AM THEN AM = A
530 PRINT "ACCURACY = "; A;"%"
540 REM  -- compute new centroids --
550 FOR J = 0 TO KN% - 1
560   KO(J,0) = KM(J,0)
570   KO(J,1) = KM(J,1)
580   KM(J,0) = 0: KM(J,1) = 0:KM(J,2) = 0
590 NEXT
600 FOR I = 0 TO NS% - 1
610   Y = DS%(I,3)
620   KM(Y,0) = KM(Y,0) + DS%(I,0)
630   KM(Y,1) = KM(Y,1) + DS%(I,1)
640   KM(Y,2) = KM(Y,2) + 1
650 NEXT
660 FOR I = 0 TO KN% - 1
670   IF KM(I,2) = 0 THEN KM(I,0) = KO(I,0): KM(I,1) = KO(I,1): GOTO 700
680   KM(I,0) = KM(I,0) / KM(I,2)
690   KM(I,1) = KM(I,1) / KM(I,2)
700 NEXT
710 REM  -- determine convergence --
720 DI = 0
730 FOR I = 0 TO KN% - 1
740   DI = DI + (KM(I,0) - KO(I,0)) ^ 2 + (KM(I,1) - KO(I,1)) ^ 2
750 NEXT
760 IF DI > 0.01 THEN GOTO 250: REM repeat if not converged
770 PRINT "K-MEANS CONVERGED!"
780 REM  -- clear graphics and redraw with decision boundaries --
790 GOSUB 1310: REM draw axes
800 GOSUB 1500: REM draw samples
810 GOSUB 830: REM draw decision boundaries
820 RETURN

830 REM  -- draw decision boundaries --
840 HCOLOR = 7
850 FOR I = 1 TO KN% - 1
860   M = 1E6
870   IF KM(I - 1,1) - KM(I,1) <> 0 THEN M = -1 * (KM(I - 1,0) - KM(I,0)) / (KM(I - 1,1) - KM(I,1))
880   P(0,0) = (KM(I,0) - KM(I - 1,0)) / 2 + KM(I - 1,0)
890   P(0,1) = (KM(I,1) - KM(I - 1,1)) / 2 + KM(I - 1,1)
900   GOSUB 930
910 NEXT
920 RETURN
930 REM  -- draw line from slope and point --
940 NX = 1 : REM number of intersections
950 P(NX,1) = M * (10 - P(0,0)) + P(0,1)
960 IF FN V(P(NX,1)-10) * FN V(P(NX,1)+10) THEN P(NX,0) = 10 : NX = NX + 1
970 P(NX,1) = M * (269 - P(0,0)) + P(0,1)
980 IF FN V(P(NX,1)-10) * FN V(P(NX,1)+10) THEN P(NX,0) = 269 : NX = NX + 1
990 IF NX = 3 THEN GOTO 1050
1000 IF M <> 0 THEN P(NX,0) = (10 - P(0,1)) / M + P(0,0)
1010 IF M <> 0 ANDFN H(P(NX,0)-10) * FN H(P(NX,0)+10) THEN P(NX,1) = 10 : NX = NX + 1
1020 IF NX = 3 THEN GOTO 1050
1030 IF M <> 0 THEN P(NX,0) = (149 - P(0,1)) / M + P(0,0)
1040 IF M <> 0 AND FN H(P(NX,0)-10) * FN H(P(NX,0)+10) THEN P(NX,1) = 149 : NX = NX + 1
1050 REM  -- DRAW LINE --
1060 IF NX = 3 THEN HPLOT P(1,0),159 - P(1,1) TO P(2,0),159 - P(2,1)
1070 RETURN

1080 REM == Run multiple k-means ==
1090 DIM DI(NS% - 1,KN% - 1): REM distance from each sample to each centroid
1100 DIM KM(KN% - 1,2): REM centroid K --> mu-XO, mu-X1, n
1110 DIM KO(KN% - 1,1): REM centroid K --> old mu-X0, old mu-X1
1120 DIM IT(NI%,2): REM store results run --> acc, iters, max-acc
1130 DIM P(2,1) : REM 3 random points for scratch work

1140 FOR L = 1 TO NI%
1150   GOSUB 1310: REM draw axes
1160   GOSUB 1500: REM draw samples
1170   GOSUB 90: REM run k-means
1180   IT(L,0) = A
1190   IT(L,1) = KI%
1200   IT(L,2) = AM
1210   PRINT "RUN "; L; ": ACC = "; A; "% (MAX: "; AM; "%)"; CHR$(13); " IN "; KI%; " ITERS"
1220   FOR I = 1 TO 3000: NEXT I: REM pause
1230 NEXT L

1240 TEXT: PRINT CHR$(13); "=SUMMARY OF K-MEANS RUNS="
1250 PRINT "RUN ACC     MAX     ITERS"
1260 PRINT "-------------------------"
1270 FOR L = 1 TO NI%
1280  PRINT L; TAB(5); IT(L,0); "%"; TAB(13); IT(L,2); "%"; TAB(21); IT(L,1)
1290 NEXT
1300 RETURN

1310 REM  == draw axes with tick marks ==
1320 HGR : HCOLOR=7
1330 HPLOT 0,159 TO 279,159
1340 HPLOT 0,159 TO 0,0
1350 J = 0
1360 FOR I = 159 TO 0 STEP -10
1370   HPLOT 0,I TO 1,I
1380   IF J / 5 = INT(J / 5) THEN HPLOT 0,I TO 2,I
1390   IF J / 10 = INT(J / 10) THEN HPLOT 0,I TO 3,I
1400   J = J + 1
1410 NEXT I
1420 J = 0
1430 FOR I = 0 TO 279 STEP 10
1440   HPLOT I,159 TO I,158
1450   IF J / 5 = INT(J / 5) THEN HPLOT I,159 TO I,157
1460   IF J / 10 = INT(J / 10) THEN HPLOT I,159 TO I,156
1470   J = J + 1
1480 NEXT I
1490 RETURN

1500 REM  == draw samples ==
1510 FOR I = 0 TO NS% - 1
1520   X0% = DS%(I,0)
1530   X1% = 159 - DS%(I,1)
1540   ON DS%(I,2) + 1 GOSUB 1570,1620
1550 NEXT
1560 RETURN
1570 REM -- draw + at X0, X1 --
1580 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1590 HPLOT X0% - 1,X1% TO X0% + 1,X1%
1600 HPLOT X0%,X1% - 1 TO X0%,X1% + 1
1610 RETURN
1620 REM -- draw box at X0, X1 --
1630 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1640 HPLOT X0% - 1,X1% - 1 TO X0% + 1,X1% - 1
1650 HPLOT X0% - 1,X1%: HPLOT X0% + 1,X1%
1660 HPLOT X0% - 1,X1% + 1 TO X0% + 1,X1% + 1
1670 RETURN

1680 REM == Load data from disk ==
1690 PRINT "LOADING DATA FROM DISK... "
1700 D$ = CHR$(4)
1710 KN% = 0: REM find # of classes in data
1720 ONERR GOTO 1930: REM no data
1730 PRINT D$;"OPEN DATA"
1740 PRINT D$;"READ DATA"
1750 GOSUB 1310: REM draw axes
1760 INPUT NS%
1770 PRINT NS%; " TOTAL SAMPLES IN DATA..."
1780 REM -- # --> X0, X1, Y-HAT, Y --
1790 DIM DS%(NS% - 1,3): REM data table
1800 FOR I = 0 TO NS% - 1
1810   FOR J = 0 TO 2
1820     INPUT DS%(I,J)
1830   NEXT J
1840   IF DS%(I,2) > KN% THEN KN% = DS%(I,2)
1850   X0% = DS%(I,0): X1% = 159 - DS%(I,1)
1860   ON DS%(I,2) + 1 GOSUB 1570,1620: REM draw sample
1870 NEXT I
1880 KN% = KN% + 1: REM adjust for 0-indexing
1890 PRINT D$;"CLOSE DATA"
1900 PRINT "DATA LOADED FROM DISK."
1910 POKE 216,0: REM disable ONERR
1920 RETURN

1930 PRINT D$;"RUN GENERATE"
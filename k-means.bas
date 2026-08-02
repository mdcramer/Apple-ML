10 LOMEM: 16400 : REM 16 bytes over HGR
20 HOME : VTAB 21
30 PRINT 8192 - PEEK(175) - 256 * PEEK(176); " BYTES FREE FOR CODE"
40 NI% = 10
50 PRINT NI%; " RUNS"
60 DEF FN H(Z) = (Z >= 0) * (Z < 280): REM X in range
70 DEF FN V(Z) = (Z >= 0) * (Z < 160): REM Y in range
80 GOSUB 1870: REM Load data from disk
90 GOSUB 1200 : REM Run multiple k-means
100 END

110 REM  == k-means ==
120 PRINT "RUN K-MEANS"
130 KI% = 0: REM iteration count
140 AM = 0: REM max accuracy
150 REM  -- clear predictions --
160 FOR I = 0 TO NS% - 1
170   DS%(I,3) = 0
180 NEXT

190 REM  -- initialize centroids --
200 FOR I = 0 TO KN%
210   IF I > 0 AND IT(L,3) = 1 THEN GOTO 250: REM k++ init
220   K = INT(RND(1) * NS%)
230   IF DS%(K,3) = 1 GOTO 220
240   GOTO 340
250   FOR J = 0 TO NS% - 1
260     DI(J,0) = (DS%(J,0)-KM(0,0))^2 + (DS%(J,1)-KM(0,1))^2
270     IF J > 0 THEN DI(J,0) = DI(J,0) + DI(J - 1,0)
280   NEXT J
290   J = RND(1) * DI(NS% - 1, 0)
300   FOR K = 0 TO NS% - 1
310     IF DI(K,0) > J THEN GOTO 340
320   NEXT K
330   K = NS% - 1
340   KM(I,0) = DS%(K,0)
350   KM(I,1) = DS%(K,1)
360   DS%(K,3) = 1
370 NEXT I
380 KI% = KI% + 1: REM next iteration starts here
390 REM  -- draw lines between centroids --
400 HCOLOR = 2
410 FOR I = 1 TO KN%
420   XA = KM(I - 1,0): YA = 159 -KM(I - 1,1)
430   XB = KM(I,0): YB = 159 -KM(I,1)
440   IF FN H(XA) * FN H(XB) * FN V(YA) * FN V(YB) THEN HPLOT XA, YA TO XB, YB
450 NEXT
460 GOSUB 960: REM draw decision boundaries

470 REM  -- compute assignments --
480 FOR I = 0 TO NS% - 1
490   DS%(I,3) = 0
500   PRINT "POINT ";I;" AT ";DS%(I,0);",";DS%(I,1);" ";
510   FOR J = 0 TO KN%
520     DI(I,J) = (DS%(I,0)-KM(J,0))^2 + (DS%(I,1)-KM(J,1))^2
530     IF DI(I,J) < DI(I,DS%(I,3)) THEN DS%(I,3) = J
540   NEXT J
550   PRINT " -> ";DS%(I,3);" Y^=";DS%(I,2)
560 NEXT I
570 REM  -- compute accuracy --
580 CT = 0
590 FOR I = 0 TO NS% - 1
600   IF DS%(I,2) = DS%(I,3) THEN CT = CT + 1
610 NEXT
620 A = CT / NS%
630 IF A < 0.5 THEN A = 1 - A
640 A = INT(A*10000+0.5)/100
650 IF A > AM THEN AM = A
660 PRINT "ACCURACY = "; A;"%"

670 REM  -- update centroids --
680 FOR J = 0 TO KN%
690   KO(J,0) = KM(J,0)
700   KO(J,1) = KM(J,1)
710   KM(J,0) = 0: KM(J,1) = 0:KM(J,2) = 0
720 NEXT
730 FOR I = 0 TO NS% - 1
740   Y = DS%(I,3)
750   KM(Y,0) = KM(Y,0) + DS%(I,0)
760   KM(Y,1) = KM(Y,1) + DS%(I,1)
770   KM(Y,2) = KM(Y,2) + 1
780 NEXT
790 FOR I = 0 TO KN%
800   IF KM(I,2) = 0 THEN KM(I,0) = KO(I,0): KM(I,1) = KO(I,1): GOTO 830
810   KM(I,0) = KM(I,0) / KM(I,2)
820   KM(I,1) = KM(I,1) / KM(I,2)
830 NEXT

840 REM  -- determine convergence --
850 DI = 0
860 FOR I = 0 TO KN%
870   DI = DI + (KM(I,0) - KO(I,0)) ^ 2 + (KM(I,1) - KO(I,1)) ^ 2
880 NEXT
890 IF DI > 0.01 THEN GOTO 380: REM repeat if not converged
900 PRINT "K-MEANS CONVERGED!"
910 REM  -- clear graphics and redraw with decision boundaries --
920 GOSUB 1500: REM draw axes
930 GOSUB 1690: REM draw samples
940 GOSUB 960: REM draw decision boundaries
950 RETURN

960 REM  -- draw decision boundaries --
970 HCOLOR = 7
980 FOR I = 1 TO KN%
990   M = 1E6: REM slope
1000   IF KM(I - 1,1) <> KM(I,1) THEN M = (KM(I,0) - KM(I - 1,0)) / (KM(I - 1,1) - KM(I,1))
1010   P(0,0) = (KM(I,0) - KM(I - 1,0)) / 2 + KM(I - 1,0)
1020   P(0,1) = (KM(I,1) - KM(I - 1,1)) / 2 + KM(I - 1,1)
1030   GOSUB 1060
1040 NEXT
1050 RETURN
1060 REM  -- draw line from slope and point --
1070 NX = 1 : REM # of intersections
1080 P(NX,1) = M * (10 - P(0,0)) + P(0,1)
1090 IF FN V(P(NX,1)-10) * FN V(P(NX,1)+10) THEN P(NX,0) = 10 : NX = NX + 1
1100 P(NX,1) = M * (269 - P(0,0)) + P(0,1)
1110 IF FN V(P(NX,1)-10) * FN V(P(NX,1)+10) THEN P(NX,0) = 269 : NX = NX + 1
1120 IF NX = 3 THEN GOTO 1180
1130 IF M <> 0 THEN P(NX,0) = (10 - P(0,1)) / M + P(0,0)
1140 IF M <> 0 ANDFN H(P(NX,0)-10) * FN H(P(NX,0)+10) THEN P(NX,1) = 10 : NX = NX + 1
1150 IF NX = 3 THEN GOTO 1180
1160 IF M <> 0 THEN P(NX,0) = (149 - P(0,1)) / M + P(0,0)
1170 IF M <> 0 AND FN H(P(NX,0)-10) * FN H(P(NX,0)+10) THEN P(NX,1) = 149 : NX = NX + 1
1180 IF NX = 3 THEN HPLOT P(1,0),159 - P(1,1) TO P(2,0),159 - P(2,1)
1190 RETURN

1200 REM == Run multiple k-means ==
1210 DIM DI(NS% - 1,KN%): REM distance from each sample to each centroid
1220 DIM KM(KN%,2): REM centroid K --> mu-XO, mu-X1, n
1230 DIM KO(KN%,1): REM centroid K --> old mu-X0, old mu-X1
1240 DIM IT(NI%,3): REM store results run --> acc, iters, max-acc, k++
1250 DIM P(2,1) : REM 3 random points for scratch work

1260 FOR L = 1 TO NI%
1270   GOSUB 1500: REM draw axes
1280   GOSUB 1690: REM draw samples
1290   IT(L,3) = 0: IF L > (NI% / 2) THEN IT(L,3) = 1
1300   GOSUB 110: REM run k-means
1310   IT(L,0) = A
1320   IT(L,1) = KI%
1330   IT(L,2) = AM
1340   PRINT "RUN "; L; ": ACC = "; A; "% (MAX: "; AM; "%)"; CHR$(13); "-> IN "; KI%; " ITERS"
1350   FOR I = 1 TO 3000: NEXT I: REM pause
1360 NEXT L

1370 TEXT: PRINT CHR$(13); "-SUMMARY OF K-MEANS RUNS-"
1380 PRINT "RUN K++ ACC     MAX     ITERS"
1390 PRINT "-----------------------------"
1400 NP = 0: TP = 0: NN = 0: TN = 0
1410 FOR L = 1 TO NI%
1420   IF IT(L,3) = 0 THEN NP = NP + 1: TP = TP + IT(L,1)
1430   IF IT(L,3) = 1 THEN NN = NN + 1: TN = TN + IT(L,1)
1440   PRINT L; TAB(5); IT(L,3); TAB(9); IT(L,0); "%"; TAB(17); IT(L,2); "%"; TAB(25); IT(L,1)
1450 NEXT
1460 PRINT
1470 IF NP > 0 THEN PRINT "AVG ITERS FOR RAND INIT = "; TP / NP
1480 IF NN > 0 THEN PRINT "AVG ITERS FOR K++  INIT = "; TN / NN
1490 RETURN

1500 REM  == draw axes with tick marks ==
1510 HGR : HCOLOR=7
1520 HPLOT 0,159 TO 279,159
1530 HPLOT 0,159 TO 0,0
1540 J = 0
1550 FOR I = 159 TO 0 STEP -10
1560   HPLOT 0,I TO 1,I
1570   IF J / 5 = INT(J / 5) THEN HPLOT 0,I TO 2,I
1580   IF J / 10 = INT(J / 10) THEN HPLOT 0,I TO 3,I
1590   J = J + 1
1600 NEXT I
1610 J = 0
1620 FOR I = 0 TO 279 STEP 10
1630   HPLOT I,159 TO I,158
1640   IF J / 5 = INT(J / 5) THEN HPLOT I,159 TO I,157
1650   IF J / 10 = INT(J / 10) THEN HPLOT I,159 TO I,156
1660   J = J + 1
1670 NEXT I
1680 RETURN

1690 REM  == draw samples ==
1700 FOR I = 0 TO NS% - 1
1710   X0% = DS%(I,0)
1720   X1% = 159 - DS%(I,1)
1730   ON DS%(I,2) + 1 GOSUB 1760,1810
1740 NEXT
1750 RETURN
1760 REM -- draw + at X0, X1 --
1770 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1780 HPLOT X0% - 1,X1% TO X0% + 1,X1%
1790 HPLOT X0%,X1% - 1 TO X0%,X1% + 1
1800 RETURN
1810 REM -- draw box at X0, X1 --
1820 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1830 HPLOT X0% - 1,X1% - 1 TO X0% + 1,X1% - 1
1840 HPLOT X0% - 1,X1%: HPLOT X0% + 1,X1%
1850 HPLOT X0% - 1,X1% + 1 TO X0% + 1,X1% + 1
1860 RETURN

1870 REM == Load data from disk ==
1880 PRINT "LOADING DATA FROM DISK... "
1890 D$ = CHR$(4)
1900 KN% = 0: REM find # of classes (0 indexed)
1910 ONERR GOTO 2110: REM no data
1920 PRINT D$;"OPEN DATA"
1930 PRINT D$;"READ DATA"
1940 GOSUB 1500: REM draw axes
1950 INPUT NS%
1960 PRINT NS%; " TOTAL SAMPLES IN DATA..."
1970 REM -- # --> X0, X1, Y-HAT, Y --
1980 DIM DS%(NS% - 1,3): REM data table
1990 FOR I = 0 TO NS% - 1
2000   FOR J = 0 TO 2
2010     INPUT DS%(I,J)
2020   NEXT J
2030   IF DS%(I,2) > KN% THEN KN% = DS%(I,2)
2040   X0% = DS%(I,0): X1% = 159 - DS%(I,1)
2050   ON DS%(I,2) + 1 GOSUB 1760,1810: REM plot sample
2060 NEXT I
2070 PRINT D$;"CLOSE DATA"
2080 PRINT "DATA LOADED: "; CHR$(13); "-> " FRE(0); " BYTES FREE FOR VARIABLES"
2090 POKE 216,0: REM disable ONERR
2100 RETURN

2110 PRINT D$;"RUN GENERATE"
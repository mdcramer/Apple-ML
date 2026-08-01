10 LOMEM: 16400 : REM 16 bytes over HGR
20 HOME : VTAB 21
30 PRINT 8192 - PEEK(175) - 256 * PEEK(176); " BYTES FREE FOR PROGRAM"
40 NI% = 5
50 PRINT NI%; " RUNS"
60 DEF FN H(Z) = (Z >= 0) * (Z < 280): REM X in range
70 DEF FN V(Z) = (Z >= 0) * (Z < 160): REM Y in range
80 GOSUB 1690: REM Load data from disk
90 GOSUB 1090 : REM Run multiple k-means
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
210   J = INT(RND(1) * NS%)
220   IF DS%(J,3) = 1 GOTO 210
230   KM(I,0) = DS%(J,0)
240   KM(I,1) = DS%(J,1)
250   DS%(J,3) = 1
260 NEXT
270 KI% = KI% + 1: REM next iteration starts here
280 REM  -- draw lines between centroids --
290 HCOLOR = 2
300 FOR I = 1 TO KN%
310   XA = KM(I - 1,0): YA = 159 -KM(I - 1,1)
320   XB = KM(I,0): YB = 159 -KM(I,1)
330   IF FN H(XA) * FN H(XB) * FN V(YA) * FN V(YB) THEN HPLOT XA, YA TO XB, YB
340 NEXT
350 GOSUB 850: REM draw decision boundaries

360 REM  -- compute assignments --
370 FOR I = 0 TO NS% - 1
380   DS%(I,3) = 0
390   PRINT "POINT ";I;" AT ";DS%(I,0);",";DS%(I,1);" ";
400   FOR J = 0 TO KN%
410     DI(I,J) = (DS%(I,0)-KM(J,0))^2 + (DS%(I,1)-KM(J,1))^2
420     IF DI(I,J) < DI(I,DS%(I,3)) THEN DS%(I,3) = J
430   NEXT J
440   PRINT " -> ";DS%(I,3);" Y^=";DS%(I,2)
450 NEXT I
460 REM  -- compute accuracy --
470 CT = 0
480 FOR I = 0 TO NS% - 1
490   IF DS%(I,2) = DS%(I,3) THEN CT = CT + 1
500 NEXT
510 A = CT / NS%
520 IF A < 0.5 THEN A = 1 - A
530 A = INT(A*10000+0.5)/100
540 IF A > AM THEN AM = A
550 PRINT "ACCURACY = "; A;"%"

560 REM  -- update centroids --
570 FOR J = 0 TO KN%
580   KO(J,0) = KM(J,0)
590   KO(J,1) = KM(J,1)
600   KM(J,0) = 0: KM(J,1) = 0:KM(J,2) = 0
610 NEXT
620 FOR I = 0 TO NS% - 1
630   Y = DS%(I,3)
640   KM(Y,0) = KM(Y,0) + DS%(I,0)
650   KM(Y,1) = KM(Y,1) + DS%(I,1)
660   KM(Y,2) = KM(Y,2) + 1
670 NEXT
680 FOR I = 0 TO KN%
690   IF KM(I,2) = 0 THEN KM(I,0) = KO(I,0): KM(I,1) = KO(I,1): GOTO 720
700   KM(I,0) = KM(I,0) / KM(I,2)
710   KM(I,1) = KM(I,1) / KM(I,2)
720 NEXT

730 REM  -- determine convergence --
740 DI = 0
750 FOR I = 0 TO KN%
760   DI = DI + (KM(I,0) - KO(I,0)) ^ 2 + (KM(I,1) - KO(I,1)) ^ 2
770 NEXT
780 IF DI > 0.01 THEN GOTO 270: REM repeat if not converged
790 PRINT "K-MEANS CONVERGED!"
800 REM  -- clear graphics and redraw with decision boundaries --
810 GOSUB 1320: REM draw axes
820 GOSUB 1510: REM draw samples
830 GOSUB 850: REM draw decision boundaries
840 RETURN

850 REM  -- draw decision boundaries --
860 HCOLOR = 7
870 FOR I = 1 TO KN%
880   M = 1E6: REM slope
890   IF KM(I - 1,1) <> KM(I,1) THEN M = (KM(I,0) - KM(I - 1,0)) / (KM(I - 1,1) - KM(I,1))
900   P(0,0) = (KM(I,0) - KM(I - 1,0)) / 2 + KM(I - 1,0)
910   P(0,1) = (KM(I,1) - KM(I - 1,1)) / 2 + KM(I - 1,1)
920   GOSUB 950
930 NEXT
940 RETURN
950 REM  -- draw line from slope and point --
960 NX = 1 : REM # of intersections
970 P(NX,1) = M * (10 - P(0,0)) + P(0,1)
980 IF FN V(P(NX,1)-10) * FN V(P(NX,1)+10) THEN P(NX,0) = 10 : NX = NX + 1
990 P(NX,1) = M * (269 - P(0,0)) + P(0,1)
1000 IF FN V(P(NX,1)-10) * FN V(P(NX,1)+10) THEN P(NX,0) = 269 : NX = NX + 1
1010 IF NX = 3 THEN GOTO 1070
1020 IF M <> 0 THEN P(NX,0) = (10 - P(0,1)) / M + P(0,0)
1030 IF M <> 0 ANDFN H(P(NX,0)-10) * FN H(P(NX,0)+10) THEN P(NX,1) = 10 : NX = NX + 1
1040 IF NX = 3 THEN GOTO 1070
1050 IF M <> 0 THEN P(NX,0) = (149 - P(0,1)) / M + P(0,0)
1060 IF M <> 0 AND FN H(P(NX,0)-10) * FN H(P(NX,0)+10) THEN P(NX,1) = 149 : NX = NX + 1
1070 IF NX = 3 THEN HPLOT P(1,0),159 - P(1,1) TO P(2,0),159 - P(2,1)
1080 RETURN

1090 REM == Run multiple k-means ==
1100 DIM DI(NS% - 1,KN%): REM distance from each sample to each centroid
1110 DIM KM(KN%,2): REM centroid K --> mu-XO, mu-X1, n
1120 DIM KO(KN%,1): REM centroid K --> old mu-X0, old mu-X1
1130 DIM IT(NI%,2): REM store results run --> acc, iters, max-acc
1140 DIM P(2,1) : REM 3 random points for scratch work

1150 FOR L = 1 TO NI%
1160   GOSUB 1320: REM draw axes
1170   GOSUB 1510: REM draw samples
1180   GOSUB 110: REM run k-means
1190   IT(L,0) = A
1200   IT(L,1) = KI%
1210   IT(L,2) = AM
1220   PRINT "RUN "; L; ": ACC = "; A; "% (MAX: "; AM; "%)"; CHR$(13); "-> IN "; KI%; " ITERS"
1230   FOR I = 1 TO 3000: NEXT I: REM pause
1240 NEXT L

1250 TEXT: PRINT CHR$(13); "-SUMMARY OF K-MEANS RUNS-"
1260 PRINT "RUN ACC     MAX     ITERS"
1270 PRINT "-------------------------"
1280 FOR L = 1 TO NI%
1290  PRINT L; TAB(5); IT(L,0); "%"; TAB(13); IT(L,2); "%"; TAB(21); IT(L,1)
1300 NEXT
1310 RETURN

1320 REM  == draw axes with tick marks ==
1330 HGR : HCOLOR=7
1340 HPLOT 0,159 TO 279,159
1350 HPLOT 0,159 TO 0,0
1360 J = 0
1370 FOR I = 159 TO 0 STEP -10
1380   HPLOT 0,I TO 1,I
1390   IF J / 5 = INT(J / 5) THEN HPLOT 0,I TO 2,I
1400   IF J / 10 = INT(J / 10) THEN HPLOT 0,I TO 3,I
1410   J = J + 1
1420 NEXT I
1430 J = 0
1440 FOR I = 0 TO 279 STEP 10
1450   HPLOT I,159 TO I,158
1460   IF J / 5 = INT(J / 5) THEN HPLOT I,159 TO I,157
1470   IF J / 10 = INT(J / 10) THEN HPLOT I,159 TO I,156
1480   J = J + 1
1490 NEXT I
1500 RETURN

1510 REM  == draw samples ==
1520 FOR I = 0 TO NS% - 1
1530   X0% = DS%(I,0)
1540   X1% = 159 - DS%(I,1)
1550   ON DS%(I,2) + 1 GOSUB 1580,1630
1560 NEXT
1570 RETURN
1580 REM -- draw + at X0, X1 --
1590 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1600 HPLOT X0% - 1,X1% TO X0% + 1,X1%
1610 HPLOT X0%,X1% - 1 TO X0%,X1% + 1
1620 RETURN
1630 REM -- draw box at X0, X1 --
1640 IF FN H(X0% - 1) * FN H(X0% + 1) * FN V(X1% - 1) * FN V(X1% + 1) = 0 THEN RETURN
1650 HPLOT X0% - 1,X1% - 1 TO X0% + 1,X1% - 1
1660 HPLOT X0% - 1,X1%: HPLOT X0% + 1,X1%
1670 HPLOT X0% - 1,X1% + 1 TO X0% + 1,X1% + 1
1680 RETURN

1690 REM == Load data from disk ==
1700 PRINT "LOADING DATA FROM DISK... "
1710 D$ = CHR$(4)
1720 KN% = 0: REM find # of classes (0 indexed)
1730 ONERR GOTO 1930: REM no data
1740 PRINT D$;"OPEN DATA"
1750 PRINT D$;"READ DATA"
1760 GOSUB 1320: REM draw axes
1770 INPUT NS%
1780 PRINT NS%; " TOTAL SAMPLES IN DATA..."
1790 REM -- # --> X0, X1, Y-HAT, Y --
1800 DIM DS%(NS% - 1,3): REM data table
1810 FOR I = 0 TO NS% - 1
1820   FOR J = 0 TO 2
1830     INPUT DS%(I,J)
1840   NEXT J
1850   IF DS%(I,2) > KN% THEN KN% = DS%(I,2)
1860   X0% = DS%(I,0): X1% = 159 - DS%(I,1)
1870   ON DS%(I,2) + 1 GOSUB 1580,1630: REM plot sample
1880 NEXT I
1890 PRINT D$;"CLOSE DATA"
1900 PRINT "DATA LOADED: "; CHR$(13); "-> " FRE(0); " BYTES FREE FOR VARIABLES"
1910 POKE 216,0: REM disable ONERR
1920 RETURN

1930 PRINT D$;"RUN GENERATE"
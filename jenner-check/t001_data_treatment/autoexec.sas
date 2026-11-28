/* cap input rows for the captured run */
options obs=100;
/* stand-in for the author's D:\PROJECTS\DATA library */
libname DIR "." ;
data DIR.SAMPLE_CUSTOMERS;
  input ID AGE INCOME VISITS SCORE;
  datalines;
1 25 40000 3 .
2 31 52000 5 .
3 47 . 2 .
4 52 78000 8 .
5 38 61000 4 .
6 29 45000 . .
7 61 90000 9 .
8 44 58000 6 .
9 35 . 1 .
10 50 72000 7 .
11 27 39000 2 .
12 33 55000 5 .
13 41 63000 4 .
14 58 85000 8 .
15 36 . 3 .
16 45 67000 6 .
17 30 48000 2 .
18 55 80000 7 .
19 39 59000 5 .
20 48 70000 6 .
;
run;

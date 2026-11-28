/* cap input rows for the captured run */
options obs=100;
/* stand-in for the author's D:\PROJECTS\DATA library */
libname DIR ".";
/* small deterministic SAMPLE_SPEND table: 6 customers x 10 purchases */
data DIR.SAMPLE_SPEND;
  length SPEND_TYPE $1;
  do ID = 1 to 6;
    do k = 1 to 10;
      SPEND_DAY = 365 - k*34 + ID;
      SPEND_TYPE = substr("GSO", mod(ID + k, 3) + 1, 1);
      SPEND = 10 + mod(ID * k * 7, 50);
      output;
    end;
  end;
  drop k;
run;

/* cap input rows for the captured run */
options obs=100;
/* stand-in for the author's KATE library */
libname KATE ".";
/* small deterministic KATE.INSURANCE table (same columns as the merged freq+sev data) */
data KATE.Insurance;
  length Brand $26 Gas $7 Region $18 Power $2;
  do PolicyID = 1 to 100;
    ClaimNb = (mod(PolicyID, 4) = 0) + (mod(PolicyID, 19) = 0);
    Exposure = 0.25 + mod(PolicyID * 7, 75) / 100;
    Power = substr("defgh", mod(PolicyID, 5) + 1, 1);
    CarAge = mod(PolicyID * 3, 12) + 1;
    DriverAge = 20 + 8 * mod(PolicyID * 3, 8);
    Brand = scan("Renault, Nissan or Citroen|Volkswagen, Audi, Skoda or Seat|Opel, General Motors or Ford|Fiat|Japanese (except Nissan) or Korean", mod(PolicyID * 3, 5) + 1, "|");
    if mod(PolicyID, 3) = 0 then Gas = "Diesel"; else Gas = "Regular";
    Region = scan("Centre|Ile-de-France|Bretagne|Pays-de-la-Loire", mod(PolicyID, 4) + 1, "|");
    Density = 50 + 400 * mod(PolicyID, 6);
    if ClaimNb > 0 then Severity = 500 + mod(PolicyID * 131, 4000); else Severity = 0;
    output;
  end;
run;
/* stand-in for KATE.INS_TOTAL: KATE.INSURANCE plus the age-band columns */
data KATE.Ins_Total;
  set KATE.Insurance;
  length Age_group $15 CarAge_group $15;
  if DriverAge <= 20 then Age_group = "< 20";
  else if DriverAge <= 30 then Age_group = "21-30";
  else if DriverAge <= 40 then Age_group = "31-40";
  else if DriverAge <= 50 then Age_group = "41-50";
  else if DriverAge <= 60 then Age_group = "51-60";
  else if DriverAge <= 70 then Age_group = "61-70";
  else Age_group = "70 > ";
  if CarAge <= 5 then CarAge_group = "0-5";
  else if CarAge <= 10 then CarAge_group = "6-10";
  else if CarAge <= 15 then CarAge_group = "11-15";
  else if CarAge <= 20 then CarAge_group = "16-20";
  else if CarAge <= 25 then CarAge_group = "21-25";
  else CarAge_group = "25 > ";
run;

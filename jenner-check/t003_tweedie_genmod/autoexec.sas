/* cap input rows for the captured run */
options obs=100;
/* small TRAINING / TESTING tables (seeded) with the columns the model reads */
data training testing;
  length Brand $1 Gas $7 Region $9;
  call streaminit(2468);
  do i = 1 to 100;
    Power = 4 + floor(rand("uniform") * 4);
    Car_Age = floor(rand("uniform") * 3);
    Driver_age = floor(rand("uniform") * 3);
    Brand = substr("ABC", 1 + floor(rand("uniform") * 3), 1);
    if rand("uniform") < 0.5 then Gas = "Diesel"; else Gas = "Regular";
    Region = scan("Centre|Bretagne|Paris", 1 + floor(rand("uniform") * 3), "|");
    Dens = floor(rand("uniform") * 3);
    exposure = 0.3 + rand("uniform") * 0.7;
    if rand("uniform") < 0.6 then severity = 0; else severity = round(300 + rand("uniform") * 2500 + 80 * Car_Age);
    if mod(i, 5) = 0 then output testing; else output training;
  end;
  drop i;
run;

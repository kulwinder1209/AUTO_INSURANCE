data Kate.Ins;
set  Kate.Ins_Total;
if ClaimNb = 0 then Status= 'NoClaims';
else Status= 'Claim';
run;
PROC FREQ DATA=Kate.Ins;
 TABLE  CarAge_group * Status/chisq norow nocol nopercent;
 
RUN;

PROC FREQ DATA=Kate.Ins;
 TABLE  Age_group * brand/chisq norow nocol nopercent;
RUN;
PROC FREQ DATA=Kate.Ins;
 TABLE  Region * brand/chisq norow nocol nopercent;
RUN;

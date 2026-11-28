data Kate.Ins;
set  Kate.Ins_Total;
if ClaimNb = 0 then Status= 'NoClaims';
else Status= 'Claim';
run;
DATA Kate.Ins1;
 SET Kate.Ins;
 Frequency = ClaimNb/ exposure;
 PureClaim = Severity/Exposure;
RUN;
data KATE.Ins(drop=PolicyID); *droping policy id since it has no use for our data;
set Kate.Ins1; 
run;
proc surveyselect data=Kate.Ins
    out= MODEL_DATA /*exports to work library*/
    method=SRS    /*simple random sampling*/
    samprate=0.8     /* Wanted Training Dataset 80% */
    seed=1357924
    outall; /*includes all observations from the input data set
	         and also each observation’s selection status*/
run;

PROC FREQ DATA = MODEL_DATA;
 TABLE Selected;
RUN;
proc print data=model_data (obs=5);run;

DATA TRAINING TESTING;
 SET MODEL_DATA;
 IF Selected EQ 1 THEN OUTPUT TRAINING;
 ELSE OUTPUT TESTING;
RUN;

proc contents data=TRAINING;run;
proc contents data=testing;run;


proc logistic data=MODEL_DATA descending;
where selected = 1;
class Exposure Power carage driverage brand gas region density severity;
model status(event= 'claim') = Exposure Power carage driverage brand gas region density severity /
selection=stepwise expb stb lackfit;
output out = temp p=new;
store insurance_logistic;
run;
















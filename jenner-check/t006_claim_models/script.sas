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
PROC PRINT DATA = Kate.Ins1 (OBS=10);
 VAR PureClaim Frequency ClaimNb exposure;
 FORMAT Frequency 12.;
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


proc genmod data = TRAINING;
	weight Exposure;
	class Power CarAge Driverage Brand Gas Region Density;
	model Frequency = Power CarAge Driverage Brand Gas Region Density /
	dist = poisson
	link = log;
ODS OUTPUT PARAMETERESTIMATES= parameters MODELFIT = MODELFIT ;
output out = p_train_out resdev = dev_res pred = prediction;
store model_freq_p;
RUN; 

proc sgplot data = p_train_out;
	histogram dev_res;
quit;

data p_train_out;
	set p_train_out;
	claim_count_pred = prediction * Exposure;
run;

/* prediction v.s. actual - checking bias;*/
proc summary data = p_train_out nway missing;
	var claim_count_pred claimnb;
	output out = p_bias_check sum=; 
quit;


proc plm restore= model_freq_p;
   score data= testing out= p_test predicted = res / ilink;
run;

data p_test;
	set p_test;
	claim_count_pred = predicted * Exposure;
	r2 = claim_count_pred - claimnb;
run;



* prediction v.s. actual - checking bias on test data;
proc summary data = p_test nway missing;
	var claim_count_pred claimnb r2;
	output out = p_bias_check_test sum=; 
quit;


/*solution 2: apply offset option*/ 
proc genmod data = training;
	class Power CarAge Driverage Brand Gas Region Density;
	model claimnb = Power CarAge Driverage Brand Gas Region Density /
	dist = poisson
	link = log
	offset = exposure;
ODS OUTPUT PARAMETERESTIMATES= parameters MODELFIT = MODELFIT ;
output out = p_train_out2 resdev = dev_res pred = prediction;
store model_freq_p2;
RUN;

proc sgplot data = p_train_out2;
	histogram dev_res;
quit;

/* prediction v.s. actual - checking bias;*/
proc summary data = p_train_out2 nway missing;
	var prediction claimnb;
	output out = p_bias_check_train2 sum=; 
quit;


proc plm restore= model_freq_p2;
   score data= testing out= p_test2 predicted residual/ ilink;
run;

data p_test2;
	set p_test2;
	r2 = predicted - claimnb;
run;

* prediction v.s. actual - checking bias on test data;
proc summary data = p_test2 nway missing;
	var predicted claimnb r2;
	output out = p_bias_check_test2 sum=; 
quit;

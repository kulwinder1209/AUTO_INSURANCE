data Kate.Ins;
set  Kate.Ins_Total;
if ClaimNb = 0 then Status= 'NoClaims';
else Status= 'Claim';
run;
proc means data=Kate.Ins n nmiss min Q1 median Q3 max range qrange mean clm std cv maxdec=2;
class Status;
var Density;
run;
/* *As you can see the mean of Density for people without any imsurance claims is 2061.83 and the mean of 
Density for people having  imsurance claims is 1982.19, 
so there is less than a 100 units difference between mean of these two groups, but the question is wheather 
those 79.64 units is significan or not?;

  *since Density is continuous variable and  Status is categorical varible with only two levels we
  should run t-test if all assumption are met;
*/
proc univariate data=Kate.Ins normal plot;
var Density;
class Status;
run;
* we have some Extreme outliers!! need to treat them before running ttest 

title '5 Number Summary';
proc means data=Kate.Ins min max median q1 q3;
var Density ;
run;

PROC SQL;
CREATE TABLE kate.outl AS
SELECT * 
FROM Kate.Ins
where Density > 1400
;
QUIT;

*we have a lot of outliers that going to affect our test, i can not delete them since those outliers are not wrong data
they represent the whole region in france so i cannot run any parametric tests;

*there are several available options:

Performing a nonparametric The Mann-Whitney U test is the most popular alternative.  This test is considered robust 
to violations of normality and outliers.  The Wilcoxon signed-rank performs a similar comparison to that of a paired 
samples t-test only on ranks.  This is the most well-known alternative.;

proc glm data =Kate.Ins PLOTS(MAXPOINTS= NONE);
class Status;
model Density = Status ; *in proc glm in model statement continuous varible is
located on the left sideof equation and categorical variable is located on the right side of equal sign;
means Status / hovtest= levene (type =abs) welch;
run;

/*perform Mann Whitney U test*/
proc npar1way data=Kate.Ins wilcoxon;
    class Status;
    var Density;
run;

*since p-value of Mann Whitney U test is less than 5% I can reject null hypothese and get coclusion that
thoes two groups don't have equal variance so
Satterthwaite (also known as Welch’s) t-test is appropriate;



*since p-value of Welch's ANOVA for Density is less than 5% we can reject null hypothese and conclude that
there is statistically difference between mean of Density for people who have had insurance claimes  and people
who didn't at 5% significant level;

* you can run proc t-test as well to get same conclusion;

proc ttest data=Kate.Ins;
var Density;
class Status;
run;
*since P-value of Satterthwaite (also known as Welch’s) is less than 5% we can reject null hypotheses and get conclusion that:
There is association between Density and Status;


/*ClaimNB and Density

cont vs cont*/


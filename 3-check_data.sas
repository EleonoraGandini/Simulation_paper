libname data "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset";
libname data_log "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset_log";

libname metr "E:\CESP-ONCOSTAT\E_GANDINI\Paper\metrics";


proc printto log="E:\CESP-ONCOSTAT\E_GANDINI\Paper\check_data.txt" new;
run;


%put %sysfunc(pathname(work));
/* ------------------------------- CALCOLO ACHIVED VALUES - DATA GANARATING MECHANISM ----------------------*/


%macro achieved(lib=, prefix= , out=, mapping=);
proc datasets library=metr nolist;
    delete &out;
quit;

%do s = 1 %to 144;

	  /* rischi e RD ottenuti*/
	  proc sql;
	    create table _a as
	    select "&prefix.&s" as dataset_name length=20,
	           mean(case when xij=0 then pij end) as p0_ach, /*empirically achieved p0*/
	           mean(case when xij=1 then pij end) as p1_ach,
	           calculated p1_ach - calculated p0_ach as rd_ach /*empirically achieved RD*/
	    from &lib..&prefix.&s;
	  quit;

	  /* una riga per centro e replica */
	  proc sql;
	    create table _c as
	    select rep, center, count(*) as n /* n soggetti per centro*/, sum(yij) as s /* n eventi per centro e replica*/,
	           max(cluster_eff) as u /* effetto centro*/ , max(n_rejections) as nrej /* nrej*/
	    from &lib..&prefix.&s
	    group by rep, center;
	  quit;

	  /* numero rejection*/
	  proc sql;
	    create table _b as
	    select count(*) as k /* n centri */, sum(n) as N /* n soggetti tot*/, sum(s) as S /* n eventi tot*/,
	           var(u) as sigma2_c , mean(nrej) as mean_rej /*numero medio di rigetti per centro*/
				 , sum(nrej) as tot_rej /*numero totale di rigetti nello scenario*/
	             , mean(nrej>0) as prop_clusters_rej /*proporzione centri che hanno richiesto resampling*/
	             , max(nrej) as max_rej /*max di estrazioni*/
				 , sum(nrej) / (sum(nrej) + count(*)) as prop_draws_rej /*quota di estrazioni scartate sul totale delle estrazioni*/
	           
	    from _c;
	  quit;

	 /* data _b;
	    set _b;
	    p    = S/N;
	    msb  = (ss1 - N*p**2)/(k-1);
	    msw  = (S - ss1)/(N-k);
	    n0   = (N - sn2/N)/(k-1);
	    icc_anova = (msb - msw)/(msb + (n0-1)*msw);
		%if &link=identity %then %do;
	      icc_emp = var_u / (p*(1-p));     inversa di sigma2 = ICC*pibar*(1-pibar) 
	    %end;
	    %else %do;
	      icc_emp = var_u * (p*(1-p));     inversa di sigma2 = ICC/(pibar*(1-pibar)) 
	    %end;
	  run;
	*/
	  data _one;
	    merge _a _b; 
	  run;
	  proc append base=metr.&out data=_one force; run;

	%end;
	  proc sort data=metr.&out; by dataset_name; run;
	  proc sort data=data.&mapping; by dataset_name; run;
	  %if &mapping ne %then %do;
	    data metr.ach_identity;
		  merge metr.&out(in=a) data.&mapping(rename=(rd=rd_t p0=p0_t));
		  by dataset_name; if a;
		  g       = input(scan(gamma,1,'*'),best.) * p0_t;
		  pi_nom  = p0_t + 0.5*rd_t + 0.35*g;
		  icc  = sigma2_c/(pi_nom*(1-pi_nom));
		  rd_ach = p1_ach -  p0_ach ;
		run;
	  


%end;
%mend;


%achieved(lib=data,     prefix=set, out=ach_identity, mapping=set_mapping);



data metr.ach_identity;
    set metr.ach_identity;
    /* Estrae solo i numeri dal nome del dataset e li trasforma in numerico */
    num_id = input(compress(dataset_name, , 'kd'), best.);
run;

proc sort data=metr.ach_identity;
    by num_id;
run;

data metr.ach_identity;
    set metr.ach_identity;
    drop num_id;
run;


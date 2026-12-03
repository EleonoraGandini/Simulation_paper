
libname data_log "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset_log";

libname mod_log "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_B";

%let nrep = 1000;

options compress=yes;
options nonotes nosource;
proc printto log="E:\CESP-ONCOSTAT\E_GANDINI\Paper\log_modelsLog_B.txt" new;
run;
/*
proc datasets lib=work kill nolist;
quit;

proc datasets lib=mod kill nolist;
quit;

data temp_single;
    set data_log.log_set3;
    where rep in (1,2,3);
run;


ods output GEEEmpPEst=parms_temp_single (where=(Parm in ("xij", "zij"))) 
                   ConvergenceStatus=convstat_temp_single
          GEEModPEst=parm_model(where=(Parm in ("xij"))) ;

proc genmod data=temp_single;
    by rep;
    class center;
    model yij(descending) = xij zij/ dist=binomial link=identity maxiter=50;
    repeated subject=center / type=exch MODELSE;
run; 



proc print data=convstat_temp_single;
run;
proc print data=parms_temp_single;
run;

proc print data=parm_model;
run;



data parms_temp_single;
            set parms_temp_single;
            dataset_name = "set1";
            drop Z ProbZ ;
        run;

        
proc print data=parms_temp_single;
run;


data parm_model;
            set parm_model;
            dataset_name = "set1";
            drop Z ProbZ ;
        run;

        
proc print data=parm_model;
run;


data CI_empiric;
            set parms_temp_single;
            where Parm="xij";
            LowerEmpiric=LowerCL;
            UpperEmpiric=UpperCL;

            keep rep dataset_name LowerEmpiric UpperEmpiric ; 
        run;
        
proc print data=CI_empiric;
run;

data CI_Model;
            set parm_model;
            LowerModelBased=LowerCL;
            UpperModelBased=UpperCL;
            keep rep dataset_name LowerModelBased UpperModelBased ;
        run;

        
proc print data=CI_Model;
run;



proc transpose data=parms_temp_single out=parms_wide_single(drop=_NAME_ _LABEL_) prefix=param_;
    by dataset_name rep;
    id Parm;
    var Estimate;
run;

proc print data=parms_wide_single; run;

proc transpose data=parms_temp_single out=se_wide_single(drop=_NAME_ _LABEL_) prefix=se_;
    by dataset_name rep;
    id Parm;
    var Stderr;
run;

proc print data=se_wide_single; run;

proc transpose data=parm_model out=se_wide_single_MB(drop=_NAME_ _LABEL_) prefix=se_MB_;
    by dataset_name rep;
    id Parm;
    var Stderr;
run;

proc print data=se_wide_single_MB; run;


data results_single;
    merge parms_wide_single 
          se_wide_single
		  se_wide_single_MB
          CI_Model
          CI_empiric;
    by dataset_name rep;
    rd_estimate = param_xij;       
    rd_se = se_xij; 
    rd_se_MB = se_MB_xij;
    zij_estimate = param_zij;
    zij_se = se_zij; 
    drop param_: se_:;
run;


        
proc print data=results_single;
run;


data convstat_1;
            set convstat_temp_single;
            by rep;
            retain all_converged;
            
        
            if first.rep then all_converged = 1;
            
    
            if Status ne 0 then all_converged = 0;
            
  
            if last.rep then do;
                converged = all_converged;
                output;
            end;
            
            keep rep converged;
        run;


data final_single;
    merge results_single(in=a) convstat_1(in=b);
    by rep;
    
    dataset_name = "set1";
    if not (a and b) then converged = 0;
    if converged=0 or abs(rd_estimate) > 1 then do;
        converged = 0;
        rd_estimate = .;
        rd_se = .;
   	    rd_se_MB = .;
        zij_estimate = .;
        zij_se = .; 
    end;
run;


proc print data=final_single;
run;

*/


/************************************************* GEE BINOMIAL IDENTITY LINK *******************************************************/

%macro gee_binomial_identity;

    /* Dataset per salvare i risultati */
    data mod_log.gee_binomial_results;
        length dataset_name $20;
        dataset_name = "";
        rep = .;
        rd_estimate = .;

    	rd_se_emp = .;       /* SE empirico (robusto) */
    	rd_se_model = .;     /* SE model-based */

		LowerModelBased = .;
		UpperModelBased = .;
		LowerEmpiric = .;
		UpperEmpiric = .;

        zij_estimate = .;
        zij_se = .;
        converged = .;
        stop;
    run;
    
    /* Loop attraverso tutti i dataset */
    %do set_num = 1 %to 144;
        
        %put *** log_set&set_num. - BINOMIAL ***;
		options nonotes nosource nosource2;

        ods select none;
        ods output GEEEmpPEst=parms_&set_num.(where=(Parm in ("xij", "zij")))  /*GEEEmpPEst= tab stime param of GEE empiriche (robuste), 
		                                                            where becouse ß (il Risk Difference)*/
                   ConvergenceStatus=convstat_&set_num. 
				   GEEModPEst=parms_model_&set_num.(where=(Parm in ("xij"))); /*GEEModPEst= tab stime param of GEE model based */
        
        proc genmod data=data_log.log_set&set_num.;
            by rep;                                       
            class center;
            model yij(descending) = xij zij / dist=binomial link=identity maxiter=50;  
            repeated subject=center / type=exch modelse;
        run;
        
        ods select all;
		options notes source source2;

       /*select var for empirical estimates*/
		data parms_&set_num.;
			set parms_&set_num.;
            dataset_name = "log_set&set_num.";
			drop Z ProbZ ;
		run;

       /*select var for MB estimates*/
		data parms_model_&set_num.;
		    set parms_model_&set_num.;
		    dataset_name = "log_set&set_num.";
		    drop Z ProbZ;
		run;

       /*Exctraction of the CI: 
		1) Empirical estimates*/
		data CI_empiric_&set_num.;
		      set parms_&set_num.;
		      where Parm="xij";
	          LowerEmpiric=LowerCL;
              UpperEmpiric=UpperCL;
              keep rep dataset_name LowerEmpiric UpperEmpiric ; 
	     run;

       /*2) Model Based estimates*/
		data CI_Model_&set_num.;
		     set parms_model_&set_num.;
             LowerModelBased=LowerCL;
	         UpperModelBased=UpperCL;
		     keep rep dataset_name LowerModelBased UpperModelBased ;
		 run;
        
		 /*Exctraction of the Risk difference */
		proc transpose data=parms_&set_num. out=parms_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=param_;
		    by dataset_name rep;
		    id Parm;
		    var Estimate;
		run;

		 /*Exctraction of the SE (empirical) */
		proc transpose data=parms_&set_num. out=se_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=se_;
		    by dataset_name rep;
		    id Parm;
		    var Stderr;
		run;

		/*Extraction of the SE (model based) */
		proc transpose data=parms_model_&set_num. out=se_model_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=semod_;
		    by dataset_name rep;
		    id Parm;
		    var Stderr;
		run;

		/* Create dataset with all the replications */
        data all_reps_&set_num.;
            length dataset_name $20;
            dataset_name = "log_set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;


        /* Merge of all the dataset */
        data results_&set_num.;
            merge all_reps_&set_num.(in=all)
                  parms_wide_&set_num.(in=a) 
                  se_wide_&set_num.(in=b)
				  se_model_wide_&set_num.(in=e)
                  CI_empiric_&set_num.(in=c)
                  CI_Model_&set_num.(in=d);
            by rep;
            
            /* missing if no estimates */
            if not (a and b and c and d and e) then do;
                param_xij = .;
                param_zij = .;
                se_xij = .;
				semod_xij = .;
                se_zij = .;
				LowerModelBased = .;
				UpperModelBased = .;
				LowerEmpiric = .;
				UpperEmpiric = .;
            end;
            
            rd_estimate = param_xij;       
		    rd_se_emp = se_xij;
		    rd_se_model = semod_xij;
            zij_estimate = param_zij;
            zij_se = se_zij; 
            drop param_: se_: semod_:;
        run;
        
        /* Flag convergence: */
        data conv_&set_num.;
            set convstat_&set_num.;
            by rep;
            retain all_converged;
            
            
            if first.rep then all_converged = 1;       
            if Status ne 0 then all_converged = 0; /* all_converged=0 se ho avuto un probela e non e' converso */
            
          
            if last.rep then do;
                converged = all_converged;
                output;
            end;
            
            keep rep converged;
        run;
        
        /* Merge all the results (double check for no convergence)*/
				
		data final_&set_num.;
		    merge results_&set_num.(in=a) conv_&set_num.(in=b);
		    by rep;
		    
		    if not  b then converged = 0;
		    if converged=0 or abs(rd_estimate) > 1 then do;
		        converged = 0;
		        rd_estimate = .;
		        rd_se_emp = .;
   			    rd_se_model = .;
		        zij_estimate = .;
		        zij_se = .; 
				LowerModelBased = .;
				UpperModelBased = .;
				LowerEmpiric = .;
				UpperEmpiric = .;
		    end;
		run;
        
        /* Append ai risultati finali */
        proc append base=mod_log.gee_binomial_results data=final_&set_num. force;
        run;
        
        /* Pulizia */
        proc datasets lib=work nolist;
            delete parms_&set_num. parms_model_&set_num. convstat_&set_num. results_&set_num.  CI_Model_&set_num. CI_empiric_&set_num.
                   final_&set_num. conv_&set_num. parms_wide_&set_num. se_model_wide_&set_num. se_wide_&set_num. all_reps_&set_num.;
        quit;
    %end;
%mend;

%gee_binomial_identity;



/* Quante repliche sono converge per dataset? 
proc sql;
    select dataset_name, 
           count(*) as total_reps,
           sum(converged) as n_converged,
           calculated n_converged / calculated total_reps as pct_converged format=percent8.2
    from mod_log.gee_binomial_results
    group by dataset_name
    order by calculated pct_converged;
quit;
*/



/**********************************************GEE POISSON IDENTITY LINK**************************************************/

%macro gee_poisson_identity;
    /* Dataset per salvare i risultati */
    data mod_log.gee_poisson_results;
        length dataset_name $20;
        dataset_name = "";
        rep = .;
        rd_estimate = .;

		rd_se_emp = .;       /* SE empirico (robusto) */
		rd_se_model = .;     /* SE model-based */
		LowerModelBased = .;
		UpperModelBased = .;
		LowerEmpiric = .;
		UpperEmpiric = .;

        zij_estimate = .;
        zij_se = .;
        converged = .;
        stop;
    run;
    
    /* Loop attraverso tutti i dataset */
    %do set_num = 1 %to 144;
        
        %put *** log_set&set_num. - POISSON ***;
		options nonotes nosource nosource2;

        ods select none;
        ods output GEEEmpPEst=parms_&set_num.(where=(Parm in ("xij", "zij")))  /*GEEEmpPEst= tab stime param of GEE empiriche (robuste), 
		                                                            where becouse ß (il Risk Difference)*/
                   ConvergenceStatus=convstat_&set_num. 
				   GEEModPEst=parms_model_&set_num.(where=(Parm in ("xij")));
        
        proc genmod data=data_log.log_set&set_num.;
            by rep;                                       
            class center;
            model yij(descending) = xij zij / dist=poisson link=identity maxiter=50;  
            repeated subject=center / type=exch modelse;
        run;
        
        ods select all;
		options notes source source2;

       /*select var for empirical estimates*/
		data parms_&set_num.;
			set parms_&set_num.;
            dataset_name = "log_set&set_num.";
			drop Z ProbZ ;
		run;
       /*select var for MB estimates*/
		data parms_model_&set_num.;
		    set parms_model_&set_num.;
		    dataset_name = "log_set&set_num.";
		    drop Z ProbZ;
		run;

		/*Exctraction of the CI*/
		data CI_empiric_&set_num.;
		      set parms_&set_num.;
		      where Parm="xij";
	          LowerEmpiric=LowerCL;
              UpperEmpiric=UpperCL;
              keep rep dataset_name LowerEmpiric UpperEmpiric ; 
	     run;

		data CI_Model_&set_num.;
		     set parms_model_&set_num.;
             LowerModelBased=LowerCL;
	         UpperModelBased=UpperCL;
		     keep rep dataset_name LowerModelBased UpperModelBased ;
		 run;

		 /*Exctraction of the RD */
		proc transpose data=parms_&set_num. out=parms_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=param_;
		    by dataset_name rep;
		    id Parm;
		    var Estimate;
		run;

		 /*Exctraction of the SE (empirical) */
		proc transpose data=parms_&set_num. out=se_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=se_;
		    by dataset_name rep;
		    id Parm;
		    var Stderr;
		run;

		/*Exctraction of the SE MB */
		proc transpose data=parms_model_&set_num. out=se_model_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=semod_;
		    by dataset_name rep;
		    id Parm;
		    var Stderr;
		run;

		/* Crea dataset scheletro con tutte le repliche */
        data all_reps_&set_num.;
            length dataset_name $20;
            dataset_name = "log_set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;


        /* Merge  */
        data results_&set_num.;
            merge all_reps_&set_num.(in=all)
                  parms_wide_&set_num.(in=a) 
                  se_wide_&set_num.(in=b)
				  se_model_wide_&set_num.(in=e)
                  CI_empiric_&set_num.(in=c)
                  CI_Model_&set_num.(in=d);
            by rep;
            
            /* missing if no estimates */
            if not (a and b and c and d and e) then do;
                param_xij = .;
                param_zij = .;
                se_xij = .;
                se_zij = .;
				semod_xij = .;
				LowerModelBased = .;
				UpperModelBased = .;
				LowerEmpiric = .;
				UpperEmpiric = .;
            end;
            
            rd_estimate = param_xij;       
            rd_se_emp = se_xij; 
			rd_se_model = semod_xij;
            zij_estimate = param_zij;
            zij_se = se_zij; 
            drop param_: se_: semod_:;
        run;
        
        /* Flag convergence: */
        data conv_&set_num.;
            set convstat_&set_num.;
            by rep;
            retain all_converged;
            
            
            if first.rep then all_converged = 1;       
            if Status ne 0 then all_converged = 0; /* all_converged=0 se ho avuto un probela e non e' converso */
            
          
            if last.rep then do;
                converged = all_converged;
                output;
            end;
            
            keep rep converged;
        run;
        
        /* Merge all the results*/
				
		data final_&set_num.;
		    merge results_&set_num.(in=a) conv_&set_num.(in=b);
		    by rep;
		    
		    if not  b then converged = 0;
		    if converged=0 or abs(rd_estimate) > 1 then do;
		        converged = 0;
		        rd_estimate = .;
		        rd_se_emp = .;
				rd_se_model = .;
		        zij_estimate = .;
		        zij_se = .; 
				LowerModelBased = .;
				UpperModelBased = .;
				LowerEmpiric = .;
				UpperEmpiric = .;
		    end;
		run;
        
        /* Append ai risultati finali */
        proc append base=mod_log.gee_poisson_results data=final_&set_num. force;
        run;
        
        /* Pulizia */
        proc datasets lib=work nolist;
            delete parms_&set_num. parms_model_&set_num. convstat_&set_num. results_&set_num.  CI_Model_&set_num. CI_empiric_&set_num.
                   final_&set_num. conv_&set_num. parms_wide_&set_num. se_model_wide_&set_num. se_wide_&set_num. all_reps_&set_num.;
        quit;
    %end;
%mend;


%gee_poisson_identity;






/**********************************************GLM BINOMIAL IDENTITY LINK**************************************************/

%macro glm_binomial_identity;

    /* Dataset per salvare i risultati */
    data mod_log.glm_binomial_results;
        length dataset_name $30;
        dataset_name = "";
        rep = .;

        rd_estimate = .;
    	rd_se_model = .; 

        LowerWaldCL = .;
        UpperWaldCL = .;

		zij_se =.;
        zij_estimate = .;
        converged = .;
        stop;
    run;
    
    /* Loop attraverso tutti i 144 dataset */
    %do set_num = 1 %to 144;
        
        %put *** log_set&set_num. - BINOMIAL GLM ***;
        options nonotes nosource nosource2;

        ods select none;
        ods output ParameterEstimates=parms_single_&set_num.(where=(Parameter in ("xij" "zij")))   
                   ConvergenceStatus=convstat_&set_num.;
        
        proc genmod data=data_log.log_set&set_num.;
            by rep;                                       
            model yij(descending) = xij zij/ dist=binomial link=identity maxiter=50;  
        run;
        
        ods select all;
        options notes source source2;

        /* Estrai stime parametri e traponi per avere una colonna delle x e una delle z */
        data parms_&set_num.;
            set parms_single_&set_num.;
            dataset_name = "log_set&set_num.";
			drop DF ChiSq ProbChiSq  ;
        run;

		proc transpose data=parms_&set_num. out=parms_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=param_;
		    by dataset_name rep;
		    id Parameter;
		    var Estimate;
		run;
		proc transpose data=parms_&set_num. out=se_wide_&set_num.(drop=_NAME_ _LABEL_) prefix=se_;
		    by dataset_name rep;
		    id Parameter;
		    var Stderr;
		run;
        
		/*Estraiamo i valori del wald CI della RD*/
		data CI_wald_&set_num.;
		      set parms_&set_num.;
		      where Parameter="xij";
              keep rep dataset_name LowerWaldCL UpperWaldCL  ; 
	     run;
       
        /* Crea dataset scheletro con tutte le repliche */
        data all_reps_&set_num.;
            length dataset_name $30;
            dataset_name = "log_set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;

        /* MERGE robuste + naive */
        data results_&set_num.;
            merge all_reps_&set_num.(in=all)
                  parms_wide_&set_num.(in=a) CI_wald_&set_num.(in=b) se_wide_&set_num.(in=c);
            by rep dataset_name;
            
            /* Se mancano stime, inizializza a missing */
            if not (a and b and c) then do;
                param_xij = .;
                param_zij = .;

                se_xij = .;
                se_zij = .;

		        LowerWaldCL = .;
		        UpperWaldCL = .;
            end;
 
            rd_estimate = param_xij;       
            rd_se_model = se_xij; 
            zij_estimate = param_zij;
            zij_se = se_zij;
 
            drop param_: se_:;
        run;
 
        /* Flag convergenza: gestisci righe multiple per rep */
        data conv_&set_num.;
            set convstat_&set_num.;
            converged = (Status=0);
            keep rep converged;
        run;
        
        /* Merge: tutte le repliche con i risultati disponibili */
        data final_&set_num.;
            merge results_&set_num.(in=a) conv_&set_num.(in=b);
            by rep;
            
            if not b then converged = 0;
            if converged=0 or abs(rd_estimate) > 1 then do;
                converged = 0;
                rd_estimate = .;
                rd_se_model = .;

	            zij_estimate = .;
	            zij_se = .;

                LowerWaldCL = .;
                UpperWaldCL = .;
            end;
        run;
        
        /* Append ai risultati finali */
        proc append base=mod_log.glm_binomial_results data=final_&set_num. force;
        run;
        
        /* Pulizia */
        proc datasets lib=work nolist;
            delete parms_single_&set_num. parms_&set_num. convstat_&set_num. 
                   parms_wide_&set_num. se_wide_&set_num. CI_wald_&set_num.
                   all_reps_&set_num. results_&set_num. conv_&set_num. final_&set_num.;
        quit;
    %end;
%mend;

/*
%glm_binomial_identity;
*/



/************************************************ PROC FREQ *********************************************/

/*

data freq_ci_results;
        length dataset_name $30 Type $30;
        dataset_name = "";
        rep = .;
        Type = "";
		rd_estimate = .;
        LowerCL = .;
        UpperCL = .;
        converged = .;
        stop;
    run;

data temp_single;
    set data_log.log_set48;
    where rep in (3);
run;

proc format;
    value xij_desc
        1 = '1'
        0 = '2'; 
run;

        ods output PdiffCLs = riskdiff_ci
                   RiskDiffCol2 = riskdiff_se;
proc freq data=temp_single ORDER=FORMATTED;
    by rep;
    format xij xij_desc.;
            tables xij * yij / riskdiff(column=2 CL=(WALD MN WILSON FM));
run;

proc freq data=temp_single;
    by rep;
            tables xij * yij / riskdiff(CL=(WALD MN WILSON FM));
run;

proc print data=riskdiff_ci;run;
proc print data=riskdiff_se;run;

 data output_ds;
        length dataset_name $30 Type $20;
        set riskdiff_ci;
         rd_estimate=RiskDifference;
         drop Table Column RiskDifference;		
dataset_name = "set1";
    run;
proc print data=output_ds;run;

data riskdiff_se_only;
    set riskdiff_se;
    where Row = "Difference";
    keep rep ASE;
    rename ASE = rd_se;
run;
proc print data=riskdiff_se_only;run;

data all_reps;
            length dataset_name $20;
            dataset_name = "set1";
            do rep = 1 to 3;
                output;
            end;
            keep dataset_name rep;
        run;
proc print data=all_reps;run;

        data results_1;
            merge all_reps(in=all)
                  output_ds(in=a)
				  riskdiff_se_only(in=b);
            by rep dataset_name;
            
            if not a then do;
                Type = "";
				rd_estimate = .;
                rd_se_
		        LowerCL = .;
		        UpperCL = .;
            end;
         if a then converged = 1;
            else converged = 0;
        run;
proc print data=results_1;run;
        data freq_ci_results;
            set results_1;
        run;
        
proc append base=freq_ci_results data=results_1 force;
        run;
proc print data=freq_ci_results;run;


*/

%macro calculate_freq_ci;
 	proc format;
        value xij_desc
            1 = '1'
            0 = '2'; 
    run;

    data mod_log.freq_ci_results;
        length dataset_name $30 Type $30;
        dataset_name = "";
        rep = .;
        Type = "";
		rd_estimate = .;
        LowerCL = .;
        UpperCL = .;
        converged = .;
        stop;
    run;
    
    %do set_num = 1 %to 144;
        %put *** log_set&set_num. - PROC FREQ ***;
		options nonotes nosource nosource2;
        
        ods select none;
        /* Calcola CI con PROC FREQ */
        ods output PdiffCLs = riskdiff_ci_&set_num.;
        proc freq data=data_log.log_set&set_num. ORDER=FORMATTED;
            by rep;
            format xij xij_desc.;  /* Applica il formato */
            tables xij * yij / riskdiff(column=2 CL=(WALD MN WILSON FM));
        run;

		ods select all;
        options notes source source2;
        
        /* Formatta output PROC FREQ */
        data freq_ci_&set_num.;
            length dataset_name $30 Type $30; 
            set riskdiff_ci_&set_num.;
			rd_estimate=RiskDifference;
            drop Table Column RiskDifference;
            dataset_name = "log_set&set_num.";
        run;

		/* Crea dataset scheletro con tutte le repliche */
        data all_reps_&set_num.;
            length dataset_name $30;
            dataset_name = "log_set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;

		/* MERGE robuste + naive */
        data results_&set_num.;
            merge all_reps_&set_num.(in=all)
                  freq_ci_&set_num.(in=a);
            by rep dataset_name;
            
            /* Se mancano stime, inizializza a missing */
            if not a then do;
                Type = "";
				rd_estimate = .;
		        LowerCL = .;
		        UpperCL = .;
            end;
			if a then converged = 1;
            else converged = 0;
        run;

		/* Escludi stime impossibili (RD > 1) */
        data final_&set_num.;
            set results_&set_num.;
            
            if converged=0 or abs(rd_estimate) > 1 then do;
                converged = 0;
                Type = "";
                rd_estimate = .;
                LowerCL = .;
                UpperCL = .;
            end;
        run;
        
        /* Salva in libreria permanente */
        proc append base=mod_log.freq_ci_results data=final_&set_num. force;
        run;
        
        /* Pulizia work */
        proc datasets lib=work nolist;
            delete riskdiff_ci_&set_num. freq_ci_&set_num. results_&set_num. all_reps_&set_num. final_&set_num.;
        quit;
    %end;

%mend calculate_freq_ci;
/*
%calculate_freq_ci;
*/


/*
proc datasets lib=work kill nolist;
quit;

proc datasets lib=modlog kill nolist;
quit;
*/


/*
data temp_single;
    set datalog.log_set1;
    where rep in (1, 2, 3);
run;

ods output 
    GEEEmpPEst = parms_temp_single      
    ConvergenceStatus = convstat_temp_single
    GEENCov=Cov_model
    GEERCov=Cov_empiric;        
    
proc genmod data=temp_single descending;
    by rep;
    class center;
    model yij = xij zij/ dist=binomial link=logit maxiter=50;
    repeated subject=center / type=exch MCOVB ECOVB;
run; 

proc print data=convstat_temp_single;
run;

proc print data=parms_temp_single;
run;

proc print data=Cov_model;
run;

proc print data=Cov_empiric;
run;

data parms_temp_single;
            set parms_temp_single;
            dataset_name = "set1";
            keep dataset_name rep Parm Estimate StdErr;
        run;


proc print data=parms_temp_single;run;

proc transpose data=parms_temp_single out=parms_wide_single(drop=_NAME_) prefix=param_;
    by dataset_name rep;
    id Parm;
    var Estimate;
run;

proc print data=parms_wide_single;run;


        data all_reps;
            length dataset_name $20;
            dataset_name = "set1";
            do rep = 1 to 3;
                output;
            end;
            keep dataset_name rep;
        run;


data cov_robust;
            set Cov_empiric;
            by rep;
            retain  var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

            
		    if RowName='Prm1' then do;  
		        var_alfa_r = Prm1;
		        cov_alfa_beta_r = Prm2;
		        cov_alfa_gamma_r = Prm3;
		    end;

		    if RowName='Prm2' then do; 
		        var_beta_r = Prm2;
		        cov_beta_gamma_r = Prm3;
		    end;

		    if RowName='Prm3' then do;  
		        var_gamma_r = Prm3;
		    end;

            if last.rep then output;
            keep rep var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

        run;

proc print data=cov_robust;run;

data cov_naive;
            set Cov_model;
            by rep;
            retain  var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

            
		    if RowName='Prm1' then do;  
		        var_alfa_n = Prm1;
		        cov_alfa_beta_n = Prm2;
		        cov_alfa_gamma_n = Prm3;
		    end;

		    if RowName='Prm2' then do; 
		        var_beta_n = Prm2;
		        cov_beta_gamma_n = Prm3;
		    end;

		    if RowName='Prm3' then do;  
		        var_gamma_n = Prm3;
		    end;

            if last.rep then output;
            keep rep var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

        run;

proc print data=cov_naive;run;

data predictions_single;
    merge temp_single(in=a) 
          parms_wide_single(in=b)
          cov_robust(in=c) cov_naive(in=d) ;
    by rep;
    if a and b and c and d;
    
    linear_pred_1 = param_Intercept + param_xij*1 + param_zij*zij;
    pi_hat_1 = exp(linear_pred_1)/(1+exp(linear_pred_1));
    
    linear_pred_0 = param_Intercept + param_xij*0 + param_zij*zij;
    pi_hat_0 = exp(linear_pred_0)/(1+exp(linear_pred_0));
    
    rd_i = pi_hat_1 - pi_hat_0;
    
    grad_alfa = pi_hat_1*(1-pi_hat_1) - pi_hat_0*(1-pi_hat_0);
    grad_beta = pi_hat_1*(1-pi_hat_1);
    grad_gamma = (pi_hat_1*(1-pi_hat_1) - pi_hat_0*(1-pi_hat_0)) * zij;
run;

proc print data=predictions_single(obs=20);
run;

proc means data=predictions_single noprint;
    by rep;
    var rd_i grad_alfa grad_beta grad_gamma;
            output out=avg_rd_single
                   mean(rd_i)=rd_estim 
                   mean(grad_alfa)=g_alfa 
                   mean(grad_beta)=g_beta
                   mean(grad_gamma)=g_gamma
                   n=n_obs;

run;

proc print data=avg_rd_single ;
run;

 data avg_rd;
            merge avg_rd_single
                  cov_robust cov_naive;
            by rep;
            
            var_rd_robust = 
                g_alfa**2 * var_alfa_r +
                g_beta**2 * var_beta_r +
                g_gamma**2 * var_gamma_r +
                
                2*g_alfa*g_beta * cov_alfa_beta_r +
                2*g_alfa*g_gamma * cov_alfa_gamma_r +
                2*g_beta*g_gamma * cov_beta_gamma_r;
            
            se_rd_robust = sqrt(var_rd_robust);
            
            var_rd_naive = 
                g_alfa**2 * var_alfa_n +
                g_beta**2 * var_beta_n +
                g_gamma**2 * var_gamma_n +
                
                2*g_alfa*g_beta * cov_alfa_beta_n +
                2*g_alfa*g_gamma * cov_alfa_gamma_n +
                2*g_beta*g_gamma * cov_beta_gamma_n;
            
            se_rd_naive = sqrt(var_rd_naive);
            
            keep rep rd_estim se_rd_robust se_rd_naive n_obs;
        run;
proc print data=avg_rd ;
run;

proc print data=parms_wide_single ;
run;

data results_single;
    merge all_reps(in=all) parms_wide_single(in=a)
          avg_rd(in=b) ;
    by rep;
    if not (a and b) then do;
                param_Intercept = .;
                param_xij = .;
                param_zij = .;
                se_rd_robust = .;
                se_rd_naive = .;
                rd_estim = .;
            end;

    
    Intercept_estimate = param_Intercept;
    rd_estimate= rd_estim;
    zij_estimate = param_zij;
    logOR_estimate = param_xij; 
    rd_se_robust = se_rd_robust;
    rd_se_naive = se_rd_naive; 

    LowerCL_robust = rd_estimate - 1.96 * rd_se_robust;
    UpperCL_robust = rd_estimate + 1.96 * rd_se_robust;

    LowerCL_naive = rd_estimate - 1.96 * rd_se_naive;
    UpperCL_naive = rd_estimate + 1.96 * rd_se_naive;
    
    drop param_: se_: _TYPE_ _FREQ_ n_obs dataset_name rd_estim;
run;

proc print data=results_single; run;

data convstat_single;
    set convstat_temp_single;
    by rep;
    retain all_converged;
    
    if first.rep then all_converged = 1;
    if Status ne 0 then all_converged = 0;
    
    if last.rep then do;
        converged = all_converged;
        output;
    end;
    
    keep rep converged;
run;

proc print data=convstat_single;
run;

data final_single;
    merge results_single(in=a) convstat_single(in=b);
    by rep;
    
    dataset_name = "set1";
    if not (a and b) then converged = 0;
    if converged=0 or abs(rd_estimate) > 1 then do;
        converged = 0;
        Intercept_estimate =.;
        rd_estimate = .;
        zij_estimate = .;
        logOR_estimate = .;
        rd_se_robust = .;
        rd_se_naive = .;
    end;
run;

proc print data=final_single;
run;

*/

/************************************************* GEE LOGIT LINK *******************************************************/

%macro gee_logit_link;

    /* Dataset per salvare i risultati finali */
    data mod_log.gee_logit_results;
        length dataset_name $20;
        dataset_name = "";
        rep = .;
        Intercept_estimate = .;

        rd_estimate = .;
    	rd_se_emp = .;       /* SE empirico (robusto) */
    	rd_se_model = .;     /* SE model-based */

        zij_estimate = .;

        logOR_estimate = .;
        LowerCL_robust = .;
        UpperCL_robust = .;

        LowerCL_naive = .;
        UpperCL_naive = .;

        converged = .;
        stop; 
    run;


    /* Loop attraverso tutti i dataset */
    %do set_num = 1 %to 144;

        %put *** log_set&set_num. -GEE LOGIT ***;

        ods select none;
        ods output 
            GEEEmpPEst = parms_&set_num.  /*Parameter estimates with empirical standard errors*/
            GEERCov = cov_robust_&set_num. /*Empirical covariance matrix*/
            GEENCov = cov_naive_&set_num. /*Model-based covariance matrix*/
            ConvergenceStatus = convstat_&set_num.;


        proc genmod data=data_log.log_set&set_num. descending;
            by rep;
            class center;
            model yij = xij zij / dist=binomial link=logit maxiter=50;
            repeated subject=center / type=exch mcovb ecovb;
        run;

        ods select all;

        /* Trasponi parametri per avere una riga per replica dato che ho sia x che z*/
        data parms_&set_num.;
            set parms_&set_num.;
            dataset_name = "log_set&set_num.";
            keep dataset_name rep Parm Estimate StdErr;
        run;

        proc transpose data=parms_&set_num. out=parms_wide_&set_num.(drop=_NAME_) prefix=param_;
            by dataset_name rep;
            id Parm;
            var Estimate;
        run;


        /* Create a dataset for all the rep */
        data all_reps_&set_num.;
            length dataset_name $20;
            dataset_name = "log_set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;

        /* Extract Empirical variances and covariances from the GEERCov matrix */
        data cov_robust_delta&set_num.;
            set cov_robust_&set_num.;
            by rep;
            retain  var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

            
		    if RowName='Prm1' then do;  
		        var_alfa_r = Prm1;
		        cov_alfa_beta_r = Prm2;
		        cov_alfa_gamma_r = Prm3;
		    end;

		    if RowName='Prm2' then do; 
		        var_beta_r = Prm2;
		        cov_beta_gamma_r = Prm3;
		    end;

		    if RowName='Prm3' then do;  
		        var_gamma_r = Prm3;
		    end;

            if last.rep then output;
            keep rep var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

        run;


        /* Extract Model based variances and covariances from the GEERCov matrix */
        data cov_naive_delta&set_num.;
            set cov_naive_&set_num.;
            by rep;
            retain  var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

            
		    if RowName='Prm1' then do;  
		        var_alfa_n = Prm1;
		        cov_alfa_beta_n = Prm2;
		        cov_alfa_gamma_n = Prm3;
		    end;

		    if RowName='Prm2' then do; 
		        var_beta_n = Prm2;
		        cov_beta_gamma_n = Prm3;
		    end;

		    if RowName='Prm3' then do;  
		        var_gamma_n = Prm3;
		    end;

            if last.rep then output;
            keep rep var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

        run;

       /* Calculate predictions and gradients for each observation */
        data predictions_&set_num.;
            merge data_log.log_set&set_num.(in=a) 
                  parms_wide_&set_num.(in=b)
                  cov_robust_delta&set_num.(in=c)
                  cov_naive_delta&set_num.(in=d);
            by rep;
            if a and b and c and d;
            
            /* p1 (treated) */
             linear_pred_1 = param_Intercept + param_xij*1 + param_zij*zij;
             pi_hat_1 = exp(linear_pred_1)/(1+exp(linear_pred_1));
            
            /* p0 (not treated) */
            linear_pred_0 = param_Intercept + param_xij*0 + param_zij*zij;
            pi_hat_0 = exp(linear_pred_0)/(1+exp(linear_pred_0));
            
            /* Risk difference (individual) */
            rd_i = pi_hat_1 - pi_hat_0;
            
            /* gradient of DELTA METHOD */
            
            grad_alfa = pi_hat_1*(1-pi_hat_1) - pi_hat_0*(1-pi_hat_0);
            grad_beta = pi_hat_1*(1-pi_hat_1);
            grad_gamma = (pi_hat_1*(1-pi_hat_1) - pi_hat_0*(1-pi_hat_0)) * zij;
        run;

        /* means of the gradients and risk difference */
        proc means data=predictions_&set_num. noprint;
            by rep;
            var rd_i grad_alfa grad_beta grad_gamma;
            output out=avg_rd_&set_num. 
                   mean(rd_i)=rd_estim 
                   mean(grad_alfa)=g_alfa 
                   mean(grad_beta)=g_beta
                   mean(grad_gamma)=g_gamma
                   n=n_obs;
        run;

        /* delta method */
        data avg_rd_&set_num.;
            merge avg_rd_&set_num. 
                  cov_robust_delta&set_num.
                  cov_naive_delta&set_num.;
            by rep;
            
            var_rd_robust = 
                g_alfa**2 * var_alfa_r +
                g_beta**2 * var_beta_r +
                g_gamma**2 * var_gamma_r +
                
                2*g_alfa*g_beta * cov_alfa_beta_r +
                2*g_alfa*g_gamma * cov_alfa_gamma_r +
                2*g_beta*g_gamma * cov_beta_gamma_r;
            
            se_rd_robust = sqrt(var_rd_robust);
            
            var_rd_naive = 
                g_alfa**2 * var_alfa_n +
                g_beta**2 * var_beta_n +
                g_gamma**2 * var_gamma_n +
                
                2*g_alfa*g_beta * cov_alfa_beta_n +
                2*g_alfa*g_gamma * cov_alfa_gamma_n +
                2*g_beta*g_gamma * cov_beta_gamma_n;
            
            se_rd_naive = sqrt(var_rd_naive);
            
            keep rep rd_estim se_rd_robust se_rd_naive;

        run;

        /* Merge of all the results */
        data results_&set_num.;
            merge all_reps_&set_num.(in=all)
                  parms_wide_&set_num.(in=a) 
                  avg_rd_&set_num.(in=b);
            by rep;
            
            /* If there are no estimates, initialize to missing */
            if not (a and b) then do;
                param_Intercept = .;
                param_xij = .;
                param_zij = .;
                se_rd_robust = .;
                se_rd_naive = .;
                rd_estim = .;
            end;

            /*Rename var*/
            Intercept_estimate = param_Intercept;
		    rd_estimate= rd_estim;
		    zij_estimate = param_zij;
		    logOR_estimate = param_xij; 
		    rd_se_emp = se_rd_robust;
		    rd_se_model = se_rd_naive; 

			/*Calulate Wald CI*/ 
		    LowerCL_robust = rd_estimate - 1.96 * rd_se_emp;
		    UpperCL_robust = rd_estimate + 1.96 * rd_se_emp;

		    LowerCL_naive = rd_estimate - 1.96 * rd_se_model;
		    UpperCL_naive = rd_estimate + 1.96 * rd_se_model;
		    
		    drop param_: se_: rd_estim;
        run;

        
        /* Convergence */
        data conv_&set_num.;
            set convstat_&set_num.;
            by rep;
            retain all_converged;

            if first.rep then all_converged = 1;
            if Status ne 0 then all_converged = 0;

            if last.rep then do;
                converged = all_converged;
                output;
            end;
            keep rep converged;
        run;

        /* Merge */
        data final_&set_num.;
            merge results_&set_num.(in=a) 
                  conv_&set_num.(in=b);
            by rep;
            
            if not (a and b) then converged = 0;
		    if converged=0 or abs(rd_estimate) > 1 then do;
		        converged = 0;
		        Intercept_estimate =.;
		        rd_estimate = .;
		        zij_estimate = .;
		        logOR_estimate = .;
				rd_se_emp = .;
				rd_se_model = .;
				LowerCL_robust = .;
		        UpperCL_robust = .;

		        LowerCL_naive = .;
		        UpperCL_naive = .;
		    end;
        run;

        /* Appendi risultati finali */
        proc append base=mod_log.gee_logit_results data=final_&set_num. force; run;

        /* Pulizia */
        proc datasets lib=work nolist;
            delete parms_&set_num. convstat_&set_num. results_&set_num. 
                   parms_wide_&set_num. 
                   avg_rd_&set_num. conv_&set_num. 
                   cov_robust_&set_num. cov_naive_&set_num.
                   cov_robust_delta&set_num. cov_naive_delta&set_num.
                   predictions_&set_num. 
                   final_&set_num. all_reps_&set_num.;
        quit;

    %end;

%mend;

%gee_logit_link;

/*
proc print data=modlog.gee_logit_results;
    where rep =922 ;
run;



proc freq data=modlog.gee_logit_results;
    tables dataset_name*converged / nocum nopercent;
    title "Convergenza per dataset";
run;
 */



/****************************GLMM LOGIT LINK - Random Effects Logistic Model****************************************/


/*
libname datalog "dataset_log";
libname modlog "mod";

%let nrep = 1000;

proc datasets lib=work kill nolist;
quit;

proc contents data=data.log_set1;
run;


data temp_log;
    set data_log.log_set1;
    where rep in (1,2,3);
run;


ods output ParameterEstimates=parms_log
                   ConvergenceStatus=convstat_log
                   CovB=cov_robust_log
                   CovBModelBased = cov_naive_log
                   CovParms=covparms_log;
        
        proc glimmix data=temp_log method=laplace empirical;
            by rep;
            class center;
            model yij(descending) = xij zij/ dist=binary link=logit solution covb(details);
            random intercept / subject=center ;
            nloptions maxiter=50;
        run;
       



proc print data=convstat_log; run;
proc print data=parms_log; run;

proc print data=cov_robust_log; run;


proc print data=cov_naive_log; run;
proc print data=covparms_log; run;




data fixef_log;
            set parms_log;
            dataset_name = "log_set1";
            keep dataset_name rep Effect Estimate;
        run;
proc print data=fixef_log;
run;

proc transpose data=fixef_log out=parms_wide_log(drop=_NAME_) prefix=param_;
    by dataset_name rep;
    id Effect;
    var Estimate;
run;

proc print data=parms_wide_log; run;


data ranef_log;
            set covparms_log;
            dataset_name = "log_set1";
            sigma2_c_estimate = Estimate;
            keep dataset_name rep sigma2_c_estimate;
        run;

proc print data=ranef_log;
run;



        data all_reps;
            length dataset_name $20;
            dataset_name = "set1";
            do rep = 1 to 3;
                output;
            end;
            keep dataset_name rep;
        run;


data cov_robust;
            set cov_robust_log;
            by rep;
            retain  var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

            
		    if Effect='Intercept' then do;  
		        var_alfa_r = Col1;
		        cov_alfa_beta_r = Col2;
		        cov_alfa_gamma_r = Col3;
		    end;

		    if Effect='xij' then do; 
		        var_beta_r = Col2;
		        cov_beta_gamma_r = Col3;
		    end;

		    if Effect='zij' then do;  
		        var_gamma_r = Col3;
		    end;

            if last.rep then output;
            keep rep var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

        run;

proc print data=cov_robust;run;

data cov_naive;
            set cov_naive_log;
            by rep;
            retain  var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

            
		    if Effect='Intercept' then do;  
		        var_alfa_n = Col1;
		        cov_alfa_beta_n = Col2;
		        cov_alfa_gamma_n = Col3;
		    end;

		    if Effect='xij' then do; 
		        var_beta_n = Col2;
		        cov_beta_gamma_n = Col3;
		    end;

		    if Effect='zij' then do;  
		        var_gamma_n= Col3;
		    end;

            if last.rep then output;
            keep rep var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

        run;

proc print data=cov_naive;run;


proc sort data=temp_log out=sorted_temp_log;
    by rep center;
run;

proc print data=sorted_temp_log;
run;

data data_with_params_log;
    merge sorted_temp_log(in=a)
          parms_wide_log(in=b)
          ranef_log(in=c) cov_robust(in=d) cov_naive(in=e);
    by rep;
    if a; 
run;
proc print data=data_with_params_log;
run;

data avg_rd_log;
    set data_with_params_log;
    by rep center;

    array u_center[3] _temporary_;
    array sum_diff[3] _temporary_;
    array n_subj[3] _temporary_;

    array grad_alpha[3] _temporary_;
    array grad_beta[3]  _temporary_;
    array grad_gamma[3] _temporary_;

    if first.rep then do;
        call streaminit(12345 + rep);

        do s = 1 to 3;
            sum_diff[s] = 0;
            n_subj[s] = 0;

            grad_alpha[s] = 0;
            grad_beta[s]  = 0;
            grad_gamma[s] = 0;
        end;
    end;

    if first.center then do;
        do s = 1 to 3;
            u_center[s] = rand("Normal", 0, sqrt(sigma2_c_estimate));
        end;
    end;

    do s = 1 to 3;

        eta1 = param_Intercept + param_xij + param_zij*zij + u_center[s];
        p1   = exp(eta1) / (1 + exp(eta1));

        eta0 = param_Intercept + param_zij*zij + u_center[s];
        p0   = exp(eta0) / (1 + exp(eta0));

        diff = p1 - p0;
        sum_diff[s] + diff;
        n_subj[s] + 1;

        grad_alpha[s] + (p1*(1-p1) - p0*(1-p0));

        grad_beta[s]  + (p1*(1-p1) * param_xij);

        grad_gamma[s] + ((p1*(1-p1) - p0*(1-p0)) * zij);

    end;

    if last.rep then do;

        sum_rd = 0;
        gradA = 0;
        gradB = 0;
        gradG = 0;

        do s = 1 to 3;

            rd_sim = sum_diff[s] / n_subj[s];
            sum_rd + rd_sim;

            gradA + grad_alpha[s] / n_subj[s];
            gradB + grad_beta[s]  / n_subj[s];
            gradG + grad_gamma[s] / n_subj[s];
        end;

        rd_estimate     = sum_rd / 3;
        grad_alpha_mean = gradA / 3;
        grad_beta_mean  = gradB / 3;
        grad_gamma_mean = gradG / 3;

        output;
    end;
 keep rep rd_estimate grad_alpha_mean grad_beta_mean grad_gamma_mean;
run;


proc print data=avg_rd_log;
run; 


 data avg_rd;
            merge avg_rd_log
                  cov_robust cov_naive;
            by rep;
            
            var_rd_robust = 
                grad_alpha_mean**2 * var_alfa_r +
                grad_beta_mean**2 * var_beta_r +
                grad_gamma_mean**2 * var_gamma_r +
                
                2*grad_alpha_mean*grad_beta_mean * cov_alfa_beta_r +
                2*grad_alpha_mean*grad_gamma_mean * cov_alfa_gamma_r +
                2*grad_beta_mean*grad_gamma_mean * cov_beta_gamma_r;
            
            se_rd_robust = sqrt(var_rd_robust);
            
            var_rd_naive = 
                grad_alpha_mean**2 * var_alfa_n +
                grad_beta_mean**2 * var_beta_n +
                grad_gamma_mean**2 * var_gamma_n +
                
                2*grad_alpha_mean*grad_beta_mean * cov_alfa_beta_n +
                2*grad_alpha_mean*grad_gamma_mean * cov_alfa_gamma_n +
                2*grad_beta_mean*grad_gamma_mean * cov_beta_gamma_n;
            
            se_rd_naive = sqrt(var_rd_naive);
            
            keep rep rd_estimate se_rd_robust se_rd_naive;
        run;
proc print data=avg_rd ;
run;


proc print data=parms_wide_log ;
run;

proc print data=avg_rd ;
run;
proc print data=ranef_log ;
run;


data results_final_log;
    merge all_reps(in=all) parms_wide_log(in=a)
          avg_rd(in=b) ranef_log(in=c);
    by rep;
    if not (a and b) then do;
                param_Intercept = .;
                param_xij = .;
                param_zij = .;
                se_rd_robust = .;
                se_rd_naive = .;
                rd_estimate = .;
                sigma2_c_estimate=.;
            end;

    
    Intercept_estimate = param_Intercept;
    zij_estimate = param_zij;
    logOR_estimate = param_xij; 
    rd_se_robust = se_rd_robust;
    rd_se_naive = se_rd_naive; 

    LowerCL_robust = rd_estimate - 1.96 * rd_se_robust;
    UpperCL_robust = rd_estimate + 1.96 * rd_se_robust;

    LowerCL_naive = rd_estimate - 1.96 * rd_se_naive;
    UpperCL_naive = rd_estimate + 1.96 * rd_se_naive;
    
    drop param_: se_: ;
run;

proc print data=results_final_log; run;


data conv_log;
    set convstat_log;
    converged = (Status=0);
    keep rep converged;
run;

proc print data=conv_log; run;
   
data final_log;
    merge results_final_log(in=b)
          conv_log(in=c);
    by rep;

    if not c or converged=0 or abs(rd_estimate)>1 or sigma2_c_estimate<=0 then do;
        converged = 0;
        Intercept_estimate = .;
	    rd_se_robust = .;
	    rd_se_naive = .;

        rd_estimate = .;
	    zij_estimate = .;
	    logOR_estimate = .;
        sigma2_c_estimate =.;
        LowerCL_robust =.;
        UpperCL_robust =.;
        LowerCL_naive =.;
        UpperCL_naive =.;
         
    end;
run;


proc print data=final_log; run;
*/


%macro glmm_logit_link;

    /* Crea il dataset finale vuoto dove verranno salvati tutti i risultati */
    data mod_log.glmm_logit_results;
        length dataset_name $20;
		dataset_name = "";
	    rep = .;
	    Intercept_estimate = .;
        rd_estimate = .;

		rd_se_emp = .;
		rd_se_model = .;

	    zij_estimate = .;
	    logOR_estimate = .;

        sigma2_c_estimate =.;
        LowerCL_robust =.;
        UpperCL_robust =.;
        LowerCL_naive =.;
        UpperCL_naive =.;
	    converged = .;
	    stop; 
    run;

    /* Loop su tutti i dataset */
    %do set_num = 1 %to 144;

        %put *** log_set&set_num. - GLMM LOGIT ***;

        ods select none;
        ods output ParameterEstimates=parms_&set_num. /*Fixed-effects solution */
                   CovParms=covparms_&set_num.        /*Estimated covariance parameters in GLMMs*/  
                   ConvergenceStatus=convstat_&set_num.
                   CovB=cov_robust_log_&set_num.      /*Approximate covariance matrix of fixed-effects parameter estimates*/
                   CovBModelBased = cov_naive_log_&set_num.; /*Model-based (unadjusted) covariance matrix of fixed effects */

        /*  GLMM logit with random intercept per center */
        proc glimmix data=data_log.log_set&set_num. method=laplace empirical;
            by rep;                             
            class center;
            model yij(descending) = xij zij / dist=binary link=logit solution covb(details);
            random intercept / subject=center; 
            nloptions maxiter=50;
        run;
        ods select all;

       /*select parameter and transpose (to have 1 rep for row and columns for x and z)*/  
        data fixef_&set_num.;
            set parms_&set_num.;
            dataset_name = "log_set&set_num.";
            keep dataset_name rep Effect Estimate StdErr;
        run;

        proc transpose data=fixef_&set_num. out=parms_wide_&set_num.(drop=_NAME_) prefix=param_;
            by dataset_name rep;
            id Effect;
            var Estimate;
        run;


        /* estraction random intercept (Covariance Parameter Estimates of the intercept inside each center)  */
        data ranef_&set_num.;
            set covparms_&set_num.;
            dataset_name = "log_set&set_num.";
            sigma2_c_estimate = Estimate;         /* Stima della varianza dell'intercept casuale */
            keep dataset_name rep sigma2_c_estimate;
        run;

        /* Create a dataset for all the rep */
        data all_reps_&set_num.;
            length dataset_name $20;
            dataset_name = "log_set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;

        /* Extract Empirical variances and covariances from the CovB matrix */
        data cov_robust_delta&set_num.;
            set cov_robust_log_&set_num.;
            by rep;
            retain  var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

            
		    if Effect='Intercept' then do;  
		        var_alfa_r = Col1;
		        cov_alfa_beta_r = Col2;
		        cov_alfa_gamma_r = Col3;
		    end;

		    if Effect='xij' then do; 
		        var_beta_r = Col2;
		        cov_beta_gamma_r = Col3;
		    end;

		    if Effect='zij' then do;  
		        var_gamma_r = Col3;
		    end;

            if last.rep then output;
            keep rep var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

        run;



        /* Extract Model-Based variances and covariances from the CovBModelBased matrix */
        data cov_naive_delta&set_num.;
            set cov_naive_log_&set_num.;
            by rep;
            retain  var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

            
		    if Effect='Intercept' then do;  
		        var_alfa_n = Col1;
		        cov_alfa_beta_n = Col2;
		        cov_alfa_gamma_n = Col3;
		    end;

		    if Effect='xij' then do; 
		        var_beta_n = Col2;
		        cov_beta_gamma_n = Col3;
		    end;

		    if Effect='zij' then do;  
		        var_gamma_n= Col3;
		    end;

            if last.rep then output;
            keep rep var_alfa_n var_beta_n var_gamma_n cov_alfa_beta_n cov_alfa_gamma_n cov_beta_gamma_n;

        run;

     /* Monte Carlo calculation of the marginal Average Risk Difference (RD) */
       proc sort data=data_log.log_set&set_num. out=sorted_data_&set_num.;
		    by rep center;
		run;

		/* Merge */
		data data_with_params_&set_num.;
		    merge sorted_data_&set_num.(in=a)
		          parms_wide_&set_num.(in=b)
		          ranef_&set_num.(in=c) cov_robust_delta&set_num.(in=d) cov_naive_delta&set_num.(in=e);
		    by rep;
            if a;
		run;

        data avg_rd_&set_num.;
            set data_with_params_&set_num.;
            by rep center;

            /*Create 6 arrays with 1000 elements each (one per Monte Carlo scenario)*/
            array u_center[1000] _temporary_;
            array sum_diff[1000] _temporary_;
            array n_subj[1000] _temporary_;
            array grad_alpha[1000] _temporary_;
            array grad_beta[1000]  _temporary_;
            array grad_gamma[1000] _temporary_;
            
			/*For the first rep (overro ogni volte che iniziamo a mostrargli un nuovo dataset, dato che in ogni rep ci 
			sono 380 obs)  reset all accumulators for the 1000 scenarios. Quinsi generiamo dei vettori che hanno
			1000 obs e a cui gli passeremo ogni soggetto del dataset, quindi questi vettori verranno aggiornati 380 volte*/
            if first.rep then do; 
                call streaminit(12345 + rep); /*different seed for each rep*/
                
                do s = 1 to 1000;
                    sum_diff[s] = 0;
                    n_subj[s] = 0;
                    grad_alpha[s] = 0;
                    grad_beta[s]  = 0;
                    grad_gamma[s] = 0;
                end;
            end;

			/*for each center you generate 1000 different values ??of u_c.	So you apply the same 
			u_center inside the same cluster but different for each scenario*/
            if first.center then do;
                do s = 1 to 1000;
                    u_center[s] = rand("Normal", 0, sqrt(sigma2_c_estimate));
                end;
            end;
            /*Quindi accumulo per tutti gli 1000 scenari mano a mano che gli passo tutti i soggetti dentro 
			ogni replica. Alla fine avro sempre degli array con 1000 osservazioni ma che si sono aggiornati mano
			a mano che gli ho passato un nuovo soggetto*/
            do s = 1 to 1000;
                eta1 = param_Intercept + param_xij + param_zij*zij + u_center[s];
                p1 = exp(eta1) / (1 + exp(eta1));
                
                eta0 = param_Intercept + param_zij*zij + u_center[s];
                p0 = exp(eta0) / (1 + exp(eta0));
                
                sum_diff[s] = sum_diff[s] + (p1 - p0);
                n_subj[s] = n_subj[s] + 1;
                
                /* GRADIENTI CORRETTI */
                grad_alpha[s] = grad_alpha[s] + (p1*(1-p1) - p0*(1-p0));
                grad_beta[s]  = grad_beta[s] + p1*(1-p1); 
                grad_gamma[s] = grad_gamma[s] + ((p1*(1-p1) - p0*(1-p0)) * zij);
            end;

           /*Arrivati qui abbiamo i 6 diversi vettori temporanei che hanno passato ogni soggwtto della replica 
			e che hanno accumulato le informazioni. Ogni vettore e lungo 1000 per ogni diverso scenario.
			Quello che facciamo ora e sostanzialemnte fare una media di tutti i valori dei vettori temporanei*/
            if last.rep then do;
                sum_rd = 0;
                gradA = 0;
                gradB = 0;
                gradG = 0;

                do s = 1 to 1000;
                    rd_sim = sum_diff[s] / n_subj[s]; /*prende mano a mano tutti i valori del vettore e si sovrascrive ogni volta*/

					 /*somma mano a mano tutti i valori della rd, quindi si aggiorna tenendo conto dei valori prima*/
                    sum_rd = sum_rd + rd_sim;             
                    gradA = gradA + grad_alpha[s] / n_subj[s];
                    gradB = gradB + grad_beta[s]  / n_subj[s];
                    gradG = gradG + grad_gamma[s] / n_subj[s];
                end;
                
                rd_estimate = sum_rd / 1000;
                grad_alpha_mean = gradA / 1000;
                grad_beta_mean  = gradB / 1000;
                grad_gamma_mean = gradG / 1000;

                output;
            end;
            
            keep dataset_name rep rd_estimate grad_alpha_mean grad_beta_mean grad_gamma_mean;
        run;

        /*take the averaged gradient and rd_estimates to calculate the variance with deltha methos*/
        data avg_rd_log_&set_num.;
            merge avg_rd_&set_num.
                  cov_robust_delta&set_num. cov_naive_delta&set_num.;
            by rep;
            
            var_rd_robust = 
                grad_alpha_mean**2 * var_alfa_r +
                grad_beta_mean**2 * var_beta_r +
                grad_gamma_mean**2 * var_gamma_r +
                
                2*grad_alpha_mean*grad_beta_mean * cov_alfa_beta_r +
                2*grad_alpha_mean*grad_gamma_mean * cov_alfa_gamma_r +
                2*grad_beta_mean*grad_gamma_mean * cov_beta_gamma_r;
            
            se_rd_robust = sqrt(var_rd_robust);
            
            var_rd_naive = 
                grad_alpha_mean**2 * var_alfa_n +
                grad_beta_mean**2 * var_beta_n +
                grad_gamma_mean**2 * var_gamma_n +
                
                2*grad_alpha_mean*grad_beta_mean * cov_alfa_beta_n +
                2*grad_alpha_mean*grad_gamma_mean * cov_alfa_gamma_n +
                2*grad_beta_mean*grad_gamma_mean * cov_beta_gamma_n;
            
            se_rd_naive = sqrt(var_rd_naive);
            
            keep rep rd_estimate se_rd_robust se_rd_naive;
        run;

		/* Merge con dataset scheletro */
        data results_final_&set_num.;
            merge all_reps_&set_num.(in=all)
                  parms_wide_&set_num.(in=a)
                  avg_rd_log_&set_num.(in=b)
                  ranef_&set_num.(in=c);
            by rep;
            
            /* If there are no estimates, initialize to missing */
            if not (a and b and c) then do;
                param_Intercept = .;
                param_xij = .;
                param_zij = .;
                se_rd_robust = .;
                se_rd_naive = .;
                sigma2_c_estimate = .;
                rd_estimate = .;
            end;
            /*Rename var*/
            Intercept_estimate = param_Intercept;
		    zij_estimate = param_zij;
		    logOR_estimate = param_xij; 
		    rd_se_emp   = se_rd_robust;
			rd_se_model = se_rd_naive; 

            /*Calculate Wald CI*/
		    LowerCL_robust = rd_estimate - 1.96 * rd_se_emp;
		    UpperCL_robust = rd_estimate + 1.96 * rd_se_emp;

		    LowerCL_naive = rd_estimate - 1.96 * rd_se_model;
		    UpperCL_naive = rd_estimate + 1.96 * rd_se_model;
		    
		    drop param_: se_: ;

        run;

        /* Convergence: 1 se Status=0, altrimenti 0 */
        data conv_&set_num.;
            set convstat_&set_num.;
            converged = (Status=0);
            keep rep converged;
        run;

        /* Merge finale dei risultati con flag di convergenza e controllo validità */
        data final_&set_num.;
            merge results_final_&set_num.(in=a)
                  conv_&set_num.(in=b);
            by rep;
            if not b then converged = 0;

            /* Check convergence and validity of RD values ??and random variance */
            if converged=0 or abs(rd_estimate)>1 or sigma2_c_estimate<=0 then do;
                converged = 0;
		        Intercept_estimate = .;
				rd_se_emp = .;
				rd_se_model = .;
		        rd_estimate = .;
			    zij_estimate = .;
			    logOR_estimate = .;
		        sigma2_c_estimate =.;
		        LowerCL_robust =.;
		        UpperCL_robust =.;
		        LowerCL_naive =.;
		        UpperCL_naive =.;
            end;
        run;

        /* Appendi i risultati finali al dataset cumulativo */
        proc append base=mod_log.glmm_logit_results data=final_&set_num. force; run;

        /* Pulizia dei dataset temporanei */
		proc datasets lib=work nolist;
		    delete parms_&set_num. covparms_&set_num. convstat_&set_num.
                   fixef_&set_num. ranef_&set_num. 
                   parms_wide_&set_num. results_final_&set_num. final_&set_num. 
                   sorted_data_&set_num. data_with_params_&set_num. 
                   avg_rd_&set_num. conv_&set_num. all_reps_&set_num.
                   cov_robust_log_&set_num. cov_naive_log_&set_num.
                   cov_robust_delta&set_num. cov_naive_delta&set_num.
                   avg_rd_log_&set_num.;
		quit;

    %end;

%mend;


/*
%glmm_logit_link;

*/






/************************************************** GLM LOGIT LINK ****************************************************/





%macro glm_logit_link;

    /* Dataset per salvare i risultati finali */
    data mod_log.glm_logit_results;
	    length dataset_name $30;
	    dataset_name = "";
	    rep = .;
        Intercept_estimate = .;
        rd_estimate = .;
        zij_estimate = .;

        rd_se_model = .;
        LowerCL = .;
		UpperCL = .;

        
        logOR_estimate = .;
        converged = .;
       stop; /* crea il dataset senza osservazioni */
	run;


    /* Loop attraverso tutti i 144 dataset */
    %do set_num = 1 %to 144;

        %put *** log_set&set_num. - GLM LOGIT ***;
		options nonotes nosource nosource2;  
        
        ods select none;

        ods output 
		    ConvergenceStatus=convstat_&set_num.
            ParameterEstimates=parms_&set_num. (where=(Parameter in ("Intercept" "xij" "zij")))

            CovB=cov_&set_num.;

        proc genmod data=data_log.log_set&set_num. descending;
            by rep;
            model yij = xij zij/ dist=binomial link=logit maxiter=50 covb;
        run;

		ods select all;  
        options notes source source2;

        /* Prepara parametri */
        data parms_&set_num.;
            set parms_&set_num.;
            dataset_name = "log_set&set_num.";
            keep dataset_name rep Parameter Estimate; 
        run;

        /* Trasponi parametri */
        proc transpose data=parms_&set_num. out=parms_wide_&set_num.(drop=_NAME_) prefix=param_;
            by dataset_name rep;
            id Parameter;
            var Estimate;
        run;


		/* Crea dataset scheletro con tutte le repliche */
        data all_reps_&set_num.;
            length dataset_name $30;
            dataset_name = "log_set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;

        /* Estrai matrice di covarianza  */
        data cov_delta_&set_num.;
            set cov_&set_num.;
            by rep;
            retain  var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;

            
		    if RowName='Prm1' then do;  
		        var_alfa_r = Prm1;
		        cov_alfa_beta_r = Prm2;
		        cov_alfa_gamma_r = Prm3;
		    end;

		    if RowName='Prm2' then do; 
		        var_beta_r = Prm2;
		        cov_beta_gamma_r = Prm3;
		    end;

		    if RowName='Prm3' then do;  
		        var_gamma_r = Prm3;
		    end;

            if last.rep then output;
            keep rep var_alfa_r var_beta_r var_gamma_r cov_alfa_beta_r cov_alfa_gamma_r cov_beta_gamma_r;
        run;


		data predictions_&set_num.;
		    merge data_log.log_set&set_num.(in=a) 
		          parms_wide_&set_num.(in=b) cov_delta_&set_num.(in=c);
		    by rep;
		    if a and b and c;
		    
		    linear_pred_1 = param_Intercept + param_xij*1 + param_zij*zij;
		    pi_hat_1 = exp(linear_pred_1)/(1+exp(linear_pred_1));
		    
		    linear_pred_0 = param_Intercept + param_xij*0 + param_zij*zij;
		    pi_hat_0 = exp(linear_pred_0)/(1+exp(linear_pred_0));
		    
		    rd_i = pi_hat_1 - pi_hat_0;
		    
		    grad_alfa = pi_hat_1*(1-pi_hat_1) - pi_hat_0*(1-pi_hat_0);
		    grad_beta = pi_hat_1*(1-pi_hat_1);
		    grad_gamma = (pi_hat_1*(1-pi_hat_1) - pi_hat_0*(1-pi_hat_0)) * zij;
		            

		run;

        proc means data=predictions_&set_num. noprint;
		    by rep;
		    var rd_i grad_alfa grad_beta grad_gamma;
		            output out=avg_rd_&set_num.
		                   mean(rd_i)=rd_estim 
		                   mean(grad_alfa)=g_alfa 
		                   mean(grad_beta)=g_beta
		                   mean(grad_gamma)=g_gamma
		                   n=n_obs;
		run;

        /*take the averaged gradient and rd_estimates to calculate the variance with deltha methos*/
        data avg_rd_log_&set_num.;
            merge avg_rd_&set_num.
                  cov_delta_&set_num.;
            by rep;
            
            var_rd = 
                g_alfa**2 * var_alfa_r +
                g_beta**2 * var_beta_r +
                g_gamma**2 * var_gamma_r +
                
                2*g_alfa*g_beta * cov_alfa_beta_r +
                2*g_alfa*g_gamma * cov_alfa_gamma_r +
                2*g_beta*g_gamma * cov_beta_gamma_r;
            
            se_rd= sqrt(var_rd);
            
            
            keep rep rd_estim se_rd;
        run;

        data results_&set_num.;
            merge all_reps_&set_num.(in=all)
                  parms_wide_&set_num.(in=a) 
                  avg_rd_log_&set_num.(in=b);
            by rep;
            
            /* Se non ci sono stime, inizializza a missing */
            if not (a and b) then do;
                param_Intercept = .;
                param_xij = .;
                param_zij = .;
                se_rd = .;
                rd_estim = .;

            end;
		    Intercept_estimate = param_Intercept;
		    rd_estimate= rd_estim;
		    zij_estimate = param_zij;
		    logOR_estimate = param_xij; 
		    rd_se_model = se_rd;

		    LowerCL = rd_estimate - 1.96 * rd_se_model;
		    UpperCL = rd_estimate + 1.96 * rd_se_model;

		    drop param_: se_: _TYPE_ _FREQ_ n_obs dataset_name rd_estim;

        run;

        /* Convergenza */
        data conv_&set_num.;
            set convstat_&set_num.;
            converged = (Status=0);
            keep rep converged;
        run;

        /* Merge finale */
				
		data final_&set_num.;
		    merge results_&set_num.(in=a) conv_&set_num.(in=b);
		    by rep;
		    dataset_name = "log_set&set_num.";

		    if not b then converged = 0;
		    if converged=0 or abs(rd_estimate) > 1 then do;
                converged = 0;  
                Intercept_estimate = .;
                rd_estimate = .;
                zij_estimate = .;
                logOR_estimate = .; 
                rd_se_model = .;
                LowerCL = .;  
                UpperCL = .;  
		    end;
		run;

        /* Appendi risultati finali */
        proc append base=mod_log.glm_logit_results data=final_&set_num. force; run;

        /* Pulizia */
        proc datasets lib=work nolist;
            delete parms_&set_num. parms_wide_&set_num. 
                   cov_&set_num. cov_delta_&set_num.
                   predictions_&set_num. avg_rd_&set_num. avg_rd_log_&set_num.
                   results_&set_num. conv_&set_num. convstat_&set_num. 
                   final_&set_num. all_reps_&set_num.;
        quit;

    %end;

%mend;
/*
%glm_logit_link;
*/


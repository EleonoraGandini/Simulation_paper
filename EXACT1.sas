
libname data "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset";
libname out "E:\CESP-ONCOSTAT\E_GANDINI\Paper\EXACT";
%let nrep = 1000;


/*
data temp_single;
    set data.set3;
    where rep in (1);
run;

proc format;
    value xij_desc
        1 = '1'
        0 = '2'; 
run;

proc freq data=temp_single ORDER=FORMATTED;
    by rep;
    format xij xij_desc.;
            tables xij * yij / riskdiff(column=2 CL=(WALD MN WILSON FM EXACT));
			exact riskdiff(method=fmscore);
run;*/

%macro calculate_freq_ci_exact_1;

	proc format;
        value xij_desc
            1 = '1'
            0 = '2'; 
    run;
    data out.freq_ci_exact_1_3;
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
    
  %do set_num = 1 %to 5 %by 2;
        %put *** SET&set_num. - PROC FREQ EXACT ***;
        options nonotes nosource nosource2;
        
        ods select none;
        ods output PdiffCLs = riskdiff_ci_exact_&set_num.;
        proc freq data=data.set&set_num. ORDER=FORMATTED;
            by rep;
            format xij xij_desc.;  /* Applica il formato */
            tables xij * yij / riskdiff(column=2 CL=(WALD MN WILSON FM EXACT));
			exact riskdiff(method=fmscore);
        run;
        ods select all;
        options notes source source2;
        
        data freq_ci_exact_&set_num.;
            length dataset_name $30 Type $30; 
            set riskdiff_ci_exact_&set_num.;
            rd_estimate=RiskDifference;
            drop Table Column RiskDifference;
            dataset_name = "set&set_num.";
        run;

        data all_reps_&set_num.;
            length dataset_name $30;
            dataset_name = "set&set_num.";
            do rep = 1 to &nrep.;
                output;
            end;
            keep dataset_name rep;
        run;

        data results_&set_num.;
            merge all_reps_&set_num.(in=all)
                  freq_ci_exact_&set_num.(in=a);
            by rep dataset_name;
            
            if not a then do;
                Type = "";
                rd_estimate = .;
                LowerCL = .;
                UpperCL = .;
            end;
            if a then converged = 1;
            else converged = 0;
        run;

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
        
        proc append base=out.freq_ci_exact_1_3 data=final_&set_num. force;
        run;
        
        proc datasets lib=work nolist;
            delete riskdiff_ci_exact_&set_num. freq_ci_exact_&set_num. 
                   results_&set_num. all_reps_&set_num. final_&set_num.;
        quit;
    %end;
%mend calculate_freq_ci_exact_1;
%calculate_freq_ci_exact_1;

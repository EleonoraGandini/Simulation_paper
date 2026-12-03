libname data "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset";
libname data_log "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset_log";
libname mod      "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod";
libname mod_pt2  "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_pt2";
libname mod_logB "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_B";
libname mod_logC "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_C";
libname out "E:\CESP-ONCOSTAT\E_GANDINI\Paper\CI";

libname ex "E:\CESP-ONCOSTAT\E_GANDINI\Paper\EXACT";

proc printto log="E:\CESP-ONCOSTAT\E_GANDINI\Paper\7-CI_corr.txt" new;
run;


%put %sysfunc(pathname(work));

/*

data all_avg_cover;
    length dataset_name $30 Type $50 cover_avg 8 _FREQ_ 8;
    stop;
run;

data all_avg_widths;
    length dataset_name $30 Type $50 width_avg 8 _FREQ_ 8;
    stop;
run;

data all_avg_concordance;
    length dataset_name $30 margin 8 concordance_avg 8 _FREQ_ 8;
    stop;
run;

data all_conclusions;
    length dataset_name $30 Type $50 conclusion $10 COUNT 8 PERCENT 8;
    stop;
run;


data models_1;
		    length dataset_name $30 Type $50;  
		    set out.all_models_ci;
		    where dataset_name = "set2";
		run;

data freq_ci_1;
                length dataset_name $30 Type $50;
                set out.all_freq;
                where dataset_name = "set2";
            run;

data output_ds_1;
		    set freq_ci_1 models_1;
		run;


 
proc print data=output_ds_1(obs=10); where rep=1;run;

proc sort data=output_ds_1;
		    by rep;
		run;


proc sql noprint;
    select rd into :true_rd_1 trimmed
    from data.set_mapping
    where dataset_name = "set2";
quit;



data coverage_1;
    set output_ds_1;
    true_rd = &true_rd_1.;
    covered = (LowerCL <= true_rd <= UpperCL);
run;

proc print data=coverage_1;where rep=1; run;

proc means data=coverage_1 mean noprint;
    class Type;
    var covered;
    output out=avg_cover_1
           mean(covered)=cover_avg;
run;

proc print data=avg_cover_1; run;

data avg_cover_1;
    set avg_cover_1;
    where _TYPE_ = 1;
	dataset_name = "set2";
	drop _TYPE_ ;
run;

proc print data=avg_cover_1; run;

proc append base=all_avg_cover data=avg_cover_1 force;
        run;
proc print data=all_avg_cover; run;





data widths_1;
    set output_ds_1;
    width = UpperCL - LowerCL;
run;

proc print data=widths_1(obs=20);run;

proc means data=widths_1 mean;
    class Type;
    var width;
	output out=avg_widths 
           mean(width) =width_avg ;
run;

proc print data=avg_widths;run;

data avg_widths;
		    set avg_widths;
		    where _TYPE_ = 1;
		    dataset_name = "set2";
		    drop _TYPE_ ;
		run;

proc print data=avg_widths;run;

 proc append base=all_avg_widths data=avg_widths force;
        run;

proc print data=all_avg_widths;run;




data classified;
    set output_ds_1;
    true_rd = &true_rd_1.;
    margin = 0.05;
    if UpperCL < margin then conclusion = "N-INF";
    else conclusion = "INC";
run;


proc print data=classified;run;

proc sort data=classified;by Type;run;

proc freq data=classified noprint;
    tables Type * conclusion / out=conclusion_summary;
    by Type;
run;

proc freq data=classified;
    tables Type ;
run;

proc print data=out.all_freq;
    where dataset_name = "set2" and missing(Type);
run;


proc print data=out.all_models_ci;
    where dataset_name = "set2" and missing(Type);
run;

proc print data=conclusion_summary;run;


data conclusion_summary;
    set conclusion_summary;
    dataset_name = "set2";
run;

proc append base=all_conclusions data=conclusion_summary force;
run;

proc print data=classified; where rep=3;run;

proc sql;
    create table concordance as
    select rep,
           (count(distinct conclusion) = 1) as concordant
    from classified
    group by rep;
quit;


proc print data=concordance;where rep in (1,2,3,4,5,6,7,8,9,10);run;


proc means data=concordance mean;
    var concordant;
	output out=avg_concordance mean(concordant)=concordance_avg;

run;

proc print data=avg_concordance;run;

data avg_concordance;
		    set avg_concordance;
		    dataset_name = "set2";
            margin = 0.05;
		    drop _TYPE_ ;
		run;



proc append base=all_avg_concordance data=avg_concordance force;
        run;
proc print data=all_avg_concordance;run;


proc print data=all_avg_cover; run;

proc print data=all_avg_widths;run;

proc print data=all_avg_concordance; run;

proc print data=all_conclusions; run;

*/


/*SISTEMA I DATI DEI MODELLI*/




/* Create empty tables with correct structure */
data out.all_avg_cover;
    length dataset_name $30 Type $50 cover_avg 8 _FREQ_ 8;
    stop;
run;

data out.all_avg_widths;
    length dataset_name $30 Type $50 width_avg 8 _FREQ_ 8;
    stop;
run;

data out.all_avg_concordance;
    length dataset_name $30 margin 8 concordance_avg 8 _FREQ_ 8;
    stop;
run;

data out.all_conclusions;
    length dataset_name $30 Type $50 conclusion $10 COUNT 8 PERCENT 8;
    stop;
run;


/*CALCULATE METRICS FOR CI*/

%macro analyze_ci(lib=, prefix=, data=, freq=);
    %put NOTE: Processing &lib..&prefix. datasets;
    %do set_num = 1 %to 144;
	%put NOTE: Processing &prefix.&set_num.;

/*Aggiungi i risultati dei modelli*/
		data models_&set_num.;
		    length dataset_name $30 Type $50;  
		    set out.&data;
		    where dataset_name = "&prefix.&set_num.";
		run;

/*In base agli input che gli diamo set o log_set calcola le metriche per una delle due proc freq*/
            data freq_ci_&set_num.;
                length dataset_name $30 Type $50;
                set out.&freq;
                where dataset_name = "&prefix&set_num.";
            run;
      

		/* Combina PROC FREQ + Modelli */
		data output_ds_&set_num.;
		    set freq_ci_&set_num. models_&set_num.;
		run;

		proc sort data=output_ds_&set_num.;
		    by rep;
		run;
		/* Ottieni true_rd unici */
		proc sql noprint;
		    select rd into :true_rd trimmed
		    from &lib..set_mapping
		    where dataset_name = "&prefix&set_num.";
		quit;
        
        /* Coverage probability */
        data coverage_&set_num.;
            set output_ds_&set_num.;
            true_rd = &true_rd.;  
            covered = (LowerCL <= true_rd <= UpperCL);
        run;
        
        proc means data=coverage_&set_num. mean noprint;
            class Type;
            var covered;
            output out=avg_cover_&set_num. mean(covered)=cover_avg;
        run;
        
        data avg_cover_&set_num.;
			length dataset_name $30;
		    set avg_cover_&set_num.;
		    where _TYPE_ = 1;
		    dataset_name = "&prefix.&set_num.";
		    drop _TYPE_ ;
		run;
        
        proc append base=out.all_avg_cover data=avg_cover_&set_num. force;
        run;
        
        /* Average width */
        data widths_&set_num.;
            set output_ds_&set_num.;
            width = UpperCL - LowerCL;
        run;
        
        proc means data=widths_&set_num. mean noprint;
            class Type;
            var width;
            output out=avg_widths_&set_num. mean(width)=width_avg;
        run;
        
        data avg_widths_&set_num.;
			length dataset_name $30;
		    set avg_widths_&set_num.;
		    where _TYPE_ = 1;
		    dataset_name = "&prefix.&set_num.";
		    drop _TYPE_ ;
		run;

        
        proc append base=out.all_avg_widths data=avg_widths_&set_num. force;
        run;
        
        /* Concordance */
       
        data classified_&set_num.;
			length conclusion $10;
            set output_ds_&set_num.;
            true_rd = &true_rd.;  
			margin=0.05;
            if UpperCL < margin then conclusion = "N-INF";
            else conclusion = "INC";
        run;

		proc sort data=classified_&set_num.;
		    by Type;
		run;

		/* Tabella riassuntiva delle conclusioni per tipo di CI */
		proc freq data=classified_&set_num. noprint;
		    tables Type * conclusion / out=conclusion_summary_&set_num.;
			by Type;
		run;

		/* Aggiungi nome dataset per identificazione */
		data conclusion_summary_&set_num.;
			length dataset_name $30;
		    set conclusion_summary_&set_num.;
		    dataset_name = "&prefix.&set_num.";
		run;

		/* Append al dataset cumulativo */
		proc append base=out.all_conclusions data=conclusion_summary_&set_num. force;
		run;
        
        proc sql;
		    create table concordance_&set_num. as
		    select rep,
		           (count(distinct conclusion) = 1) as concordant
		    from classified_&set_num.
		    group by rep;
		quit;
        
        proc means data=concordance_&set_num. mean noprint;
            var concordant;
            output out=avg_concordance_&set_num. mean(concordant)=concordance_avg;
        run;
        
        data avg_concordance_&set_num.;
		    length dataset_name $30;
		    set avg_concordance_&set_num.;
		    dataset_name = "&prefix.&set_num.";
			margin = 0.05;
		    drop _TYPE_;
		run;

        
        proc append base=out.all_avg_concordance data=avg_concordance_&set_num. force;
        run;
		/* Cleanup */
        proc datasets lib=work nolist;
            delete models_&set_num. freq_ci_&set_num. output_ds_&set_num. 
                   temp_single_&set_num. true_rd_unique_&set_num.
                   coverage_&set_num. avg_cover_&set_num.
                   widths_&set_num. avg_widths_&set_num.
                   classified_&set_num. conclusion_summary_&set_num.
                   concordance_&set_num. avg_concordance_&set_num.;
        quit;
    %end;
%mend analyze_ci;

/* Esegui per i dataset identity link */
%analyze_ci(lib=data, prefix=set, data=all_models_ci, freq=all_freq);
%analyze_ci(lib=data_log, prefix=log_set, data=all_models_ci_log, freq=all_freq_log);

/* Log link datasets 
%analyze_ci(lib=datalog, prefix=log_set);*/

/*

proc freq data=mod.gee_binomial_results;
  tables converged;
  where dataset_name="set1";
run;*/

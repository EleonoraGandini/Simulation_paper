libname data "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset";
libname data_log "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset_log";
libname mod      "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod";
libname mod_pt2  "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_pt2";
libname mod_logB "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_B";
libname mod_logC "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_C";

libname metr "E:\CESP-ONCOSTAT\E_GANDINI\Paper\metrics";



proc printto log="E:\CESP-ONCOSTAT\E_GANDINI\Paper\metrics.txt" new;
run;


%put %sysfunc(pathname(work));


/* ----------------------------------- METRICS ----------------------------------------*/

%macro create_summary(
    input_table=,      /* Tabella input */
    output_table=,     /* Tabella output */
    map_table=set_mapping,        /* Mapping table */
    model_name=,       /* Nome del modello */
    input_lib=,        /* Libreria input */
    mapping_lib=,      /* Libreria mapping */
	dgm=,              /*link */
    where_clause=,      /* Clausola WHERE opzionale */
	se_emp=a.rd_se_emp,
    se_model=a.rd_se_model
);

proc sql;
    create table metr.&output_table as
    select 
        a.dataset_name,
        "&model_name" as model length=20,
		"&dgm" as dgm length=8,
        b.scenario, b.p0, b.icc,
        case 
            when b.gamma = "0.2*alfa" then "0.2(beta0)"
            when b.gamma = "0*alfa" then "0"
            else b.gamma 
        end as gamma,
        b.rd       as nominal_rd,

        /* Media delle stime */
        mean(case when a.converged = 1 then a.rd_estimate else . end) as Estim_RD,
       
        
        /* Bias medio (SISTEMATICO) - signed bias - E(RD_hat) - RD*/
        mean(case when a.converged = 1 then (a.rd_estimate - b.rd) else . end) as bias,

        /* Absolute Bias = |E(RD_hat) - RD|  (NON è la media degli |errori|) */
        abs(mean(case when a.converged = 1 then (a.rd_estimate - b.rd) else . end)) as absolute_bias,

        /* Mean Absolute Error = media di |RD_hat - RD| */
        mean(case when a.converged = 1 then abs(a.rd_estimate - b.rd) else . end) as mae,
        
        /* Varianza empirica delle stime */
        var(case when a.converged = 1 then a.rd_estimate else . end) as variance_rd,
        
        /* Empirical  Standard deviation */
        std(case when a.converged = 1 then a.rd_estimate else . end) as sd_rd,
        
		/* Average Estimated Standard Error  */
		mean(case when a.converged = 1 then &se_emp   else . end) as avg_se_emp,
		mean(case when a.converged = 1 then &se_model else . end) as avg_se_model,  
 
        /* RMSE */
        sqrt(mean(case when a.converged = 1 then (a.rd_estimate - b.rd)**2 else . end)) as rmse,

        /* MSE decomposto: MSE = bias^2 + variance */
        calculated rmse**2 as mse,

        calculated bias**2 as bias_squared,

        /* Convergence Rate */
        sum(a.converged) / count(*) as convergence_rate,
        
        /* Numero repliche convergenti */
        sum(a.converged) as n_converged
        
    from &input_lib..&input_table as a
    left join &mapping_lib..&map_table as b on a.dataset_name = b.dataset_name
    %if %length(&where_clause) %then %do;
        where &where_clause
    %end;
    group by a.dataset_name, b.scenario, b.p0, b.icc, b.rd, b.gamma
    order by input(compress(a.dataset_name, '', 'kd'), best.);
quit;
%mend create_summary;


/* Modelli con libreria mod e data --------------- IDENTITY LINK ---------------------------- */
%create_summary(
    input_table=gee_binomial_results,
    output_table=sum_id_gee_bin,
    model_name=GEE Binomial,
    input_lib=mod,
    mapping_lib=data, 
	dgm=identity
);

%create_summary(
    input_table=gee_poisson_results,
    output_table=sum_id_gee_pois,
    
    model_name=GEE Poisson,
    input_lib=mod,
    mapping_lib=data, 
	dgm=identity
);

%create_summary(
    input_table=glm_binomial_results,
    output_table=sum_id_glm,
    
    model_name=GLM Binomial,
    input_lib=mod,
    mapping_lib=data, 
	dgm=identity,
	se_emp=.
);

%create_summary(
    input_table=freq_ci_results,
    output_table=sum_id_freq_ci,
    
    model_name=PROC FREQ,
    input_lib=mod,
    mapping_lib=data, 
	dgm=identity,
    where_clause=a.Type = "Wald",
    se_emp=.,
    se_model=(a.UpperCL - a.LowerCL)/(2*probit(0.975))
);


/*mod_pt2*/

%create_summary(
    input_table=gee_logit_results,
    output_table=sum_id_gee_logit,
    
    model_name=GEE Logit,
    input_lib=mod_pt2,
    mapping_lib=data, 
	dgm=identity
);

%create_summary(
    input_table=glmm_logit_results,
    output_table=sum_id_glmm_logit,
    
    model_name=GLMM Logit,
    input_lib=mod_pt2,
    mapping_lib=data, 
	dgm=identity
);

%create_summary(
    input_table=glm_logit_results,
    output_table=sum_id_glm_logit,
    
    model_name=GLM Logit,
    input_lib=mod_pt2,
    mapping_lib=data, 
    dgm=identity, 
	se_emp=.
);


/* ------------------------ --------------- LOGIT LINK ---------------------------- */
%create_summary(
    input_table=gee_binomial_results,
    output_table=sum_log_gee_bin,
    model_name=GEE Binomial,
    input_lib=mod_logB,
    mapping_lib=data_log, 
	dgm=logit
);

%create_summary(
    input_table=gee_poisson_results,
    output_table=sum_log_gee_pois,
    
    model_name=GEE Poisson,
    input_lib=mod_logB,
    mapping_lib=data_log, 
	dgm=logit
);

%create_summary(
    input_table=glm_binomial_results,
    output_table=sum_log_glm,
    
    model_name=GLM Binomial,
    input_lib=mod_logC,
    mapping_lib=data_log, 
	dgm=logit,
	se_emp=.
);

%create_summary(
    input_table=freq_ci_results,
    output_table=sum_log_freq_ci,
    
    model_name=PROC FREQ,
    input_lib=mod_logC,
    mapping_lib=data_log, 
	dgm=logit,
    where_clause=a.Type = "Wald",
    se_emp=.,
    se_model=(a.UpperCL - a.LowerCL)/(2*probit(0.975))
);



%create_summary(
    input_table=gee_logit_results,
    output_table=sum_log_gee_logit,
    
    model_name=GEE Logit,
    input_lib=mod_logB,
    mapping_lib=data_log, 
	dgm=logit
);

%create_summary(
    input_table=glmm_logit_results,
    output_table=sum_log_glmm_logit,
    
    model_name=GLMM Logit,
    input_lib=mod_logC,
    mapping_lib=data_log, 
	dgm=logit
);

%create_summary(
    input_table=glm_logit_results,
    output_table=sum_log_glm_logit,
    
    model_name=GLM Logit,
    input_lib=mod_logC,
    mapping_lib=data_log, 
    dgm=logit, 
	se_emp=.
);



/* ============================================COMBINA TUTTI I 4 MODELLI============================================ */

data metr.plot_data_all;
    set metr.sum_id_gee_bin
        metr.sum_id_gee_pois
        metr.sum_id_glm
        metr.sum_id_freq_ci
        metr.sum_id_gee_logit
        metr.sum_id_glmm_logit
        metr.sum_id_glm_logit

        metr.sum_log_gee_bin
        metr.sum_log_gee_pois
        metr.sum_log_glm
        metr.sum_log_freq_ci
        metr.sum_log_gee_logit
        metr.sum_log_glmm_logit
        metr.sum_log_glm_logit;

run;

proc sort data=metr.plot_data_all;
    by dgm scenario p0 gamma icc nominal_rd model;
run;
proc datasets library=metr nolist;
    modify plot_data_all;
    label p0="Event Rate";
quit;

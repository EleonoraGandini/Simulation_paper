libname data "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset";
libname data_log "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset_log";
libname mod      "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod";
libname mod_pt2  "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_pt2";
libname mod_logB "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_B";
libname mod_logC "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_C";
libname out "E:\CESP-ONCOSTAT\E_GANDINI\Paper\CI";

libname ex "E:\CESP-ONCOSTAT\E_GANDINI\Paper\EXACT";



/*UNISCI EXACT CON PROC FREQ*/
data ex.exact;
    set ex.freq_ci_exact_1_3 
		ex.freq_ci_exact_4_6 
		ex.freq_ci_exact_7_9 	
		ex.freq_ci_exact_10_12;
run;

proc sort data=ex.exact;
		    by dataset_name;
		run;




/*Crea dataset dei CI*/

data freq;
    set mod.freq_ci_results;
     where converged=1 and  dataset_name not in ("set1", "set3", "set5", "set7", "set9",
                                "set11", "set13", "set15", "set17", "set19", "set21", "set23");
run;

data out.all_freq;
    set freq
        ex.exact (where=(converged=1));
run;

data out.all_freq_log;
     set mod_logC.freq_ci_results;
	 run;

	 
%macro prep_model_ci(
    input_lib=, /*lib input*/
    input_table=, /*tab input*/
    type_mb=, /*nome modello model based*/
    type_e=, /*nome modello empirical*/
    lower_mb=, /*CI model based*/
    upper_mb=, /*CI model based*/
    lower_e=, /*CI empir*/
    upper_e= /*CI empir*/
);
    /* Model-Based */
    data &type_mb._data;
	    length Type $50;
        set &input_lib..&input_table (where=(converged=1));
        Type = "&type_mb";
        LowerCL = &lower_mb;
        UpperCL = &upper_mb;
        keep rep dataset_name Type LowerCL UpperCL;
    run;
    
    /* Empirical */
    data &type_e._data;
	    length Type $50;
        set &input_lib..&input_table (where=(converged=1));
        Type = "&type_e";
        LowerCL = &lower_e;
        UpperCL = &upper_e;
        keep rep dataset_name Type LowerCL UpperCL;
    run;
%mend prep_model_ci;


/*_________________________________________ IDENTITY DATA__________________________________________________*/

/* GEE Binomial */
%prep_model_ci(
    input_lib=mod,
    input_table=gee_binomial_results,
    type_mb=W_bin_MB,
    type_e=W_bin_E,
    lower_mb=LowerModelBased,
    upper_mb=UpperModelBased,
    lower_e=LowerEmpiric,
    upper_e=UpperEmpiric
);

/* GEE Poisson */
%prep_model_ci(
    input_lib=mod,
    input_table=gee_poisson_results,
    type_mb=W_pois_MB,
    type_e=W_pois_E,
    lower_mb=LowerModelBased,
    upper_mb=UpperModelBased,
    lower_e=LowerEmpiric,
    upper_e=UpperEmpiric
);

/* GEE Logit */
%prep_model_ci(
    input_lib=mod_pt2,
    input_table=gee_logit_results,
    type_mb=W_log_MB,
    type_e=W_log_E,
    lower_mb=LowerCL_naive,
    upper_mb=UpperCL_naive,
    lower_e=LowerCL_robust,
    upper_e=UpperCL_robust
);

/* GLMM Logit */
%prep_model_ci(
    input_lib=mod_pt2,
    input_table=glmm_logit_results,
    type_mb=W_log_glmm_MB,
    type_e=W_log_glmm_E,
    lower_mb=LowerCL_naive,
    upper_mb=UpperCL_naive,
    lower_e=LowerCL_robust,
    upper_e=UpperCL_robust
);

/* GLM Binomial */
data glm_binomial_data;
    length Type $50;
    set mod.glm_binomial_results (where=(converged=1));
    Type = "W_glm_bin";
	LowerCL = LowerWaldCL;
    UpperCL = UpperWaldCL;
    /*GLM ha SOLO LowerCL e UpperCL */
    keep rep dataset_name Type LowerCL UpperCL;
run;


/* GLM Logit */
data glm_logit_data;
    length Type $50;
    set mod_pt2.glm_logit_results (where=(converged=1));
    Type = "W_glm_log";
    keep rep dataset_name Type LowerCL UpperCL;
run;



/* Combina tutti i modelli */
data out.all_models_ci;
    set W_bin_MB_data
        W_bin_E_data
        W_pois_MB_data
        W_pois_E_data
        W_log_MB_data
        W_log_E_data
        W_log_glmm_MB_data
        W_log_glmm_E_data
        glm_binomial_data
        glm_logit_data;
run;




/*_________________________________________ LOGIT DATA__________________________________________________*/

/* GEE Binomial */
%prep_model_ci(
    input_lib=mod_logB,
    input_table=gee_binomial_results,
    type_mb=W_bin_MB_log,
    type_e=W_bin_E_log,
    lower_mb=LowerModelBased,
    upper_mb=UpperModelBased,
    lower_e=LowerEmpiric,
    upper_e=UpperEmpiric
);

/* GEE Poisson */
%prep_model_ci(
    input_lib=mod_logB,
    input_table=gee_poisson_results,
    type_mb=W_pois_MB_log,
    type_e=W_pois_E_log,
    lower_mb=LowerModelBased,
    upper_mb=UpperModelBased,
    lower_e=LowerEmpiric,
    upper_e=UpperEmpiric
);

/* GEE Logit */
%prep_model_ci(
    input_lib=mod_logB,
    input_table=gee_logit_results,
    type_mb=W_log_MB_log,
    type_e=W_log_E_log,
    lower_mb=LowerCL_naive,
    upper_mb=UpperCL_naive,
    lower_e=LowerCL_robust,
    upper_e=UpperCL_robust
);

/* GLMM Logit */
%prep_model_ci(
    input_lib=mod_logC,
    input_table=glmm_logit_results,
    type_mb=W_log_glmm_MB_log,
    type_e=W_log_glmm_E_log,
    lower_mb=LowerCL_naive,
    upper_mb=UpperCL_naive,
    lower_e=LowerCL_robust,
    upper_e=UpperCL_robust
);

/* GLM Binomial */
data glm_binomial_log_data;
    length Type $50;
    set mod_logC.glm_binomial_results (where=(converged=1));
    Type = "W_glm_bin";
	LowerCL = LowerWaldCL;
    UpperCL = UpperWaldCL;
    /*GLM ha SOLO LowerCL e UpperCL */
    keep rep dataset_name Type LowerCL UpperCL;
run;


/* GLM Logit */
data glm_logit_log_data;
    length Type $50;
    set mod_logC.glm_logit_results (where=(converged=1));
    Type = "W_glm_log";
    keep rep dataset_name Type LowerCL UpperCL;
run;



/* Combina tutti i modelli */
data out.all_models_ci_log;
    set W_bin_MB_log_data
        W_bin_E_log_data
        W_pois_MB_log_data
        W_pois_E_log_data
        W_log_MB_log_data
        W_log_E_log_data
        W_log_glmm_MB_log_data
        W_log_glmm_E_log_data
        glm_binomial_log_data
        glm_logit_log_data;
run;

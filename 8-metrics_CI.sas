libname data "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset";
libname data_log "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset_log";

libname mod      "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod";
libname mod_pt2  "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_pt2";
libname mod_logB "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_B";
libname mod_logC "E:\CESP-ONCOSTAT\E_GANDINI\Paper\mod_log_C";
libname out "E:\CESP-ONCOSTAT\E_GANDINI\Paper\metrics_CI";
libname ci "E:\CESP-ONCOSTAT\E_GANDINI\Paper\CI";

data map_identity;
    length link $10;
    set data.set_mapping;
    link = "identity";
run;

data map_log;
    length link $10;
    set data_log.set_mapping;
    link = "log";
run;

data out.set_mapping_all;
    set map_identity
        map_log;  
run;



/* 1A. Merge con risultati PROC FREQ (tutti i link) - usa mapping unificato */
proc sql;
    create table freq_cover_with_info as
    select 
        f.*,
		m.link,
        m.scenario,
        m.p0,
        m.rd as true_rd,
		m.gamma as gamma,
		m.icc as icc
  from ci.all_avg_cover as f
    left join out.set_mapping_all as m
    on f.dataset_name = m.dataset_name;
quit;

proc sql;
    create table freq_widths_with_info as
    select 
        f.*,
		m.link,
        m.scenario,
        m.p0,
        m.rd as true_rd,
		m.gamma as gamma,
		m.icc as icc

    from ci.all_avg_widths as f
    left join out.set_mapping_all as m
    on f.dataset_name = m.dataset_name;
quit;

proc sql;
    create table freq_concordance_with_info as
    select 
        f.*,
		m.link,
        m.scenario,
        m.p0,
        m.rd as true_rd,
		m.gamma as gamma,
		m.icc as icc
    from ci.all_avg_concordance as f
    left join out.set_mapping_all as m
    on f.dataset_name = m.dataset_name;
quit;


proc sql;
    create table freq_conclusions_with_info as
    select 
        f.*,
		m.link,
        m.scenario,
        m.p0,
        m.rd as true_rd,
		m.gamma as gamma,
		m.icc as icc
    from ci.all_conclusions as f
    left join out.set_mapping_all as m
    on f.dataset_name = m.dataset_name;
quit;

/* Aggiungi label e formattazione */
data out.plot_coverage;
    set freq_cover_with_info;
    label 
        true_rd = "Risk Difference"
        Type = "CI Method"
        scenario = "Dataset"
        p0 = "Event Rate"
        cover_avg = "Coverage Rate"
		gamma = "Covariate";
run;





data out.plot_widths;
    set freq_widths_with_info;
    label 
        true_rd = "Risk Difference"
        Type = "CI Method"
        scenario = "Dataset"
        p0 = "Event Rate"
        width_avg = "Average CI Width"
		gamma = "Covariate";

run;

data out.plot_concordance;
    set freq_concordance_with_info;
    label 
        true_rd = "Risk Difference"
        Type = "CI Method"
        scenario = "Dataset"
        p0 = "Event Rate"
        concordance_avg = "Concordance Rate"
		gamma = "Covariate";
run;


data out.plot_conclusions;
    set freq_conclusions_with_info;
    label 
        true_rd = "Risk Difference"
        Type = "CI Method"
        scenario = "Dataset"
        p0 = "Event Rate"
		gamma = "Covariate";
run;

/* Ordina i dati */
proc sort data=out.plot_coverage;
    by link scenario p0 Type gamma true_rd;
run;

proc sort data=out.plot_widths;
    by link scenario p0 Type gamma true_rd;
run;

proc sort data=out.plot_concordance;
    by link scenario p0 Type gamma true_rd;
run;

proc sort data=out.plot_conclusions;
    by link scenario p0 Type gamma true_rd;
run;


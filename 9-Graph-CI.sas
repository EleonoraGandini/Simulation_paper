
libname out "E:\CESP-ONCOSTAT\E_GANDINI\Paper\metrics_CI";

proc printto log="E:\CESP-ONCOSTAT\E_GANDINI\Paper\9-Graph_CI.txt" new;
run;

%put %sysfunc(pathname(work));




proc format;
    value $type_fmt
        'W_log_glmm_MB' = 'GLMM_logit_W_MB'
        'W_log_glmm_E' = 'GLMM_logit_W_E'
        'W_bin_MB' = 'GEE_bin_W_MB'
        'W_bin_E' = 'GEE_bin_W_E'
        'W_pois_MB' = 'GEE_pois_W_MB'
        'W_pois_E' = 'GEE_pois_W_E'
        'W_log_MB' = 'GEE_logit_W_MB'
		'W_log_E' = 'GEE_logit_W_E'
		'W_glm_log' = 'GLM_logit_W'
		'W_glm_bin' = 'GLM_bin_W'
        'Wald' = 'Wald'
        'Miettinen-Nurminen' = 'Miettinen-Nurminen'
        'Newcombe' = 'Newcombe'
        'Farrington-Manning' = 'Farrington-Manning'
        'Exact (Score)' = 'Exact (Score)'
;
run;
 

data work.attrmap;
    length id $10 value $32 linecolor markercolor $20 linepattern markersymbol $20;
    id = "typeid";
    length_dummy = .;
    drop length_dummy;

    value="Exact (Score)";        linecolor="SaddleBrown"; linepattern="dash";      markersymbol="circlefilled";   output;
    value="Farrington-Manning";   linecolor="red";         linepattern="dash";      markersymbol="trianglefilled"; output;
    value="Miettinen-Nurminen";   linecolor="blue";        linepattern="dash";      markersymbol="squarefilled";   output;
    value="Newcombe";             linecolor="green";       linepattern="dash";      markersymbol="diamondfilled";  output;
    value="Wald";                 linecolor="orange";      linepattern="dash";      markersymbol="plus";           output;

    value="GEE_bin_W_E";         linecolor="Orchid";      linepattern="shortdash"; markersymbol="diamondfilled";  output;
    value="GEE_bin_W_MB";        linecolor="purple";      linepattern="solid";     markersymbol="starfilled";     output;
    value="GLMM_logit_W_E";      linecolor="pink";        linepattern="shortdash"; markersymbol="trianglefilled";  output;
    value="GLMM_logit_W_MB";     linecolor="HotPink";     linepattern="solid";     markersymbol="homedownfilled"; output;

    value="GEE_logit_W_E";       linecolor="purple";      linepattern="shortdash"; markersymbol="starfilled";     output;
    value="GEE_logit_W_MB";      linecolor="pink";        linepattern="solid";     markersymbol="trianglefilled";  output;
    value="GLM_logit_W";         linecolor="Brown";       linepattern="solid";     markersymbol="diamondfilled";  output;
    value="GLM_bin_W";           linecolor="purple";      linepattern="solid";     markersymbol="starfilled";     output;
run;
data work.attrmap;
    set work.attrmap;
    markercolor = linecolor;
run;

***************************************** MACRO GRAFICI MULTIPLI ********************************;

%macro plot_metric(plot=, y=, label=, dgm=, gam=, icc=, p0list=,types=, ref=, ymin=AUTO, ymax=AUTO,  showtitle=1);

    %local filt;
    %let filt = link="&dgm" and icc=&icc and gamma="&gam" and p0 in (&p0list);
    %if %length(&types) %then %let filt = &filt and Type in (&types);

ods graphics / attrpriority=none width=10in height=8in;
%if &showtitle=1 %then %do;
    title "&label - Link &dgm, ICC &icc, gamma &gam, p0 &p0list";
%end;
%else %do;
    title;
%end;
proc sgpanel data=out.&plot dattrmap=work.attrmap;
    where &filt;
    panelby scenario p0/ columns=4 headerattrs=(size=9) layout=lattice;

	format Type $type_fmt.;
	%if %length(&ref) %then %do;
            refline &ref / axis=y lineattrs=(color=black thickness=2 pattern=2);
    %end;

    series x=true_rd y=&y / group=Type attrid=typeid markers
           lineattrs=(thickness=2) markerattrs=(size=10) datalabel=_FREQ_;
    %if &ymin=AUTO or &ymax=AUTO %then %do;
        rowaxis label="&label" grid;
    %end;
    %else %do;
        rowaxis label="&label" grid min=&ymin max=&ymax;
    %end;
    colaxis label="Risk Difference" grid;
    keylegend / position=bottom across=4;
run;
ods graphics / attrpriority=color;
title;
%mend;

 

***************************************** MACRO GRAFICI SINGOLI ********************************;

%macro plot_metric_single(plot=, y=, label=, dgm=, gam=, icc=, p0list=,types=, ref=, ymin=AUTO, ymax=AUTO,  showtitle=1);

    %local filt;
    %let filt = link="&dgm" and icc=&icc and gamma="&gam" and p0 in (&p0list);
    %if %length(&types) %then %let filt = &filt and Type in (&types);

ods graphics / attrpriority=none width=10in height=8in;
%if &showtitle=1 %then %do;
    title "&label - Link &dgm, ICC &icc, gamma &gam, p0 &p0list";
%end;
%else %do;
    title;
%end;
proc sgplot data=out.&plot;
    where &filt;
    by scenario p0 gamma;
	format Type $type_fmt.;
	%if %length(&ref) %then %do;
            refline &ref / axis=y lineattrs=(color=black thickness=2 pattern=2);
    %end;

    series x=true_rd y=&y / group=Type markers
           lineattrs=(thickness=2) markerattrs=(size=10) datalabel=_FREQ_;
    %if &ymin=AUTO or &ymax=AUTO %then %do;
        yaxis label="&label" grid;
    %end;
    %else %do;
        yaxis label="&label" grid min=&ymin max=&ymax;
    %end;
    xaxis label="Risk Difference" grid;
    keylegend / position=bottom across=4;
run;
ods graphics / attrpriority=color;
title;
%mend;

/* Lista di TUTTE le combinazioni grafici */
proc sql;
    create table combos as
    select distinct link, icc, gamma, p0
    from out.set_mapping_all;
quit;

/* Lancia la macro per ogni combinazione, per una data misura */
%macro plot_all(plot=, y=, label=, p0=, types=, ref=, ymin=AUTO, ymax=AUTO);
data _null_;
    set combos;
    call execute(cats('%nrstr(%plot_metric)(plot=&plot, y=&y, label=&label, dgm=', link,
                      ', gam=%str(', gamma, '), icc=', icc,
                      ', p0list=', p0, ', ref=&ref, ymin=&ymin, ymax=&ymax, types=&types)'));
run;
%mend;

************************************* COVERAGE ******************************************;

ods graphics / reset;
ods rtf file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs_CI\Coverage_CI.rtf";

ods rtf text="Figure 1. Coverage rate, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(plot=plot_coverage, y=cover_avg, label=Coverage rate, dgm=identity,
             gam=%str(0.2*alfa), icc=0.1, p0list=%str(0.01,0.2) , ref=0.95, showtitle=0,
              types=%str('W_log_glmm_MB' 'W_log_glmm_E' 'W_bin_MB' 'W_bin_E' 'Wald' 'Miettinen-Nurminen' 'Newcombe' 
                                        'Farrington-Manning'));

										
ods rtf text="Figure 2. Coverage rate, Logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(plot=plot_coverage, y=cover_avg, label=Coverage rate, dgm=log,
             gam=%str(0.2*alfa), icc=0.1, p0list=%str(0.01,0.2) , ref=0.95, showtitle=0,
              types=%str('W_log_glmm_MB' 'W_log_glmm_E' 'W_bin_MB' 'W_bin_E' 'Wald' 'Miettinen-Nurminen' 'Newcombe' 
                                        'Farrington-Manning'));


ods rtf text="The others";
%plot_all(plot=plot_coverage,  y=cover_avg, label=Coverage rate, ref=0.95);
ods rtf  close;
			 


/*singoli grafici


%plot_metric_single(plot=plot_coverage, y=cover_avg, label=Coverage rate, dgm=identity,
             gam=%str(0.2*alfa), icc=0.1, p0list=0.2, ref=0.95, ymin=0.9, ymax=0.96, showtitle=0,
              types=%str('W_log_glmm_MB' 'W_log_glmm_E' 'W_bin_MB' 'W_bin_E' 'Wald' 'Miettinen-Nurminen' 'Newcombe' 
                                        'Farrington-Manning'));
*/



/* ***************************************** AVERAGE CI WIDTH B ******************************* */

ods graphics / reset;
ods rtf file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs_CI\AVERAGE_WIDTH_CI.rtf";

ods rtf text="Figure 1. Average CI Width, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(plot=plot_widths, y=width_avg, label=Average CI Width, dgm=identity,
             gam=%str(0.2*alfa), icc=0.1, p0list=%str(0.01,0.2) , showtitle=0,
              types=%str('W_log_glmm_MB' 'W_log_glmm_E' 'W_bin_MB' 'W_bin_E' 'W_log_MB' 'W_log_E' 'W_glm_log' 'Wald' 'Miettinen-Nurminen' 'Newcombe' 
                                        'Farrington-Manning' 'Exact (Score)'));

										
ods rtf text="Figure 2. Average CI Width, Logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(plot=plot_widths, y=width_avg, label=Average CI Width,  dgm=log,
             gam=%str(0.2*alfa), icc=0.1, p0list=%str(0.01,0.2) , showtitle=0,
              types=%str('W_log_glmm_MB' 'W_log_glmm_E' 'W_bin_MB' 'W_bin_E' 'Wald' 'Miettinen-Nurminen' 'Newcombe' 
                                        'Farrington-Manning'));


ods rtf text="The others";
%plot_all(plot=plot_widths, y=width_avg, label=Average CI Width);
ods rtf  close;





/* CONCORDANCE RATE BY TRUE RD 
ods graphics / attrpriority=none width=12in height=10in;
proc sgpanel data=out.plot_concordance;
    panelby scenario p0 gamma/ columns=2 rows=4;
    
    
   vbar true_rd / response=concordance_avg fillattrs=(color=CX1F78B4) outlineattrs=(color=black) datalabel;
    
    colaxis label="Risk Difference" grid;
    
    keylegend / position=bottom across=3;
    
    title "Concordance Rate Comparison: CI Methods";
run;
ods graphics / attrpriority=color;

*/


***************************************** MACRO GRAFICI  A BARRE MULTIPLI ********************************;

%macro plot_vbar(plot=, dgm=, gam=, icc=, p0list=,types=, ymin=AUTO, ymax=AUTO,  showtitle=1);

    %local filt;
    %let filt = link="&dgm" and icc=&icc and gamma="&gam" and p0 in (&p0list);
    %if %length(&types) %then %let filt = &filt and Type in (&types);

ods graphics / attrpriority=none width=10in height=8in;
%if &showtitle=1 %then %do;
    title "Conclusion Distribution - Link &dgm, ICC &icc, gamma &gam, p0 &p0list";
%end;
%else %do;
    title;
%end;
proc sgpanel data=out.&plot dattrmap=work.attrmap;
    where &filt;
    panelby scenario p0 gamma true_rd/ columns=3 headerattrs=(size=9);

	format Type $type_fmt.;
	styleattrs datacontrastcolors=(CX4DAF4A CXCD534C);

    vbar Type / 
        response=percent 
        group=conclusion 
        groupdisplay=stack
        fillattrs=(transparency=0.2)
        outlineattrs=(color=black thickness=1)
        datalabel;

    %if &ymin=AUTO or &ymax=AUTO %then %do;
        rowaxis label="Percent" grid;
    %end;
    %else %do;
        rowaxis label="Percent" grid min=&ymin max=&ymax;
    %end;
    colaxis label="CI Method" grid;
    keylegend / position=bottom across=2;
run;
ods graphics / attrpriority=color;
title;
%mend;



/* Lancia la macro per ogni combinazione, per una data misura */

%macro plot_all_bar(p0=, types=);
data _null_;
    set combos;
    call execute(cats('%nrstr(%plot_vbar)(plot=plot_conclusions, dgm=', link,
                      ', gam=%str(', gamma, '), icc=', icc,
                      ', p0list=', p0, ',types=&types)'));
run;
%mend;

/* ***************************************** CONCLUSIONS PLOTS ******************************* */

ods graphics / reset;
ods rtf file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs_CI\CONCLUSION_CI.rtf";

ods rtf text="Figure 1. Conclusion Distribution, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_vbar(plot=plot_conclusions, dgm=identity,
             gam=%str(0.2*alfa), icc=0.1, p0list=%str(0.01,0.2), showtitle=0,
              types=%str('W_log_glmm_MB' 'W_log_glmm_E' 'W_bin_MB' 'W_bin_E' 'W_log_MB' 'W_log_E' 'W_glm_log' 'Wald' 'Miettinen-Nurminen' 'Newcombe' 
                                        'Farrington-Manning' 'Exact (Score)'));

										
ods rtf text="Figure 2. Conclusion Distribution:, Logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_vbar(plot=plot_conclusions,  dgm=log,
             gam=%str(0.2*alfa), icc=0.1, p0list=%str(0.01,0.2), showtitle=0,
              types=%str('W_log_glmm_MB' 'W_log_glmm_E' 'W_bin_MB' 'W_bin_E' 'Wald' 'Miettinen-Nurminen' 'Newcombe' 
                                        'Farrington-Manning'));


ods rtf text="The others";
%plot_all_bar;
ods rtf  close;










/*  CONTRONTO TYPE 1 ERROR E POWER


data out.type1_error;
    set out.freq_conclusions_with_info;
    where true_rd = 0.05 and conclusion = "N-INF";
    type1_error_rate = percent;
run;

data out.power;
    set out.freq_conclusions_with_info;
    where true_rd in (0, 0.025) and conclusion = "N-INF";
    power_rate = percent;
run;


*/




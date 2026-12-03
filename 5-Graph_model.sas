libname metr "E:\CESP-ONCOSTAT\E_GANDINI\Paper\metrics";

proc printto log="E:\CESP-ONCOSTAT\E_GANDINI\Paper\5-Graph_model.txt" new;
run;


%put %sysfunc(pathname(work));
/* --------------------------------------- MACRO GRAFICI MULTIPLI ----------------------------------------*/
%macro plot_metric(y=, label=, dgm=,gam=, icc=, p0list=, ymin=AUTO, ymax=AUTO, showtitle=1);

ods graphics / attrpriority=none width=10in height=8in;
%if &showtitle=1 %then %do;
    title "&label - DGM &dgm, ICC &icc, gamma &gam, p0 &p0list";
%end;
%else %do;
    title;
%end;
proc sgpanel data=metr.plot_data_all;
    where dgm="&dgm" and icc=&icc and gamma="&gam" and p0 in (&p0list);
    panelby scenario p0 / columns=4 headerattrs=(size=9) layout=lattice;
    styleattrs datacontrastcolors=(olive red purple green lightred darkorange blue)
               datalinepatterns=(4 4 4 2 2 2 1);
    series x=nominal_rd y=&y / group=model markers
           lineattrs=(thickness=2) markerattrs=(size=10);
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



/* --------------------------------------- MACRO GRAFICI SINGOLI ----------------------------------------*/
%macro plot_metric_single(y=, label=);

ods graphics / attrpriority=none width=10in height=8in;
proc sgplot data=metr.plot_data_all;
    by scenario p0 dgm gamma icc;
    styleattrs datacontrastcolors=(olive red purple green lightred darkorange blue)
               datalinepatterns=(4 4 4 2 2 2 1);
    series x=nominal_rd y=&y / group=model markers
           lineattrs=(thickness=2) markerattrs=(size=10);
    yaxis label="&label" grid ;
    xaxis label="Risk Difference" grid;
    keylegend / position=bottom across=4;
run;
ods graphics / attrpriority=color;
title;
%mend;





/*------------------------------------- GRAFICI MULTIPLI ------------------------------------------------------------------------------*/
/* Lista di TUTTE le combinazioni grafici */
proc sql;
    create table combos as
    select distinct dgm, icc, gamma,
           case when p0 in (0.01, 0.2) then "0.01 0.2" else "0.05 0.1" end as p0list
    from metr.plot_data_all;
quit;

/* Lancia la macro per ogni combinazione, per una data misura */
%macro plot_all(y=, label=, ymin=AUTO, ymax=1);
data _null_;
    set combos;
    call execute(cats('%nrstr(%plot_metric)(y=&y, label=&label, dgm=', dgm,
                      ', gam=%str(', gamma, '), icc=', icc,
                      ', p0list=', p0list, ', ymin=&ymin, ymax=&ymax)'));
run;
%mend;

/* _________________________________CONVERGENCE multiple plot _____________________________*/
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\Convergence.rtf";

ods rtf text="Figure 1. Convergence rate, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=convergence_rate, label=Convergence rate, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. Convergence rate, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=convergence_rate, label=Convergence rate, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=convergence_rate, label=Convergence rate);
ods rtf  close;


/* _________________________________ ABSOLUTE BIAS multiple plot _____________________________*/
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\Absolute_bias.rtf";

ods rtf text="Figure 1. Absolute bias, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=absolute_bias, label=Absolute bias, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, ymin=0.0, ymax=0.1, showtitle=0);

ods rtf text="Figure 2. Absolute bias, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=absolute_bias, label=Absolute bias, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, ymin=0.0, ymax=0.1, showtitle=0);

/*Suppl*/
ods rtf text="The others";
%plot_all(y=absolute_bias, label=Absolute bias);
ods rtf close;

   
/*Single graphs*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\Absolute_bias_singleGraphs.rtf";
%plot_metric_single(y=absolute_bias, label=Absolute bias);
ods rtf close;




/*-----------------------------GRAPHS SIGNED BIAS---------------------------------*/
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\Signed_bias.rtf";

ods rtf text="Figure 1. Signed bias, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=bias, label=Signed bias, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. Signed bias, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=bias, label=Signed bias, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=bias, label=Signed bias);
ods rtf close;

/* Absolute bias single plot
   proc sort data=metr.plot_data_all; by scenario p0 dgm gamma icc; run;
%plot_metric_single(y=absolute_bias, label=Absolute bias);
*/




/*-----------------------------GRAPHS Mean Absolute Error ---------------------------------*/
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\MAE.rtf";

ods rtf text="Figure 1. Mean Absolute Error, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=mae, label=Mean Absolute Error, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. Mean Absolute Error, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=mae, label=Mean Absolute Error, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=mae, label=Mean Absolute Error);
ods rtf close;

/* Absolute bias single plot
   proc sort data=metr.plot_data_all; by scenario p0 dgm gamma icc; run;
%plot_metric_single(y=absolute_bias, label=Absolute bias);
*/





/*--------------------------GRAPHS EMPIRICAL STANDARD DEVIATION --------------------*/
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\SD_emp.rtf";

ods rtf text="Figure 1. EMPIRICAL STANDARD DEVIATION, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=sd_rd, label=Empirical Standard Deviation, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. EMPIRICAL STANDARD DEVIATION, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=sd_rd, label=Empirical Standard Deviation, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=sd_rd, label=Empirical Standard Deviation);
ods rtf close;

/* Absolute bias single plot
   proc sort data=metr.plot_data_all; by scenario p0 dgm gamma icc; run;
%plot_metric_single(y=absolute_bias, label=Absolute bias);
*/



/*--------------------------GRAPHS Average Estimated Standard Error Empirical--------------------*/
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\AVG_se_Emp.rtf";

ods rtf text="Figure 1. Average Estimated Standard Error Empirical, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=avg_se_emp, label=Average Standard Error Empirical, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. Average Estimated Standard Error Empirical, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=avg_se_emp, label=Average Standard Error Empirical, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=avg_se_emp, label=Average Standard Error Empirical);
ods rtf close;

/* Absolute bias single plot
   proc sort data=metr.plot_data_all; by scenario p0 dgm gamma icc; run;
%plot_metric_single(y=absolute_bias, label=Absolute bias);
*/




/*--------------------------GRAPHS Average Estimated Standard Error Model --------------------*/
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\AVG_se_MB.rtf";

ods rtf text="Figure 1. Average Estimated Standard Error Model, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=avg_se_model, label=Average Standard Error Model, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. Average Estimated Standard Error Model, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=avg_se_model, label=Average Standard Error Model, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=avg_se_model, label=Average Standard Error Model);
ods rtf close;

/* Absolute bias single plot
   proc sort data=metr.plot_data_all; by scenario p0 dgm gamma icc; run;
%plot_metric_single(y=absolute_bias, label=Absolute bias);
*/




/* -----------------------------GRAFICO RMSE ------------------------------ */
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\RMSE.rtf";

ods rtf text="Figure 1. RMSE, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=rmse, label=RMSE, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. RMSE, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=rmse, label=RMSE, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=rmse, label=RMSE);
ods rtf close;




/* -----------------------------GRAFICO MSE ------------------------------ */
/* article*/
ods graphics / reset;
ods rtf  file="E:\CESP-ONCOSTAT\E_GANDINI\Paper\Graphs\MSE.rtf";

ods rtf text="Figure 1. MSE, identity link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=mse, label=MSE, dgm=identity, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

ods rtf text="Figure 2. MSE, logit link, ICC 0.1, covariate effect 0.2*beta0, baseline risk 0.01 and 0.2.";
%plot_metric(y=mse, label=MSE, dgm=logit, gam=0.2(beta0) , icc=0.1, p0list=0.01 0.2, showtitle=0);

/*Suppl*/
ods rtf text="The others";

%plot_all(y=mse, label=MSE);
ods rtf close;


libname mylib "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset";
libname libLog "E:\CESP-ONCOSTAT\E_GANDINI\Paper\dataset_log";

options compress=yes;
options nonotes nosource;
proc printto log="E:\CESP-ONCOSTAT\E_GANDINI\Paper\log_sim.txt" new;
run;

/*proc datasets lib=mylib kill nolist;
quit;

proc datasets lib=work kill nolist;
quit; */

%let nrep = 1000; *1000;
%let seed = 12345;

%macro create_clusters(scenario=, rep=, size_mult=1);
data clusters_s&scenario;
    do i = 1 to &rep;
        do center_orig = 1 to 26;
            center = (i-1)*26 + center_orig;
            select (center_orig);
                when (1)  base_size = 2;
                when (2)  base_size = 2;
                when (3)  base_size = 4;
                when (4)  base_size = 5;
                when (5)  base_size = 5;
                when (6)  base_size = 6;
                when (7)  base_size = 6;
                when (8)  base_size = 7;
                when (9)  base_size = 8;
                when (10) base_size = 9;
                when (11) base_size = 9;
                when (12) base_size = 9;
                when (13) base_size = 10;
                when (14) base_size = 10;
                when (15) base_size = 10;
                when (16) base_size = 10;
                when (17) base_size = 11;
                when (18) base_size = 16;
                when (19) base_size = 19;
                when (20) base_size = 19;
                when (21) base_size = 20;
                when (22) base_size = 25;
                when (23) base_size = 25;
                when (24) base_size = 37;
                when (25) base_size = 46;
                when (26) base_size = 50;
            end;
            size = round(base_size * &size_mult.);
            output;
        end;
    end;
    drop i center_orig base_size;
run;
%mend create_clusters;

%create_clusters(scenario=1, rep=1);
%create_clusters(scenario=2, rep=3);
%create_clusters(scenario=3, rep=9);

/*%create_clusters(scenario=4, rep=2, size_mult=1.5);*/

/*
proc print data=WORK.CLUSTERS_S4; run;
proc sql;
    select type, sum(size) as total_patients
    from WORK.CLUSTERS_S4
    group by type;
quit;

proc sort data=clusters_s1;
    by size;
run;

proc sort data=clusters_s2;
    by size;
run;
proc sort data=clusters_s3;
    by size;
run;

proc sgplot data=clusters_s1;
    vbar center / response=size
                  fillattrs=(color=steelblue);
    xaxis label="Center" integer discreteorder=data;
    yaxis label="Number of patients";
run;

proc sgplot data=clusters_s2;
    vbar center / response=size
                  fillattrs=(color=steelblue);
    xaxis label="Center" display=(novalues) discreteorder=data ;
    yaxis label="Number of patients";
run;

proc sgplot data=clusters_s4;
    vbar center / response=size
                  fillattrs=(color=steelblue);
    xaxis label="Center" display=(novalues) discreteorder=data;
    yaxis label="Number of patients";
run;



proc sql;
    select type, sum(size) as total_patients
    from WORK.CLUSTERS_S4
    group by type;
quit;

*/

data p0_scenarios;
    input p0;
    datalines;
0.01
0.05
0.10
0.20
;
run;

data rd_scenarios;
    input rd_param;
    datalines;
0 
0.025
0.05 
;
run;


data gamma_scenarios;
    input gamma;
    datalines;
0.2 
0
;
run;

data icc_scenarios;
    input icc_val;
    datalines;
    0.1
    0.01
    ;
run;

proc sql noprint;
    select p0 into :p0_1 - :p0_4 from p0_scenarios;
	select rd_param into :rd_1 - :rd_3 from rd_scenarios;
    select gamma into :gamma_1 - :gamma_2 from gamma_scenarios;
    select icc_val into :icc_1 - :icc_2 from icc_scenarios;
quit;



*****************************************************IDENTITY LINK*****************************************************;


%macro sim_loop;

    %let set_id = 0;

    %do scenario = 1 %to 3;

		%do p0_scn = 1 %to 4;
            %let control_rate = &&p0_&p0_scn;

            %do RD_scn = 1 %to 3;
                %let true_rd = &&rd_&RD_scn;

				%do gamma_scn = 1 %to 2; 
                    %let cov_effect = &&gamma_&gamma_scn;

					%do icc_scn = 1 %to 2;
                        %let current_icc = &&icc_&icc_scn;

	                %let set_id = %eval(&set_id. + 1);
	                %let dsname = set&set_id.;

	                /* Map table */
	                data mapping_row;
	                    length dataset_name $20;
	                    dataset_name = "&dsname.";
						scenario = &scenario.;
	                    p0 = &control_rate.;
	                    rd = &true_rd.;
						gamma = cats("&cov_effect.", "*alfa");
						icc = &current_icc.;
	                run;

	                proc append base=mylib.set_mapping data=mapping_row force;
	                run;

	                proc datasets lib=work nolist;
	                    delete mapping_row;
	                quit;

	                %do rep = 1 %to &nrep.;

	                    data sim_block(keep=rep center zij xij yij pij cluster_eff size n_rejections);
							length rep center zij xij yij size 3;
	                        set clusters_s&scenario;
							/*ogni centro indipendente da tutti gli altri all'interno della stessa simulazione,*/
	                        call streaminit(&seed. + (&rep. * 100000) + center);                         *The same for all the rep?;

	                        /******** variables *********/
	                        rep = &rep.;
	                        true_rd = &true_rd.;
	                        control_rate = &control_rate.;

	                        /********* Parameters ***********/
	                        alpha = control_rate;
	                        beta = true_rd;
	                        gamma = &cov_effect. * control_rate;       
							icc_param = &current_icc.;

	                        pi_bar = alpha + 0.5*beta + 0.35*gamma;
	                        sigma2_c = &current_icc. * pi_bar * (1 - pi_bar);

	                        array z_temp[1000] _temporary_;
	                        array x_temp[1000] _temporary_;
							array pij_temp[1000] _temporary_;

	                        do i = 1 to size;
	                            z_temp[i] = rand("Bernoulli", 0.35);
	                            x_temp[i] = rand("Bernoulli", 0.5);
	                        end;
							

	                        valid_cluster = 0;
							n_rejections = 0;

	                        do while (valid_cluster = 0);
	                            cluster_eff = rand("Normal", 0, sqrt(sigma2_c));
	                            valid_cluster = 1;

	                            do i = 1 to size;
	                                pij_temp[i] = alpha + beta*x_temp[i] + gamma*z_temp[i] + cluster_eff;
	                                if pij_temp[i] <= 0 or pij_temp[i] >= 1 then do;

	                                    valid_cluster = 0;
										n_rejections + 1;
	                                    leave;
	                                end;
	                            end;
	                        end;

	                        do i = 1 to size;
	                            zij = z_temp[i];
	                            xij = x_temp[i];
	                            pij = pij_temp[i]; 
	                            yij = (rand("Uniform") < pij);
	                            output;
	                        end;

						drop beta alpha i valid_cluster pi_bar;
						label 
	            		    true_rd = "Beta (True RD)"
	                        control_rate = "Alpha (p0)"
							gamma = "Covariate effect"
	                        xij = "Trt"
	                        yij =  "outcome"
	                        pij = "prob. of event"
							sigma2_c = "sigma2_c";
				     run;


	                    proc append base=mylib.&dsname. data=sim_block force;
	                    run;

	                    proc datasets lib=work nolist;
	                        delete sim_block;
	                    quit;


                    %end; /* rep */
				  %end; /* icc */
                %end; /* gamma */
            %end; /* RD */
        %end; /* p0 */
    %end; /* scenario */
%mend;

%sim_loop;




*****************************************************LOGIT LINK*****************************************************;


%macro sim_loop_log;

    %let set_id = 0;

    %do scenario = 1 %to 3;

		%do p0_scn = 1 %to 4;
            %let control_rate = &&p0_&p0_scn;

            %do RD_scn = 1 %to 3;
                %let true_rd = &&rd_&RD_scn;

				%do gamma_scn = 1 %to 2; 
                    %let cov_effect = &&gamma_&gamma_scn;

					%do icc_scn = 1 %to 2;
                        %let current_icc = &&icc_&icc_scn;

	                %let set_id = %eval(&set_id. + 1);
	                %let dsname = log_set&set_id.;

	                /* Map table */
	                data mapping_row_log;
	                    length dataset_name $20;
	                    dataset_name = "&dsname.";
						scenario = &scenario.;
	                    p0 = &control_rate.;
	                    rd = &true_rd.;
						gamma = cats("&cov_effect.", "*alfa");
						icc = &current_icc.;
	                run;

	                proc append base=libLog.set_mapping data=mapping_row_log force;
	                run;

	                proc datasets lib=work nolist;
	                    delete mapping_row_log;
	                quit;

	                %do rep = 1 %to &nrep.;

	                    data sim_block(keep=rep center zij xij yij pij cluster_eff size);
							length rep center zij xij yij size 3;
	                        set clusters_s&scenario;
							/*ogni centro indipendente da tutti gli altri all'interno della stessa simulazione,*/
	                        call streaminit(&seed. + (&rep. * 100000) + center);                         *The same for all the rep?;

	                        /******** variables *********/
	                        rep = &rep.;
	                        true_rd = &true_rd.;
	                        control_rate = &control_rate.;
							icc_param = &current_icc.;

	                        /********* Parameters ***********/
	                        p1    = control_rate + true_rd;
						    pz1   = control_rate * (1 + &cov_effect.);

						    alpha = log(control_rate / (1 - control_rate));
						    beta  = log(p1 / (1 - p1)) - alpha;
						    gamma = log(pz1 / (1 - pz1)) - alpha;       
							
                            p_exp = alpha + 0.5*beta + 0.35*gamma;
	                        pi_bar = 1/(1+exp(-p_exp));
	                        sigma2_c = &current_icc. / (pi_bar*(1 - pi_bar));

	                        array z_temp[1000] _temporary_;
	                        array x_temp[1000] _temporary_;
							array pij_temp[1000] _temporary_;
							array eta_temp[1000] _temporary_;

	                        do i = 1 to size;
	                            z_temp[i] = rand("Bernoulli", 0.35);
	                            x_temp[i] = rand("Bernoulli", 0.5);
	                        end;
							
	                        cluster_eff = rand("Normal", 0, sqrt(sigma2_c));

                            do i = 1 to size;
                                eta_temp[i] = alpha + beta*x_temp[i] + gamma*z_temp[i] + cluster_eff;
								pij_temp[i] = 1/(1+exp(-eta_temp[i]));

                            end;

	                        do i = 1 to size;
	                            zij = z_temp[i];
	                            xij = x_temp[i];
								eta = eta_temp[i];
	                            pij = pij_temp[i]; 
	                            yij = (rand("Uniform") < pij);
	                            output;
	                        end;

						 drop i p1 pz1 p_exp pi_bar;
						label 
	            		    true_rd = "Beta (True RD)"
	                        control_rate = "Alpha (p0)"
							gamma = "Covariate effect"
	                        xij = "Trt"
	                        yij =  "outcome"
	                        pij = "prob. of event"
                            sigma2_c = "sigma2_c";
				     run;


	                    proc append base=libLog.&dsname. data=sim_block force;
	                    run;

	                    proc datasets lib=work nolist;
	                        delete sim_block;
	                    quit;


                    %end; /* rep */
				  %end; /* icc */
                %end; /* gamma */
            %end; /* RD */
        %end; /* p0 */
    %end; /* scenario */
%mend;

%sim_loop_log;




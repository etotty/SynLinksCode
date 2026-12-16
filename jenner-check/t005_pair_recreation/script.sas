/* mock data standing in for the external libraries named in filelocations.sas */
%let estfile=person_file;
data estlib_person_file;
  input personid spouse_personid;
  datalines;
1 2
2 1
3 4
4 3
5 6
6 5
7 8
8 7
;
run;
data outlib_syn0_spouse_xwalk1;
  input m_personid f_personid;
  datalines;
1 2
3 4
5 8
7 6
;
run;
data outlib_syn0_spouse_xwalk2;
  input m_personid f_personid;
  datalines;
1 2
3 4
5 6
7 8
;
run;

proc sort data=estlib_&estfile. (keep=personid spouse_personid) out=temp0;
  by personid spouse_personid;
run;

%macro loop(implicates);

%do m=1 %to &implicates.;

proc sort data=outlib_syn0_spouse_xwalk&m. out=temp&m. (rename=(m_personid=personid f_personid=spouse_personid));
  by m_personid f_personid;
run;
data check&m.;
  merge temp&m. (in=aa) temp0 (in=bb);
  by personid spouse_personid;
  if aa;
  if bb then flag=1; else flag=0;
run;
proc freq data=check&m.;
  tables flag;
run;

%end;

%mend;
%loop(2);

#!/bin/bash

main_path="/mnt/f/Project_AD"
code_path=${main_path}/Code
orig_path=${main_path}/Data_orig
prep_path=${main_path}/Data_prep
proc_path=${main_path}/Data_proc

main_path2="/mnt/g/Project_AD"
code_path2=${main_path2}/Code
orig_path2=${main_path2}/Data_orig
prep_path2=${main_path2}/Data_prep
proc_path2=${main_path2}/Data_proc


while IFS=',' read -r PTID TIME_SM TIME_S
do
	TIME_S="${TIME_S//[$'\r\n']/}"
	pet_path=${orig_path2}/${PTID}/PET/Tau/${TIME_S}
	petprep_path=${prep_path2}/${PTID}/PET/Tau/${TIME_S}
	mkdir -p ${petprep_path}
	echo ${petprep_path}/start
	
	3dToutcount -automask -fraction -polort 3 -legendre ${pet_path}/Tau.nii > ${petprep_path}/outcount.1D
	minindex=`3dTstat -argmin -prefix - ${petprep_path}/outcount.1D\'`
	3dbucket -prefix ${petprep_path}/pet_min_outlier ${pet_path}/Tau.nii"[$minindex]"

	3dvolreg -verbose -zpad 1 -base ${petprep_path}/pet_min_outlier+orig -cubic \
		-1Dfile ${petprep_path}/motion_parameters -1Dmatrix_save ${petprep_path}/trans_motion \
		-prefix ${petprep_path}/Tau_volreg.nii ${pet_path}/Tau.nii
	

done < ${code_path}/PET/Subject_Tau.txt

# 3dTshift: -tzero, zero time slice; -tpattern, slice time pattern; -quintic, Interpolation algorithm;
# 3dvolreg: -verbose, Print progress reports; zpad, zeropad; -cubic, cubic polynomial interpolation;
# 3dbucket, align_epi_anat.py, @auto_tlrc, 3dAllineate
# 3dmerge
# 3dTstat, 3dcalc




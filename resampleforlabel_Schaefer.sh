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


while IFS=',' read -r PTID TIME_T1 TIME_S
do

	TIME_S="${TIME_S//[$'\r\n']/}"
	echo ${prep_path2}/${PTID}/PET/Abeta/${TIME_S}
#	master_path=${prep_path2}/${PTID}/PET/Abeta/${TIME_S}/rAbeta_reorient.nii
#	prefix_path=${prep_path2}/${PTID}/PET/Abeta/${TIME_S}/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz
#	input_path=${prep_path2}/${PTID}/T1WI/${TIME_T1}/surf2surf/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz
#	3dresample -master ${master_path} -prefix ${prefix_path} -input ${input_path}

	master_path=${prep_path2}/${PTID}/PET/Tau/${TIME_S}/rTau_reorient.nii
	prefix_path=${prep_path2}/${PTID}/PET/Tau/${TIME_S}/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz
	input_path=${prep_path2}/${PTID}/T1WI/${TIME_T1}/surf2surf/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz
	3dresample -master ${master_path} -prefix ${prefix_path} -input ${input_path}

done < ${main_path2}/Manuscripts_MultiNet/Code/Subject_Tau.txt

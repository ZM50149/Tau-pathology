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


while IFS=',' read -r PTID TIME_S
do
	TIME_S="${TIME_S//[$'\r\n']/}"
	dwi_seq=${prep_path2}/${PTID}/DTI/${TIME_S}
	rsf_seq=${prep_path}/${PTID}/rsfMRI/${TIME_S}
	rsf_seq2=${prep_path2}/${PTID}/rsfMRI/${TIME_S}
	mkdir -p ${rsf_seq2}
	echo ${rsf_seq2}
	
	3dresample -master ${rsf_seq}/Regress/errts+orig -input ${prep_path2}/${PTID}/T1WI/${TIME_S}/surf2surf/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz -prefix ${rsf_seq2}/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz -overwrite
	3dNetCorr -inset ${rsf_seq}/Regress/errts+orig -in_rois ${rsf_seq2}/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz -prefix ${rsf_seq2}/Connectome_Schaefer2018_a2009s -overwrite

done < ${code_path}/rsfMRI/Subject_rsfMRIrep.txt

# 3dresample -master errts.sub-01.tproject+tlrc. -input AAL3v1_1mm.nii.gz -prefix AAL_resample.nii.gz
# 3dcalc -a AAL_resample.nii.gz 'equals(a,39)' -prefix Cingulate_Post_L.nii.gz
# 3dNetCorr -inset ${rsf_seq}/Regress/errts+orig -in_rois Cingulate_Post_L.nii.gz -fish_z -ts_wb_corr -mask mask_anat.sub-01+tlrc -prefix Cingulate_Post_L.nii.gz




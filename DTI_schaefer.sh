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

	cp ${prep_path2}/${PTID}/T1WI/${TIME_S}/surf2surf/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz \
		${dwi_seq}/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz

	mrconvert ${prep_path2}/${PTID}/T1WI/${TIME_S}/surf2surf/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz \
		${dwi_seq}/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz \
		-datatype uint32 -force
#	labelconvert ${dwi_seq}/aparc.a2009s+aseg.nii.gz ${FREESURFER_HOME}/FreeSurferColorLUT.txt \
#		/home/qian/Application/mrtrix3/share/mrtrix3/labelconvert/fs_a2009s.txt \
#		${dwi_seq}/aparc.a2009s+aseg_relabel.nii.gz -force
	lab_seq=${dwi_seq}/Schaefer2018_200Parcels_7Networks_order_vol.nii.gz
	tck2connectome -symmetric -zero_diagonal -scale_invnodevol \
		${dwi_seq}/Response/fibs_200k_angle45_maxlen200_act.tck \
		${lab_seq} \
		${dwi_seq}/Response/connectome_Schaefer2018_a2009s_streamlines.csv \
		-out_assignment ${dwi_seq}/Response/assignments_Schaefer2018_a2009s.csv -force
	tck2connectome -symmetric -zero_diagonal -scale_length \
		${dwi_seq}/Response/fibs_200k_angle45_maxlen200_act.tck \
		${lab_seq} \
		${dwi_seq}/Response/connectome_Schaefer2018_a2009s_length.csv \
		-stat_edge mean -force
	tcksample ${dwi_seq}/Response/fibs_200k_angle45_maxlen200_act.tck \
		${dwi_seq}/DTI_fa.mif ${dwi_seq}/Response/tck_meanFA.txt -stat_tck mean -force
	tck2connectome -symmetric -zero_diagonal -scale_file ${dwi_seq}/Response/tck_meanFA.txt \
		${dwi_seq}/Response/fibs_200k_angle45_maxlen200_act.tck \
		${lab_seq} \
		${dwi_seq}/Response/connectome_Schaefer2018_a2009s_meanFA.csv \
		-stat_edge mean -force

done < ${code_path}/DTI/Subject_DTI_mrtixad.txt

# dwi2tensor
# tensor2metric



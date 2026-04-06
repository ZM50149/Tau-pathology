#!/bin/bash

save_path="/mnt/f/Project_AD/Data_prep"
code_path="/mnt/f/Project_AD/Code"
INPUT_DIR="/mnt/f/Project_AD/Data_orig"


while IFS=',' read -r PTID TIME_S
do 
	TIME_S="${TIME_S//[$'\r\n']/}"
	img_path=${INPUT_DIR}/${PTID}/T1WI/${TIME_S}/T1WI.nii.gz
	export SUBJECTS_DIR=${save_path}/${PTID}/T1WI
	mkdir -p ${SUBJECTS_DIR}

	echo ${img_path}/Start
	recon-all -s ${TIME_S} -i ${img_path} -all -qcache -parallel -threads 12
done < Subject_T1WI.txt


#!/bin/bash

code_path="/mnt/f/Project_AD/Code"
main_path="/mnt/f/Project_AD/Data_orig"
save_path="/mnt/f/Project_AD/Data_prep"



while IFS=',' read -r PTID TIME_S
do
	TIME_S="${TIME_S//[$'\r\n']/}"
	t1_path=${main_path}/${PTID}/T1WI/${TIME_S}
	rsf_path=${main_path}/${PTID}/rsfMRI/${TIME_S}
	rsfprep_path=${save_path}/${PTID}/rsfMRI/${TIME_S}
	rsftmp_path=${save_path}/${PTID}/rsfMRI/${TIME_S}/tmp
	mkdir -p ${rsftmp_path}

	echo ${rsf_path}/start

	tzero_path=${rsf_path}/tzero.txt
	zeroslice=$(cat ${tzero_path}); zeroslice="${zeroslice//[$'\r\n']/}"
	tpattern_path=${rsf_path}/tpattern.txt

	cd ${main_path}/${PTID}/T1WI/${TIME_S}

	3dTcat -prefix ${rsfprep_path}/rsfMRI_tcat ${rsf_path}/rsfMRI.nii.gz'[5..$]'

	3dTshift -tzero ${zeroslice} -tpattern @${tpattern_path} -quintic \
		-prefix ${rsfprep_path}/rsfMRI_tshift ${rsfprep_path}/rsfMRI_tcat+orig

	3dToutcount -automask -fraction -polort 3 -legendre ${rsfprep_path}/rsfMRI_tcat+orig > ${rsfprep_path}/outcount.1D
	minindex=`3dTstat -argmin -prefix - ${rsfprep_path}/outcount.1D\'`
	3dbucket -prefix ${rsfprep_path}/rsfMRI_min_outlier ${rsfprep_path}/rsfMRI_tshift+orig"[$minindex]"

	3dvolreg -verbose -zpad 1 -base ${rsfprep_path}/rsfMRI_min_outlier+orig -cubic \
		-1Dfile ${rsfprep_path}/motion_parameters -1Dmatrix_save ${rsfprep_path}/trans_motion \
		-prefix ${rsfprep_path}/rsfMRI_volreg ${rsfprep_path}/rsfMRI_tshift+orig
	align_epi_anat.py -anat2epi -anat T1WI.nii.gz -epi ${rsfprep_path}/rsfMRI_min_outlier+orig -epi_base 0 \
		-epi_strip 3dAutomask -save_skullstrip -suffix _trans_rsf \
		-giant_move -volreg off -tshift off

	#mni_path="/mnt/f/Project_AD/Data_template/MNI152/MNI152_T1_2mm_Brain.nii.gz"
	#@auto_tlrc -base ${mni_path} -input T1WI_ns+orig -no_ss
	#cat_matvec T1WI_ns+tlrc::WARP_DATA -I > warp.anat.Xat.1D

	cat_matvec -ONELINE T1WI_trans_rsf_mat.aff12.1D -I \
		${rsfprep_path}/trans_motion.aff12.1D > ${rsfprep_path}/trans_t1_wrap.1D
	3dAllineate -base T1WI_ns+orig -input ${rsfprep_path}/rsfMRI_tshift+orig -1Dmatrix_apply ${rsfprep_path}/trans_t1_wrap.1D \
		-mast_dxyz 2 \
		-prefix  ${rsftmp_path}/rsfMRI_trans_t1

	3dcalc -overwrite -a ${rsfprep_path}/rsfMRI_tshift+orig -expr 1 -prefix ${rsftmp_path}/mask_all1
	3dAllineate -base T1WI_ns+orig -input ${rsftmp_path}/mask_all1+orig -1Dmatrix_apply ${rsfprep_path}/trans_t1_wrap.1D \
		-mast_dxyz 2 -final NN -quit \
		-prefix ${rsftmp_path}/mask_trans_t1
	3dTstat -min -prefix ${rsftmp_path}/mask_trans_t1_min ${rsftmp_path}/mask_trans_t1+orig
	3dMean -datum short -prefix  ${rsftmp_path}/mask_trans_t1_mean ${rsftmp_path}/mask_trans_t1_min+orig.HEAD
	3dcalc -a ${rsftmp_path}/mask_trans_t1_mean+orig -expr 'step(a-0.999)' -prefix ${rsftmp_path}/mask_trans_t1_final

	3dcalc -a ${rsftmp_path}/rsfMRI_trans_t1+orig -b ${rsftmp_path}/mask_trans_t1_final+orig \
		-expr 'a*b' -prefix ${rsfprep_path}/rsfMRI_regis_t1

	3dmerge -1blur_fwhm 4.0 -doall -prefix ${rsfprep_path}/rsfMRI_blur ${rsfprep_path}/rsfMRI_regis_t1+orig
	
done < ${code_path}/rsfMRI/Subject_rsfMRIrep.txt

# 3dTshift: -tzero, zero time slice; -tpattern, slice time pattern; -quintic, Interpolation algorithm;
# 3dvolreg: -verbose, Print progress reports; zpad, zeropad; -cubic, cubic polynomial interpolation;
# 3dbucket, align_epi_anat.py, @auto_tlrc, 3dAllineate
# 3dmerge
# 3dTstat, 3dcalc




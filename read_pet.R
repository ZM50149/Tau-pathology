read_pet <- function(subj, time) {
  file_path <- file.path(base_dir, subj, time,'Schaefer2018_200Parcels_7Networks')
  dat1 <- readxl::read_excel(file.path(file_path, excel_name1))
  dat2 <- readxl::read_excel(file.path(file_path, excel_name2))
  
  
  dat <- dat1 %>%
    left_join(dat2, by = "ROI_Index") 
  colnames(dat)[-1] <- c('SUVNode_PET_Abeta','SUVNode_PET_Tau')
  dat_long <- dat %>%
    rename(ROI_Index = 1) %>%          # 把第 1 列重命名为 ROI_Index
    pivot_longer(cols = -ROI_Index, names_to = "Metric", values_to = "Value") %>%
    mutate(Subject = subj, Time = time, Subject_File = paste(Subject, Time, sep = ",")) %>%
    dplyr::select(Subject_File, ROI_Index, Metric, Value)
  return(dat_long)}
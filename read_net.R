read_net <- function(subj, time) {
  file_path <- file.path(base_dir, subj, time,'Schaefer2018_200Parcels_7Networks')
  dat1 <- readxl::read_excel(file.path(file_path, excel_name1))
  dat2 <- readxl::read_excel(file.path(file_path, excel_name2))
  dat3 <- readxl::read_excel(file.path(file_path, excel_name3))
  
  dat_long1 <- dat1 %>% 
    rename(ROI_from = 1) %>% 
    pivot_longer(cols = -ROI_from, names_to = "ROI_to", values_to = "Value") %>%
    mutate(Subject = subj, Time = time, Subject_File = paste(Subject, Time, sep = ","),
           Net = 'T1WI') %>%
    dplyr::select(Subject_File,Net, ROI_from, ROI_to, Value) %>%
    dplyr::mutate(Value = atanh(Value))
  dat_long2 <- dat2 %>% 
    rename(ROI_from = 1) %>% 
    pivot_longer(cols = -ROI_from, names_to = "ROI_to", values_to = "Value") %>%
    mutate(Subject = subj, Time = time, Subject_File = paste(Subject, Time, sep = ","),
           Net = 'DTI') %>%
    dplyr::select(Subject_File,Net, ROI_from, ROI_to, Value)
  dat_long3 <- dat3 %>% 
    rename(ROI_from = 1) %>% 
    pivot_longer(cols = -ROI_from, names_to = "ROI_to", values_to = "Value") %>%
    mutate(Subject = subj, Time = time, Subject_File = paste(Subject, Time, sep = ","),
           Net = 'rsfMRI') %>%
    dplyr::select(Subject_File,Net, ROI_from, ROI_to, Value) %>%
    dplyr::mutate(Value = atanh(Value))
  dat_long <- dat_long1 %>% bind_rows(dat_long2) %>% bind_rows(dat_long3)
  return(dat_long)
}
r_boot <- replicate(B, {
  subj <- df_group[["Subject_File"]][grepl(var_group, df_group$Group)]
  subj_boot <- sample(subj, size = length(subj), replace = TRUE)
  
  Index_tmp <- grepl(seq1, Metric_All$Metric) 
  df_metric <- Metric_All[Index_tmp, ] %>% filter(Subject_File %in% subj_boot) %>% 
    group_by(Metric, ROI_Index) %>%
    summarise(Value = mean(Value, na.rm = TRUE), .groups = "drop") %>%
    mutate(Subject_File = paste0('Group,',var_group)) %>%
    dplyr::select(Subject_File, ROI_Index, Metric, Value) %>%
    mutate(ROI_Index = factor(ROI_Index, levels = roi_levels)) %>% arrange(ROI_Index)
  
  Index_tmp <- grepl(seq2, Connectome_All$Net) 
  df_connect <- Connectome_All[Index_tmp, ] %>% filter(Subject_File %in% subj_boot) %>% 
    group_by(Net, ROI_from, ROI_to) %>%
    summarise(Value = mean(Value, na.rm = TRUE), .groups = "drop") %>%
    mutate(Subject_File = paste0('Group,',var_group)) %>%
    dplyr::select(Subject_File,Net, ROI_from, ROI_to, Value) %>%
    mutate(
      ROI_from = factor(ROI_from, levels = roi_levels),
      ROI_to   = factor(ROI_to,   levels = roi_levels)
    ) %>% arrange(ROI_from, ROI_to)
  
  b <- rep(NA_real_, length(roi_levels))
  names(b) <- roi_levels
  for (seed in roi_levels) {
    y <- df_metric[!grepl(seed, df_metric$ROI_Index),][['Value']]
    Index_tmp <- grepl(seed, df_connect$ROI_from) & !grepl(seed, df_connect$ROI_to)
    x <- df_connect[Index_tmp, ][['Value']]
    fit <- lm(y ~ x)
    b[seed] <- coef(fit)['x'] 
  }
  cor(df_metric$Value, b, method = "pearson")
})

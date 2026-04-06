plotpet_f <- function(mydata, var_Metric, var_group){
  mydata <- mydata %>% group_by(Group, ROI_Index, Metric) %>%
    summarise(mean_Value = mean(Value, na.rm = TRUE), .groups = "drop") %>%
    left_join(df_map %>% dplyr::select(ROI_Index, Schaefer2018ROI),by = 'ROI_Index') %>%
    filter(Metric == var_Metric) %>%  filter(Group == var_group) %>%
    dplyr::select(Schaefer2018ROI, mean_Value) %>%
    mutate(mean_Value = case_when(mean_Value >  1.6  ~  1.6, mean_Value < 0.9  ~ 0.9,TRUE ~  mean_Value))
  colnames(mydata) <- c('region','mean_Value')
  
  p <- ggplot(mydata) +
    geom_brain(atlas = schaefer7_200, mapping  = aes(fill = mean_Value),size = 0,colour   = NA,
               position = position_brain(hemi ~ side), show.legend = TRUE) +
    scale_fill_gradientn(colours = c("#00007F", "blue", "#007FFF", "cyan", "yellow","#FF7F00","red"),
                         limits   = c(0.9, 1.6), name = "Fill_value",
                         guide = guide_colorbar(barwidth = 0.5, barheight = 10))+
    theme_brain() +
    theme(text = element_text(size = 10,family = "Times"),legend.position = "right") +
    labs(title    = "DTI connect",subtitle = "Schaefer2018 200 atlas")
  return(p)
}